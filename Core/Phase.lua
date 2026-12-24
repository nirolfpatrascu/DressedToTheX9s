-- The switch from free levelling to the steps. On reaching the active pack's
-- strict level (Route.GetStrictLevel) one warning says to stop levelling
-- freely, train and follow the steps in order. It is saved until the player
-- acknowledges it, so a reload shows it again. A character already past the
-- strict level when the addon loads (or when the pack is chosen) goes
-- straight to the steps, without the warning. UI\PhaseWarning.lua shows it,
-- never in combat. The turn-in guard is not involved: it stays on at every
-- level.
--
-- Saved per character in ns.charDB.phase[packID]:
--   warning   "pending" until acknowledged, then "done". nil while the
--             character has not reached the strict level with this pack.

local addonName, ns = ...

local Phase = {}
ns.Phase = Phase

local handlers = {}
local checked = {} -- pack id -> true once a plain level was checked this session
local inWorld = false

local function GetRecord(pack)
    ns.charDB.phase = ns.charDB.phase or {}
    ns.charDB.phase[pack.id] = ns.charDB.phase[pack.id] or {}
    return ns.charDB.phase[pack.id]
end

local function Notify()
    for _, handler in ipairs(handlers) do
        handler()
    end
end

-- Calls handler() when the warning starts waiting or is acknowledged.
function Phase.OnChange(handler)
    table.insert(handlers, handler)
end

-- The strict level while its warning waits to be acknowledged, else nil.
function Phase.GetPendingWarning()
    local pack = ns.Packs.GetActive()
    local saved = pack and ns.charDB and ns.charDB.phase
    local record = saved and saved[pack.id]
    if record and record.warning == "pending" then
        return ns.Route.GetStrictLevel(pack)
    end
    return nil
end

-- The player read the warning.
function Phase.Acknowledge()
    local pack = ns.Packs.GetActive()
    if not (pack and ns.charDB) then
        return
    end
    local record = GetRecord(pack)
    if record.warning == "pending" then
        record.warning = "done"
        Notify()
    end
end

-- Compares the level with the strict level. The first check of a pack in a
-- session (at login, or when the pack is chosen) lets a character already
-- past the strict level through without the warning; one exactly at it, or
-- reaching it later, gets the warning once.
local function Check()
    local pack = ns.Packs.GetActive()
    if not (inWorld and pack and ns.charDB) then
        return
    end
    local _, strictLevel, level = ns.Route.GetPlayPhase()
    if not (strictLevel and level) then
        return -- no strict level, or the level cannot be read yet
    end
    local first = not checked[pack.id]
    checked[pack.id] = true
    local record = GetRecord(pack)
    if level < strictLevel or record.warning ~= nil then
        return
    end
    if first and level > strictLevel then
        record.warning = "done"
    else
        record.warning = "pending"
        Notify()
    end
end

-- The level may lag behind on PLAYER_LEVEL_UP, hence PLAYER_XP_UPDATE too.
ns.On("PLAYER_LEVEL_UP", Check)
ns.On("PLAYER_XP_UPDATE", Check)
ns.Profile.OnChange(function(key)
    if key == "packID" then
        Check()
    end
end)

-- Route.lua loads first, so the route is built before this runs.
ns.XPGuard.OnEnterWorld(function()
    inWorld = true
    Check()
end)
