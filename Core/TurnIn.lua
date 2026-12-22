-- The turn-in guard: what a quest turn-in would do to the character, read from
-- the quest window when it opens. Logic only, no frames: UI\TurnInWarning.lua
-- shows the result and handles the Complete button.

local addonName, ns = ...

local TurnIn = {}
ns.TurnIn = TurnIn

-- How long after the quest window closes an XP gain from that quest still
-- counts as the turn-in the player saw.
local EXPECTED_SECONDS = 10

local windowHandlers = {}
local openQuestID -- quest of the reward window that is open, nil when none
local seen = {} -- questID -> { at, expected, previewXP }

--------------------------------------------------------------------------------
-- Reading the quest window
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: GetQuestID() returns the ID of the quest shown in the open
-- quest window (offer, progress and reward).
local function GetWindowQuestID()
    if type(GetQuestID) ~= "function" then
        return nil
    end
    local questID = GetQuestID()
    if ns.IsSecret(questID) or type(questID) ~= "number" or questID <= 0 then
        return nil
    end
    return questID
end

-- UNVERIFIED A03: GetRewardXP() returns the XP that completing the quest in
-- the open reward window gives the character at its current level.
local function GetWindowRewardXP()
    if type(GetRewardXP) ~= "function" then
        return nil
    end
    local xp = GetRewardXP()
    if ns.IsSecret(xp) or type(xp) ~= "number" then
        return nil
    end
    return xp
end

-- Whether a quest is on the active pack's never-turn-in list.
local function IsNeverTurnIn(questID)
    return ns.Packs.IsNeverTurnIn(questID)
end

-- The suggestion hook: the pending route step with the smallest overflow into
-- the target level, when that is less than this turn-in's. Returns
-- { step, text, overflow } or nil.
local function FindSuggestion(questID, overflow)
    for _, option in ipairs(ns.Ledger.GetDingOptions()) do
        if option.step.quest ~= questID then
            if option.overflow < overflow then
                return {
                    step = option.step,
                    text = ns.Route.GetStepText(option.step),
                    overflow = option.overflow,
                }
            end
            return nil -- sorted: every later option has more overflow
        end
    end
    return nil
end

--------------------------------------------------------------------------------
-- The decision
--------------------------------------------------------------------------------

-- Where the bar would stand after gaining xp: the level, the XP in the bar,
-- and the headroom when that level is the target. Counts at most one level-up.
local function Project(guard, xp)
    local total = guard.xp + xp
    local levelAfter, after = guard.level, total
    if total >= guard.xpMax then
        levelAfter, after = guard.level + 1, total - guard.xpMax
    end

    local headroomAfter
    if guard.target and levelAfter == guard.target then
        local maxAfter = guard.xpMax
        if levelAfter ~= guard.level then
            maxAfter = ns.XPGuard.GetLevelXP(levelAfter)
        end
        if maxAfter then
            headroomAfter = maxAfter - 1 - after
        end
    end
    return levelAfter, after, headroomAfter
end

-- What a turn-in of xp for questID would do. Returns a table:
--   decision       preview, ding, hold, block or never
--   reason         "unknown" when the XP or the bar cannot be read
--   xp             the XP of the turn-in, nil when unknown
--   levelAfter, after, headroomAfter   the bar afterwards, each nil when unknown
--   overflow       ding only: the XP that goes into the target level's bar
--   neverTurnIn    the quest is on the active pack's never-turn-in list
--   suggestion     ding only: a pending step with less overflow, or nil
function TurnIn.Evaluate(xp, questID)
    local guard = ns.XPGuard.GetState()
    local settings = ns.XPGuard.GetSettings()
    local result = { neverTurnIn = questID ~= nil and IsNeverTurnIn(questID) }

    local known = guard.state ~= "hidden" and xp ~= nil and not ns.IsSecret(xp)
    if known then
        result.xp = xp
        result.levelAfter, result.after, result.headroomAfter = Project(guard, xp)
    end

    if result.neverTurnIn then
        result.decision = "never"
    elseif not known then
        result.decision = "hold"
        result.reason = "unknown"
    elseif not guard.target or guard.level > guard.target then
        result.decision = "preview"
    elseif guard.level == guard.target then
        local after = guard.xp + xp
        if after >= guard.xpMax then
            result.decision = "block"
        elseif guard.xpMax - 1 - after < settings.hardReserve then
            result.decision = "hold"
        else
            result.decision = "preview"
        end
    elseif guard.level + 1 == guard.target and guard.xp + xp >= guard.xpMax then
        result.decision = "ding"
        result.overflow = guard.xp + xp - guard.xpMax
        result.suggestion = FindSuggestion(questID, result.overflow)
    else
        result.decision = "preview"
    end
    return result
end

--------------------------------------------------------------------------------
-- What the player saw
--------------------------------------------------------------------------------

-- Whether an XP gain from this quest is a turn-in the player previewed, or
-- confirmed with the hold button, in the last few seconds.
function TurnIn.WasExpected(questID)
    local record = seen[questID]
    return record ~= nil and record.expected and ns.Now() - record.at <= EXPECTED_SECONDS
end

-- The XP the reward window showed for this quest, the last time it was open.
function TurnIn.GetPreviewXP(questID)
    local record = seen[questID]
    return record and record.previewXP
end

-- The player held the button to confirm the open turn-in.
function TurnIn.Confirm()
    local record = openQuestID and seen[openQuestID]
    if record then
        record.expected = true
        record.at = ns.Now()
    end
end

--------------------------------------------------------------------------------
-- Quest window events
--------------------------------------------------------------------------------

-- Calls handler(kind, evaluation) when a quest window needs the warning:
--   "reward"  the reward window opened, evaluation of its turn-in
--   "offer"   an offer or progress window of a never-turn-in quest
function TurnIn.OnWindow(handler)
    table.insert(windowHandlers, handler)
end

local function Notify(kind, evaluation)
    for _, handler in ipairs(windowHandlers) do
        handler(kind, evaluation)
    end
end

ns.On("QUEST_COMPLETE", function()
    local questID = GetWindowQuestID()
    local evaluation = TurnIn.Evaluate(GetWindowRewardXP(), questID)
    evaluation.questID = questID

    openQuestID = questID
    if questID then
        seen[questID] = {
            at = ns.Now(),
            expected = evaluation.decision == "preview" or evaluation.decision == "ding",
            previewXP = evaluation.xp,
        }
    end
    Notify("reward", evaluation)
end)

-- Offer and progress windows only warn about never-turn-in quests.
local function OnOfferOrProgress()
    local questID = GetWindowQuestID()
    if questID and IsNeverTurnIn(questID) then
        Notify("offer", { decision = "never", neverTurnIn = true, questID = questID })
    end
end

ns.On("QUEST_DETAIL", OnOfferOrProgress)
ns.On("QUEST_PROGRESS", OnOfferOrProgress)

-- Kept to plain assignments, so it cannot fail before the warning's own
-- QUEST_FINISHED handler re-enables the button.
ns.On("QUEST_FINISHED", function()
    local record = openQuestID and seen[openQuestID]
    if record then
        record.at = ns.Now()
    end
    openQuestID = nil
end)
