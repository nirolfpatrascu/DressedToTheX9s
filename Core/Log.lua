-- The XP log. Measures every XP gain from the character's own values, then
-- finds its source from the events that came around the same time.

local addonName, ns = ...

local Log = {}
ns.Log = Log

local MAX_ENTRIES = 2000
local WAIT = 0.5 -- seconds between a gain and its classification
local HINT_WINDOW = 1 -- seconds between a gain and its hint, on either side
local HINT_LIFETIME = 3 -- seconds until an unused hint is dropped
local PRIORITY = { "quest", "discovery", "kill" }

local entryHandlers = {}

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon == addonName then
        ns.charDB.log = ns.charDB.log or {}
    end
end)

-- Every entry, newest last.
function Log.GetEntries()
    return ns.charDB.log
end

-- Calls handler(entry) whenever the log changes: entry is the new entry, or
-- nil when the log was emptied.
function Log.OnEntry(handler)
    table.insert(entryHandlers, handler)
end

local function NotifyEntry(entry)
    for _, handler in ipairs(entryHandlers) do
        handler(entry)
    end
end

function Log.Clear()
    local entries = ns.charDB.log
    for i = #entries, 1, -1 do
        entries[i] = nil
    end
    NotifyEntry(nil)
end

-- Seconds after a source event by which its gain, if any, is in the log.
function Log.GetClassifyWindow()
    return HINT_LIFETIME
end

-- Returns the value, or nil when it is secret. Secrets cannot be saved.
local function Plain(value)
    if ns.IsSecret(value) then
        return nil
    end
    return value
end

--------------------------------------------------------------------------------
-- Hints: events that say where XP came from
--------------------------------------------------------------------------------

local hints = {} -- oldest first

local function AddHint(kind, hint)
    local now = ns.Now()
    while hints[1] and now - hints[1].seen > HINT_LIFETIME do
        table.remove(hints, 1)
    end

    hint.kind = kind
    hint.seen = now
    table.insert(hints, hint)
end

-- Removes and returns the most recent hint around a moment, by priority.
local function TakeHint(moment)
    for _, kind in ipairs(PRIORITY) do
        for i = #hints, 1, -1 do
            if hints[i].kind == kind and math.abs(hints[i].seen - moment) <= HINT_WINDOW then
                return table.remove(hints, i)
            end
        end
    end
    return nil
end

-- Turns a client format string into a match pattern. Returns the pattern and
-- which of its captures is the %s, the name of the area.
local function BuildPattern(formatString)
    local text = formatString
        :gsub("%%%%", "\1")
        :gsub("%%%d*%$?s", "\2") -- %s, or %1$s in some languages
        :gsub("%%%d*%$?d", "\3")
        :gsub("%p", "%%%0")

    local areaCapture
    local captures = 0
    for mark in text:gmatch("[\2\3]") do
        captures = captures + 1
        if mark == "\2" then
            areaCapture = areaCapture or captures
        end
    end

    text = text:gsub("\2", "(.+)"):gsub("\3", "(%%d+)"):gsub("\1", "%%%%")
    return "^" .. text .. "$", areaCapture
end

local discoveryPatterns = {}
for _, formatString in ipairs({ ERR_ZONE_EXPLORED_XP or false, ERR_ZONE_EXPLORED or false }) do
    if type(formatString) == "string" then
        local pattern, areaCapture = BuildPattern(formatString)
        if areaCapture then
            table.insert(discoveryPatterns, { pattern = pattern, areaCapture = areaCapture })
        end
    end
end

-- Returns the area name when the text is a discovery message.
local function MatchDiscovery(text)
    if ns.IsSecret(text) or type(text) ~= "string" then
        return nil
    end
    for _, discovery in ipairs(discoveryPatterns) do
        local captures = { text:match(discovery.pattern) }
        if captures[1] then
            return captures[discovery.areaCapture]
        end
    end
    return nil
end

ns.On("QUEST_TURNED_IN", function(_, questID, xp)
    AddHint("quest", { questID = Plain(questID), xp = Plain(xp) })
end)

Log.MatchDiscovery = MatchDiscovery

