local LoadingMode = require("src.engine.loading.LoadingMode")
---@class Assets
---
---@field loaded boolean
---
---@field data Assets.data
---
---@field frames_for table<string, {[1]: string, [2]: number}>
---@field texture_ids table<love.Image, string>
---@field sounds table<string, Sound>
---@field sound_instances table<string, Sound[]>
---@field quads table<string, love.Quad>
---
---@field saved_data table?
---
local Assets = {}
local self = Assets

---@class Assets.data
---@field texture table<string, love.Image>
---@field texture_data table<string, love.ImageData>
---@field frames table<string, love.Image[]>
---@field frame_ids table<string, string[]>
---@field fonts table<string, love.Font|{default: number, [number]: love.Font}>
---@field font_data table<string, love.Data>
---@field font_bmfont_data table<string, string>
---@field font_image_data table<string, love.ImageData>
---@field font_settings table<string, Assets.font_settings>
---@field sound_data table<string, love.SoundData>
---@field sound_settings table<string, Assets.sound_settings>
---@field music table<string, string>
---@field shaders table<string, love.Shader>
---@field shader_paths table<string, string>
---@field videos table<string, string>
---@field bubble_settings table<string, table>

--- Settings for a font asset, paired with the actual font data as a .json file.
---@class Assets.font_settings
---@field defaultSize integer? # The default size of the font.
---@field autoScale boolean? # Whether to scale the default-sized font to fit requested sizes. This is true by default for image and BMFont fonts.
---@field glyphs string? # (Image fonts only) Characters in the font, in order from left to right.
---@field hinting love.HintingMode? # (TrueType fonts only) The hinting mode to load the font with.
---@field fallbacks Assets.font_settings.fallbacks[]? # Fallback fonts to use in case there are missing glyphs.

---@class Assets.font_settings.fallbacks
---@field font string # ID of the fallback font. It must be of the same font type as the base font.
---@field size number? # (TrueType fonts only) The default size of the fallback font.

--- Settings for a sound asset, paired with the actual sound data as a .json file.
---@class Assets.sound_settings
---@field volume number? # Default volume to play the sound at.

Assets.saved_data = nil

---@internal
---@return any task
function Assets.getQueue(bucket_id, asset_type)
    if not self.queued_tasks[bucket_id] then
        self.queued_tasks[bucket_id] = {}
    end
    if not self.queued_tasks[bucket_id][asset_type] then
        self.queued_tasks[bucket_id][asset_type] = {}
    end
    return self.queued_tasks[bucket_id][asset_type]
end

function Assets.init()
    Assets.clear()
    AssetLoaders.init()
    self.queued_tasks = {}
    self.asset_load_in_channel = love.thread.getChannel("asset_load_in")
    self.asset_load_out_channel = love.thread.getChannel("asset_load_out")
    self.asset_load_in_channel:clear()
    self.asset_load_out_channel:clear()
    local thread_arg = Kristal.Args["asset-loader-threads"]
    local configured_threads = tonumber(thread_arg and thread_arg[1])
        or tonumber(Kristal.Config["assetLoaderThreads"])
        or 0
    local processor_count = love.system.getProcessorCount()
    if configured_threads <= 0 then
        configured_threads = math.min(4, math.max(1, processor_count - 1))
    end
    self.asset_load_worker_count = math.max(1, math.min(8, math.floor(configured_threads)))
    self.asset_load_in_flight_limit = math.max(64, self.asset_load_worker_count * 32)
    self.asset_load_threads = {}
    for worker_id = 1, self.asset_load_worker_count do
        local thread = love.thread.newThread("src/engine/loading/assetloadthread.lua")
        thread:start(worker_id)
        table.insert(self.asset_load_threads, thread)
    end
    print(string.format("[AssetLoader] Started %d decode worker(s) on %d logical processor(s), queue limit %d",
        self.asset_load_worker_count, processor_count, self.asset_load_in_flight_limit))
    ---@type AssetBucket[]
    self.buckets = {
        AssetBucket("engine", { "assets" }),
        AssetBucket("project", { "assets" }),
    }
    self.getBucket("engine"):startLoading({ "assets" })
end

function Assets.shutdown()
    for _, thread in ipairs(self.asset_load_threads or {}) do
        if thread:isRunning() then self.asset_load_in_channel:push("stop") end
    end
end

---@return boolean loading
function Assets.isLoading()
    for _, bucket in ipairs(self.buckets or {}) do
        if bucket.state == AssetBucket.State.LOADING then return true end
    end
    return false
end

