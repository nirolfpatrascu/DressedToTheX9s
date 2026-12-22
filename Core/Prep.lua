-- Prep: profession targets, and the checklist of consumables, ammunition,
-- pet food, buffs and camp buffs from the active pack's prep block. Tells
-- the UI when a battleground queue is ready while the checklist has open rows.

local addonName, ns = ...

local Prep = {}
ns.Prep = Prep

local EMPTY = {}
local MAX_AURA_INDEX = 64 -- a safety stop for the aura walk
local MAX_QUEUE_INDEX = 8 -- a safety stop when the number of queues is unknown

local ITEM_LISTS = { "consumables", "ammo", "petFood" }
local BUFF_LISTS = { "buffs", "campBuffs" }
Prep.LISTS = { "consumables", "ammo", "petFood", "buffs", "campBuffs" }

local auras -- spell ID -> expiration time (0: none), nil until read once
local changeHandlers = {}
local queueHandlers = {}
local queueStatus = {} -- queue index -> last status

local function Notify(handlers, ...)
    for _, handler in ipairs(handlers) do
        handler(...)
    end
end

-- Calls handler() when an aura reading changes the checklist.
function Prep.OnChange(handler)
    table.insert(changeHandlers, handler)
end

-- Calls handler(openRows) once per queue pop while the checklist has open
-- rows.
function Prep.OnQueueReady(handler)
    table.insert(queueHandlers, handler)
end

--------------------------------------------------------------------------------
-- Professions
--------------------------------------------------------------------------------

-- The target for the current level: the first target level at or above it,
-- else the last one. Returns rank and level, or nil.
local function GetTarget(targets, level)
    local bestLevel, lastLevel
    for targetLevel in pairs(targets or EMPTY) do
        if targetLevel >= level and (not bestLevel or targetLevel < bestLevel) then
            bestLevel = targetLevel
        end
        if not lastLevel or targetLevel > lastLevel then
            lastLevel = targetLevel
        end
    end
    local chosen = bestLevel or lastLevel
    if not chosen then
        return nil
    end
    return targets[chosen], chosen
end

-- One row per profession: skillLine, name, rank (nil when it cannot be
-- read), target, targetLevel.
function Prep.GetProfessions()
    local pack = ns.Packs.GetActive()
    local level = UnitLevel("player")
    if ns.IsSecret(level) then
        level = 0
    end
    local rows = {}
    for _, entry in ipairs(pack and pack.prep and pack.prep.professions or EMPTY) do
        local rank, name = ns.Detect.GetSkill(entry.skillLine)
        local target, targetLevel = GetTarget(entry.targets, level)
        table.insert(rows, {
            skillLine = entry.skillLine, name = name, rank = rank,
            target = target, targetLevel = targetLevel,
        })
    end
    return rows
end

--------------------------------------------------------------------------------
-- Auras
--------------------------------------------------------------------------------

-- UNVERIFIED A12: C_UnitAuras.GetAuraDataByIndex("player", index, "HELPFUL")
-- returns a table with spellId and expirationTime (0 for none) for each
-- helpful aura, and nil after the last one. Called outside combat only.
local function ReadAuras()
    if InCombatLockdown() or not (C_UnitAuras and type(C_UnitAuras.GetAuraDataByIndex) == "function") then
        return nil
    end
    local found = {}
    for index = 1, MAX_AURA_INDEX do
        local called, aura = pcall(C_UnitAuras.GetAuraDataByIndex, "player", index, "HELPFUL")
        if not called or ns.IsSecret(aura) or type(aura) ~= "table" then
            break
        end
        local spellID, expires = aura.spellId, aura.expirationTime
        if not ns.IsSecret(spellID) and type(spellID) == "number" then
            if ns.IsSecret(expires) or type(expires) ~= "number" then
                expires = 0
            end
            found[spellID] = expires
        end
    end
    return found
end

local function UpdateAuras()
    local found = ReadAuras()
    if found then
        auras = found
        Notify(changeHandlers)
    end
end

