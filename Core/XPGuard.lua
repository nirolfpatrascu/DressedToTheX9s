-- The guard: settings, and how close the character is to the level after its
-- target. Logic only, no frames.

local addonName, ns = ...
local L = ns.L

local XPGuard = {}
ns.XPGuard = XPGuard

local DEFAULT_HARD_RESERVE = 2000
local DEFAULT_TARGET_RESERVE = 6000
local DEFAULT_HOLD_SECONDS = 2 -- hold to confirm a turn-in inside the hard reserve
local DEFAULT_BLOCK_SECONDS = 5 -- hold to confirm a turn-in that levels past the target
local MAX_HOLD_SECONDS = 60
local CARRY_MARGIN = 12 -- no kill XP when a helper is more than this above the enemies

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
    settings.holdSeconds = settings.holdSeconds or DEFAULT_HOLD_SECONDS
    settings.blockSeconds = settings.blockSeconds or DEFAULT_BLOCK_SECONDS
    if settings.sound == nil then
        settings.sound = true
    end
end)

-- The saved table itself:
-- target (nil means none), hardReserve, targetReserve, shown, locked,
-- holdSeconds, blockSeconds, sound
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

function XPGuard.SetHoldSeconds(seconds)
    if seconds < 1 or seconds > MAX_HOLD_SECONDS then
        return false, L.HOLD_OUT_OF_RANGE:format(1, MAX_HOLD_SECONDS)
    end
    SaveSetting("holdSeconds", seconds)
    return true
end

function XPGuard.SetSound(on)
    SaveSetting("sound", on)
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
        result.state = XPGuard.GetHeadroomState(result.headroom)
    end
    return result
end

-- The state word for a headroom at the target level: safe, targetReserve or
-- hardReserve.
function XPGuard.GetHeadroomState(headroom)
    local settings = ns.charDB.guard
    if headroom < settings.hardReserve then
        return "hardReserve"
    elseif headroom < settings.targetReserve then
        return "targetReserve"
    end
    return "safe"
end

--------------------------------------------------------------------------------
-- Rules
--------------------------------------------------------------------------------

-- XP needed to go from the start of a level to the next one, and its status.
-- Never hard-coded: the client for the current level, then the measured table,
-- then the active pack. Returns nil when none of them has it.
function XPGuard.GetLevelXP(level)
    local current, xpMax = UnitLevel("player"), UnitXPMax("player")
    if not ns.IsSecret(current) and not ns.IsSecret(xpMax) and current == level and xpMax > 0 then
        return xpMax, "measured"
    end

    if ns.Measure and ns.Measure.GetXPMax then
        local value, status = ns.Measure.GetXPMax(level)
        if value then
            return value, status
        end
    end

    local pack = ns.Packs and ns.Packs.GetActive and ns.Packs.GetActive()
    local entry = pack and pack.xpPerLevel and pack.xpPerLevel[level]
    if entry then
        local value = ns.Packs.PlannedXP(entry)
        if value then
            return value, entry.status or "unknown"
        end
    end
    return nil
end

-- Below the target level: the XP left until the target level starts, when
-- every level in between is known. Otherwise nil.
function XPGuard.GetXPToTarget(guard)
    if guard.state ~= "belowTarget" then
        return nil
    end
    local total = guard.xpMax - guard.xp
    for level = guard.level + 1, guard.target - 1 do
        local value = XPGuard.GetLevelXP(level)
        if not value then
            return nil
        end
        total = total + value
    end
    return total
end

-- The carry rule: whether a group member of this level keeps kills from
-- giving XP in a dungeon whose enemies go up to enemyMaxLevel.
function XPGuard.HelperBlocksKillXP(helperLevel, enemyMaxLevel)
    return helperLevel > enemyMaxLevel + CARRY_MARGIN
end

-- The lowest helper level the carry rule accepts for that dungeon.
function XPGuard.GetMinHelperLevel(enemyMaxLevel)
    return enemyMaxLevel + CARRY_MARGIN + 1
end