---@return integer, integer
function Assets.getAssetCount()
    local asset_total = 0
    local asset_loaded = 0
    for _, bucket in pairs(self.buckets) do
        asset_loaded = asset_loaded + bucket.assets_loaded
        asset_total = asset_total + bucket.assets_total
    end
    return asset_loaded, asset_total
end

---@param bucket_id string
---@return table? stats
function Assets.getLoadStats(bucket_id)
    return self.getBucket(bucket_id).last_load_stats
end

function Assets.clear()
    self.loaded = false
    self.data = {
        texture = {},
        texture_data = {},
        frame_ids = {},
        frames = {},
        fonts = {},
        font_data = {},
        font_bmfont_data = {},
        font_image_data = {},
        font_settings = {},
        sound_data = {},
        sound_settings = {},
        music = {},
        videos = {},
        bubbles = {},
        bubble_settings = {},
        shaders = {},
        shader_paths = {}
    }
    self.frames_for = {}
    self.texture_ids = {}
    self.sounds = {}
    self.sound_instances = {}
    self.quads = {}
end

---@param path string
---@return new_path string
function Assets.checkSpritesOverride(path)
    local split_path = Utils.splitFast(path, "/")
    if #split_path > 1 then
        if split_path[1] == "player" then
            table.insert(split_path, 2, Kristal.getSoulFacing())
            return table.concat(split_path, "/")
        end
    end
    return path
end

---@param data Assets.data
function Assets.loadData(data)
    TableUtils.merge(self.data, data, true)

    self.parseData(data)

    self.loaded = true
end

---@param asset_type string
---@param asset_id string
---@return any asset
function Assets.get(asset_type, asset_id)
    if not AssetLoaders.exists(asset_type) then
        error(string.format("Attempt to get unknown asset type '%s' with id '%s'", asset_type, asset_id), 2)
    end
    return Assets.internalGet(asset_type, asset_id, 2)
end

function Assets.tryGet(asset_type, asset_id)
    if not AssetLoaders.exists(asset_type) then
        error(string.format("Attempt to get unknown asset type '%s' with id '%s'", asset_type, asset_id), 2)
    end
    if Assets.internalHas(asset_type, asset_id) then
        return Assets.internalGet(asset_type, asset_id)
    end
end

--- Iterate over assets of a particular type.
---@param asset_type string
---@param id_prefix string?
---@return fun(): string
function Assets.iterate(asset_type, id_prefix)
    id_prefix = id_prefix or ""
    return coroutine.wrap(function()
        for _, bucket in ipairs(self.buckets) do
            for id in pairs(Assets.getQueue(bucket.bucket_id, asset_type)) do
                if StringUtils.startsWith(id, id_prefix) then
                    coroutine.yield(id)
                end
            end
            for id in pairs(bucket.loaded_assets[asset_type] or {}) do
                if StringUtils.startsWith(id, id_prefix) then
                    coroutine.yield(id)
                end
            end
        end
    end)
end

---@private
---@param asset_type string
---@param asset_id string
---@return any asset
function Assets.internalGet(asset_type, asset_id, error_level)
    for i = #self.buckets, 1, -1 do
        if self.buckets[i]:has(asset_type, asset_id) then
            return self.buckets[i]:get(asset_type, asset_id)
        end
    end
    local errstring = string.format("Attempt to get missing asset of type '%s' with ID '%s'", asset_type, asset_id)
    error(errstring, error_level)
end

---@private
---@param asset_type string
---@param asset_id string
---@return boolean found
function Assets.internalHas(asset_type, asset_id)
    for i = #self.buckets, 1, -1 do
        if self.buckets[i]:has(asset_type, asset_id) then
            return true
        end
    end
    return false
    
end

---@private
---@param exact_id string
---@return love.Image? texture
---@return love.ImageData? data
function Assets.internalGetExactSprite(exact_id)
    for i = #self.buckets, 1, -1 do
        local bucket = self.buckets[i]
        if bucket:hasExactSprite(exact_id) then
            return bucket:getExactSprite(exact_id)
        end
    end
    return nil, nil
end

---@param bucket_id string
---@return AssetBucket bucket
function Assets.getBucket(bucket_id)
    for i = 1, #self.buckets do
        if self.buckets[i].bucket_id == bucket_id then
            return self.buckets[i]
        end
    end
    error(string.format("Attempt to get non-existent bucket '%s'", bucket_id))
end

function Assets.saveData()
    self.saved_data = {
        data = TableUtils.copy(self.data, true),
        frames_for = TableUtils.copy(self.frames_for, true),
        texture_ids = TableUtils.copy(self.texture_ids, true),
        sounds = TableUtils.copy(self.sounds, true),
    }
