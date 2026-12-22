-- Measured XP values, account-wide in ns.db.measured, and the export text.
-- Every value carries the client build and the date it was seen.
--
-- ns.db.measured:
--   xpMax   = { [level] = { value, build, date } }
--   quests  = { [questID] = { [level] = { xp, reportedXP, previewXP, build, date } } }
--   areas   = { ["<zone text>|<area text>"] = { [level] = { xp, build, date } } }
--   unknown = { <copies of log entries with source unknown, newest last> }
-- The level of a quest or area is the character's level before the gain.

local addonName, ns = ...
local L = ns.L

local Measure = {}
ns.Measure = Measure

local MAX_UNKNOWN = 200
local AREA_KEY = "%s|%s"

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    ns.db.measured = ns.db.measured or {}
    local measured = ns.db.measured
    measured.xpMax = measured.xpMax or {}
    measured.quests = measured.quests or {}
    measured.areas = measured.areas or {}
    measured.unknown = measured.unknown or {}
end)

-- The client build as a number when it is one, and today's date.
local function Stamp()
    local build
    if GetBuildInfo then
        build = select(2, GetBuildInfo())
    end
    if ns.IsSecret(build) then
        build = nil
    end
    return tonumber(build) or build, date and date("%Y-%m-%d") or nil
end

--------------------------------------------------------------------------------
-- Recording
--------------------------------------------------------------------------------

local function RecordXPMax(level, value)
    if type(level) ~= "number" or type(value) ~= "number" or value <= 0 then
        return
    end
    local known = ns.db.measured.xpMax[level]
    if known and known.value == value then
        return
    end
    local build, day = Stamp()
    ns.db.measured.xpMax[level] = { value = value, build = build, date = day }
end

-- Reads UnitXPMax for the current level, when nothing is secret.
local function RecordCurrentXPMax()
    local level, xpMax = UnitLevel("player"), UnitXPMax("player")
    if ns.IsSecret(level) or ns.IsSecret(xpMax) then
        return
    end
    RecordXPMax(level, xpMax)
end

local function RecordQuest(entry, levelBefore)
    local quests = ns.db.measured.quests
    quests[entry.questID] = quests[entry.questID] or {}
    local build, day = Stamp()
    quests[entry.questID][levelBefore] = {
        xp = entry.amount,
        reportedXP = entry.reportedXP,
        previewXP = ns.TurnIn.GetPreviewXP(entry.questID),
        build = build,
        date = day,
    }
end

-- A measured zero never replaces a gain measured at the same level.
local function RecordArea(zone, area, level, xp)
    local key = AREA_KEY:format(zone, area)
    local areas = ns.db.measured.areas
    areas[key] = areas[key] or {}
    local known = areas[key][level]
    if xp == 0 and known and (known.xp or 0) > 0 then
        return
    end
    local build, day = Stamp()
    areas[key][level] = { xp = xp, build = build, date = day }
end

local function RecordUnknown(entry)
    local copy = {}
    for key, value in pairs(entry) do
        copy[key] = value
    end
    local unknown = ns.db.measured.unknown
    table.insert(unknown, copy)
    while #unknown > MAX_UNKNOWN do
        table.remove(unknown, 1)
    end
end

--------------------------------------------------------------------------------
-- Discoveries without a gain (check A05)
--------------------------------------------------------------------------------

local pendingAreas = {} -- discovery messages that wait for their gain, oldest first
local areaTimer
local OnAreaTimer

local function StartAreaTimer()
    if not areaTimer then
        areaTimer = C_Timer.NewTicker(ns.Log.GetClassifyWindow(), OnAreaTimer, 1)
    end
end

OnAreaTimer = function()
    areaTimer = nil
    local window = ns.Log.GetClassifyWindow()
    while pendingAreas[1] and ns.Now() - pendingAreas[1].seen >= window - 0.05 do
        local pending = table.remove(pendingAreas, 1)
        RecordArea(pending.zone, pending.area, pending.level, 0)
    end
    if pendingAreas[1] then
        StartAreaTimer()
    end
end

ns.On("UI_INFO_MESSAGE", function(_, _, text)
    local area = ns.Log.MatchDiscovery(text)
    local zone, level = GetZoneText(), UnitLevel("player")
    if not area or ns.IsSecret(zone) or type(zone) ~= "string" or ns.IsSecret(level) then
        return
    end
    table.insert(pendingAreas, { area = area, zone = zone, level = level, seen = ns.Now() })
    StartAreaTimer()
end)

