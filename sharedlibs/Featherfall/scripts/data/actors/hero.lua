local actor, super = Class("hero", true)

local function drAnimationSpeed(image_speed)
    return 1 / (30 * image_speed)
end

local function drRunSpeed(state)
    local hspeed = math.abs(state and state.hspeed or 0)
    local hspeed_max = (Featherfall and Featherfall.constants and Featherfall.constants.hspeed_max) or 9
    local image_speed = 0.15 + (0.25 * MathUtils.clamp(hspeed / hspeed_max, 0, 1))
    return drAnimationSpeed(image_speed)
end

local function drRelativeOffset(sprite, base_sprite)
    return function(actor, name, facing, width, height)
        local metadata = actor:getPlatformSpriteMetadata(sprite)
        local data = actor.getPlatformData and actor:getPlatformData()
        local base_metadata = actor:getPlatformSpriteMetadata(base_sprite or (data and data.base_sprite) or sprite)
        if metadata then
            local offset_x = (width / 2) - metadata.origin_x
            local offset_y = height - metadata.origin_y
            if base_metadata then
                offset_y = (height - base_metadata.margin_bottom) + base_metadata.origin_y - metadata.origin_y
            end
            return offset_x, offset_y
        end
        return 0, 0
    end
end

local DR_ANIM_SPEED = drAnimationSpeed(0.25)
local DR_FAST_TURN_SPEED = drAnimationSpeed(0.5)

local function spriteMeta(origin_x, origin_y, margin_bottom, margin_left, margin_right, margin_top)
    return {
        origin_x = origin_x,
        origin_y = origin_y,
        margin_left = margin_left or 0,
        margin_right = margin_right or 0,
        margin_top = margin_top or 0,
        margin_bottom = margin_bottom,
    }
end

function actor:init()
    super.init(self)
	
    self.platform = {
        size = {29, 38},
        hitbox = {4, 0, 20, 38},
        base_sprite = "party/hero/platform/idle",
		metadata = {
			["party/hero/platform/ball"] = spriteMeta(12, 11, 21, 0, 23, 0),
			["party/hero/platform/crouch"] = spriteMeta(24, 18, 35, 15, 32, 11),
			["party/hero/platform/halt"] = spriteMeta(24, 18, 35, 15, 33, 12),
			["party/hero/platform/hurt_air"] = spriteMeta(13, 30, 48, 4, 22, 18),
			["party/hero/platform/hurt_ground"] = spriteMeta(16, 30, 49, 5, 39, 21),
			["party/hero/platform/idle"] = spriteMeta(24, 18, 35, 15, 32, 11),
			["party/hero/platform/jump_down"] = spriteMeta(23, 21, 41, 6, 37, 0),
			["party/hero/platform/jump_up"] = spriteMeta(32, 16, 36, 13, 47, 0),
			["party/hero/platform/land"] = spriteMeta(36, 14, 32, 27, 45, 12),
			["party/hero/platform/run"] = spriteMeta(25, 16, 31, 19, 33, 24),
			["party/hero/platform/slash_air"] = spriteMeta(52, 41, 76, 22, 93, 5),
			["party/hero/platform/slash_ground"] = spriteMeta(43, 43, 79, 18, 93, 0),
			["party/hero/platform/turn"] = spriteMeta(17, 16, 33, 8, 26, 12),
		},
        animations = {
            idle = {sprite = "party/hero/platform/idle", speed = DR_ANIM_SPEED, loop = true},
            crouch = {sprite = "party/hero/platform/crouch"},
            run = {sprite = "party/hero/platform/run", speed = drRunSpeed, loop = true},
            jump_up = {sprite = "party/hero/platform/jump_up"},
            jump_down = {sprite = "party/hero/platform/jump_down"},
			transition_fall = {sprite = "party/hero/platform/jump_down", speed = DR_ANIM_SPEED, loop = true},
            land = {sprite = "party/hero/platform/land", speed = DR_ANIM_SPEED, loop = true},
            turn = {sprite = "party/hero/platform/turn", speed = DR_ANIM_SPEED, loop = true},
            halt = {sprite = "party/hero/platform/halt", speed = DR_ANIM_SPEED, loop = true},
            hurt_air = {sprite = "party/hero/platform/hurt_air"},
            hurt_ground = {sprite = "party/hero/platform/hurt_ground"},
            slash_ground = {
                sprite = "party/hero/platform/slash_ground",
                manual = true,
                offset = drRelativeOffset("party/hero/platform/slash_ground"),
            },
            slash_air = {
                sprite = "party/hero/platform/slash_air",
                manual = true,
                offset = drRelativeOffset("party/hero/platform/slash_air"),
            },
        },
    }

    self.platform_follower_action = {
        kind = "hero",
        target_kind = "hero",
        name = "Hero",
        label = "H-Action",
        color = { 1, 0.5, 0 },
        label_color = { 1, 0.5, 0 },
        afterimage_color = { 1, 0.5, 0 },
        inactive_message = "Hero is recharging.",
        free_will = true,
        horizontal_radius = 260,
        vertical_radius = 160,
        horizontal_margin = 100,
        vertical_margin = 40,
        minimum_target_age = 20,
        approach_distance = 10,
        approach_timer = 40,
        ready_cue_timer = 30,
        perform_timer = 40,
        recover_timer = 22,
        cooldown = 120,
        cooldown_text = "RECHARGE",
        skip_approach = true,
        beam_x_offset = 40,
        beam_y_offset = -12,
        beam_damage = 2,
        beam_explodes = true,
        beam_interim = 0,
        charge_animation = "spellready",
        attack_ready_animation = "attackready",
        ready_animation = "spellready",
        release_animation = "attack",
        ready_sound = "boost",
        release_sound = "rudebuster_swing",
        findTarget = findLineTarget,
        canAct = canActWhileFalling,
    }
end

return actor