end

---@return boolean
function Assets.restoreData()
    if self.saved_data then
        Assets.clear()
        for k, v in pairs(self.saved_data) do
            self[k] = TableUtils.copy(v, true)
        end
        self.loaded = true
        return true
    else
        return false
    end
end

---@param data Assets.data
function Assets.parseData(data)
    -- thread can't create images, we do it here
    for key, image_data in pairs(data.texture_data) do
        self.data.texture[key] = love.graphics.newImage(image_data)
        self.texture_ids[self.data.texture[key]] = key
    end

    -- create frame tables with images
    for key, ids in pairs(data.frame_ids) do
        self.data.frames[key] = {}
        for i, id in pairs(ids) do
            self.data.frames[key][i] = self.data.texture[id]
            self.frames_for[id] = { key, i }
        end
    end

    -- create TTF fonts
    for key, file_data in pairs(data.font_data) do
        local default = data.font_settings[key] and data.font_settings[key].defaultSize or 12
        self.data.fonts[key] = { default = default }
    end
    -- create bmfont fonts
    for key, file_path in pairs(data.font_bmfont_data) do
        data.font_settings[key] = data.font_settings[key] or {}
        if data.font_settings[key].autoScale == nil then
            data.font_settings[key].autoScale = true
        end
        self.data.fonts[key] = love.graphics.newFont(file_path)
    end
    -- set up bmfont font fallbacks
    for key, _ in pairs(data.font_bmfont_data) do
        if data.font_settings[key].fallbacks then
            local fallbacks = {}
            for _, fallback in ipairs(data.font_settings[key].fallbacks) do
                local font = self.data.fonts[fallback.font]
                if type(font) == "table" or (self.data.font_settings[fallback.font] and self.data.font_settings[fallback.font].glyphs) then
                    error("Attempt to use TTF or image fallback on BMFont font: " .. key)
                else
                    table.insert(fallbacks, font)
                end
            end
            self.data.fonts[key]:setFallbacks(unpack(fallbacks))
        end
    end
    -- create image fonts
    for key, image_data in pairs(data.font_image_data) do
        local glyphs = data.font_settings[key] and data.font_settings[key].glyphs or ""
        data.font_settings[key] = data.font_settings[key] or {}
        if data.font_settings[key].autoScale == nil then
            data.font_settings[key].autoScale = true
        end
        self.data.fonts[key] = love.graphics.newImageFont(image_data, glyphs)
    end
    -- set up image font fallbacks
    for key, _ in pairs(data.font_image_data) do
        if data.font_settings[key].fallbacks then
            local fallbacks = {}
            for _, fallback in ipairs(data.font_settings[key].fallbacks) do
                local font = self.data.fonts[fallback.font]
                if type(font) == "table" or not (self.data.font_settings[fallback.font] and self.data.font_settings[fallback.font].glyphs) then
                    error("Attempt to use TTF or BMFont fallback on image font: " .. key)
                else
                    table.insert(fallbacks, font)
                end
            end
            self.data.fonts[key]:setFallbacks(unpack(fallbacks))
        end
    end

    -- may be a memory hog, we clone the existing source so we dont need the sound data anymore
    --self.data.sound_data = {}
end

function Assets.update()
    local sounds_to_remove = {}
    for key, sounds in pairs(self.sound_instances) do
        for _, sound in ipairs(sounds) do
            if not sound:isPlaying() then
                table.insert(sounds_to_remove, { key = key, value = sound })
            end
        end
    end
    for _, sound in ipairs(sounds_to_remove) do
        TableUtils.removeValue(self.sound_instances[sound.key], sound.value)
    end
    for _, thread in ipairs(self.asset_load_threads or {}) do
        if not thread:isRunning() then
            local thread_error = thread:getError()
            if thread_error then error("Asset loader thread failed:\n" .. thread_error) end
        end
    end

    local max_in_flight = self.asset_load_in_flight_limit or 64
    local in_flight = 0
    for _, bucket in ipairs(self.buckets) do in_flight = in_flight + bucket.pending_tasks end
    for _, bucket in ipairs(self.buckets) do
        if in_flight >= max_in_flight then break end
        in_flight = in_flight + bucket:dispatchTasks(max_in_flight - in_flight)
    end

    local start_time = love.timer.getTime()
    local state = Kristal.getState()
    local blocking_load = MOD_LOADING
        or state == Kristal.States["Loading"]
        or state == Kristal.States["Empty"]
    local apply_budget = blocking_load and (2 / 30) or (0.5 / 30)
    while self.asset_load_out_channel:getCount() > 0 do
        local message = self.asset_load_out_channel:pop()
        local bucket = self.getBucket(message.bucket_id)
        if bucket.state == AssetBucket.State.LOADING
            and bucket.generation == message.generation then
            bucket:receiveTask(message.asset_type, message.asset_id,
                message.success, message.result, message.decode_time,
                message.worker_id, message.worker_heap_kb)
            if Kristal.Config["verboseLoader"] then
                Kristal.Loader.message = string.format("%s/%s: %s",
                    message.bucket_id, message.asset_type, message.asset_id)
            end
        elseif message.success then
            AssetLoaders.get(message.asset_type):releaseOutput(message.result)
        end
        if love.timer.getTime() - start_time >= apply_budget then break end
    end

    in_flight = 0
    for _, bucket in ipairs(self.buckets) do in_flight = in_flight + bucket.pending_tasks end
    for _, bucket in ipairs(self.buckets) do
        if in_flight >= max_in_flight then break end
        in_flight = in_flight + bucket:dispatchTasks(max_in_flight - in_flight)
    end

    for _, bucket in ipairs(self.buckets) do bucket:finishIfReady() end

    if self.isLoading() then
        Kristal.Overlay.setLoading(true)
    elseif Kristal.Loader.waiting == 0 then
        Kristal.Loader.message = ""
		Kristal.Overlay.setLoadBarProgress(1, true)
        Kristal.Overlay.setLoading(false)
    end