-- A discovery gain arrived: its message no longer waits.
local function ResolveArea(area)
    for i, pending in ipairs(pendingAreas) do
        if pending.area == area then
            table.remove(pendingAreas, i)
            return
        end
    end
end

--------------------------------------------------------------------------------
-- From the log
--------------------------------------------------------------------------------

ns.Log.OnEntry(function(entry)
    if not entry then
        return
    end
    if not entry.uncertain then
        RecordXPMax(entry.level, entry.xpMax)
    end

    local levelBefore = entry.leveledUp and entry.level - 1 or entry.level
    if entry.source == "quest" and entry.questID then
        RecordQuest(entry, levelBefore)
    elseif entry.source == "discovery" and entry.area then
        ResolveArea(entry.area)
        if entry.zone then
            RecordArea(entry.zone, entry.area, levelBefore, entry.amount)
        end
    elseif entry.source == "unknown" then
        RecordUnknown(entry)
    end
end)

ns.XPGuard.OnEnterWorld(RecordCurrentXPMax)

--------------------------------------------------------------------------------
-- Reading
--------------------------------------------------------------------------------

-- The measured XP needed for a level, and the status "measured". nil when it
-- was never measured.
function Measure.GetXPMax(level)
    local known = ns.db and ns.db.measured and ns.db.measured.xpMax[level]
    if known then
        return known.value, "measured"
    end
    return nil
end

--------------------------------------------------------------------------------
-- Export text
--------------------------------------------------------------------------------

-- One line: the kind, then each value, separated by tabs. nil becomes empty.
local function Line(lines, kind, ...)
    local fields = { kind }
    for i = 1, select("#", ...) do
        local value = select(i, ...)
        if value == nil then
            fields[i + 1] = ""
        else
            fields[i + 1] = ns.ToText(value)
        end
    end
    table.insert(lines, table.concat(fields, "\t"))
end

local function SortedKeys(map)
    local keys = {}
    for key in pairs(map) do
        table.insert(keys, key)
    end
    table.sort(keys, function(a, b)
        if type(a) == type(b) then
            return a < b
        end
        return tostring(a) < tostring(b)
    end)
    return keys
end

-- The whole export: a header with addon, client and date, then one line per
-- value. The format is fixed. Fields are separated by one tab:
--   xpmax    level, xp, build, date
--   quest    questID, level, xp, reportedXP, previewXP, build, date
--   area     zone, area, level, xp, build, date
--   unknown  time, level, amount, zone, subZone, inInstance, groupSize, uncertain
-- Header lines start with "#".
function Measure.BuildExport()
    local measured = ns.db.measured
    local lines = {}

    local version, build, buildDate, interface
    if GetBuildInfo then
        version, build, buildDate, interface = GetBuildInfo()
    end
    table.insert(lines, L.EXPORT_HEADER_TITLE)
    Line(lines, L.EXPORT_HEADER_ADDON, ns.version)
    Line(lines, L.EXPORT_HEADER_CLIENT, version, build, buildDate, interface)
    Line(lines, L.EXPORT_HEADER_DATE, date and date(L.EXPORT_DATE_FORMAT) or nil)
    for _, formatLine in ipairs(L.EXPORT_HEADER_FORMAT) do
        table.insert(lines, formatLine)
    end

    for _, level in ipairs(SortedKeys(measured.xpMax)) do
        local value = measured.xpMax[level]
        Line(lines, L.EXPORT_KIND_XPMAX, level, value.value, value.build, value.date)
    end
    for _, questID in ipairs(SortedKeys(measured.quests)) do
        for _, level in ipairs(SortedKeys(measured.quests[questID])) do
            local value = measured.quests[questID][level]
            Line(lines, L.EXPORT_KIND_QUEST, questID, level, value.xp, value.reportedXP,
                value.previewXP, value.build, value.date)
        end
    end
    for _, key in ipairs(SortedKeys(measured.areas)) do
        local zone, area = key:match("^(.-)|(.*)$")
        for _, level in ipairs(SortedKeys(measured.areas[key])) do
            local value = measured.areas[key][level]
            Line(lines, L.EXPORT_KIND_AREA, zone, area, level, value.xp, value.build, value.date)
        end
    end
    for _, entry in ipairs(measured.unknown) do
        Line(lines, L.EXPORT_KIND_UNKNOWN, entry.time, entry.level, entry.amount, entry.zone,
            entry.subZone, entry.inInstance, entry.groupSize, entry.uncertain)
    end
    return table.concat(lines, "\n")
end
