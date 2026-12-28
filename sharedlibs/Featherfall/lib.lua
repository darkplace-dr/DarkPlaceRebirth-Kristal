local Featherfall = {
    id = "featherfall",
    state = "FEATHERFALL",
    transition_timer = 0,
    transition_timemax = 20,
    transition_extra_time = 0,
    transition_mode = 0,
    transition_projection_hold = 0,
    transition_source = nil,
    transition_platform_target_x = nil,
    transition_platform_target_y = nil,
    transition_prop = nil,
    follower_transition_props = {},
    transition_visual_owner = nil,
    follower_visual_owners = {},
    statue_refusal_callback = nil,
    pending_platform = false,
    platforming = false,
    floortex_projection_layers = {},
    action_ui = nil,
    dynamic_platforms = {},
    petalwings = {},
    action_colors = {},
    action_gradients = {},
    action_labels = {},
    platform_camera = nil,
    platform_dialogue = nil,
    platform_pause_coyote = 0,
    platform_hitstop = 0,
    platform_hitstop_pending = 0,
    camera_restore_pending = false,
}

_G.Featherfall = Featherfall

Featherfall.constants = {
    transition_timemax = 20,
    transition_platform_delay = 8,
    transition_extra_threshold = 10,
    transition_extra_time = 9,
    exit_prop_x_offset = 0,
    exit_prop_y_offset = 0,

    gravity = 1.25,
    fall_speed = 20,
    hspeed_max = 9,
    air_accel = 2,
    air_decel = 0.5,
    ground_accel = 2,
    ground_decel = 0.65,
    jumpheight = 20,
    jump_mintime = 4,
    coyote = 4,
    jumpbuffer = 4,
    jumpsquat = 2,
    dashspeed = 11,
    camera_lerptime_max = 15,
    camera_zone_lerpstrength = 1,
}

Featherfall.assets = {
    effects = {
        landingdust = "effects/platform/landingdust",
        landingdust_new = "effects/platform/landingdust_new",
        petal_barrier = "effects/platform/petal/barrier",
        petalwing = "effects/platform/petalwing",
    },
    statue = {
        base = "world/statue/base",
        top = "world/statue/top",
        bottom = "world/statue/bottom",
        wings = "world/statue/wings",
        light = "world/statue/light",
        fall_cue = "world/statue/fall_cue",
        palette = "effects/platform/statue_palette",
    },
}

Featherfall.sounds = {
    enter = "platswap_2",
    exit = "platswap_1",
    statue_recover = "impact",
    pit_start = "firework_send",
    pit_jump = "jump",
    pit_wing = "wing",
    action_open = "spearrise",
    action_select = "plat_act_select",
    action_auto_select = "ui_select",
    action_move = "plat_act_move",
    action_fail = "plat_act_move_fail",
    action_ready = "boost",
    action_release = "rudebuster_swing",
    action_heal = "power",
    action_axe_ready = "wallclaw",
    action_platform_grab = "grab",
    slashpusher_launch = "glove_launch",
    slashpusher_bounce = "bounceflower_subtle",
    dash_start = "weaponpull_fast",
    dash_cancel = "wing",
    dash_windloop = "plat_windloop",
    dash_impact = "punchmed",
    dash_impact_cymbal = "cymbal",
    torii_sparkle = "sparkle_glock",
    petal_grab = "grab",
    petal_drain = "petaldrain",
    transition_flip = "dtrans_flip",
    attack_1 = "ui_cancel_small",
    attack_2 = "heavyswing",
    attack_3 = "ultraswing",
    landing = "noise",
    jump_launch = "ui_cancel_small",
}

local function clamp01(value)
    return MathUtils.clamp(value, 0, 1)
end

local function inverseLerp(from, to, value)
    if from == to then
        return 0
    end
    return (value - from) / (to - from)
end

local function easeInOutSine(value)
    value = clamp01(value)
    return -(math.cos(math.pi * value) - 1) / 2
end

local function easeInOutQuad(value)
    value = clamp01(value)
    if value < 0.5 then
        return 2 * value * value
    end
    return 1 - (((-2 * value) + 2) ^ 2) / 2
end