end

---@param path string
---@return table
function Assets.getBubbleData(path)
    return self.get("bubble", path)
end

---@return FontAssetLoader.Font
function Assets.getFontInfo(asset_id)
    return self.get("font", asset_id)
end

---@param path string
---@param size? number
---@return love.Font
function Assets.getFont(path, size)
    local font = self.getFontInfo(path)
    local font_cache = self.data.fonts[path] or {}
    self.data.fonts[path] = font_cache
    local settings = font.settings or {}
    if not font.font then
        if settings.autoScale then
            size = font.default
        else
            size = size or font.default
        end
        if not font_cache[size] then
            ---@diagnostic disable-next-line: param-type-mismatch
            font_cache[size] = love.graphics.newFont(font.font_data --[[@as string]], size, settings.hinting or "mono")

            if settings.fallbacks then
                local fallbacks = {}

                for _, fallback in ipairs(settings.fallbacks) do
                    local fb_font = self.get("font", fallback.font).settings

                    if type(fb_font) ~= "table" then
                        error("Attempt to use image or BMFont fallback on TTF font: " .. path)
                    else
                        local ratio = (fallback.size or fb_font.default) / font.default
                        table.insert(fallbacks, self.getFont(fallback.font, size * ratio))
                    end
                end

                font_cache[size]:setFallbacks(unpack(fallbacks))
            end
        end
        return font_cache[size]
    else
        return font.font
    end
end

---@param path string
function Assets.getFontData(path)
    return self.getFontInfo(path).settings or {}
end

---@param path string
---@param size? number
---@return number
function Assets.getFontScale(path, size)
    local data = self.data.font_settings[path]
    if data and data.autoScale then
        return (size or 1) / (data.defaultSize or 1)
    else
        return 1
    end
end

---@param path string
---@return love.Image
function Assets.getTexture(path)
    local exact_texture = self.internalGetExactSprite(path)
    if exact_texture then return exact_texture end

    local identifier, split_frame = SpriteAssetLoader.splitIdentifier(path)
    local frames = self.getFrames(identifier)
    if not frames then return nil end
    local texture = frames[split_frame or 1] or error(string.format("Out-of-bounds frame %s on sprite '%s'", split_frame, identifier))
    return texture
end

---@return boolean
function Assets.hasSprite(asset_id)
    return Assets.internalHas("sprite", asset_id)
end

--[[Utils.hook(Assets, "getTexture", function (orig, path)
    return orig(Assets.checkSpritesOverride(path)) or orig(path)
end)]]

---@param path string
---@return love.ImageData
function Assets.getTextureData(path)
    local _, exact_data = self.internalGetExactSprite(path)
    if exact_data then return exact_data end

    local identifier, split_frame = SpriteAssetLoader.splitIdentifier(path)
    if not self.internalHas("sprite", identifier) then return nil end
    local frames = self.get("sprite", identifier).data
    local texture = frames[split_frame or 1] or error(string.format("Out-of-bounds frame %s on sprite '%s'", split_frame, identifier))
    return texture
end

---@param texture love.Image|string
---@return string
function Assets.getTextureID(texture)
    if type(texture) == "string" then return texture end
    for bucket_n = #Assets.buckets, 1, -1 do
        local id = Assets.buckets[bucket_n].texture_ids[texture]
        if id then return id end
    end
