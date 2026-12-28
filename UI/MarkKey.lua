-- The marker key: with a mob or a person of the current step targeted, a key
-- press puts the diamond on it. The key is in the game's key bindings list
-- under "Dressed to the x9s" (Bindings.xml).
--
-- The game does not let addon code set a marker (MEASURED in game, build
-- 71619: blocked), so nothing here ever tries. The key presses one of the
-- game's own secure buttons, whose action "raidtarget" with "set-unmarked"
-- marks a target that has no marker yet (MEASURED on the same build: the
-- diamond appears, nothing is blocked).
--
-- The button has no action, except during one press: PreClick gives it the
-- action when the target matches, PostClick takes it away. In a fight an addon
-- may not change the button, so it still has none and the key does nothing.
--
-- The match is by name, as the pack or the quest's own objective writes it.
-- When the pack also has the NPC's ID, the ID in the target's GUID must be the
-- same. UnitCreatureID is not used: for Foreman Thazz'ril it said 3098 and the
-- GUID 11378 (MEASURED, build 71619).
--
-- Setting per character in ns.charDB.markTargets, on by default (nil).

local _, ns = ...
local L = ns.L

local MarkKey = {}
ns.MarkKey = MarkKey

local BUTTON_NAME = "DressedToTheX9sMarkTarget"
local ACTION = "raidtarget"
local DIAMOND = 3
local UNIT = "target"
local GUID_ID_PART = 6 -- Creature-0-<server>-<instance>-<zone>-<NPC ID>-<spawn>

_G["BINDING_NAME_CLICK " .. BUTTON_NAME .. ":LeftButton"] = L.MARK_KEY_BINDING

local button -- nil until it could be built
local handlers = {}

--------------------------------------------------------------------------------
-- Setting
--------------------------------------------------------------------------------

function MarkKey.IsOn()
    return ns.charDB == nil or ns.charDB.markTargets ~= false
end

-- Calls handler() after the switch changed.
function MarkKey.OnChange(handler)
    table.insert(handlers, handler)
end

function MarkKey.Set(on)
    ns.charDB.markTargets = on and true or false
    print(on and L.MARK_KEY_ON or L.MARK_KEY_OFF)
    for _, handler in ipairs(handlers) do
        local succeeded, message = pcall(handler)
        if not succeeded then
            ns.ReportError(message)
        end
    end
end

--------------------------------------------------------------------------------
-- The match
--------------------------------------------------------------------------------

-- What a client function returns first, or nil: missing, failed or secret.
local function Read(func, ...)
    if type(func) ~= "function" then
        return nil
    end
    local called, value = pcall(func, ...)
    if not called or ns.IsSecret(value) then
        return nil
    end
    return value
end

-- The kind of unit and the NPC ID a GUID names; nil for what it does not say.
local function ReadGUID(guid)
    if type(guid) ~= "string" then
        return nil
    end
    local parts = {}
    for part in guid:gmatch("[^-]+") do
        table.insert(parts, part)
    end
    return parts[1], tonumber(parts[GUID_ID_PART])
end

-- UNVERIFIED NEW: C_QuestLog.GetQuestObjectives(questID) returns tables with
-- text ("Vile Familiar slain: 0/8", or the count first) and finished. Without
-- it only the names in the pack count.
local function IsOpenObjective(questID, name)
    local objectives = Read(C_QuestLog and C_QuestLog.GetQuestObjectives, questID)
    for _, objective in ipairs(type(objectives) == "table" and objectives or {}) do
        local text = type(objective) == "table" and objective.text
        if not ns.IsSecret(text) and type(text) == "string"
            and not ns.IsSecret(objective.finished) and not objective.finished then
            local what = text:gsub("^%s*%d+/%d+%s+", ""):gsub("%s*:%s*%d+/%d+%s*$", "")
            if what == name or what == name .. L.MARK_KEY_SLAIN then
                return true
            end
        end
    end
    return false
end

-- Whether a unit belongs to what the step asks for now: who gives the quest,
-- its objective while it is open, who takes it, the trainer or the vendor.
-- npcID: from the unit's GUID, nil when it could not be read.
function MarkKey.Matches(target, name, npcID)
    local step = target.step
    for _, spot in ipairs(type(step.location) == "table" and step.location or {}) do
        if spot.point == target.point and spot.npc == name
            and (spot.npcID == nil or npcID == nil or spot.npcID == npcID) then
            return true
        end
    end
    return step.type == "quest" and target.point == "objective" and IsOpenObjective(step.quest, name)
end

-- Returns true when the press may mark the target, or false and why not.
local function Decide()
    if InCombatLockdown() then
        return false, L.MARK_KEY_FIGHT
    elseif not MarkKey.IsOn() then
        return false, L.MARK_KEY_IS_OFF
    elseif Read(UnitExists, UNIT) == false then
        return false, L.MARK_KEY_NO_TARGET
    end
    local name = Read(UnitName, UNIT)
    if type(name) ~= "string" then
        return false, L.MARK_KEY_UNREADABLE
    end
    local kind, npcID = ReadGUID(Read(UnitGUID, UNIT))
    local target = ns.Packs.GetActive() and not ns.Route.GetFreeGoal() and ns.Locate.GetMarks().current
    if not target then
        return false, L.MARK_KEY_NO_STEP
    end
    local isNPC = kind == nil or kind == "Creature" or kind == "Vehicle"
    if not isNPC or not MarkKey.Matches(target, name, npcID) then
        return false, L.MARK_KEY_NO_MATCH:format(name, (ns.Route.GetStepDetail(target.step)))
    end
    -- The secure button checks this itself; here it only explains the press.
    if Read(GetRaidTargetIndex, UNIT) ~= nil then
        return false, L.MARK_KEY_MARKED:format(name)
    end
    return true
end

--------------------------------------------------------------------------------
-- The secure button
--------------------------------------------------------------------------------

local function PreClick(self, _, down)
    if not down then
        return
    end
    local succeeded, allowed, reason = pcall(Decide)
    if not succeeded then
        ns.ReportError(allowed)
    elseif allowed then
        self:SetAttribute("type", ACTION)
    else
        print(reason)
    end
end

local function PostClick(self)
    if not InCombatLockdown() then
        self:SetAttribute("type", nil)
    end
end

-- UNVERIFIED NEW: PreClick and PostClick run around the press, and the button
-- takes an action set in PreClick. "useOnKeyDown" makes the press count, not
-- the release, whatever the game's own setting.
local function Build()
    if button or InCombatLockdown() then
        return
    end
    local built, result = pcall(function()
        local new = _G[BUTTON_NAME] or CreateFrame("Button", BUTTON_NAME, nil, "SecureActionButtonTemplate")
        new:RegisterForClicks("AnyDown", "AnyUp")
        new:SetAttribute("useOnKeyDown", true)
        new:SetAttribute("marker", DIAMOND)
        new:SetAttribute("action", "set-unmarked")
        new:SetScript("PreClick", PreClick)
        new:SetScript("PostClick", PostClick)
        return new
    end)
    if built then
        button = result
    else
        ns.ReportError(result)
    end
end

Build()
ns.On("PLAYER_REGEN_ENABLED", Build) -- after a reload in a fight
