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

-- The turn-in of the open reward window as it was last judged: questID, xp
-- (what the window offered), decision, and the level, bar and bar size it was
-- judged with (nil while the game hides them). nil when no reward window is
-- open. See "While the reward window is open".
local openReward

local STRICTNESS = { preview = 0, ding = 1, hold = 2, block = 3, never = 4 }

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
--   reason         "unknown" when the XP or the bar cannot be read. In a quest
--                  window also "noQuest", when the quest ID cannot be read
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

-- The decision for the turn-in in the open window. Without a quest ID nobody
-- can say whether the quest is on the never-turn-in list, so it needs at least
-- a hold (reason "noQuest").
local function Judge(xp, questID)
    local evaluation = TurnIn.Evaluate(xp, questID)
    evaluation.questID = questID
    if not questID and STRICTNESS[evaluation.decision] < STRICTNESS.hold then
        evaluation.decision = "hold"
        evaluation.reason = "noQuest"
    end
    return evaluation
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

-- Calls handler(kind, evaluation, recheck) when a quest window needs the warning:
--   "reward"  the reward window opened, evaluation of its turn-in. recheck is
--             set when the window was open already and the answer got stricter:
--             "xp" after an XP or level change, "settings" after a change of
--             the guard's settings or the plan
--   "offer"   an offer or progress window of a never-turn-in quest
function TurnIn.OnWindow(handler)
    table.insert(windowHandlers, handler)
end

local function Notify(kind, evaluation, recheck)
    for _, handler in ipairs(windowHandlers) do
        handler(kind, evaluation, recheck)
    end
end

local function KeepOpenReward(questID, evaluation, guard)
    openReward = {
        questID = questID,
        xp = evaluation.xp,
        decision = evaluation.decision,
        level = guard.level,
        barXP = guard.xp,
        barMax = guard.xpMax,
    }
end

ns.On("QUEST_COMPLETE", function()
    local questID = GetWindowQuestID()
    local evaluation = Judge(GetWindowRewardXP(), questID)

    KeepOpenReward(questID, evaluation, ns.XPGuard.GetState())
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
    openReward = nil -- the window shows another page now
    local questID = GetWindowQuestID()
    if questID and IsNeverTurnIn(questID) then
        Notify("offer", { decision = "never", neverTurnIn = true, questID = questID })
    end
end

ns.On("QUEST_DETAIL", OnOfferOrProgress)
ns.On("QUEST_PROGRESS", OnOfferOrProgress)

-- Whether the reward window is still on the screen after QUEST_FINISHED: the
-- event can belong to the quest before it. The caller must look again until it
-- is false, so this is false when the client has no timer to do that with.
-- UNVERIFIED NEW: IsVisible() of QuestFrameCompleteQuestButton is true exactly
-- while the reward window is on the screen.
function TurnIn.IsRewardStillOpen()
    local button = _G.QuestFrameCompleteQuestButton
    if type(button) ~= "table" or type(button.IsVisible) ~= "function"
        or not (C_Timer and C_Timer.NewTicker) then
        return false
    end
    return button:IsVisible() == true
end

-- The reward window is gone. Plain assignments, so it cannot fail.
function TurnIn.CloseWindow()
    local record = openQuestID and seen[openQuestID]
    if record then
        record.at = ns.Now()
    end
    openQuestID = nil
    openReward = nil
end

-- While the window is still open, UI\TurnInWarning.lua looks again and calls
-- TurnIn.CloseWindow() once it is gone.
ns.On("QUEST_FINISHED", function()
    if not TurnIn.IsRewardStillOpen() then
        TurnIn.CloseWindow()
    end
end)

--------------------------------------------------------------------------------
-- While the reward window is open
--------------------------------------------------------------------------------

-- XP that arrives while the window is open (a kill, a discovery, the quest
-- turned in just before) can make a safe turn-in unsafe, and so can a new
-- target, reserve or plan. The turn-in is judged again whenever one of them
-- changes. Only a stricter answer counts: nothing here takes a hold or a block
-- back. cause is "xp" or "settings" (see TurnIn.OnWindow).
local SETTLE_SECONDS = 0.5
local settleTimer -- the one running wait, nil when none is needed

local function Recheck(cause, settled)
    if not openReward then
        return
    end
    local guard = ns.XPGuard.GetState()

    -- UNVERIFIED NEW: on PLAYER_LEVEL_UP the client can show the new level with
    -- the old bar for a moment, and PLAYER_XP_UPDATE follows. Judging that
    -- would hold a safe turn-in, so it waits for the bar, at most half a second.
    local halfUpdated = guard.level ~= openReward.level and guard.xp ~= nil
        and guard.xp == openReward.barXP and guard.xpMax == openReward.barMax
    if halfUpdated and not settled and C_Timer and C_Timer.NewTicker then
        settleTimer = settleTimer or C_Timer.NewTicker(SETTLE_SECONDS, function()
            settleTimer = nil
            Recheck(cause, true)
        end, 1)
        return
    end

    -- The reward can change with the level. Without a new value: the one before.
    local xp = GetWindowRewardXP()
    if not xp or xp == 0 then
        xp = openReward.xp
    end
    local before = openReward
    local questID = before.questID or GetWindowQuestID()
    local evaluation = Judge(xp, questID)
    KeepOpenReward(questID, evaluation, guard)
    if STRICTNESS[evaluation.decision] > STRICTNESS[before.decision] then
        Notify("reward", evaluation, cause)
    else
        openReward.decision = before.decision
    end
end

ns.On("PLAYER_XP_UPDATE", function()
    Recheck("xp")
end)
ns.On("PLAYER_LEVEL_UP", function()
    Recheck("xp")
end)

-- The guard's settings or the plan changed. Protected, so an error here does
-- not keep the change from the other parts of the addon.
function TurnIn.OnSettingsChanged()
    local succeeded, message = pcall(Recheck, "settings")
    if not succeeded then
        ns.ReportError(message)
    end
end
ns.XPGuard.OnChange(TurnIn.OnSettingsChanged) -- the plan: see UI\TurnInWarning.lua

-- This turn-in is done: its own XP must not be judged a second time.
-- UNVERIFIED NEW: QUEST_TURNED_IN comes before the PLAYER_XP_UPDATE of the
-- quest's XP. If it comes after, the warning flashes once until the window
-- closes, and nothing else happens.
ns.On("QUEST_TURNED_IN", function(_, questID)
    if openReward and not ns.IsSecret(questID) and questID ~= nil and questID == openReward.questID then
        openReward = nil
    end
end)