end

---@param path string
---@return love.Image[]
function Assets.getFrames(path)
    if not self.internalHas("sprite", path) then return nil end
    return self.get("sprite", path).textures
end

--[[Utils.hook(Assets, "getFrames", function (orig, path)
    return orig(Assets.checkSpritesOverride(path)) or orig(path)
end)]]

---@param path string
---@return string[]
function Assets.getFrameIds(path)
    if not self.internalHas("sprite", path) then return nil end
    return self.get("sprite", path).frame_ids
end

---@param texture string
---@return string texture, number frame
function Assets.getFramesFor(texture)
    for bucket_n = #self.buckets, 1, -1 do
        local bucket = self.buckets[bucket_n]
        if bucket:hasExactSprite(texture) then
            return bucket:getFramesForExactSprite(texture)
        end
    end
    return nil, nil
end

---@param path string
---@return love.Image[]
function Assets.getFramesOrTexture(path)
    local exact_texture = self.internalGetExactSprite(path)
    if exact_texture then return { exact_texture } end
    return self.getFrames(path)
end

---@param x number
---@param y number
---@param w number
---@param h number
---@param sw number
---@param sh number
---@return love.Quad
function Assets.getQuad(x, y, w, h, sw, sh)
    local key = x .. "," .. y .. "," .. w .. "," .. h .. "," .. sw .. "," .. sh
    if not self.quads[key] then
        self.quads[key] = love.graphics.newQuad(x, y, w, h, sw, sh)
    end
    return self.quads[key]
end

---@param sound string
---@return Sound
function Assets.getSound(sound)
    return self.tryGet("sound", sound)
end

function Assets.hasSound(sound)
    return self.internalHas("sound", sound)
end

---@param sound string
---@return Sound
function Assets.newSound(sound)
    local source = self.getSound(sound)
    if not source then return end
    return source:clone()
end

---@param sound string
---@return Sound
function Assets.startSound(sound)
    local src = self.get("sound", sound)
    src:stop()
    src:play()
    return src
end

---@param sound string
---@param actually_stop? boolean
function Assets.stopSound(sound, actually_stop)
    for _, src in ipairs(self.sound_instances[sound] or {}) do
        if actually_stop then
            src:stop()
        else
            src:setVolume(0)
            if src:isLooping() then
                src:setLooping(false)
            end
        end
    end
    if actually_stop then
        self.sound_instances[sound] = {}
    end
end

function Assets.stopAllSounds()
    for key,_ in pairs(Assets.sound_instances) do
        Assets.stopSound(key, true)
    end
end

---@param sound string
---@param volume? number
---@param pitch? number
---@return Sound
function Assets.playSound(sound, volume, pitch)
    if self.hasSound(sound) then
        self.sound_instances[sound] = self.sound_instances[sound] or {}
        local src = self.getSound(sound):clone()

        if volume then
            src:setVolume(volume)
        end

        if pitch then
            src:setPitch(pitch)
        end

        src:play()

        table.insert(self.sound_instances[sound], src)

        return src
    else
        Logging.warnNotify("Sound not found: \"" .. sound .. "\"")
    end
end

---@param sound string
---@param volume? number
---@param pitch? number
---@param actually_stop? boolean
---@return Sound
function Assets.stopAndPlaySound(sound, volume, pitch, actually_stop)
    self.stopSound(sound, actually_stop)
    return self.playSound(sound, volume, pitch)
end

---@param music string
---@return MusicAssetLoader.MusicResult
function Assets.getMusic(music)
    return self.get("music", music)
end

function Assets.hasMusic(music)
    return self.internalHas("music", music)
end

---@param music string
---@return string
function Assets.getMusicPath(music)
    if not self.internalHas("music", music) then
        ---@diagnostic disable-next-line
        return nil, string.format("Attempt to fetch missing music '%s'", music)
    end
    return self.getMusic(music).path
end

---@param video string
---@return string
function Assets.getVideoPath(video)
    return self.get("video", video)
end

---@param video string
---@param load_audio? boolean
---@return love.Video
function Assets.newVideo(video, load_audio)
    return love.graphics.newVideo(self.getVideoPath(video), { audio = load_audio })
end

---@param id string
---@return love.Shader
function Assets.getShader(id)
    if self.internalHas("shader", id) then
        return self.get("shader", id).shader
    end
end

function Assets.newShader(id)
    return love.graphics.newShader(self.get("shader", id).source)
end

function Assets.hasShader(id)
    return self.internalHas("shader", id)
end

return Assets
