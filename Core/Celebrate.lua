-- Celebrations: which small moments happened, no frames. UI\Toast.lua shows
-- them. A moment is announced once, after it turns true, and never again:
--   item:<itemID>  a pack item became equipped, in the bags or in the bank
--   phase:<level>  every route step of a milestone is closed, one or more done
--   set:<setID>    a set's picks are all collected (and it has picks)
-- Shown keys are saved per character and pack in ns.charDB.celebrated.
-- Never at login: at login and on every pack change every moment already
-- true is written as shown, without a toast. With celebrations off moments
-- are still written as shown, so switching them on later replays nothing.
-- No work in combat; it looks again when the fight ends.

local addonName, ns = ...

local Celebrate = {}
ns.Celebrate = Celebrate

local EMPTY = {}
local HAVE = { equipped = true, owned = true, bank = true }
-- Seconds after entering the world during which every look is a baseline:
-- step detection runs once at login, a moment after it, and progress made
-- before login must not be announced.
local LOGIN_GRACE = 5

local handlers = {}
local baselinePackID -- the pack the baseline was taken for
local graceUntil = 0

-- Calls handler(kind, data) for each moment: kind "item" with data.items (the
-- pack items, several at once in one call), "phase" with data.milestone,
-- "set" with data.set and data.progress.
function Celebrate.OnMoment(handler)
    table.insert(handlers, handler)
end

local function GetShown(pack)
    ns.charDB.celebrated = ns.charDB.celebrated or {}
    ns.charDB.celebrated[pack.id] = ns.charDB.celebrated[pack.id] or {}
    return ns.charDB.celebrated[pack.id]
end

local function CelebrationsOn()
    local ui = ns.db and ns.db.ui
    return ui == nil or ui.celebrations ~= false
end

-- Whether the celebrations setting is on.
Celebrate.IsOn = CelebrationsOn

-- Every moment that is true now: a list of { key, kind, data }.
local function GetTrueMoments(pack)
    local moments = {}
    for _, item in ipairs(pack.items or EMPTY) do
        if HAVE[ns.Gear.GetItemState(item.id)] then
            table.insert(moments, { key = "item:" .. item.id, kind = "item", data = item })
        end
    end
    for _, milestone in ipairs(ns.Route.GetMilestones()) do
        -- The free stretch is no phase to celebrate: reaching its end shows the strict level's warning.
        if #milestone.steps > 0 and milestone.open == 0 and milestone.done > 0 and not milestone.isFree then
            table.insert(moments, { key = "phase:" .. milestone.level, kind = "phase", data = milestone })
        end
    end
    for _, set in ipairs(ns.Gear.GetGearSets(pack)) do
        local progress = ns.Gear.GetSetProgress(set.id)
        if progress.total > 0 and progress.collected == progress.total then
            table.insert(moments, { key = "set:" .. set.id, kind = "set", data = { set = set, progress = progress } })
        end
    end
    return moments
end

local function Notify(kind, data)
    for _, handler in ipairs(handlers) do
        local succeeded, message = pcall(handler, kind, data)
        if not succeeded and ns.ReportError then
            ns.ReportError(message)
        end
    end
end

-- Writes every true moment as shown, without a toast.
local function TakeBaseline()
    local pack = ns.Packs.GetActive()
    baselinePackID = pack and pack.id
    if not pack then
        return
    end
    local shown = GetShown(pack)
    for _, moment in ipairs(GetTrueMoments(pack)) do
        shown[moment.key] = true
    end
end

-- Looks for moments that turned true since the last look.
local function Check()
    if InCombatLockdown() or not ns.charDB then
        return
    end
    local pack = ns.Packs.GetActive()
    if (pack and pack.id) ~= baselinePackID or ns.Now() < graceUntil then
        TakeBaseline()
        return
    end
    if not pack then
        return
    end
    local shown = GetShown(pack)
    local newItems = {}
    local others = {}
    for _, moment in ipairs(GetTrueMoments(pack)) do
        if not shown[moment.key] then
            shown[moment.key] = true
            if moment.kind == "item" then
                table.insert(newItems, moment.data)
            else
                table.insert(others, moment)
            end
        end
    end
    if not CelebrationsOn() then
        return
    end
    if #newItems > 0 then
        Notify("item", { items = newItems })
    end
    for _, moment in ipairs(others) do
        if moment.kind == "phase" then
            Notify("phase", { milestone = moment.data })
        else
            Notify("set", moment.data)
        end
    end
end

ns.XPGuard.OnEnterWorld(function()
    graceUntil = ns.Now() + LOGIN_GRACE
    TakeBaseline()
end)
ns.Route.OnChange(Check)
ns.On("BAG_UPDATE_DELAYED", Check)
ns.On("PLAYER_EQUIPMENT_CHANGED", Check)
ns.On("PLAYER_REGEN_ENABLED", Check)
