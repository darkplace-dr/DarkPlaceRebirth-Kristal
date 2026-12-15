local party, super = HookSystem.hookScript("hero")

function party:onPlatformFollowerAction(kind, follower_state, target, action_data)
    return true
end

return party
