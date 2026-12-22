-- Alarms: one chat line, one sound and a line on the guard display for things
-- that put the target level at risk. Logic only: the display reads the list.

local addonName, ns = ...
local L = ns.L

local Alarms = {}
ns.Alarms = Alarms

local REPEAT_SECONDS = 60 -- the same alarm is not repeated sooner

-- UNVERIFIED A18: candidates, not confirmed to automate turn-ins in Forever
local AUTO_TURN_IN_ADDONS = {
    "Leatrix_Plus",
}

local active = {} -- raised alarms, oldest first: { key, text }
local lastRaised = {} -- key -> time of the last chat line
local changeHandlers = {}

--------------------------------------------------------------------------------
-- Raising and clearing
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: SOUNDKIT.RAID_WARNING is a sound kit ID and PlaySound(id,
-- "Master") plays it. Plays nothing when the sound setting is off.
function Alarms.PlaySound()
    if not ns.XPGuard.GetSettings().sound then
        return
    end
    if type(SOUNDKIT) ~= "table" or type(SOUNDKIT.RAID_WARNING) ~= "number"
        or type(PlaySound) ~= "function" then
        return
    end
    pcall(PlaySound, SOUNDKIT.RAID_WARNING, "Master")
end

-- Calls handler() whenever the list of raised alarms changes.
function Alarms.OnChange(handler)
    table.insert(changeHandlers, handler)
end

local function NotifyChange()
    for _, handler in ipairs(changeHandlers) do
        handler()
    end
end

local function FindActive(key)
    for index, alarm in ipairs(active) do
        if alarm.key == key then
            return index
        end
    end
    return nil
end

function Alarms.IsActive(key)
    return FindActive(key) ~= nil
end

-- Raised alarms, newest first.
function Alarms.GetActive()
    local newestFirst = {}
    for i = #active, 1, -1 do
        table.insert(newestFirst, active[i])
    end
    return newestFirst
end

-- Prints the text once, plays the alarm sound and keeps the alarm on the guard
-- display until it is cleared. Within REPEAT_SECONDS of the last time, the
-- same key only updates the text.
function Alarms.Raise(key, text)
    local index = FindActive(key)
    if index then
        table.remove(active, index)
    end
    table.insert(active, { key = key, text = text })

    local now = ns.Now()
    if not lastRaised[key] or now - lastRaised[key] >= REPEAT_SECONDS then
        lastRaised[key] = now
        print(L.ALARM_CHAT:format(text))
        Alarms.PlaySound()
    end
    NotifyChange()
end

function Alarms.Clear(key)
    local index = FindActive(key)
    if index then
        table.remove(active, index)
        NotifyChange()
    end
end

function Alarms.ClearAll()
    for i = #active, 1, -1 do
        active[i] = nil
    end
    NotifyChange()
end

-- Raises a condition alarm only when it is not already showing, so a check
-- that runs often prints nothing new.
local function RaiseOnce(key, text)
    if not Alarms.IsActive(key) then
        Alarms.Raise(key, text)
    end
end

--------------------------------------------------------------------------------
-- Unplanned XP at the target level
--------------------------------------------------------------------------------

local lastEntry -- the newest log entry already checked

-- Whether a quest gain was planned: a turn-in the player previewed or
-- confirmed a moment ago.
local function IsPlannedQuest(questID)
    return ns.TurnIn.WasExpected(questID)
end