-- Whether a buff is on, and its seconds left (nil: no end). nil when the
-- auras were never read.
local function GetBuff(spellID)
    if not auras then
        return nil
    end
    local expires = auras[spellID]
    if not expires then
        return false
    end
    if expires > 0 then
        return true, math.max(0, expires - ns.Now())
    end
    return true
end

--------------------------------------------------------------------------------
-- Checklist
--------------------------------------------------------------------------------

-- Rows of one list. Items: { list, item, have (nil: cannot tell), wanted,
-- done }. Buffs: { list, spell, active (nil: cannot tell), timeLeft, done }.
function Prep.GetList(listName)
    local pack = ns.Packs.GetActive()
    local prep = pack and pack.prep or EMPTY
    local rows = {}
    for _, entry in ipairs(prep[listName] or EMPTY) do
        if entry.item then
            local have = ns.Detect.CountItem(entry.item, false)
            local wanted = entry.count or 1
            table.insert(rows, { list = listName, item = entry.item, have = have, wanted = wanted,
                done = have ~= nil and have >= wanted })
        elseif entry.spell then
            local active, timeLeft = GetBuff(entry.spell)
            table.insert(rows, { list = listName, spell = entry.spell, active = active,
                timeLeft = timeLeft, done = active == true })
        end
    end
    return rows
end

-- Every checklist row that is not done.
function Prep.GetOpenRows()
    local open = {}
    for _, lists in ipairs({ ITEM_LISTS, BUFF_LISTS }) do
        for _, listName in ipairs(lists) do
            for _, row in ipairs(Prep.GetList(listName)) do
                if not row.done then
                    table.insert(open, row)
                end
            end
        end
    end
    return open
end

-- Whether the active pack has a prep block with anything in it.
function Prep.HasPrep()
    local pack = ns.Packs.GetActive()
    local prep = pack and pack.prep
    if not prep then
        return false
    end
    if #(prep.professions or EMPTY) > 0 then
        return true
    end
    for _, listName in ipairs(Prep.LISTS) do
        if #(prep[listName] or EMPTY) > 0 then
            return true
        end
    end
    return false
end

--------------------------------------------------------------------------------
-- Queue
--------------------------------------------------------------------------------

-- UNVERIFIED A13: GetBattlefieldStatus(index) returns "confirm" first while
-- that queue is ready to enter, and GetMaxBattlefieldID() returns the number
-- of queue slots. Returns the list of queue indexes that just became ready.
local function ReadReadyQueues()
    if type(GetBattlefieldStatus) ~= "function" then
        return {}
    end
    local count = MAX_QUEUE_INDEX
    if type(GetMaxBattlefieldID) == "function" then
        local called, value = pcall(GetMaxBattlefieldID)
        if called and not ns.IsSecret(value) and type(value) == "number" then
            count = value
        end
    end
    local ready = {}
    for index = 1, count do
        local called, status = pcall(GetBattlefieldStatus, index)
        if not called or status == nil then
            break
        end
        if ns.IsSecret(status) then
            status = nil
        end
        if status == "confirm" and queueStatus[index] ~= "confirm" then
            table.insert(ready, index)
        end
        queueStatus[index] = status
    end
    return ready
end

local function OnBattlefieldStatus()
    if #ReadReadyQueues() == 0 or not ns.Packs.GetActive() then
        return
    end
    UpdateAuras()
    local open = Prep.GetOpenRows()
    if #open > 0 then
        Notify(queueHandlers, open)
    end
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: UNIT_AURA fires with the unit whose auras changed.
local function OnAuraChange(handler)
    pcall(ns.On, "UNIT_AURA", handler)
end

OnAuraChange(function(_, unit)
    if not ns.IsSecret(unit) and unit == "player" then
        UpdateAuras()
    end
end)
ns.XPGuard.OnEnterWorld(UpdateAuras)
ns.On("PLAYER_REGEN_ENABLED", UpdateAuras)
ns.On("UPDATE_BATTLEFIELD_STATUS", OnBattlefieldStatus)