function Featherfall:computeBezier(curve, iteration)
	local numpoints = math.max(#curve.x, #curve.y)
	if numpoints < 2 then return nil end
	local points = {}
	local iterations = iteration * 2
	local iter = 1 / iterations
	for i = 1, numpoints do
		local p0x = curve.x[i]
		local p0y = curve.y[i]
		local p1x = curve.x[i] + curve.tx1[i]
		local p1y = curve.y[i] + curve.ty1[i]
		local p2x = curve.x[math.min(i + 1, numpoints)] + curve.tx0[math.min(i + 1, numpoints)]
		local p2y = curve.y[math.min(i + 1, numpoints)] + curve.ty0[math.min(i + 1, numpoints)]
		local p3x = curve.x[math.min(i + 1, numpoints)]
		local p3y = curve.y[math.min(i + 1, numpoints)]
		for j = 0, iterations do
			local t = j * iter
			local t2 = t * t
			local t3 = t2 * t
			local mt = 1 - t
			local mt2 = mt * mt
			local mt3 = mt2 * mt
			local vx = (p0x * mt3) + (3 * p1x * mt2 * t) + (3 * p2x * mt * t2) + (p3x * t3)
			local vy = (p0y * mt3) + (3 * p1y * mt2 * t) + (3 * p2y * mt * t2) + (p3y * t3)
			table.insert(points, {x = vx, value = vy})
		end
	end
	return points
end

function Featherfall:init()
    local aliases = {
        platform_statue = "platform/statue",
        platform_attackable = "platform/attackable",
        platform_slashpusher = "platform/slashpusher",
        platform_bounce_flower = "platform/slashpusher",
        platform_slashpusher_anchor = "platform/slashpusher_anchor",
        platform_torii_gate = "platform/torii_gate",
        platform_speed_gate = "platform/torii_gate",
        platform_dash_gate = "platform/torii_gate",
        platform_floor = "platform/floor",
        platform_slope = "platform/floor",
        platform_block = "platform/block",
        platform_checkpoint = "platform/checkpoint",
        platform_followercue = "platform/followercue",
        platform_action_target = "platform/action_target",
        platform_talk = "platform/talk",
        platform_text_at_bottom_zone = "platform/text_at_bottom_zone",
        platform_bullet = "platform/bullet",
        platform_bullet_emitter = "platform/bullet_emitter",
        platform_bullet_blue = "platform/bullet",
        platform_fallcue = "platform/fall_cue",
        platform_fall_cue = "platform/fall_cue",
        platform_cam_steadyzone = "platform/cam_steadyzone",
        platform_cam_clampzone = "platform/cam_clampzone",
        platform_cam_nudgezone = "platform/cam_nudgezone",
        platform_cam_autoscroll = "platform/cam_autoscroll",
        platform_cam_extra_target = "platform/cam_extra_target",
        platform_floortex_floor = "platform/floortex_floor",
        platform_floortex_auto = "platform/floortex_auto",
        platform_floortex_front = "platform/floortex_front",
        platform_floortex_back = "platform/floortex_back",
        platform_floortex_yplat = "platform/floortex_yplat",
        platform_floortex_yorigin = "platform/floortex_yorigin",
        platform_wardrobe = "platform/wardrobe",
    }

    for alias, event_id in pairs(aliases) do
        Game:registerEvent(alias, function(data)
            return Registry.createLegacyEvent(event_id, data)
        end)
    end

	-- Values from Deltarune's "ac_ripples" anim curve. Don't ask how I got these lol
	self.ripple_curve = {
		norm = self:computeBezier({
			x = {0, 0.051526718, 1},
			y = {0, 0.20855069, 1},
			tx0 = {-0.1, -0.007633588, -0.62404585},
			tx1 = {0, 0.014325198, 0.1},
			ty0 = {0, -0.06856331, -0.0013129711},
			ty1 = {0, 0.12866598, 0},
		}, 16),
		slow = self:computeBezier({
			x = {0, 0.013358779, 1},
			y = {0, 0.10375321, 1},
			tx0 = {-0.1, -0.010598192, -0.69488364},
			tx1 = {0.0000000002337616, 0.06633949, 0.1},
			ty0 = {0, -0.046568524, -0.37333333},
			ty1 = {0, 0.2914962, 0},
		}, 16),
	}
    self:resetControllerState()
end

function Featherfall:resetControllerState()
    self:restorePlayerVisual()
    self:restoreAllFollowerVisuals()
    self:restoreAllFloortexSourceVisibility()
    if self.transition_prop and self.transition_prop.parent then
        self.transition_prop.suppress_finish = true
        self.transition_prop:remove()
    end
    for follower, prop in pairs(self.follower_transition_props or {}) do
        if prop and prop.parent then
            prop.suppress_finish = true
            prop:remove()
        end
        self.follower_transition_props[follower] = nil
    end
    self.transition_timer = 0
    self.transition_timemax = self.constants.transition_timemax
    self.transition_extra_time = 0
    self.transition_mode = 0
    self.transition_projection_hold = 0
    self.transition_source = nil
    self.transition_prop = nil
    self.follower_transition_props = {}
    self.transition_visual_owner = nil
    self.follower_visual_owners = {}
    self.pending_platform = false
    self.platforming = false
    self.platform_pause_coyote = 0
    self.platform_hitstop = 0
    self.platform_hitstop_pending = 0
    self.camera_restore_pending = false
    self.dynamic_platforms = {}
    self:resetPlatformCamera()
    self:clearPetalWings(true)
    if self.action_ui and self.action_ui.parent then
        self.action_ui:remove()
    end
    self.action_ui = nil
    self:closePlatformText()
end

function Featherfall:getConfig(key, default)
    local value = Kristal.getLibConfig(self.id, key)
    if value == nil then
        return default
    end
    return value
end

function Featherfall:getEnabledFlag()
    return self:getConfig("enabled_flag", "PLATFORMING_ENABLED")
end

function Featherfall:getMapProperties()
    local map = Game.world and Game.world.map
    return map and map.data and map.data.properties or {}
end

function Featherfall:getSourceProperties(source)
    return type(source) == "table" and source.properties or {}
end

function Featherfall:getPropertyFrom(properties, names)
    for _, name in ipairs(names) do
        if properties[name] ~= nil then
            return properties[name]
        end
    end
end

function Featherfall:getLayeredProperty(source, source_names, map_names, config_key, default)
    local value = self:getPropertyFrom(self:getSourceProperties(source), source_names or {})
    if value ~= nil then
        return value
    end

    value = self:getPropertyFrom(self:getMapProperties(), map_names or source_names or {})
    if value ~= nil then
        return value
    end

    if config_key then
        return self:getConfig(config_key, default)
    end

    return default
end

function Featherfall:getFloorLayerPrefix()
    return self:getConfig("floor_layer_prefix", "floors_")
end

function Featherfall:getWallLayerPrefix()
    return self:getConfig("wall_layer_prefix", "walls_")
end

function Featherfall:getAttackPressMode(source)
    local value = self:getLayeredProperty(
        source,
        {"attack_press_mode", "platform_attack_press_mode"},
        {"platform_attack_press_mode"},
        "attack_press_mode",
        0
    )
    if value == true then
        return 1
    elseif value == false then
        return 0
    end
    return tonumber(value) or 0
end

function Featherfall:getActionStateForKind(kind, target)
    local player = Game.world and Game.world.player
    local player_state = player and player.platform_state
    if player_state and player_state.getActionState then
        local character, state, data = player_state:getActionState(kind, target)
        return character, state, data
    end
end

function Featherfall:getActionPresentation(kind, target, state, data)
    kind = PlatformActionUtils.normalizeKind(kind)
    local presentation = {}
    PlatformActionUtils.copyPresentation(presentation, PlatformActionUtils.default_presentation[kind])
    local color_kind = kind
	if kind == "soul" then color_kind = Game.party[1].id end
    local color_presentation = {}
    PlatformActionUtils.copyPresentation(color_presentation, PlatformActionUtils.default_presentation[color_kind])

    local registered_color = self.action_colors and self.action_colors[color_kind]
    local registered_gradient = self.action_gradients and self.action_gradients[color_kind]
    local registered_label = self.action_labels and self.action_labels[kind]
    if registered_color ~= nil then
        presentation.color = registered_color
    end
    if registered_gradient ~= nil then
        presentation.gradient = registered_gradient
    end
    if registered_label ~= nil then
        presentation.label = registered_label
    end

    if not state then
        local _, resolved_state, resolved_data = self:getActionStateForKind(kind, target)
        state = resolved_state
        data = data or resolved_data
    end

    local actor = state and state.getPlatformActor and state:getPlatformActor()
    if actor and actor.getPlatformActionPresentation then
        PlatformActionUtils.copyPresentation(presentation, actor:getPlatformActionPresentation(kind, state, target, data))
    end

    if target and target.getPlatformActionPresentation then
        PlatformActionUtils.copyPresentation(presentation, target:getPlatformActionPresentation(kind, state, data))
    end

    presentation.color = PlatformActionUtils.resolveValue(color_presentation.color, color_kind, target, state, data)
    presentation.label_color = PlatformActionUtils.resolveValue(color_presentation.label_color, color_kind, target, state, data)
    presentation.gradient = PlatformActionUtils.resolveValue(color_presentation.gradient, color_kind, target, state, data)
    presentation.label = PlatformActionUtils.resolveValue(presentation.label, kind, target, state, data)
    if not presentation.color and presentation.gradient then
        presentation.color = PlatformActionUtils.sampleGradient(presentation.gradient)
    end
    if not presentation.label_color then
        presentation.label_color = presentation.color
    end

    return presentation
end

function Featherfall:getActionColor(kind, target, state, data)
    local color = self:getActionColorTable(kind, target, state, data)
    if color then
        return color
    end
    return Game.party[1].color
end

function Featherfall:getActionColorTable(kind, target, state, data)
    local presentation = self:getActionPresentation(kind, target, state, data)
    return presentation and presentation.color
end

function Featherfall:registerActionColor(kind, color)
    kind = PlatformActionUtils.normalizeKind(kind)
    self.action_colors = self.action_colors or {}
    self.action_colors[kind] = color
end

function Featherfall:getActionGradient(kind, target, state, data)
    local presentation = self:getActionPresentation(kind, target, state, data)
    return presentation and presentation.gradient
end

function Featherfall:registerActionGradient(kind, gradient)
    kind = PlatformActionUtils.normalizeKind(kind)
    self.action_gradients = self.action_gradients or {}
    self.action_gradients[kind] = gradient
end

function Featherfall:getActionLabel(kind, target, state, data)
    local presentation = self:getActionPresentation(kind, target, state, data)
    return presentation and presentation.label
end

function Featherfall:registerActionLabel(kind, label)
    kind = PlatformActionUtils.normalizeKind(kind)
    self.action_labels = self.action_labels or {}
    self.action_labels[kind] = label
end

function Featherfall:makeRipple(x, y, options)
    if not Game.world then
        return
    end
    local ripple = PlatformRipple(x, y, options)
    Game.world:spawnObject(ripple, ripple.layer)
    return ripple
end

function Featherfall:registerPetalWing(petalwing)
    if not petalwing then
        return
    end
    self.petalwings = self.petalwings or {}
    for _, existing in ipairs(self.petalwings) do
        if existing == petalwing then
            return
        end
    end
    table.insert(self.petalwings, petalwing)
end

function Featherfall:unregisterPetalWing(petalwing)
    for index = #(self.petalwings or {}), 1, -1 do
        if self.petalwings[index] == petalwing then
            table.remove(self.petalwings, index)
        end
    end
end

function Featherfall:clearPetalWings(silent)
    if silent then
        local petalwings = self.petalwings or {}
        self.petalwings = {}
        for index = #petalwings, 1, -1 do
            local petalwing = petalwings[index]
            if petalwing and petalwing.parent then
                petalwing:remove()
            end
        end
        return
    end

    for index = #(self.petalwings or {}), 1, -1 do
        local petalwing = self.petalwings[index]
        if petalwing and petalwing.parent then
            if petalwing.disperse and not petalwing.dispersing then
                petalwing:disperse()
                petalwing.dispersing = true
            end
        else
            table.remove(self.petalwings, index)
        end
    end
end

function Featherfall:spawnPetalWing(x, y, options)
    if not (Game.world and PetalWing) then
        return
    end

    local petalwing = PetalWing(x, y, options)
    local spawned = Game.world:spawnObject(petalwing, petalwing.layer)
    self:registerPetalWing(spawned)
    return spawned
end

function Featherfall:makeRingHitRipple(x, y, color, layer)
    local ripples = {}
    local configs = {
        {life = 80, radmax = 280, radstart = 2, thickness = 20},
        {life = 120, radmax = 480, radstart = 2, thickness = 15},
        {life = 160, radmax = 680, radstart = 2, thickness = 10},
    }
    for _, config in ipairs(configs) do
        config.color = color or COLORS.white
        config.curve = Featherfall.ripple_curve["slow"]
        config.yratio = 0.8
        config.layer = layer or WORLD_LAYERS["above_events"]
        local ripple = self:makeRipple(x, y, config)
        if ripple then
            table.insert(ripples, ripple)
        end
    end
    return ripples
end

function Featherfall:makeDust(x, y, direction, sprite)
    if not Game.world then
        return
    end
    local dust = PlatformDust(x, y, direction, sprite)
    Game.world:spawnObject(dust, WORLD_LAYERS["above_events"])
    return dust
end

function Featherfall:getTileLayersByPrefix(prefix, map)
    prefix = (prefix or ""):lower()
    local layers = {}

    map = map or (Game.world and Game.world.map)
    if not map then
        return layers
    end

    for _, layer in ipairs(map.tile_layers or {}) do
        if layer.name and StringUtils.startsWith(layer.name:lower(), prefix) then
            table.insert(layers, layer)
        end
    end

    return layers
end

function Featherfall:getFloorLayers(map)
    return self:getTileLayersByPrefix(self:getFloorLayerPrefix(), map)
end

function Featherfall:getWallLayers(map)
    return self:getTileLayersByPrefix(self:getWallLayerPrefix(), map)
end

function Featherfall:isPlatformModeActive()
    local player = Game.world and Game.world.player
    return self.platforming or (player and player.state == self.state) or false
end

function Featherfall:isTransitioning()
    return self.transition_timer > 0
end

function Featherfall:isPlatformPauseRequested()
    local player = Game.world and Game.world.player
    local platformer_active = self.platforming or (player and player.state == self.state) or false
    if platformer_active and Game.world and Game.world.state == "MENU" and Game.world.menu then
        return true
    end
    if platformer_active and Game.pause_plat_override then
        return true
    end
    if (self.platform_pause_coyote or 0) > 0 then
        return true
    end
    local player_state = Game.world and Game.world.player and Game.world.player.platform_state
    return player_state and player_state.targetmode or false
end

function Featherfall:isPlatformPaused()
    if self:isPlatformPauseRequested() then
        return true
    end
    if (self.platform_hitstop or 0) > 0 then
        return true
    end
    return false
end

function Featherfall:queuePlatformPauseCoyote(frames)
    self.platform_pause_coyote = math.max(self.platform_pause_coyote or 0, frames or 1)
end

function Featherfall:updatePlatformPauseCoyote()
    self.platform_pause_coyote = MathUtils.approach(self.platform_pause_coyote or 0, 0, DTMULT)
end

function Featherfall:requestPlatformHitstop(frames)
    frames = tonumber(frames) or 0
    if frames <= 0 then
        return
    end
    self.platform_hitstop_pending = math.max(self.platform_hitstop_pending or 0, frames)
end

function Featherfall:clearPlatformHitstop()
    self.platform_hitstop = 0
    self.platform_hitstop_pending = 0
end

function Featherfall:updatePlatformHitstop()
    if self:isPlatformPauseRequested() then
        return
    end
    local pending = self.platform_hitstop_pending or 0
    if pending > 0 then
        self.platform_hitstop = math.max(self.platform_hitstop or 0, math.max(0, pending - 1))
        self.platform_hitstop_pending = 0
        return
    end
    self.platform_hitstop = MathUtils.approach(self.platform_hitstop or 0, 0, DTMULT)
end

function Featherfall:getActionTargets()
    local map = Game.world and Game.world.map
    if not map then
        return {}
    end

    local targets = {}
    for _, event in ipairs(map.events or {}) do
        if event.platform_action_target_event then
            table.insert(targets, event)
        end
    end
    return targets
end

function Featherfall:closePlatformText()
    if self.platform_dialogue and self.platform_dialogue.parent then
        self.platform_dialogue:remove()
    end
    self.platform_dialogue = nil
end

function Featherfall:showPlatformText(text, options)
    if not Game.world then
        return
    end

    self:closePlatformText()
    local dialogue = PlatformDialogueBox(text, options or {})
    self.platform_dialogue = Game.world:spawnObject(dialogue, dialogue.layer or WORLD_LAYERS["textbox"])
    return self.platform_dialogue
end

function Featherfall:getPlatformCameraEvents(flag)
    local map = Game.world and Game.world.map
    if not map then
        return {}
    end

    local events = {}
    for _, event in ipairs(map.events or {}) do
        if event[flag] then
            table.insert(events, event)
        end
    end
    return events
end

function Featherfall:isPointInsidePlatformEvent(event, x, y)
    if not event then
        return false
    end
    local left = math.min(event.x or 0, (event.x or 0) + (event.width or 0))
    local right = math.max(event.x or 0, (event.x or 0) + (event.width or 0))
    local top = math.min(event.y or 0, (event.y or 0) + (event.height or 0))
    local bottom = math.max(event.y or 0, (event.y or 0) + (event.height or 0))
    return x >= left and x <= right and y >= top and y <= bottom
end

function Featherfall:getPlatformCameraZone(flag, x, y)
    for _, event in ipairs(self:getPlatformCameraEvents(flag)) do
        if self:isPointInsidePlatformEvent(event, x, y) then
            return event
        end
    end
end

function Featherfall:getPlatformCameraEventCenter(event)
    return (event.x or 0) + ((event.width or 0) / 2), (event.y or 0) + ((event.height or 0) / 2)
end

function Featherfall:getPlatformCameraEventModeLerp(event, x, y)
    local mode = event and event.mode or "Constant"
    if mode == "Gradual - Left" then
        return 1 - clamp01(inverseLerp(event.x, event.x + event.width, x))
    elseif mode == "Gradual - Right" then
        return clamp01(inverseLerp(event.x, event.x + event.width, x))
    elseif mode == "Gradual - Up" then
        return 1 - clamp01(inverseLerp(event.y, event.y + event.height, y))
    elseif mode == "Gradual - Down" then
        return clamp01(inverseLerp(event.y, event.y + event.height, y))
    end
    return 1
end

function Featherfall:getPlatformCameraClampZonePair(zone)
    if not (zone and zone.gradual_extflag and zone.gradual_extflag ~= "") then
        return nil
    end

    for _, other in ipairs(self:getPlatformCameraEvents("platform_cam_clampzone")) do
        if other ~= zone and other.extflag == zone.gradual_extflag then
            return other
        end
    end
end

function Featherfall:addDynamicPlatform(platform)
    self.dynamic_platforms = self.dynamic_platforms or {}
    table.insert(self.dynamic_platforms, platform)
end

function Featherfall:removeDynamicPlatform(platform)
    for index = #(self.dynamic_platforms or {}), 1, -1 do
        if self.dynamic_platforms[index] == platform then
            table.remove(self.dynamic_platforms, index)
        end
    end
end

function Featherfall:getDynamicPlatforms()
    local platforms = {}
    for index = #(self.dynamic_platforms or {}), 1, -1 do
        local platform = self.dynamic_platforms[index]
        if platform and platform.parent then
            table.insert(platforms, 1, platform)
        else
            table.remove(self.dynamic_platforms, index)
        end
    end
    return platforms
end

function Featherfall:updatePlatformDifference(object)
    if not object then
        return 0, 0
    end
    if self.motion_update_id ~= nil and object.platform_difference_update_id == self.motion_update_id then
        return object.dif_x or 0, object.dif_y or 0
    end
    object.platform_difference_update_id = self.motion_update_id

    local previous_x = object.platform_previous_x
    local previous_y = object.platform_previous_y
    if previous_x == nil or previous_y == nil then
        object.platform_previous_x = object.x
        object.platform_previous_y = object.y
        object.dif_x = 0
        object.dif_y = 0
        return 0, 0
    end

    local raw_dx = object.x - previous_x
    local raw_dy = object.y - previous_y
    local speed_x = object.hspeed or object.speed_x or 0
    local speed_y = object.vspeed or object.speed_y or 0
    local dx = raw_dx == 0 and 0 or (MathUtils.sign(raw_dx) * math.max(math.abs(speed_x), math.abs(raw_dx)))
    local dy = raw_dy == 0 and 0 or (MathUtils.sign(raw_dy) * math.max(math.abs(speed_y), math.abs(raw_dy)))

    object.dif_x = dx
    object.dif_y = dy
    object.platform_previous_x = object.x
    object.platform_previous_y = object.y

    if (dx ~= 0 or dy ~= 0) and (object.is_slope or object.platform_slope) then
        if object.x1 then
            object.x1 = object.x1 + dx
        end
        if object.x2 then
            object.x2 = object.x2 + dx
        end
        if object.y1 then
            object.y1 = object.y1 + dy
        end
        if object.y2 then
            object.y2 = object.y2 + dy
        end
    end

    if (dx ~= 0 or dy ~= 0) and object.platform_floortex then
        self:shiftFloortexMetadataAfterMotion(object, dx, dy)
    end

    return dx, dy
end

function Featherfall:setupPlatformMotion(object, properties)
    properties = properties or object.properties or {}
    local axis = properties["move_axis"] or properties["motion_axis"]
    local state = properties["state"] or properties["move_state"]
    if not axis and (state == 10 or state == "10") then
        axis = "x"
    elseif not axis and (state == 11 or state == "11") then
        axis = "y"
    end
    if not axis then
        return
    end

    object.platform_motion_axis = axis == "horizontal" and "x"
        or axis == "vertical" and "y"
        or axis
    local amp_key = object.platform_motion_axis == "y" and "ay" or "ax"
    local freq_key = object.platform_motion_axis == "y" and "fy" or "fx"
    object.platform_motion_amp = tonumber(properties[amp_key] or properties["amp"] or properties["move_amp"] or properties["amplitude"]) or 0
    object.platform_motion_freq = tonumber(properties[freq_key] or properties["freq"] or properties["move_freq"] or properties["frequency"]) or 1
    object.platform_motion_position_offset = tonumber(properties["position_offset"] or properties["move_offset"]) or 0
    object.platform_motion_timer_start = tonumber(properties["timer_start"] or properties["move_timer_start"]) or 0
    object.platform_motion_timer = tonumber(properties["timer"] or properties["move_timer"]) or 0
    object.platform_motion_platform_only = properties["move_platform_only"] ~= false
    object.moving_platform = properties["moving_platform"] ~= false
    object.platform_motion_start_x = object.x
    object.platform_motion_start_y = object.y
end

function Featherfall:updatePlatformMotion(object)
    if not (object and object.platform_motion_axis) then
        return false
    end
    if not self.platform_motion_phase then
        return false
    end
    if self.motion_update_id ~= nil and object.platform_motion_update_id == self.motion_update_id then
        return false
    end
    object.platform_motion_update_id = self.motion_update_id
    if object.platform_motion_platform_only and not (self:isPlatformModeActive() or self.transition_timer > 0) then
        return false
    end

    if object.platform_motion_start_x == nil then
        object.platform_motion_start_x = object.x
    end
    if object.platform_motion_start_y == nil then
        object.platform_motion_start_y = object.y
    end

    if not self:isPlatformPaused() then
        object.platform_motion_timer = (object.platform_motion_timer or 0) + DTMULT
        local angle = ((object.platform_motion_timer or 0) + (object.platform_motion_timer_start or 0)) * (object.platform_motion_freq or 1)
        local offset = (object.platform_motion_position_offset or 0) + ((object.platform_motion_amp or 0) * math.sin(angle))
        if object.platform_motion_axis == "x" then
            object.x = object.platform_motion_start_x + offset
        elseif object.platform_motion_axis == "y" then
            object.y = object.platform_motion_start_y + offset
        end
        Object.uncache(object)
    end
    return true
end

function Featherfall:updatePlatformMotionForPhysics()
    self.motion_update_id = (self.motion_update_id or 0) + 1
    if not (Game.world and Game.world.map) then
        return
    end

    self.platform_motion_phase = true
    for _, event in ipairs(Game.world.map.events or {}) do
        if event.platform_collision ~= false and (event.platform_motion_axis or event.moving_platform or event.platform_floortex) then
            self:updatePlatformMotion(event)
            self:updatePlatformDifference(event)
            self:snapEntitiesStandingOnPlatform(event)
        end
    end

    for _, platform in ipairs(self:getDynamicPlatforms()) do
        self:updatePlatformDifference(platform)
        self:snapEntitiesStandingOnPlatform(platform)
    end
    self.platform_motion_phase = false
end

function Featherfall:snapEntitiesStandingOnPlatform(platform)
    if not platform then
        return
    end

    local function snapCharacter(character, precarry_x)
        local state = character
            and character.state_manager
            and character.state_manager.state == self.state
            and character.platform_state
            or nil
        local entity = state and state.entity
        if entity and entity.grounded and entity.ground == platform then
            if precarry_x and entity.preCarryMovingGroundX then
                local start_x, start_y = entity.owner.x, entity.owner.y
                entity:preCarryMovingGroundX(platform)
                entity:snapToGround(platform)
                if entity.recordMovingGroundPreCarry then
                    entity:recordMovingGroundPreCarry(platform, start_x, start_y)
                end
            elseif state.applyGroundDifference then
                state:applyGroundDifference()
                entity:snapToGround(platform)
            else
                entity:snapToGround(platform)
            end
        end
    end

    if Game.world then
        snapCharacter(Game.world.player, true)
        for _, follower in ipairs(Game.world.followers or {}) do
            snapCharacter(follower)
        end
    end
end

function Featherfall:resetPlatformCamera()
    self.platform_camera = nil
end

function Featherfall:restoreOverworldCamera()
    local world = Game.world
    local camera = world and world.camera
    self:resetPlatformCamera()
    self.camera_restore_pending = false
    if not camera then
        return
    end

    camera.pan_target = nil
    if world.setCameraAttached then
        world:setCameraAttached(true, true)
    else
        camera:setAttached(true, true)
    end
end

function Featherfall:getPlatformCameraState(camera)
    if not self.platform_camera then
        local x = camera and camera.x or 0
        local y = camera and camera.y or 0
        local lerptime = self.constants.camera_lerptime_max or 15
        self.platform_camera = {
            x = x,
            y = y,
            raw_x = x,
            raw_y = y,
            lerptime_h = lerptime,
            lerptime_v = lerptime,
            lerptimemax = lerptime,
            zone_lerpstrength = self.constants.camera_zone_lerpstrength or 1,
            nudgex = 0,
            nudgey = 0,
            nudgerate = 999,
            lerpinit = false,
            last_ideal_y = 0,
            last_ideal_y_real = 0,
            y_stick = 1,
            y_stick_lerp = 1,
            wants_ideal_y = 0,
            shakex = 0,
            shakey = 0,
            just_started = true,
            oldgoalx = -999,
            oldgoaly = -999,
            zone = nil,
            min_x = -1,
            max_x = -1,
            scroll_mode = false,
            autoscroll_speed = 3.46,
            extra_targets = {},
            extra_target_markers = {},
            extra_target_lerp = 1,
            transition_offset_start_x = nil,
            transition_offset_start_y = nil,
            transition_offset_end_x = 0,
            transition_offset_end_y = 0,
        }
    end
    return self.platform_camera
end

function Featherfall:beginPlatformCameraTransition(prop)
    local camera = Game.world and Game.world.camera
    if not (camera and prop) then
        return
    end

    local state = self:getPlatformCameraState(camera)
    state.transition_offset_start_x = camera.x - prop.x
    state.transition_offset_start_y = camera.y - prop.y
    state.transition_offset_end_x = 0
    state.transition_offset_end_y = 0
end

function Featherfall:setPlatformCameraTransitionEnd(x, y)
    local camera = Game.world and Game.world.camera
    local prop = self.transition_prop
    if not (camera and prop and x and y) then
        return
    end

    local state = self:getPlatformCameraState(camera)
    state.transition_offset_end_x = x - prop.target_x
    state.transition_offset_end_y = y - prop.target_y
end

function Featherfall:getPlatformCameraTransitionOffset(state)
    if self.transition_timer <= 0 or state.transition_offset_start_x == nil then
        return 0, 0
    end

    local duration = math.max(self.transition_timemax, 1)
    local progress
    if self.transition_mode == 1 then
        progress = 1 - ((self.transition_timer - self.transition_extra_time) / duration)
    else
        progress = 1 - (self.transition_timer / duration)
    end
    progress = self:easeInOutPower(MathUtils.clamp(progress, 0, 1), 3)
    return MathUtils.lerp(state.transition_offset_start_x, state.transition_offset_end_x or 0, progress),
        MathUtils.lerp(state.transition_offset_start_y, state.transition_offset_end_y or 0, progress)
end

function Featherfall:nudgePlatformCamera(nudgex, nudgey, rate)
    local camera = Game.world and Game.world.camera
    if not camera then
        return
    end

    local state = self:getPlatformCameraState(camera)
    state.manual_nudgex = nudgex
    state.manual_nudgey = nudgey
    state.manual_nudge_rate = rate or 8
    state.manual_nudge_timer = 2
end

function Featherfall:getPlatformCameraTarget(player)
    if self.transition_timer > 0 and self.transition_prop and self.transition_prop.parent then
        return self.transition_prop
    end

    if player and player.state_manager and player.state_manager.state == self.state then
        return player
    end
end

function Featherfall:updatePlatformCamera()
    local world = Game.world
    local camera = world and world.camera
    local player = world and world.player
    local camera_target = self:getPlatformCameraTarget(player)
    if not (camera and player and camera_target) then
        return
    end

    if camera.pan_target then
        camera.pan_target = nil
    end
    if camera.state_manager and camera.state_manager.state ~= "STATIC" then
        camera:setState("STATIC")
    end

    local state = self:getPlatformCameraState(camera)
    local camera_x = state.raw_x or state.x
    local camera_y = state.raw_y or state.y
    if self:isPlatformPaused() then
        camera.x = camera_x
        camera.y = camera_y
        camera:keepInBounds()
        return
    end
    local scroll_x = camera_x
    local lerpmax = state.lerptimemax or self.constants.camera_lerptime_max or 15
    state.lerptimemax = lerpmax
    state.lerptime_h = math.min((state.lerptime_h or lerpmax) + ((state.zone_lerpstrength or 1) * DTMULT), lerpmax)
    state.lerptime_v = math.min((state.lerptime_v or lerpmax) + ((state.zone_lerpstrength or 1) * DTMULT), lerpmax)

    local transition_offset_x, transition_offset_y = self:getPlatformCameraTransitionOffset(state)
    local tx = camera_target.x + transition_offset_x
    local ty = camera_target.y + transition_offset_y
    local player_state = player.platform_state
    local entity = player_state and player_state.entity
    local grounded = entity and entity.grounded
    local steady_zone = self:getPlatformCameraZone("platform_cam_steadyzone", player.x, player.y)
    if grounded then
        if steady_zone then
            state.wants_ideal_y = 1
            state.y_stick = 2
            state.y_stick_lerp = 1
        else
            state.wants_ideal_y = MathUtils.approach(state.wants_ideal_y or 0, 0, 0.05 * DTMULT)
        end
    elseif (state.wants_ideal_y or 0) < 1 then
        state.wants_ideal_y = MathUtils.approach(state.wants_ideal_y or 0, 0, 0.05 * DTMULT)
    end

    local _, yscale = self:getFloortexTransition()
    if yscale ~= 1 or not state.lerpinit then
        state.last_ideal_y_real = camera_target.y
        state.lerpinit = true
        state.last_ideal_y = camera_target.y
        state.y_stick = 2
        state.y_stick_lerp = 1
    end
    if (state.wants_ideal_y or 0) > 0 then
        if grounded then
            state.last_ideal_y_real = camera_target.y
            if state.y_stick ~= 2 then
                state.y_stick_lerp = 0
                state.y_stick = 2
            end
        elseif state.y_stick == 1 then
            state.last_ideal_y_real = camera_target.y
        else
            state.y_stick = 0
            if (state.last_ideal_y or camera_target.y) < (camera_target.y - 20) or (state.last_ideal_y or camera_target.y) > (camera_target.y + 160) then
                state.y_stick = 1
                state.y_stick_lerp = 0
                state.last_ideal_y_real = camera_target.y
            end
            if player_state and player_state.jump_boost then
                state.y_stick = 1
                state.y_stick_lerp = 0
                state.last_ideal_y_real = camera_target.y
            end
        end
        state.last_ideal_y = MathUtils.lerp(state.last_ideal_y or camera_target.y, state.last_ideal_y_real or camera_target.y, easeInOutQuad(state.y_stick_lerp or 0))
        state.y_stick_lerp = (state.y_stick_lerp or 0) + (0.07 * DTMULT)
        ty = MathUtils.lerp(ty, state.last_ideal_y, state.wants_ideal_y or 0)
    end

    state.extra_target_lerp = math.min((state.extra_target_lerp or 1) + (0.05 * DTMULT), 1)
    state.extra_target_markers = state.extra_target_markers or {}
    local active_extra_targets = {}
    for _, extra_target in ipairs(self:getPlatformCameraEvents("platform_cam_extra_target")) do
        active_extra_targets[extra_target] = true
        if not state.extra_target_markers[extra_target] then
            state.extra_target_markers[extra_target] = {
                target = extra_target,
                lerp = 0,
            }
        end
    end

    local num = 1
    for target, marker in pairs(state.extra_target_markers) do
        if active_extra_targets[target] and target.parent then
            marker.lerp = MathUtils.approach(marker.lerp or 0, 1, 0.05 * DTMULT)
        else
            marker.lerp = MathUtils.approach(marker.lerp or 0, 0, 0.05 * DTMULT)
            if marker.lerp <= 0 then
                state.extra_target_markers[target] = nil
            end
        end

        if state.extra_target_markers[target] then
            local marker_x, marker_y = self:getPlatformCameraEventCenter(target)
            local falloff = clamp01(((300 - MathUtils.dist(camera_target.x, camera_target.y, marker_x, marker_y)) + 100) / 300) * 0.75
            falloff = falloff * (easeInOutSine(marker.lerp or 0) * (state.extra_target_lerp or 1))
            tx = tx + (marker_x * falloff)
            ty = ty + (marker_y * falloff)
            num = num + falloff
        end
    end
    tx = tx / num
    ty = ty / num

    local goal_x = tx + (state.nudgex or 0)
    local goal_y = ty + (state.nudgey or 0)

    local min_x, min_y = camera:getMinPosition()
    local max_x, max_y = camera:getMaxPosition()
    local target_x, target_y = camera_target.x, camera_target.y
    local clamp_zone = self:getPlatformCameraZone("platform_cam_clampzone", target_x, target_y)
    if clamp_zone then
        local half_w = (camera.width / camera.zoom_x) / 2
        local half_h = (camera.height / camera.zoom_y) / 2
        local lclamp = min_x - half_w
        local rclamp = max_x - half_w
        local uclamp = min_y - half_h
        local dclamp = max_y - half_h
        if clamp_zone.xmin ~= -4 then
            lclamp = clamp_zone.xmin
        end
        if clamp_zone.xmax ~= -4 then
            rclamp = clamp_zone.xmax
        end
        if clamp_zone.ymin ~= -4 then
            uclamp = clamp_zone.ymin
        end
        if clamp_zone.ymax ~= -4 then
            dclamp = clamp_zone.ymax
        end

        if clamp_zone.mode ~= "Constant" then
            local pair = self:getPlatformCameraClampZonePair(clamp_zone)
            if pair then
                local zone_lerp = self:getPlatformCameraEventModeLerp(clamp_zone, target_x, target_y)
                if clamp_zone.xmin ~= -4 and pair.xmin ~= -4 then
                    lclamp = MathUtils.lerp(clamp_zone.xmin, pair.xmin, zone_lerp)
                end
                if clamp_zone.xmax ~= -4 and pair.xmax ~= -4 then
                    rclamp = MathUtils.lerp(clamp_zone.xmax, pair.xmax, zone_lerp)
                end
                if clamp_zone.ymin ~= -4 and pair.ymin ~= -4 then
                    uclamp = MathUtils.lerp(clamp_zone.ymin, pair.ymin, zone_lerp)
                end
                if clamp_zone.ymax ~= -4 and pair.ymax ~= -4 then
                    dclamp = MathUtils.lerp(clamp_zone.ymax, pair.ymax, zone_lerp)
                end
            end
        end

        goal_x = MathUtils.clamp(goal_x, lclamp + half_w, rclamp + half_w)
        goal_y = MathUtils.clamp(goal_y, uclamp + half_h, dclamp + half_h)
        state.zone_lerpstrength = clamp_zone.lerpstrength and clamp_zone.lerpstrength >= 0 and clamp_zone.lerpstrength or 1
    else
        state.zone_lerpstrength = self.constants.camera_zone_lerpstrength or 1
    end

    if state.zone ~= clamp_zone then
        state.zone = clamp_zone
        if (state.oldgoalx or -999) ~= (goal_x - camera_target.x - (state.nudgex or 0)) and not state.just_started then
            state.lerptime_h = 0
        end
        if (state.oldgoaly or -999) ~= (goal_y - camera_target.y - (state.nudgey or 0)) and not state.just_started then
            state.lerptime_v = 0
        end
    end
    state.oldgoalx = goal_x - camera_target.x - (state.nudgex or 0)
    state.oldgoaly = goal_y - camera_target.y - (state.nudgey or 0)

    local nudge_zone = self:getPlatformCameraZone("platform_cam_nudgezone", target_x, target_y)
    local nudge_rate = 8
    if nudge_zone then
        nudge_rate = nudge_zone.nudgerate or 8
        if state.nudgerate == 999 then
            nudge_rate = 999
            state.nudgerate = 8
        end
        local mode_lerp = self:getPlatformCameraEventModeLerp(nudge_zone, target_x, target_y)
        local nx = nudge_zone.mode == "Constant" and nudge_zone.nudgex or MathUtils.lerp(0, nudge_zone.nudgex or 0, mode_lerp)
        local ny = nudge_zone.mode == "Constant" and nudge_zone.nudgey or MathUtils.lerp(0, nudge_zone.nudgey or 0, mode_lerp)
        state.nudgex = MathUtils.approach(state.nudgex or 0, nx, nudge_rate * DTMULT)
        state.nudgey = MathUtils.approach(state.nudgey or 0, ny, nudge_rate * DTMULT)
    else
        if state.nudgerate == 999 then
            nudge_rate = 999
            state.nudgerate = 8
        end
        state.nudgex = MathUtils.approach(state.nudgex or 0, 0, nudge_rate * DTMULT)
        state.nudgey = MathUtils.approach(state.nudgey or 0, 0, nudge_rate * DTMULT)
    end
    if (state.manual_nudge_timer or 0) > 0 then
        local manual_rate = state.manual_nudge_rate or 8
        if state.manual_nudgex ~= nil then
            state.nudgex = MathUtils.approach(state.nudgex or 0, state.manual_nudgex, manual_rate * DTMULT)
        end
        if state.manual_nudgey ~= nil then
            state.nudgey = MathUtils.approach(state.nudgey or 0, state.manual_nudgey, manual_rate * DTMULT)
        end
        state.manual_nudge_timer = state.manual_nudge_timer - DTMULT
        if state.manual_nudge_timer <= 0 then
            state.manual_nudgex = nil
            state.manual_nudgey = nil
        end
    end

    local autoscroll_zone = self:getPlatformCameraZone("platform_cam_autoscroll", target_x, target_y)
    if autoscroll_zone then
        state.scroll_mode = true
        state.autoscroll_speed = autoscroll_zone.autoscroll_speed or 3.46
    elseif state.scroll_mode_from_zone then
        state.scroll_mode = false
    end
    state.scroll_mode_from_zone = autoscroll_zone ~= nil

    goal_x = MathUtils.clamp(goal_x, min_x, max_x)
    goal_y = MathUtils.clamp(goal_y, min_y, max_y)

    camera_x = MathUtils.lerp(camera_x, goal_x, state.lerptime_h / lerpmax)
    camera_y = MathUtils.lerp(camera_y, goal_y, state.lerptime_v / lerpmax)

    if state.min_x ~= -1 then
        camera_x = math.max(camera_x, state.min_x)
    end
    if state.max_x ~= -1 then
        camera_x = math.min(camera_x, state.max_x)
    end

    camera_x = MathUtils.clamp(camera_x, min_x, max_x)
    camera_y = MathUtils.clamp(camera_y, min_y, max_y)

    if state.scroll_mode and not self:isPlatformPaused() then
        camera_x = scroll_x + ((state.autoscroll_speed or 3.46) * DTMULT)
    end

    camera_x = camera_x + math.floor((state.shakex or 0) * 0.5)
    camera_y = camera_y + math.floor((state.shakey or 0) * 0.5)
    state.shakex = MathUtils.approach(-(state.shakex or 0), 0, DTMULT)
    state.shakey = MathUtils.approach(-(state.shakey or 0), 0, DTMULT)
    state.raw_x = camera_x
    state.raw_y = camera_y
    state.x = math.ceil(camera_x)
    state.y = math.ceil(camera_y)
    state.just_started = false

    camera.x = state.raw_x
    camera.y = state.raw_y
    camera:keepInBounds()
end

function Featherfall:shiftFloortexMetadataAfterMotion(object, dx, dy)
    if dy ~= 0 then
        for _, key in ipairs({
            "y_plat",
            "y_ow",
            "bbox_bottom_ow",
            "bbox_top_ow",
            "bbox_bottom_plat",
            "bbox_top_plat",
        }) do
            if object[key] then
                object[key] = object[key] + dy
            end
        end
    end

    if dx ~= 0 then
        if object.front_x then
            object.front_x = object.front_x + dx
        end
        if object.back_x then
            object.back_x = object.back_x + dx
        end
    end

    object.floortex_plane_dirty = true
    self:shiftFloortexAttachmentsAfterMotion(object, dx, dy)
end

function Featherfall:drawPlatformMotionDebug(object)
    if not (DEBUG_RENDER and object) then
        return
    end

    if not (object.platform_motion_axis or object.moving_platform or object.rideable) then
        return
    end

    love.graphics.setColor(1, 1, 1, 0.9)
    love.graphics.print(
        string.format(
            "pos %.2f %.2f\ndif %.2f %.2f",
            object.x or 0,
            object.y or 0,
            object.dif_x or 0,
            object.dif_y or 0
        ),
        0,
        -22,
        0,
        0.5,
        0.5
    )
    love.graphics.setColor(1, 1, 1, 1)
end

function Featherfall:shiftFloortexAttachmentsAfterMotion(object, dx, dy)
    if dx == 0 and dy == 0 then
        return
    end

    for _, event in ipairs(self:getFloortexEvents()) do
        if event ~= object
            and event.platform_floortex
            and not event.platform_floortex_yorigin
            and not event.platform_floortex_yplat
            and self:markerMatchesFloortex(event, object)
        then
            event.x = event.x + dx
            event.y = event.y + dy
            if event.floortex_original_x then
                event.floortex_original_x = event.floortex_original_x + dx
            end
            if event.floortex_original_y then
                event.floortex_original_y = event.floortex_original_y + dy
            end
            if event.y_ow then
                event.y_ow = event.y_ow + dy
            end
            if event.y_plat then
                event.y_plat = event.y_plat + dy
            end
            event.floortex_plane_dirty = true
            event.floortex_source_bounds_dirty = true
            Object.uncache(event)
        end
    end
end

function Featherfall:isMenuTargetAvailable(target, player)
    if not (target and target.parent and target.opens_menu) then
        return false
    end
    if target.isMenuTargetAvailable then
        return target:isMenuTargetAvailable(player) ~= false
    end
    if not (target.active and not target.blocked) then
        return false
    end

    player = player or (Game.world and Game.world.player)
    if not player then
        return true
    end

    local margin = target.menu_margin or target.menu_radius or 24
    local left = target.x - margin
    local right = target.x + (target.width or 0) + margin
    local top = target.y - margin
    local bottom = target.y + (target.height or 0) + margin
    return player.x >= left and player.x <= right and player.y >= top and player.y <= bottom
end

function Featherfall:hasMenuTarget(player)
    for _, target in ipairs(self:getActionTargets()) do
        if self:isMenuTargetAvailable(target, player) then
            return true
        end
    end
    return false
end

function Featherfall:updateActionUI()
    if not (Game.world and self:isPlatformModeActive() and PlatformActionUI) then
        if self.action_ui and self.action_ui.parent then
            self.action_ui:remove()
        end
        self.action_ui = nil
        return
    end

    if not (self.action_ui and self.action_ui.parent) then
        self.action_ui = Game.world:spawnObject(PlatformActionUI(), WORLD_LAYERS["ui"])
    end
end

function Featherfall:easeInOutPower(value, power)
    value = MathUtils.clamp(value, 0, 1)
    power = power or 3
    if value < 0.5 then
        return (((value * 2) ^ power) / 2)
    end
    return 1 - ((((1 - value) * 2) ^ power) / 2)
end

function Featherfall:getFloortexTransition()
    if self.transition_timer <= 0 then
        local mult = self:isPlatformModeActive() and 1 or 0
        return mult, MathUtils.lerp(1, 0.1, mult)
    end

    local mode = self.transition_mode or 0
    local delay = 0
    if self.transition_timemax == self.constants.transition_timemax and mode == 1 then
        delay = self.constants.transition_platform_delay
    end

    local mult
    if mode == 1 then
        mult = 1 - ((self.transition_timer - delay) / self.transition_timemax)
    else
        mult = (self.transition_timer - delay) / self.transition_timemax
    end

    mult = self:easeInOutPower(mult, 3)
    return mult, MathUtils.lerp(1, 0.1, mult)
end

function Featherfall:getTransitionLerpProgress()
    if self.transition_timer <= 0 then
        return self:isPlatformModeActive() and 1 or 0
    end

    local offset = self.transition_mode == 1 and self.transition_extra_time or 0
    local progress
    if self.transition_mode == 1 then
        progress = 1 - ((self.transition_timer - offset) / self.transition_timemax)
    else
        progress = self.transition_timer / self.transition_timemax
    end
    return self:easeInOutPower(progress, 3)
end

function Featherfall:setupFloortexProjection(object, properties)
    properties = properties or object.properties or {}

    object.platform_floortex_projection = properties["projection"] ~= false
    object.source_prefix = properties["source_prefix"] or object.source_prefix or self:getFloorLayerPrefix()
    object.projection_always = properties["always_project"] == true
    object.projection_hide_source = properties["hide_source"] ~= false
    object.projection_source_visibility = object.projection_source_visibility or {}
    object.projection_ignore_layercast = properties["ignore_layercast"] or false
end

function Featherfall:getFloortexProjectionLayerOffset(object)
    local properties = object.properties or {}
    if properties["projection_layer_offset"] ~= nil then
        return tonumber(properties["projection_layer_offset"]) or 0
    end
    if object.platform_floortex_front then
        return -0.001
    end
    if object.platform_floortex_back then
        return -0.002
    end
    return -0.001
end

function Featherfall:getFloortexProjectionBaseLayer(object)
    local properties = object.properties or {}
    if properties["projection_layer"] ~= nil then
        return tonumber(properties["projection_layer"]) or object.layer or 0
    end
    --[[if object.platform_floortex_front then
        local map = Game.world and Game.world.map
        if map and map.object_layer then
            return map.object_layer
        end
    end]]
    return object.floortex_base_layer or object.layer or 0
end

function Featherfall:syncFloortexProjectionLayer(object)
    if not (object and object.setLayer) then
        return
    end
    if not object.floortex_base_layer then
        object.floortex_base_layer = object.layer or 0
    end
	local extra_layer_offset = 0
    if object.can_render_grass then
        extra_layer_offset = -0.0001
    end
    object:setLayer(self:getFloortexProjectionBaseLayer(object) + self:getFloortexProjectionLayerOffset(object) + extra_layer_offset)
end

function Featherfall:setupFloortexPlane(object, properties)
    properties = properties or object.properties or {}

    object.floortex_plane_enabled = properties["plane"] ~= false
    object.floortex_source_x = properties["source_x"] or object.x
    object.floortex_source_y = properties["source_y"] or object.y
    object.floortex_source_width = properties["source_width"] or object.width
    object.floortex_source_height = properties["source_height"] or object.height
    object.floortex_original_x = object.x
    object.floortex_original_y = object.y
    object.floortex_original_width = object.width
    object.floortex_original_height = object.height
    object.yorigin_id = properties["yorigin_id"] or properties["anchor_id"] or object.yorigin_id
    object.yorigin = properties["yorigin"]
    object.y_ow = properties["y_ow"] or object.y
    object.y_plat = properties["y_plat"]
    object.y_ow_anchor = properties["y_ow_anchor"]
    object.y_plat_anchor = properties["y_plat_anchor"]
    object.floortex_plane_dirty = true
    object.floortex_source_bounds_dirty = true
end

function Featherfall:getFloortexEvents()
    local map = Game.world and Game.world.map
    return map and map.events or {}
end

function Featherfall:markerMatchesFloortex(marker, object, kind)
    if not (marker and object and marker ~= object) then
        return false
    end
    if kind and not marker[kind] then
        return false
    end

    local object_id = object.yorigin_id or object.properties and (object.properties["yorigin_id"] or object.properties["anchor_id"])
    if object_id then
        return marker.yorigin_id == object_id
            or marker.name == object_id
            or marker.properties and (marker.properties["id"] == object_id or marker.properties["yorigin_id"] == object_id)
    end

    local marker_left = marker.x
    local marker_right = marker.x + math.max(marker.width or 0, 1)
    local object_left = object.floortex_original_x or object.x
    local object_right = object_left + (object.floortex_original_width or object.width)
    return marker_right >= object_left and marker_left <= object_right
end

function Featherfall:findFloortexMarker(object, kind, y, tolerance)
    tolerance = tolerance or 2
    local best, best_dist
    for _, marker in ipairs(self:getFloortexEvents()) do
        if self:markerMatchesFloortex(marker, object, kind) then
            local marker_y = marker.y
            local dist = math.abs(marker_y - y)
            if dist <= tolerance and (not best_dist or dist < best_dist) then
                best = marker
                best_dist = dist
            end
        end
    end
    return best
end

function Featherfall:resolveFloortexPlane(object)
    if not (object and object.floortex_plane_enabled and object.floortex_plane_dirty) then
        return
    end

    local source_y = object.floortex_source_y or object.y
    local source_height = object.floortex_source_height or object.height
    local yorigin = object.yorigin
    local center_y = source_y + (source_height / 2)
    local yorigin_marker = self:findFloortexMarker(object, "platform_floortex_yorigin", center_y, source_height / 2)

    if yorigin_marker then
        yorigin = yorigin_marker.y - source_y
    end
    yorigin = yorigin or (source_height / 2)

    local anchor_y = object.y_ow_anchor or (source_y + yorigin)
    local y_plat_marker = self:findFloortexMarker(object, "platform_floortex_yplat", anchor_y, 4)
    local y_plat = object.y_plat or (y_plat_marker and y_plat_marker.y) or (anchor_y - (0.1 * yorigin))
    local height_plat = object.properties["height_plat"] or math.max(1, source_height * 0.1)

    object.yorigin = yorigin
    object.y_ow = object.y_ow or source_y
    object.y_ow_anchor = anchor_y
    object.y_plat = y_plat
    object.y_plat_anchor = object.y_plat_anchor or (y_plat + (0.1 * ((object.y_ow or source_y) - source_y)))
    object.height_ow = source_height
    object.height_plat = height_plat
    object.x = object.properties["x_plat"] or object.x
    object.y = y_plat
    object.height = height_plat
    object.floortex_plane_dirty = false
    Object.uncache(object)
end

function Featherfall:shouldDrawFloortexProjection(object)
    if not (object and object.platform_floortex_projection) then
        return false
    end
    return object.projection_always or self:isPlatformModeActive() or self.transition_timer > 0 or self.transition_projection_hold > 0
end

function Featherfall:findFloortexFloorForAttachment(object)
    if not object then
        return
    end

    for _, event in ipairs(self:getFloortexEvents()) do
        if event.platform_floortex_floor and self:markerMatchesFloortex(object, event) then
            self:resolveFloortexPlane(event)
            return event
        end
    end
end

function Featherfall:findFloortexFloorAt(x, y)
    local best, best_dist
    for _, event in ipairs(self:getFloortexEvents()) do
        if event.platform_floortex_floor then
            self:resolveFloortexPlane(event)
            local left = event.floortex_original_x or event.x
            local width = event.floortex_original_width or event.width
            local top = event.y_ow or event.floortex_source_y or event.y
            local height = event.height_ow or event.floortex_source_height or event.height
            if x >= left and x <= left + width and y >= top and y <= top + height then
                local dist = math.abs(y - ((event.y_ow_anchor or top) or y))
                if not best_dist or dist < best_dist then
                    best = event
                    best_dist = dist
                end
            end
        end
    end
    return best
end

function Featherfall:findFloortexFrontAt(x, y)
    local best, best_dist
    for _, event in ipairs(self:getFloortexEvents()) do
        if event.platform_floortex_front then
            self:resolveFloortexPlane(event)
            local left = event.floortex_original_x or event.x
            local width = event.floortex_original_width or event.width
            local top = event.y_ow or event.floortex_source_y or event.y
            local height = event.height_ow or event.floortex_source_height or event.height
            if x >= left and x <= left + width and y >= top and y <= top + height then
                local dist = math.abs(y - ((top + height) or y))
                if not best_dist or dist < best_dist then
                    best = event
                    best_dist = dist
                end
            end
        end
    end
    return best
end

function Featherfall:findFloortexBackAt(x, y)
    local best, best_dist
    for _, event in ipairs(self:getFloortexEvents()) do
        if event.platform_floortex_back then
            self:resolveFloortexPlane(event)
            local left = event.floortex_original_x or event.x
            local width = event.floortex_original_width or event.width
            local top = event.y_ow or event.floortex_source_y or event.y
            local height = event.height_ow or event.floortex_source_height or event.height
            if x >= left and x <= left + width and y >= top and y <= top + height then
                local dist = math.abs(y - ((top) or y))
                if not best_dist or dist < best_dist then
                    best = event
                    best_dist = dist
                end
            end
        end
    end
    return best
end

function Featherfall:findFloortexFloorForLayerCastAt(left, right, top)
    local best, best_dist
    for _, event in ipairs(self:getFloortexEvents()) do
        if event.platform_floortex_floor then
            self:resolveFloortexPlane(event)
            local tex_left = event.floortex_original_x or event.x
            local tex_width = event.floortex_original_width or event.width
            local tex_top = event.y_plat or event.y
            local tex_height = event.height_plat or event.height
            if right >= tex_left and left <= tex_left + tex_width and top <= tex_top then
                local dist = math.abs(top - ((event.y_ow_anchor or tex_top) or top))
                if not best_dist or dist < best_dist then
                    best = event
                    best_dist = dist
                end
            end
        end
    end
    return best
end

function Featherfall:performLayerCast(object)
    local map = Game.world and Game.world.map
    if not map then
		return
	end
	local floortex = self:findFloortexFloorForLayerCastAt(object.x - (object.width / 2), object.x + (object.width / 2), object.y)
	if floortex and not floortex.ignore_layercast then
		object:setLayer(self:getFloortexProjectionBaseLayer(floortex) + self:getFloortexProjectionLayerOffset(floortex) + 0.001)
		object.stored_layer = object.layer
	else
		if not object.stored_layer then
			object.stored_layer = map.object_layer
		end
		object:setLayer(object.stored_layer)
	end
end

function Featherfall:performLayerCastCustom(object, left, right, top)
    local map = Game.world and Game.world.map
    if not map then
		return
	end
	local floortex = self:findFloortexFloorForLayerCastAt(left, right, top)
	if floortex and not floortex.ignore_layercast then
		object:setLayer(self:getFloortexProjectionBaseLayer(floortex) + self:getFloortexProjectionLayerOffset(floortex) + 0.001)
		object.stored_layer = object.layer
	else
		if not object.stored_layer then
			object.stored_layer = map.object_layer
		end
		object:setLayer(object.stored_layer)
	end
end

function Featherfall:performWallLayerCast(object)
    local map = Game.world and Game.world.map
    if not map then
		return
	end
	local floortex = self:findFloortexBackAt(object.x, object.y)
	if not floortex or floortex.ignore_layercast then
		local floortex = self:findFloortexFrontAt(object.x, object.y)
		if floortex and not floortex.ignore_layercast then
			object:setLayer(self:getFloortexProjectionBaseLayer(floortex) + self:getFloortexProjectionLayerOffset(floortex) + 0.001)
		else
			self:performLayerCast(object)
		end
	else
		object:setLayer(self:getFloortexProjectionBaseLayer(floortex) + self:getFloortexProjectionLayerOffset(floortex) + 0.001)
	end
end

function Featherfall:getFloortexProjectionRect(object, source_x, source_y, source_width, source_height)
    local properties = object.properties or {}

    if object.floortex_plane_enabled then
        self:resolveFloortexPlane(object)
        local mult = self:getTransitionLerpProgress()
        local y_ow = object.y_ow or source_y
        local y_plat = object.y_plat or object.y
        local height_ow = object.height_ow or source_height
        local height_plat = object.height_plat or object.height or math.max(1, source_height * 0.1)
        local visual_y_offset = properties["visual_y_offset"]
        if visual_y_offset == nil and object.platform_floortex_floor then
            visual_y_offset = -(height_plat / 2)
        end
        visual_y_offset = visual_y_offset or 0
        return properties["dest_x"] or object.x,
            properties["dest_y"] or MathUtils.lerp(y_ow, y_plat + visual_y_offset, mult),
            properties["dest_width"] or object.width or source_width,
            properties["dest_height"] or MathUtils.lerp(height_ow, height_plat, mult)
    end

    if object.platform_floortex_front or object.platform_floortex_back then
        local floor = self:findFloortexFloorForAttachment(object)
        if floor then
            local floor_source_x, floor_source_y, floor_source_width, floor_source_height =
                self:getFloortexSourceBounds(floor, self:getFloortexProjectionLayers(floor))
            local floor_x, floor_y, floor_width, floor_height =
                self:getFloortexProjectionRect(floor, floor_source_x, floor_source_y, floor_source_width, floor_source_height)
            local dest_height = properties["dest_height"] or object.height or source_height
            local dest_y = floor_y + floor_height
            if object.platform_floortex_back then
                dest_y = floor_y - dest_height
            end
            return properties["dest_x"] or object.x or floor_x,
                properties["dest_y"] or dest_y,
                properties["dest_width"] or object.width or source_width or floor_width,
                dest_height
        end
    end

    return properties["dest_x"] or object.x,
        properties["dest_y"] or object.y,
        properties["dest_width"] or object.width,
        properties["dest_height"] or object.height
end

function Featherfall:getFloortexProjectionLayers(object)
    return self:getTileLayersByPrefix(object.source_prefix or self:getFloorLayerPrefix())
end

function Featherfall:getFloortexSourceBounds(object, layers)
    if object.floortex_cached_source_bounds and not object.floortex_source_bounds_dirty then
        return unpack(object.floortex_cached_source_bounds)
    end

    local properties = object.properties or {}
    local source_x = properties["source_x"] or object.floortex_source_x
    local source_y = properties["source_y"] or object.floortex_source_y
    local source_width = properties["source_width"] or object.floortex_source_width
    local source_height = properties["source_height"] or object.floortex_source_height

    if source_x and source_y and source_width and source_height then
        object.floortex_cached_source_bounds = {source_x, source_y, source_width, source_height}
        object.floortex_source_bounds_dirty = false
        return source_x, source_y, source_width, source_height
    end

    local map = Game.world and Game.world.map
    if not map then
        return object.x, object.y, object.width, object.height
    end

    local tile_width = map.tile_width
    local tile_height = map.tile_height
    local scan_left = source_x or object.x
    local scan_right = scan_left + (source_width or object.width)
    local scan_top = source_y or (object.y - (properties["source_scan_above"] or 160))
    local scan_bottom = source_y and (source_y + (source_height or object.height))
        or (object.y + object.height + (properties["source_scan_below"] or object.height))
    local min_x, min_y, max_x, max_y

    for _, layer in ipairs(layers or self:getFloortexProjectionLayers(object)) do
        local start_x = math.max(0, math.floor((scan_left - layer.x) / tile_width))
        local end_x = math.min(layer.map_width - 1, math.floor(((scan_right - 1) - layer.x) / tile_width))
        local start_y = math.max(0, math.floor((scan_top - layer.y) / tile_height))
        local end_y = math.min(layer.map_height - 1, math.floor(((scan_bottom - 1) - layer.y) / tile_height))

        for ty = start_y, end_y do
            for tx = start_x, end_x do
                local index = tx + (ty * layer.map_width) + 1
                local gid = layer.tile_data[index] or 0
                if TiledUtils.parseTileGid(gid) ~= 0 then
                    local tile_x = layer.x + (tx * tile_width)
                    local tile_y = layer.y + (ty * tile_height)
                    min_x = min_x and math.min(min_x, tile_x) or tile_x
                    min_y = min_y and math.min(min_y, tile_y) or tile_y
                    max_x = max_x and math.max(max_x, tile_x + tile_width) or (tile_x + tile_width)
                    max_y = max_y and math.max(max_y, tile_y + tile_height) or (tile_y + tile_height)
                end
            end
        end
    end

    if not min_x then
        return object.x, object.y, object.width, object.height
    end

    local resolved_x = source_x or min_x
    local resolved_y = source_y or min_y
    local resolved_width = source_width or (max_x - min_x)
    local resolved_height = source_height or (max_y - min_y)
    object.floortex_cached_source_bounds = {resolved_x, resolved_y, resolved_width, resolved_height}
    object.floortex_source_bounds_dirty = false
    return resolved_x, resolved_y, resolved_width, resolved_height
end

function Featherfall:setFloortexDirty(object)
    if object then
        object.floortex_plane_dirty = true
        object.floortex_source_bounds_dirty = true
        object.floortex_cached_source_bounds = nil
        return
    end

    for _, event in ipairs(self:getFloortexEvents()) do
        if event.platform_floortex then
            self:setFloortexDirty(event)
        end
    end
end

function Featherfall:syncFloortexSourceVisibility(object)
    if not object.projection_hide_source then
        return
    end

    local active = self:shouldDrawFloortexProjection(object)
    for _, layer in ipairs(self:getFloortexProjectionLayers(object)) do
        local entry = self.floortex_projection_layers[layer]
        if active then
            if not entry then
                entry = {
                    visible = layer.visible,
                    objects = {},
                }
                self.floortex_projection_layers[layer] = entry
            end
            entry.objects[object] = true
            layer.visible = false
        elseif entry and entry.objects[object] then
            entry.objects[object] = nil
            if not next(entry.objects) then
                layer.visible = entry.visible
                self.floortex_projection_layers[layer] = nil
            end
        end
    end
end

function Featherfall:restoreFloortexSourceVisibility(object)
    for layer, entry in pairs(self.floortex_projection_layers) do
        if entry.objects[object] then
            entry.objects[object] = nil
            if not next(entry.objects) then
                layer.visible = entry.visible
                self.floortex_projection_layers[layer] = nil
            end
        end
    end
    object.projection_source_visibility = {}
end

function Featherfall:restoreAllFloortexSourceVisibility()
    for layer, entry in pairs(self.floortex_projection_layers or {}) do
        if layer then
            layer.visible = entry.visible
        end
    end
    self.floortex_projection_layers = {}
end

function Featherfall:drawFloortexProjection(object)
    if not self:shouldDrawFloortexProjection(object) then
        return
    end

    -- if object.platform_floortex_front then
    --     local _, yscale = self:getFloortexTransition()
    --     if yscale > 0.8 then
    --         return
    --     end
    -- end

    local map = Game.world and Game.world.map
    if not map then
        return
    end

    local layers = self:getFloortexProjectionLayers(object)
    if #layers == 0 then
        return
    end

    local source_x, source_y, source_width, source_height = self:getFloortexSourceBounds(object, layers)
    if source_width <= 0 or source_height <= 0 then
        return
    end

    local dest_x, dest_y, dest_width, dest_height =
        self:getFloortexProjectionRect(object, source_x, source_y, source_width, source_height)
    local scale_x = dest_width / source_width
    local scale_y = dest_height / source_height
    local tile_width = map.tile_width
    local tile_height = map.tile_height

    for _, layer in ipairs(layers) do
		local palette_active = false
		if #Game.world:getEvents("parallax_cliffs") > 0 then
			local parallax = Game.world:getEvent("parallax_cliffs")
			local palshader = Assets.getShader("palette")
			local paltex = Assets.getTexture("world/maps/cliff/parallax/cliff_palette")
			for _, lay in ipairs(parallax.cliff_layers) do
				if layer.name == lay then
					if not palette_active then
						Draw.pushShader(palshader)
					end
					palette_active = true
					palshader:send("palette_tex", paltex)
					local palw, palh = paltex:getWidth(), paltex:getHeight()
					palshader:send("palette_uvs", {(1.0 / palw) * 0.5, (1.0 / palh) * 0.5, 1, 1})
					palshader:send("pixel_size", {1.0 / palw, 1.0 / palh})
					palshader:send("palette_id", parallax.pal_index)
				end
			end
			paltex = Assets.getTexture("world/maps/cliff/parallax/palette_cliffsuncol")
			for _, lay in ipairs(parallax.suncolor_layers) do
				if layer.name == lay then
					if not palette_active then
						Draw.pushShader(palshader)
					end
					palette_active = true
					palshader:send("palette_tex", paltex)
					local palw, palh = paltex:getWidth(), paltex:getHeight()
					palshader:send("palette_uvs", {(1.0 / palw) * 0.5, (1.0 / palh) * 0.5, 1, 1})
					palshader:send("pixel_size", {1.0 / palw, 1.0 / palh})
					palshader:send("palette_id", parallax.sun_colour - 1)
				end
			end
		end
        local r, g, b = layer:getDrawColor()
        if object.blend then
            local factor
            if object.platform_floortex_back then
                _, factor = self:getFloortexTransition()
            else
                factor = 0
            end
            r = MathUtils.lerp(object.blend[1], r, factor)
            g = MathUtils.lerp(object.blend[2], g, factor)
            b = MathUtils.lerp(object.blend[3], b, factor)
        end
        local projection_opacity = object.properties and object.properties["projection_opacity"]
        Draw.setColor(r, g, b, projection_opacity or 1)

        local start_x = math.max(0, math.floor((source_x - layer.x) / tile_width))
        local end_x = math.min(layer.map_width - 1, math.floor(((source_x + source_width - 1) - layer.x) / tile_width))
        local start_y = math.max(0, math.floor((source_y - layer.y) / tile_height))
        local end_y = math.min(layer.map_height - 1, math.floor(((source_y + source_height - 1) - layer.y) / tile_height))

        for ty = start_y, end_y do
            for tx = start_x, end_x do
                local index = tx + (ty * layer.map_width) + 1
                local gid, flip_x, flip_y, flip_diag = TiledUtils.parseTileGid(layer.tile_data[index] or 0)
                local tileset, tile_id = map:getTileset(gid)
                if tileset then
                    local tile_x = layer.x + (tx * tile_width)
                    local tile_y = layer.y + (ty * tile_height)
                    local draw_x = (dest_x + ((tile_x - source_x) * scale_x)) - object.x
                    local draw_y = (dest_y + ((tile_y - source_y) * scale_y)) - object.y

                    love.graphics.push()
                    love.graphics.translate(draw_x, draw_y)
                    love.graphics.scale(scale_x, scale_y)
                    tileset:drawGridTile(tile_id, 0, 0, tile_width, tile_height, flip_x, flip_y, flip_diag)
                    love.graphics.pop()
                end
            end
        end
		if palette_active then
			Draw.popShader()
		end
    end

    Draw.setColor(1, 1, 1)
end

function Featherfall:isEnabled(source)
    local explicit_enabled = self:getPropertyFrom(self:getSourceProperties(source), {"enabled", "platform_enabled"})
    if explicit_enabled == false then
        return false
    end

    local default = self:getLayeredProperty(
        source,
        {"enabled_by_default", "default_enabled", "platform_default_enabled"},
        {"platform_default_enabled"},
        "enabled_by_default",
        true
    )
    local flag = self:getLayeredProperty(
        source,
        {"enabled_flag", "platform_enabled_flag"},
        {"platform_enabled_flag"},
        "enabled_flag",
        "PLATFORMING_ENABLED"
    )
    local expected = self:getLayeredProperty(
        source,
        {"enabled_value", "platform_enabled_value"},
        {"platform_enabled_value"}
    )
    local value = Game:getFlag(flag, default)

    if expected ~= nil then
        return value == expected
    end

    return value and true or false
end

function Featherfall:setEnabled(value)
    Game:setFlag(self:getEnabledFlag(), value)
end

function Featherfall:setStatueRefusalCallback(callback)
    self.statue_refusal_callback = callback
end

function Featherfall:showStatueRefusal(source, player, text)
    if source and source.onPlatformRefused then
        source:onPlatformRefused(player, text)
    elseif text and Game.world and Game.world.showText then
        Game.world:showText(text)
    end
end

function Featherfall:shouldRefuseStatueUse(source, player)
    local properties = self:getSourceProperties(source)
    local callback = properties["refuse_callback"] or properties["platform_refuse_callback"] or self.statue_refusal_callback
    if type(callback) == "function" then
        local refused, text = callback(source, player)
        if refused then
            self:showStatueRefusal(source, player, text)
            return true
        end
    end

    local item = self:getPropertyFrom(properties, {"refuse_if_has_item", "refuse_item", "platform_refuse_item"})
    if item and Game.inventory and Game.inventory.hasItem and Game.inventory:hasItem(item) then
        self:showStatueRefusal(source, player, properties["refuse_text"] or properties["platform_refuse_text"])
        return true
    end

    return false
end

function Featherfall:beginTransition(source, target_mode)
    self.transition_source = source
    self.transition_platform_target_x = nil
    self.transition_platform_target_y = nil
    self.transition_timemax = type(source) == "table" and source.timer_max or self.constants.transition_timemax
    self.transition_extra_time = 0
    self.transition_mode = target_mode or self.transition_mode or 0
    if self.transition_mode == 1 then
        self.camera_restore_pending = false
    end

    if self.transition_mode == 1 and self.transition_timemax > self.constants.transition_extra_threshold then
        self.transition_extra_time = self.constants.transition_extra_time
    end

    self.transition_timer = self.transition_timemax + self.transition_extra_time
    self.transition_projection_hold = 0
end

function Featherfall:getPlayerFacing()
    if not (Game.world and Game.world.player) then
        return "right"
    end
    local facing = Game.world.player:getFacing()
    return facing == "left" and "left" or "right"
end

function Featherfall:getPlayerTransitionAnimation(default)
    local player = Game.world and Game.world.player
    local platform_state = player and player.platform_state
    return (platform_state and platform_state.current_animation) or default or "idle"
end

function Featherfall:getPlayerTransitionFrame()
    local player = Game.world and Game.world.player
    local platform_state = player and player.platform_state
    if platform_state and platform_state.attacking then
        return math.floor(platform_state.attack_frame) + 1
    end
end

function Featherfall:hidePlayerVisual()
    local player = Game.world and Game.world.player
    local sprite = player and player.sprite
    if not sprite then
        return
    end

    if self.transition_visual_owner and self.transition_visual_owner.sprite == sprite then
        sprite.visible = false
        return
    end

    self.transition_visual_owner = {
        sprite = sprite,
        visible = sprite.visible,
    }
    sprite.visible = false
end

function Featherfall:restorePlayerVisual()
    local owner = self.transition_visual_owner
    if owner and owner.sprite then
        owner.sprite.visible = owner.visible
    end
    self.transition_visual_owner = nil
end

function Featherfall:hideFollowerVisual(follower)
    if not follower then
        return
    end

    local owner = self.follower_visual_owners[follower]
    if owner then
        follower.visible = false
        return
    end

    self.follower_visual_owners[follower] = {
        visible = follower.visible,
        alpha = follower.alpha,
    }
    follower.visible = false
end

function Featherfall:restoreFollowerVisual(follower)
    local owner = self.follower_visual_owners[follower]
    if owner then
        follower.visible = owner.visible
        follower.alpha = owner.alpha or 1
        self.follower_visual_owners[follower] = nil
    end
end

function Featherfall:restoreAllFollowerVisuals()
    for follower, owner in pairs(self.follower_visual_owners or {}) do
        if follower then
            follower.visible = owner.visible
            follower.alpha = owner.alpha or 1
        end
    end
    self.follower_visual_owners = {}
end

function Featherfall:isFollowerVisualOwned(follower)
    return self.follower_visual_owners and self.follower_visual_owners[follower] ~= nil
end

function Featherfall:onTransitionPropFinished(prop)
    if prop ~= self.transition_prop then
        return
    end

    self.transition_prop = nil
    self:restorePlayerVisual()
    if self.camera_restore_pending and self.transition_mode == 0 and not self:isPlatformModeActive() then
        self:restoreOverworldCamera()
    end
end

function Featherfall:onFollowerTransitionPropFinished(follower, prop)
    if self.follower_transition_props[follower] ~= prop then
        return
    end

    self.follower_transition_props[follower] = nil
    self:restoreFollowerVisual(follower)
end

function Featherfall:getPlatformEnterPosition(source, player)
    if type(source) == "table" and source.getPlatformEnterPosition then
        return source:getPlatformEnterPosition(player)
    end
end

function Featherfall:getOverworldExitPosition(source, player)
    if type(source) == "table" and source.getPlatformOverworldExitPosition then
        return source:getPlatformOverworldExitPosition(player)
    end
    if type(source) == "table" and source.getOverworldExitPosition then
        return source:getOverworldExitPosition(player)
    end
end

function Featherfall:getOverworldExitPropPosition(source, player, exit_x, exit_y)
    if type(source) == "table" and source.getPlatformOverworldExitPropPosition then
        return source:getPlatformOverworldExitPropPosition(player, exit_x, exit_y)
    end
    if type(source) == "table" and source.getOverworldExitPropPosition then
        return source:getOverworldExitPropPosition(player, exit_x, exit_y)
    end
    if exit_x and exit_y then
        return exit_x + self.constants.exit_prop_x_offset, exit_y + self.constants.exit_prop_y_offset
    end
end

function Featherfall:spawnTransitionProp(animation_name, target_x, target_y, start_frame, options)
    options = options or {}
    options.role = options.role or "leader"
    options.core_duration = options.core_duration or self.transition_timemax
    if self.transition_prop and self.transition_prop.parent then
        self.transition_prop.suppress_finish = true
        self.transition_prop:remove()
    end
    self.transition_prop = nil

    if not (Game.world and Game.world.player and PlatformTransitionProp) then
        return nil
    end

    local player = Game.world.player
    local duration = options.duration
    if duration == nil then
        duration = options.kind == "enter" and self.transition_timer or self.transition_timemax
    end
    local prop = PlatformTransitionProp(
        player.actor,
        player.x,
        player.y,
        self:getPlayerFacing(),
        animation_name or "jump_down",
        duration,
        target_x,
        target_y,
        start_frame,
        options
    )
    prop.on_finish = function(transition_prop)
        self:onTransitionPropFinished(transition_prop)
    end
    self.transition_prop = Game.world:spawnObject(prop)
    if Game.world.map and Game.world.map.object_layer then
        self.transition_prop:setLayer(Game.world.map.object_layer)
    else
        self.transition_prop:setLayer(player.layer)
    end
    if options.kind == "enter" and target_y == nil then
        local ground_y = self.transition_prop:findPlatformGroundY(target_x or player.x, player.y)
        if ground_y ~= nil then
            self.transition_prop.target_y = ground_y
            self.transition_platform_target_y = ground_y
        end
    end
    self:hidePlayerVisual()
    self:beginPlatformCameraTransition(self.transition_prop)
    return self.transition_prop
end

function Featherfall:spawnFollowerTransitionProp(follower, animation_name, start_x, start_y, target_x, target_y, start_frame, options)
    options = options or {}
    options.role = options.role or "follower"
    options.core_duration = options.core_duration or self.transition_timemax
    if not (Game.world and follower and PlatformTransitionProp) then
        return nil
    end

    local old_prop = self.follower_transition_props[follower]
    if old_prop and old_prop.parent then
        old_prop.suppress_finish = true
        old_prop:remove()
    end
    self.follower_transition_props[follower] = nil

    local facing = follower:getFacing()
    facing = facing == "left" and "left" or "right"
    local prop = PlatformTransitionProp(
        follower.actor,
        start_x or follower.x,
        start_y or follower.y,
        facing,
        animation_name or "jump_down",
        options.duration or self.transition_timemax,
        target_x or follower.x,
        target_y or follower.y,
        start_frame,
        options
    )
    prop.on_finish = function(transition_prop)
        self:onFollowerTransitionPropFinished(follower, transition_prop)
    end

    self.follower_transition_props[follower] = Game.world:spawnObject(prop)
    self.follower_transition_props[follower]:setLayer(follower.layer)
    self:hideFollowerVisual(follower)
    return self.follower_transition_props[follower]
end

function Featherfall:putPlayerInState(source, settings)
    if Game.world and Game.world.player and Game.world.player.state_manager:hasState(self.state) then
        local completing_entry = self.pending_platform and self.transition_mode == 1
        if not completing_entry and not (self.platform_camera and self.transition_prop and self.transition_prop.parent) then
            self:resetPlatformCamera()
        end
        settings = settings or {}
        local target_x = settings.target_x
        local target_y = settings.target_y
        if self.pending_platform then
            if target_x == nil then
                target_x = self.transition_platform_target_x
            end
            if target_y == nil then
                target_y = self.transition_platform_target_y
            end
        end
        if target_x ~= nil then
            Game.world.player.x = target_x
        end
        if target_y ~= nil then
            Game.world.player.y = target_y
        end
        if target_x ~= nil or target_y ~= nil then
            Object.uncache(Game.world.player)
        end
        settings.source = source
        Game.world.player:setState(self.state, settings)
        self.platforming = true
        self.transition_platform_target_x = nil
        self.transition_platform_target_y = nil
        return true
    end
    return false
end

function Featherfall:getPlatformFollowerIndex(follower)
    for index, other in ipairs(Game.world and Game.world.followers or {}) do
        if other == follower then
            return index
        end
    end
    return follower and follower.index or 1
end

function Featherfall:getPlatformFollowerOffset(follower, index)
    index = index or self:getPlatformFollowerIndex(follower)
    local spacing = self:getConfig("follower_spawn_spacing", 40)
    local side = index % 2 == 1 and -1 or 1
    local ring = math.floor((index + 1) / 2)
    return side * ring * spacing
end

function Featherfall:getPlatformFollowerHistoryDistance(follower, index)
    index = index or self:getPlatformFollowerIndex(follower)
    return math.max(index, 1) * 6
end

function Featherfall:putFollowersInState(source, settings)
    if not (Game.world and Game.world.followers) then
        return
    end

    settings = settings or {}
    for index, follower in ipairs(Game.world.followers) do
        if follower.state_manager and follower.state_manager:hasState(self.state) then
            if follower.state_manager.state == self.state and follower.platform_state then
                if settings.transition_pending == true then
                    follower.platform_state.transition_entry_pending = settings.transition_pending == true
                elseif self.transition_timer <= 0 and follower.platform_state.transition_entry_pending
                    and follower.platform_state.finishEntryTransition
                then
                    follower.platform_state:finishEntryTransition(Game.world.player)
                end
            else
                follower.state_manager:setState(self.state, {
                    source = source,
                    index = index,
                    x_offset = self:getPlatformFollowerOffset(follower, index),
                    transition_pending = settings.transition_pending == true,
                    leader_x = settings.leader_x,
                    leader_y = settings.leader_y,
                })
            end
        else
            follower.visible = false
            follower.alpha = 0
        end
    end
end

function Featherfall:restoreFollowersFromState()
    if not (Game.world and Game.world.followers) then
        return
    end

    for _, follower in ipairs(Game.world.followers) do
        if follower.state_manager and follower.state_manager.state == self.state then
            follower.state_manager:setState("WALK")
        end
        if not self:isFollowerVisualOwned(follower) then
            follower.visible = true
            follower.alpha = 1
        end
    end
end

function Featherfall:getOverworldFollowerPosition(index, player, facing)
    player = player or (Game.world and Game.world.player)
    if not player then
        return
    end

    facing = facing or (player.getFacing and player:getFacing()) or player.facing
    index = index or 1

    local offset_x, offset_y = 0, 0
    if facing == "left" then
        offset_x = 1
    elseif facing == "right" then
        offset_x = -1
    elseif facing == "up" then
        offset_y = 1
    elseif facing == "down" then
        offset_y = -1
    end

    local delay = FOLLOW_DELAY or 0
    local dist = (((index * delay) / (1 / 30)) * 4)
    return player.x + (offset_x * dist), player.y + (offset_y * dist), facing
end

function Featherfall:getFollowerOverworldExitPosition(follower, source)
    if type(source) == "table" and source.getPlatformFollowerOverworldExitPosition then
        local x, y = source:getPlatformFollowerOverworldExitPosition(follower)
        if x and y then
            return x, y
        end
    end
    if type(source) == "table" and source.getFollowerOverworldExitPosition then
        local x, y = source:getFollowerOverworldExitPosition(follower)
        if x and y then
            return x, y
        end
    end
    local player = Game.world and Game.world.player
    if not (follower and player) then
        return
    end

    local index = self:getPlatformFollowerIndex(follower)
    local actor = follower.actor
    if actor and actor.getPlatformTransitionExitOffset then
        local offset_x, offset_y = actor:getPlatformTransitionExitOffset(index, #(Game.world.followers or {}))
        return player.x + (offset_x or 0), player.y + (offset_y or -7)
    end
    return player.x + self:getPlatformFollowerOffset(follower, index), player.y - 7
end

function Featherfall:resetFollowerHistoryForOverworld(state)
    local player = Game.world and Game.world.player
    if not (player and player.history) then
        return
    end

    local history_time = player.history_time or 0
    local facing = player.getFacing and player:getFacing() or player.facing
    local delay = FOLLOW_DELAY or 0
    local max_followers = Game.max_followers or #(Game.world.followers or {})

    player.history = {}
    table.insert(player.history, {
        x = player.x,
        y = player.y,
        facing = facing,
        time = history_time,
        state = state or "WALK",
        state_args = {},
    })
    for index = 1, max_followers do
        local follower = Game.world.followers and Game.world.followers[index]
        local use_transition_position = self.transition_mode == 0
            and self.transition_timer > 0
            and follower ~= nil
        local x, y
        if use_transition_position then
            x, y = follower.x, follower.y
        else
            x, y = self:getOverworldFollowerPosition(index, player, facing)
        end
        table.insert(player.history, {
            x = x,
            y = y,
            facing = facing,
            time = history_time - (index * delay),
            state = state or "WALK",
            state_args = {},
        })
    end

    if player.resetFollowerHistory then
        player:resetFollowerHistory()
    end
end

function Featherfall:enterPlatformMode(source)
    if not self:isEnabled(source) then
        return false
    end
    if not (Game.world and Game.world.player) then
        return false
    end
    if Game.world.player.state == self.state then
        return true
    end
    if self:isTransitioning() or self.pending_platform then
        return false
    end

    self:beginTransition(source, 1)
    Assets.playSound(self.sounds.enter)
    local target_x, target_y = self:getPlatformEnterPosition(source, Game.world.player)
    self.transition_platform_target_x = target_x
    self.transition_platform_target_y = target_y
    self:spawnTransitionProp("transition_fall", target_x, target_y, nil, {
        kind = "enter",
        role = "leader",
        core_duration = self.transition_timemax,
        duration = self.transition_timer,
        manual_speed = 0.25,
    })
    self:putFollowersInState(source, {
        transition_pending = true,
        leader_x = target_x or Game.world.player.x,
        leader_y = target_y or Game.world.player.y,
    })
    self.pending_platform = true
    return true
end

function Featherfall:exitPlatformMode(source, options)
    options = options or {}
    if not (Game.world and Game.world.player) then
        return false
    end
    if Game.world.player.state ~= self.state then
        return true
    end
    self:resetPlatformCamera()

    local target_x, target_y = self:getOverworldExitPosition(source, Game.world.player)
    local prop_target_x, prop_target_y = self:getOverworldExitPropPosition(source, Game.world.player, target_x, target_y)
    self:beginTransition(source, 0)
    Assets.playSound(self.sounds.exit)
    local animation_name = options.animation_name or self:getPlayerTransitionAnimation("idle")
    local start_frame = options.start_frame or self:getPlayerTransitionFrame()
    self:spawnTransitionProp(animation_name, prop_target_x, prop_target_y, start_frame, {kind = "exit", manual_speed = 0.25})
    if target_x and target_y then
        Game.world.player.x = target_x
        Game.world.player.y = target_y
        Object.uncache(Game.world.player)
    end
    self.pending_platform = false
    self.platforming = false
    self.camera_restore_pending = true
    Game.world.player:setState("WALK")
	Game.world.player:setFacing("down")
	for i, follower in ipairs(Game.world.followers) do
		follower:setFacing("down")
		follower:interpolateHistory()
	end
    if Game.world.camera then
        local camera_x, camera_y = Game.world.camera:getTargetPosition()
        self:setPlatformCameraTransitionEnd(camera_x, camera_y)
    end
    if self.transition_prop and self.transition_prop.parent then
        self:hidePlayerVisual()
    end
    return true
end

function Featherfall:beginPlatformMapTransfer()
    local world = Game.world
    local player = world and world.player
    if not (player and self:isPlatformModeActive()) then
        return
    end

    local state = player.platform_state
    local active = player.state == self.state or self.platforming
    if not active then
        return
    end

    return {
        active = true,
        hspeed = state and state.hspeed or 0,
        vspeed = state and state.vspeed or 0,
        facing = player.getFacing and player:getFacing() or player.facing,
    }
end

function Featherfall:finishPlatformMapTransfer(transfer)
    if not (transfer and transfer.active and Game.world and Game.world.player) then
        return
    end

    self.transition_timer = 0
    self.transition_extra_time = 0
    self.transition_projection_hold = 0
    self.transition_source = nil
    self.transition_platform_target_x = nil
    self.transition_platform_target_y = nil
    self.transition_prop = nil
    self.follower_transition_props = {}
    self.transition_visual_owner = nil
    self.follower_visual_owners = {}
    self.pending_platform = false
    self.platforming = false
    self.camera_restore_pending = false
    self.action_ui = nil

    if transfer.facing and Game.world.player.setFacing then
        Game.world.player:setFacing(transfer.facing)
    end

    self:putPlayerInState(nil, {
        hspeed = transfer.hspeed or 0,
        vspeed = transfer.vspeed or 0,
    })
end

function Featherfall:togglePlatformMode(source)
    if Game.world and Game.world.player and Game.world.player.state == self.state then
        return self:exitPlatformMode(source)
    else
        return self:enterPlatformMode(source)
    end
end

function Featherfall:preUpdate()
end

function Featherfall:postUpdate()
    self:updateActionUI()

    if self.transition_timer <= 0 then
        local was_holding_projection = self.transition_projection_hold > 0
        self.transition_projection_hold = MathUtils.approach(self.transition_projection_hold, 0, DTMULT)
        if was_holding_projection and self.transition_projection_hold <= 0 and not self:isPlatformModeActive() then
            self:restoreAllFloortexSourceVisibility()
        end
        return
    end

    local was_transitioning = self.transition_timer > 0
    self.transition_timer = MathUtils.approach(self.transition_timer, 0, DTMULT)
    if was_transitioning and self.transition_timer <= 0 and self.transition_mode == 0 then
        self.transition_projection_hold = 2
        if self.camera_restore_pending then
            self:restoreOverworldCamera()
        end
    end
    if self.pending_platform and self.transition_timer <= 0 then
        self:putPlayerInState(self.transition_source)
        self.pending_platform = false
        Assets.playSound(self.sounds.transition_flip, nil, 1.3)
        for _, petalwing in ipairs(self.petalwings or {}) do
            if petalwing and petalwing.parent and petalwing.beginPlatformDisperse then
                petalwing:beginPlatformDisperse()
            end
        end
    end
end

function Featherfall:enableBarrier()
    local barrier = PlatformBarrier()
	barrier:appear()
    self.platform_barrier = Game.world:spawnObject(barrier, barrier.layer or WORLD_LAYERS["below_ui"])
    return self.platform_barrier
end

function Featherfall:disableBarrier()
	if self.platform_barrier then
		self.platform_barrier:disappear()
	end
end

function Featherfall:toggleTopBarrier(lerp, time, ease)
	if self.platform_barrier then
		self.platform_barrier:toggleTop(lerp, time or 20, ease or "in-out-cubic")
	end
end

function Featherfall:toggleBottomBarrier(lerp, time, ease)
	if self.platform_barrier then
		self.platform_barrier:toggleBottom(lerp, time or 20, ease or "in-out-cubic")
	end
end

function Featherfall:toggleLeftBarrier(lerp, time, ease)
	if self.platform_barrier then
		self.platform_barrier:toggleLeft(lerp, time or 20, ease or "in-out-cubic")
	end
end

function Featherfall:toggleRightBarrier(lerp, time, ease)
	if self.platform_barrier then
		self.platform_barrier:toggleRight(lerp, time or 20, ease or "in-out-cubic")
	end
end

function Featherfall:unload()
    self:resetControllerState()
end

function Featherfall:cleanup()
    self:resetControllerState()
end

return Featherfall