ns.On("UI_INFO_MESSAGE", function(_, _, text)
    local area = MatchDiscovery(text)
    if area then
        AddHint("discovery", { area = area })
    end
end)

-- The text may be secret. It is kept with the hint, never read.
ns.On("CHAT_MSG_COMBAT_XP_GAIN", function(_, text)
    AddHint("kill", { text = text })
end)

--------------------------------------------------------------------------------
-- Classification
--------------------------------------------------------------------------------

local pending = {} -- gains that wait for their hints, oldest first

local function Classify(gain)
    local entry = gain.entry
    local hint = not entry.uncertain and TakeHint(gain.seen)
    if hint then
        entry.source = hint.kind
        entry.questID = hint.questID
        entry.reportedXP = hint.xp
        entry.area = hint.area
    else
        entry.source = "unknown"
    end

    local entries = ns.charDB.log
    table.insert(entries, entry)
    while #entries > MAX_ENTRIES do
        table.remove(entries, 1)
    end
    NotifyEntry(entry)
end

local timer -- the one running ticker, nil when none is needed
local OnTimer

local function StartTimer()
    if not timer then
        timer = C_Timer.NewTicker(WAIT, OnTimer, 1)
    end
end

-- Whether the wait that began at this moment is over. A little slack, because
-- the timer may fire a frame early.
local function HasWaited(since)
    return ns.Now() - since >= WAIT - 0.05
end

--------------------------------------------------------------------------------
-- Measuring gains
--------------------------------------------------------------------------------

local last -- the last known level, xp and xpMax
local wasHidden = false -- values were secret since the last known ones
local recheckSince -- when the values first looked half updated

local function GetEntryTime()
    if GetServerTime then
        return GetServerTime()
    end
    return time and time() or 0
end

-- Compares the character's values with the last known ones.
-- recheck: the values had half a second to settle, so take them as they are.
local function Check(recheck)
    local level, xp, xpMax = UnitLevel("player"), UnitXP("player"), UnitXPMax("player")
    if ns.IsSecret(level) or ns.IsSecret(xp) or ns.IsSecret(xpMax) then
        wasHidden = true
        recheckSince = nil
        return
    end
    if not last then
        last = { level = level, xp = xp, xpMax = xpMax }
        wasHidden = false
        return
    end

    local levels = level - last.level
    local amount
    if levels == 0 then
        amount = xp - last.xp
    else
        amount = last.xpMax - last.xp + xp
    end

    -- A new level with the old XP values means the client is not done updating.
    local halfUpdated = levels ~= 0 and xp == last.xp and xpMax == last.xpMax
    local uncertain = amount < 0 or levels < 0 or levels > 1 or halfUpdated
    if uncertain and not recheck then
        recheckSince = recheckSince or ns.Now()
        StartTimer()
        return
    end

    last.level, last.xp, last.xpMax = level, xp, xpMax
    local seen = recheckSince or ns.Now()
    recheckSince = nil

    -- After a hidden stretch the difference may cover several gains.
    uncertain = uncertain or wasHidden
    wasHidden = false
    if amount == 0 then
        return
    end

    table.insert(pending, {
        seen = seen,
        entry = {
            time = GetEntryTime(),
            amount = amount,
            level = level,
            xpAfter = xp,
            xpMax = xpMax,
            leveledUp = levels > 0,
            zone = Plain(GetZoneText()),
            subZone = Plain(GetSubZoneText()),
            inInstance = Plain(IsInInstance()) == true,
            groupSize = Plain(GetNumGroupMembers()),
            uncertain = uncertain,
        },
    })
    StartTimer()
end

OnTimer = function()
    timer = nil
    if recheckSince and HasWaited(recheckSince) then
        Check(true)
    end
    while pending[1] and HasWaited(pending[1].seen) do
        Classify(table.remove(pending, 1))
    end
    if pending[1] or recheckSince then
        StartTimer()
    end
end

-- The arguments of these events are not verified, so they are not used.
local function OnValuesChanged()
    Check(false)
end

ns.On("PLAYER_XP_UPDATE", OnValuesChanged)
ns.On("PLAYER_LEVEL_UP", OnValuesChanged)
ns.XPGuard.OnEnterWorld(OnValuesChanged)