local function CheckEntry()
    local entries = ns.Log.GetEntries()
    local entry = entries[#entries]
    if not entry or entry == lastEntry then
        return
    end
    lastEntry = entry

    local target = ns.XPGuard.GetSettings().target
    local levelBefore = entry.leveledUp and entry.level - 1 or entry.level
    if not target or levelBefore ~= target then
        return
    end
    if entry.source == "quest" and entry.questID and IsPlannedQuest(entry.questID) then
        return
    end
    Alarms.Raise("unplannedXP", L.ALARM_UNPLANNED:format(entry.amount, L.LOG_SOURCES[entry.source]))
end

--------------------------------------------------------------------------------
-- Rested XP at the target level
--------------------------------------------------------------------------------

local function CheckRested()
    local guard = ns.XPGuard.GetState()
    if guard.state == "hidden" then
        return -- cannot tell: leave the alarm as it is
    end
    if guard.target and guard.level == guard.target and guard.rested > 0 then
        RaiseOnce("rested", L.ALARM_RESTED:format(guard.rested))
    else
        Alarms.Clear("rested")
    end
end

-- UNVERIFIED NEW: UPDATE_EXHAUSTION fires when the rested XP changes.
local function OnRestedChange(handler)
    pcall(ns.On, "UPDATE_EXHAUSTION", handler)
end

--------------------------------------------------------------------------------
-- Dungeon without a helper
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: IsInInstance() returns true and "party" inside a dungeon, and
-- the eighth value of GetInstanceInfo() is the instance ID packs use.
-- Returns whether the character is in a dungeon, and its instance ID or nil.
local function GetDungeon()
    local inInstance, instanceType = IsInInstance()
    if ns.IsSecret(inInstance) or ns.IsSecret(instanceType) then
        return false
    end
    if not inInstance or instanceType ~= "party" then
        return false
    end
    local instanceID = select(8, GetInstanceInfo())
    if ns.IsSecret(instanceID) or type(instanceID) ~= "number" then
        return true, nil
    end
    return true, instanceID
end

-- UNVERIFIED NEW: UnitLevel works on the unit tokens party1 to party4 and raid1
-- to raid40. Returns the readable levels of the other group members.
local function GetGroupLevels()
    local levels = {}
    local count = GetNumGroupMembers()
    local inRaid = IsInRaid()
    if ns.IsSecret(count) or type(count) ~= "number" or ns.IsSecret(inRaid) then
        return levels
    end
    local last = inRaid and count or count - 1 -- party tokens leave out the player
    for i = 1, last do
        local level = UnitLevel((inRaid and "raid" or "party") .. i)
        if not ns.IsSecret(level) and type(level) == "number" and level > 0 then
            table.insert(levels, level)
        end
    end
    return levels
end

-- The active pack's dungeon with this instance ID: its key and its table.
local function FindPackDungeon(instanceID)
    local pack = instanceID and ns.Packs and ns.Packs.GetActive and ns.Packs.GetActive()
    if not (pack and pack.dungeons) then
        return nil
    end
    for key, dungeon in pairs(pack.dungeons) do
        if dungeon.instanceID == instanceID then
            return key, dungeon
        end
    end
    return nil
end

local function CheckDungeon()
    local guard = ns.XPGuard.GetState()
    local inDungeon, instanceID = GetDungeon()
    local level, target = guard.level, guard.target
    if not (inDungeon and level and target and (level == target or level == target - 1)) then
        Alarms.Clear("dungeon")
        return
    end

    -- The character itself counts: far enough above the enemies, it gets no XP.
    local levels = GetGroupLevels()
    table.insert(levels, level)

    local key, dungeon = FindPackDungeon(instanceID)
    local covered, text = false, nil
    if dungeon and type(dungeon.enemyMaxLevel) == "number" then
        for _, memberLevel in ipairs(levels) do
            covered = covered or ns.XPGuard.HelperBlocksKillXP(memberLevel, dungeon.enemyMaxLevel)
        end
        text = L.ALARM_DUNGEON:format(key, ns.XPGuard.GetMinHelperLevel(dungeon.enemyMaxLevel))
    else
        for _, memberLevel in ipairs(levels) do
            covered = covered or memberLevel > level
        end
        text = L.ALARM_DUNGEON_UNKNOWN
    end

    if covered then
        Alarms.Clear("dungeon")
    else
        RaiseOnce("dungeon", text)
    end
end

-- UNVERIFIED NEW: GROUP_ROSTER_UPDATE fires when someone joins or leaves the
-- group.
local function OnGroupChange(handler)
    pcall(ns.On, "GROUP_ROSTER_UPDATE", handler)
end

--------------------------------------------------------------------------------
-- Auto turn-in addons
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: C_AddOns.IsAddOnLoaded(name) returns true first when that
-- addon is loaded.
local function IsAddOnLoaded(name)
    if not (C_AddOns and type(C_AddOns.IsAddOnLoaded) == "function") then
        return false
    end
    local called, loaded = pcall(C_AddOns.IsAddOnLoaded, name)
    return called and loaded == true
end

local addonsChecked = false

local function CheckAddOns()
    if addonsChecked then
        return
    end
    addonsChecked = true
    for _, name in ipairs(AUTO_TURN_IN_ADDONS) do
        if IsAddOnLoaded(name) then
            Alarms.Raise("addon:" .. name, L.ALARM_AUTO_TURN_IN:format(name))
        end
    end
end

--------------------------------------------------------------------------------
-- When to check
--------------------------------------------------------------------------------

local function CheckConditions()
    CheckRested()
    CheckDungeon()
end

ns.XPGuard.OnEnterWorld(function()
    CheckAddOns()
    CheckConditions()
end)
ns.XPGuard.OnChange(CheckConditions)
ns.On("PLAYER_LEVEL_UP", CheckConditions)
ns.On("PLAYER_XP_UPDATE", CheckRested) -- the level may lag behind on PLAYER_LEVEL_UP
OnRestedChange(CheckRested)
OnGroupChange(CheckDungeon)
ns.Log.OnEntry(CheckEntry)
