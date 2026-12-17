-- The guard: settings, and how close the character is to the level after its
-- target. Logic only, no frames.

local addonName, ns = ...
local L = ns.L

local XPGuard = {}
ns.XPGuard = XPGuard

local DEFAULT_HARD_RESERVE = 2000
local DEFAULT_TARGET_RESERVE = 6000

local changeHandlers = {}

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end

    ns.charDB.guard = ns.charDB.guard or {}
    local settings = ns.charDB.guard
    settings.hardReserve = settings.hardReserve or DEFAULT_HARD_RESERVE
    settings.targetReserve = settings.targetReserve or DEFAULT_TARGET_RESERVE
    if settings.shown == nil then
        settings.shown = true
    end
    if settings.locked == nil then
        settings.locked = false
    end
end)

-- The saved table itself:
-- target (nil means none), hardReserve, targetReserve, shown, locked
function XPGuard.GetSettings()
    return ns.charDB.guard
end

-- Calls handler() whenever a setting changes.
function XPGuard.OnChange(handler)
    table.insert(changeHandlers, handler)
end

local function SaveSetting(name, value)
    ns.charDB.guard[name] = value
    for _, handler in ipairs(changeHandlers) do
        handler()
    end
end

-- Calls handler() when the character is in the world, so its level and XP can
-- be read. PLAYER_ENTERING_WORLD is not verified, hence the test.
function XPGuard.OnEnterWorld(handler)
    if not pcall(ns.On, "PLAYER_ENTERING_WORLD", handler) then
        ns.On("ZONE_CHANGED_NEW_AREA", handler)
    end
end

--------------------------------------------------------------------------------
-- Changing settings. Each function returns true, or false and the reason.
--------------------------------------------------------------------------------

-- nil switches the target off.
function XPGuard.SetTarget(level)
    if level then
        local current = UnitLevel("player")
        if ns.IsSecret(current) then
            return false, L.TARGET_LEVEL_HIDDEN
        end
        if level < current then
            return false, L.TARGET_TOO_LOW:format(level, current)
        end
    end
    SaveSetting("target", level)
    return true
end

-- The hard reserve may not be above the target reserve, whichever one changes.
function XPGuard.SetHardReserve(xp)
    local targetReserve = ns.charDB.guard.targetReserve
    if xp > targetReserve then
        return false, L.RESERVE_WRONG_ORDER:format(xp, targetReserve)
    end
    SaveSetting("hardReserve", xp)
    return true
end

function XPGuard.SetTargetReserve(xp)
    local hardReserve = ns.charDB.guard.hardReserve
    if hardReserve > xp then
        return false, L.RESERVE_WRONG_ORDER:format(hardReserve, xp)
    end
    SaveSetting("targetReserve", xp)
    return true
end

function XPGuard.ToggleShown()
    SaveSetting("shown", not ns.charDB.guard.shown)
end

function XPGuard.ToggleLocked()
    SaveSetting("locked", not ns.charDB.guard.locked)
end

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

-- Computes the state from the client. The returned table has:
--   state     noTarget, belowTarget, safe, targetReserve, hardReserve,
--             pastTarget or hidden
--   level     nil when it is secret
--   target    nil when none is set
--   xp, xpMax, rested   missing in the hidden state
--   xpLeft    XP left in this level, only below the target level
--   headroom  XP left before the level-up, only at the target level
function XPGuard.GetState()
    local settings = ns.charDB.guard
    local level, xp, xpMax = UnitLevel("player"), UnitXP("player"), UnitXPMax("player")
    local rested = GetXPExhaustion()
    local result = { target = settings.target }

    if not ns.IsSecret(level) then
        result.level = level
    end
    if ns.IsSecret(level) or ns.IsSecret(xp) or ns.IsSecret(xpMax) or ns.IsSecret(rested) then
        result.state = "hidden"
        return result
    end

    result.xp, result.xpMax = xp, xpMax
    result.rested = rested or 0 -- nil means no rested XP

    if not settings.target then
        result.state = "noTarget"
    elseif level < settings.target then
        result.state = "belowTarget"
        result.xpLeft = xpMax - xp
    elseif level > settings.target then
        result.state = "pastTarget"
    else
        result.headroom = xpMax - 1 - xp
        if result.headroom < settings.hardReserve then
            result.state = "hardReserve"
        elseif result.headroom < settings.targetReserve then
            result.state = "targetReserve"
        else
            result.state = "safe"
        end
    end
    return result
end
