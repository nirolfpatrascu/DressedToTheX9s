-- The turn-in warning: a small window beside the quest window with the preview
-- of a turn-in, and the interlock on the Complete button.
--
-- It fails safe: when the window cannot be built or filled, a turn-in that
-- needs a hold stays locked, the chat says why, and /x9 release followed by
-- /x9 release confirm is the way out in place of the hold button. A turn-in
-- that needs no hold is never locked.
--
-- It says "locked" only when the disabled button is one the player can see and
-- press (IsPressable). Another addon can show its own quest window instead of
-- the game's; then the chat says in red that the guard could not lock it.
--
-- In a fight the button is never disabled. A turn-in that needs a hold and
-- opens in a fight is locked when the fight ends, and the chat says so in red.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local WIDTH = 300
local HEIGHT = 168
local PADDING = Widgets.PANEL_PADDING
local LINE = 16

-- Chat lines and texts used only here.
local TEXT = {
    TITLE_NO_QUEST = "Careful: this quest cannot be recognised",
    NO_QUEST = "The game does not say which quest this is, so the guard cannot check your never-turn-in list. "
        .. "Hold the button for %d seconds to unlock Complete.",
    -- The turn-in is not locked, or the guard cannot tell whether it is
    HOLD_OPEN = "This turn-in cuts into your hard reserve.",
    HOLD_UNKNOWN_OPEN = "The game hides the XP, so the guard cannot check this turn-in.",
    NO_QUEST_OPEN = "The game does not say which quest this is, so the guard cannot check your never-turn-in list.",
    BLOCK_OPEN = "Your character would be past its target level for good.",
    CANNOT_LOCK = "x9s: THE GUARD COULD NOT LOCK THIS QUEST WINDOW. Do not complete this quest unless you are sure.",
    RELEASE_BUTTON = "Hold to give back the Complete button",
    NO_WINDOW_RELEASE = "x9s: the warning window could not be shown either. The guard has switched off the game's "
        .. "own Complete button for this turn-in. To switch it on again, type /x9 release",
    RELEASE_ASK_FIRST = "x9s: type /x9 release first, read what it says, then confirm.",
    FIGHT_STUCK = "x9s: the game's own Complete button is still switched off from the quest before. It comes back "
        .. "when the fight ends. This turn-in needs no lock.",
    RECHECK_SETTINGS = "x9s: your target, reserves or plan changed while this quest window was open, "
        .. "and the guard now holds this turn-in.",
}

local warning -- the window: nil before the first try, false when the client cannot show it
local lockedButton -- the Complete button this addon disabled, until it is enabled again
-- What the window shows, nil when closed: kind, evaluation, needsHold, locked
-- (only when that is certain, see IsLockCertain), inFight (it opened in a fight), confirmed (the player released it),
-- presented (the window or its chat lines had their turn), toldFight (the chat
-- said that it is not locked during this fight), toldWindow (the chat said that
-- this window could not be locked) and looks (how often in a row the watcher
-- found no certain lock).
local shown

local RELEASE_SECONDS = 30 -- how long /x9 release waits for its confirmation
local WATCH_SECONDS = 0.1 -- how often an open reward window is looked at
local watcher -- the ticker that does it, nil when nothing needs it
local UNCERTAIN_LOOKS = 5 -- looks without a certain lock before the chat says so
local closing = false -- QUEST_FINISHED came, but the reward window is still open
local releaseAsk -- the open question of /x9 release: { shown, at }, nil when none

local Refresh -- see "The window"
local StartWatching -- see "Watching the open window"

--------------------------------------------------------------------------------
-- The Complete button
--------------------------------------------------------------------------------

-- UNVERIFIED A08: QuestFrameCompleteQuestButton is the Complete button of the
-- reward window in both interface presets, and Disable() and Enable() on it
-- raise no "Interface action failed".
-- locked = true: disables the button and returns whether it did. Touches no
-- Blizzard frame in combat, or when the button is missing or not shown.
-- locked = false: enables the button again if this function disabled it.
local function SetCompleteButtonLocked(locked)
    if InCombatLockdown() then
        return false
    end
    if not locked then
        if lockedButton then
            lockedButton:Enable()
            lockedButton = nil
        end
        return false
    end

    local button = _G.QuestFrameCompleteQuestButton
    if type(button) ~= "table" or type(button.Disable) ~= "function"
        or type(button.Enable) ~= "function" or type(button.IsShown) ~= "function"
        or not button:IsShown() then
        return false
    end
    button:Disable()
    lockedButton = button
    return true
end

-- Whether the button this addon disabled is still disabled.
local function IsStillLocked()
    if not lockedButton then
        return false
    end
    return type(lockedButton.IsEnabled) ~= "function" or not lockedButton:IsEnabled()
end

-- Raises an error when anything it needs is missing, secret or not a number.
local function CheckPressable(button)
    local uiScale, scale = UIParent:GetEffectiveScale(), button:GetEffectiveScale()
    local x, y = button:GetCenter()
    x, y = x * scale, y * scale
    return button:IsVisible() == true and button:GetEffectiveAlpha() > 0
        and x > 0 and x < UIParent:GetWidth() * uiScale
        and y > 0 and y < UIParent:GetHeight() * uiScale
end

-- Whether the player can see and press the button: on the screen, shown with
-- all its parents and not transparent. false when that cannot be told, or when
-- the button does not say whether it is enabled.
-- UNVERIFIED NEW: IsVisible(), GetEffectiveAlpha(), GetEffectiveScale() and
-- GetCenter() are readable on the game's Complete button, also in a fight. An
-- addon that keeps the game's window in place and adds its own way to turn in
-- is not noticed.
local function IsPressable(button)
    if type(button) ~= "table" or type(button.IsEnabled) ~= "function" then
        return false
    end
    local called, pressable = pcall(CheckPressable, button)
    return called and pressable == true
end

-- Whether the turn-in is locked for certain: the button this addon disabled is
-- known to be disabled, and it is one the player can press.
local function IsLockCertain()
    return IsStillLocked() and IsPressable(lockedButton)
end

-- Says in red that the open turn-in is not locked.
local function TellNotLocked()
    if InCombatLockdown() and not IsStillLocked() and IsPressable(_G.QuestFrameCompleteQuestButton) then
        shown.toldFight = true
        print(L.TURNIN_LOUD:format(L.TURNIN_FIGHT_NOT_LOCKED))
    else
        shown.toldWindow = true
        print(L.TURNIN_LOUD:format(TEXT.CANNOT_LOCK))
    end
end

-- Makes the button match the open turn-in: locked while that needs a hold the
-- player has not given, enabled otherwise. Only outside a fight.
local function SyncLock()
    if not (shown and shown.needsHold) or shown.confirmed then
        SetCompleteButtonLocked(false)
    else
        local before = shown.locked
        if not IsStillLocked() then
            SetCompleteButtonLocked(true)
        end
        shown.locked = IsLockCertain()
        if shown.locked ~= before then
            Refresh()
        end
    end
end

-- UNVERIFIED NEW: QuestFrameCompleteQuestButton is not a protected frame
-- (IsProtected() is false), so Enable() on it works in a fight.
-- The one change this addon makes to the button in a fight: it gives back a
-- lock left from an earlier quest, so a turn-in that needs no hold does not
-- inherit it. When the client does not allow it, the chat says so and the
-- lock ends with the fight.
local function UnlockInFight()
    if not lockedButton then
        return
    end
    local button = lockedButton
    if not (type(button.IsProtected) == "function" and button:IsProtected()) then
        pcall(button.Enable, button)
        if not IsStillLocked() or type(button.IsEnabled) ~= "function" then
            lockedButton = nil
            return
        end
    end
    print(L.TURNIN_LOUD:format(IsLockCertain() and L.TURNIN_FIGHT_STUCK or TEXT.FIGHT_STUCK))
end

-- Enables the button now, or as soon as the fight is over, unless another
-- turn-in that needs the lock is open by then.
local function UnlockCompleteButton()
    if lockedButton then
        Widgets.AfterCombat("turnInButton", SyncLock)
    end
end

-- UNVERIFIED NEW: QuestFrame is the quest window in both interface presets, so
-- the warning can stand beside it. Returns it only while it is shown.
local function GetQuestWindow()
    local frame = _G.QuestFrame
    if type(frame) == "table" and type(frame.IsShown) == "function" and frame:IsShown() then
        return frame
    end
    return nil
end

--------------------------------------------------------------------------------
-- Texts
--------------------------------------------------------------------------------

local function NeedsHold(decision)
    return decision == "hold" or decision == "block" or decision == "never"
end

local function GetHoldSeconds(decision)
    local settings = ns.XPGuard.GetSettings()
    if decision == "hold" then
        return settings.holdSeconds
    end
    return settings.blockSeconds
end

-- The headline and its colour.
local function GetTitle(kind, evaluation)
    local decision = evaluation.decision
    if decision == "never" then
        return L.TURNIN_TITLE_NEVER, Style.COLORS.danger
    elseif decision == "block" then
        return L.TURNIN_TITLE_BLOCK, Style.COLORS.danger
    elseif decision == "hold" then
        if evaluation.reason == "unknown" then
            return L.TURNIN_TITLE_HOLD_UNKNOWN, Style.COLORS.caution
        elseif evaluation.reason == "noQuest" then
            return TEXT.TITLE_NO_QUEST, Style.COLORS.caution
        end
        return L.TURNIN_TITLE_HOLD, Style.COLORS.caution
    elseif decision == "ding" then
        return L.TURNIN_TITLE_DING:format(evaluation.levelAfter), Style.COLORS.caution
    end
    return L.TURNIN_TITLE_PREVIEW, Style.COLORS.title
end

-- The sentence of a hold, by its reason (none: the hard reserve).
local HOLD_SENTENCES = {
    unknown = L.TURNIN_HOLD_UNKNOWN,
    noQuest = TEXT.NO_QUEST,
}

-- The same, and the other decisions, when the turn-in is not locked.
local OPEN_HOLD_SENTENCES = {
    unknown = TEXT.HOLD_UNKNOWN_OPEN,
    noQuest = TEXT.NO_QUEST_OPEN,
}

local function GetOpenSentence(evaluation)
    local sentence = OPEN_HOLD_SENTENCES[evaluation.reason] or TEXT.HOLD_OPEN
    if evaluation.decision == "never" then
        sentence = L.TURNIN_NEVER_OFFER
    elseif evaluation.decision == "block" then
        sentence = TEXT.BLOCK_OPEN
    end
    return sentence .. " " .. L.TURNIN_NOT_LOCKED
end

-- The one sentence for the decision.
local function GetSentence(kind, evaluation, locked)
    local decision = evaluation.decision
    if kind == "reward" and NeedsHold(decision) and not locked then
        return GetOpenSentence(evaluation)
    end
    local seconds = GetHoldSeconds(decision)
    local sentence
    if decision == "never" then
        sentence = kind == "offer" and L.TURNIN_NEVER_OFFER or L.TURNIN_NEVER:format(seconds)
    elseif decision == "block" then
        sentence = L.TURNIN_BLOCK:format(seconds)
    elseif decision == "hold" then
        sentence = (HOLD_SENTENCES[evaluation.reason] or L.TURNIN_HOLD):format(seconds)
    elseif decision == "ding" then
        sentence = L.TURNIN_DING:format(evaluation.levelAfter, evaluation.overflow)
        if evaluation.suggestion then
            sentence = sentence .. " " .. L.TURNIN_DING_SUGGESTION:format(
                evaluation.suggestion.text, evaluation.suggestion.overflow)
        end
    else
        local guard = ns.XPGuard.GetState()
        if guard.state == "noTarget" then
            sentence = L.TURNIN_PREVIEW_NO_TARGET
        elseif guard.state == "pastTarget" then
            sentence = L.TURNIN_PREVIEW_PAST
        else
            sentence = L.TURNIN_PREVIEW
        end
    end
    return sentence
end

-- The bar afterwards, e.g. "level 19, 3000 / 19400".
local function GetAfterText(evaluation)
    if not evaluation.after then
        return L.TURNIN_AFTER_UNKNOWN
    end
    local guard = ns.XPGuard.GetState()
    local maxAfter
    if guard.level == evaluation.levelAfter then
        maxAfter = guard.xpMax
    else
        maxAfter = ns.XPGuard.GetLevelXP(evaluation.levelAfter)
    end
    if maxAfter then
        return L.TURNIN_AFTER:format(evaluation.levelAfter, evaluation.after, maxAfter)
    end
    return L.TURNIN_AFTER_NO_MAX:format(evaluation.levelAfter, evaluation.after)
end

-- The headroom afterwards with its state word, and the colour.
local function GetHeadroomText(evaluation)
    local target = ns.XPGuard.GetSettings().target
    local headroom = evaluation.headroomAfter
    if headroom and headroom >= 0 then
        local state = ns.XPGuard.GetHeadroomState(headroom)
        local style = Style.GUARD_STATES[state]
        return L.TURNIN_HEADROOM:format(headroom, style.word), style.color
    end
    if evaluation.levelAfter and target and evaluation.levelAfter > target
        or headroom and headroom < 0 then
        return L.TURNIN_PAST, Style.COLORS.danger
    end
    return "", Style.COLORS.body
end

local function SetColor(fontString, color)
    fontString:SetTextColor(color.r, color.g, color.b)
end

--------------------------------------------------------------------------------
-- The window
--------------------------------------------------------------------------------

local function OnConfirmed()
    ns.TurnIn.Confirm()
    if shown then
        shown.confirmed = true
    end
    UnlockCompleteButton()
    if warning then
        warning.Sentence:SetText(L.TURNIN_CONFIRMED)
        Widgets.AfterCombat("turnInHold", function()
            warning.Hold:Hide()
        end)
    end
end

local function AddLine(frame, font, offset)
    local text = frame:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, offset)
    text:SetPoint("RIGHT", frame, "RIGHT", -PADDING, 0)
    text:SetJustifyH("LEFT")
    return text
end

local function CreateWarning()
    -- The panel's title line shows the headline of each turn-in (see Fill).
    local frame = Widgets.CreatePanel("turnInWarning", nil, { title = L.TURNIN_PANEL_TITLE, lines = L.TURNIN_HELP })
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetLocked(true) -- it follows the quest window
    if frame.SetFrameStrata then
        frame:SetFrameStrata("DIALOG")
    end

    frame.XP = AddLine(frame, Style.FONTS.body, -PADDING - LINE - 4)
    frame.After = AddLine(frame, Style.FONTS.body, -PADDING - 2 * LINE - 4)
    frame.Headroom = AddLine(frame, Style.FONTS.body, -PADDING - 3 * LINE - 4)
    frame.Sentence = AddLine(frame, Style.FONTS.body, -PADDING - 4 * LINE - 10)
    frame.Sentence:SetWordWrap(true)

    frame.Hold = Widgets.CreateHoldButton(frame, 1, OnConfirmed)
    frame.Hold:SetText(L.TURNIN_HOLD_BUTTON)
    frame.Hold:SetSize(WIDTH - 2 * PADDING, 22)
    frame.Hold:SetPoint("BOTTOM", frame, "BOTTOM", 0, PADDING)
    return frame
end

-- Builds the window outside combat. Returns it, or nil.
local function EnsureWarning()
    if warning == nil and not InCombatLockdown() then
        warning = false -- one try: a failed build is not repeated
        if Widgets.IsSupported() then
            local built, result = pcall(CreateWarning)
            if built then
                warning = result
            else
                ns.ReportError(result)
            end
        end
    end
    return warning or nil
end

local function Fill()
    local evaluation = shown.evaluation
    local title, titleColor = GetTitle(shown.kind, evaluation)
    warning.Title:SetText(title)
    SetColor(warning.Title, titleColor)

    if shown.kind == "offer" then
        warning.XP:SetText("")
        warning.After:SetText("")
        warning.Headroom:SetText("")
    else
        warning.XP:SetText(evaluation.xp and L.TURNIN_XP:format(evaluation.xp) or L.TURNIN_XP_UNKNOWN)
        warning.After:SetText(GetAfterText(evaluation))
        local headroomText, headroomColor = GetHeadroomText(evaluation)
        warning.Headroom:SetText(headroomText)
        SetColor(warning.Headroom, headroomColor)
    end
    warning.Sentence:SetText(GetSentence(shown.kind, evaluation, shown.locked))
end

-- Fills the window for `shown`, puts it beside the quest window and shows it.
local function PlaceWarning()
    Fill()
    if shown.needsHold and lockedButton then -- else there is nothing to unlock
        warning.Hold:SetText(shown.locked and L.TURNIN_HOLD_BUTTON or TEXT.RELEASE_BUTTON)
        warning.Hold:SetSeconds(GetHoldSeconds(shown.evaluation.decision))
        warning.Hold:Show()
    else
        warning.Hold:Hide()
    end

    warning:ClearAllPoints()
    local questWindow = GetQuestWindow()
    if questWindow then
        warning:SetPoint("TOPLEFT", questWindow, "TOPRIGHT", 8, 0)
    else
        warning:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    warning:Show()
end

-- The lock changed while the window is up: its text and hold button follow. In
-- a fight only the texts, so a window that has to wait for the end of the
-- fight does not go on saying that something is locked.
function Refresh()
    if not (warning and warning:IsShown()) or shown.confirmed then
        return
    end
    if InCombatLockdown() then
        Fill()
    elseif shown.presented then
        PlaceWarning()
    end
end

-- What the open turn-in would do, in one line: the headline and the XP.
local function GetChatSummary()
    local evaluation = shown.evaluation
    return L.TURNIN_CHAT:format(GetTitle(shown.kind, evaluation),
        evaluation.xp and L.TURNIN_XP:format(evaluation.xp) or L.TURNIN_XP_UNKNOWN)
end

-- The window could not be shown. A locked turn-in stays locked: the chat says
-- so, why, and how to release it. The way out is also named when the button is
-- disabled but the lock is not certain. A turn-in that could not be locked had its
-- chat line when it opened, and one that needs no hold has nothing to say.
local function TellWithoutWindow()
    if shown.locked then
        print(L.TURNIN_LOUD:format(GetChatSummary()))
        print(L.TURNIN_LOUD:format(L.TURNIN_NO_WINDOW))
        print(L.TURNIN_LOUD:format(L.TURNIN_NO_WINDOW_RELEASE))
    elseif shown.needsHold and lockedButton then
        print(L.TURNIN_LOUD:format(TEXT.NO_WINDOW_RELEASE))
    elseif shown.kind == "offer" then
        print(L.TURNIN_LOUD:format(L.TURNIN_CHAT:format(GetTitle(shown.kind, shown.evaluation),
            GetSentence(shown.kind, shown.evaluation, false))))
    end
end

-- Locks what needs a lock, then shows what is in `shown`. Outside a fight.
local function Present()
    if not shown then
        return
    end
    shown.presented = true
    SyncLock()
    -- A button that is disabled but not certain is the watcher's to report.
    if shown.inFight and shown.needsHold and not lockedButton and not shown.toldWindow then
        shown.toldWindow = true
        print(L.TURNIN_LOUD:format(L.TURNIN_FIGHT_LOCK_FAILED))
    end
    if EnsureWarning() then
        local placed, message = pcall(PlaceWarning)
        if placed then
            return
        end
        ns.ReportError(message)
        pcall(warning.Hide, warning)
    end
    TellWithoutWindow()
end

-- Shows what is in `shown`, now or after the fight.
local function ShowWarning()
    Widgets.AfterCombat("turnInWarning", Present)
end

local function HideWarning()
    if warning and (warning:IsShown() or InCombatLockdown()) then
        Widgets.AfterCombat("turnInWarning", function()
            warning:Hide()
        end)
    end
end

--------------------------------------------------------------------------------
-- /x9 release: the way out of a locked turn-in without the hold button
--------------------------------------------------------------------------------

ns.TurnInWarning = {}

-- option "": says what the locked turn-in would do and asks. "confirm": unlocks
-- Complete, only for the turn-in that was asked about and only for a short
-- while after the question. Like the hold button, it never turns a quest in.
-- Returns false for any other option.
function ns.TurnInWarning.Release(option)
    if option ~= "" and option ~= "confirm" then
        return false
    end
    local asked = releaseAsk
    releaseAsk = nil
    if not (lockedButton and shown and shown.needsHold) then
        print(L.RELEASE_NOTHING)
    elseif InCombatLockdown() then
        print(L.RELEASE_IN_COMBAT)
    elseif option == "" then
        releaseAsk = { shown = shown, at = ns.Now() }
        print(L.TURNIN_LOUD:format(GetChatSummary()))
        print(L.RELEASE_ASK:format(RELEASE_SECONDS))
    elseif not asked or asked.shown ~= shown or ns.Now() - asked.at > RELEASE_SECONDS then
        print(shown.locked and L.RELEASE_ASK_FIRST or TEXT.RELEASE_ASK_FIRST)
    else
        local succeeded, message = pcall(OnConfirmed)
        if not succeeded then
            ns.ReportError(message) -- the window's part; Complete is unlocked before it
        end
        print(lockedButton and L.RELEASE_FAILED or L.RELEASE_DONE)
    end
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

-- recheck: the window was open already and the answer got stricter. Then no
-- lock is taken back, only added.
ns.TurnIn.OnWindow(function(kind, evaluation, recheck)
    local inFight = InCombatLockdown()
    if not recheck then
        closing = false
        SetCompleteButtonLocked(false) -- a lock left from an earlier window (not in a fight)
    end

    local warns = NeedsHold(evaluation.decision)
    local needsHold = kind == "reward" and warns
    local locked = false
    if needsHold then
        -- In a fight only a lock that is still there from before can hold it.
        SetCompleteButtonLocked(true)
        locked = IsLockCertain()
    elseif inFight and not recheck then
        UnlockInFight()
    end
    shown = {
        kind = kind,
        evaluation = evaluation,
        locked = locked,
        needsHold = needsHold,
        inFight = inFight,
    }

    if warns then
        ns.Alarms.PlaySound()
        if recheck then
            print(L.TURNIN_LOUD:format(recheck == "settings" and TEXT.RECHECK_SETTINGS or L.TURNIN_RECHECK))
        end
        -- Without the lock, or in combat, the chat line comes at once. A button
        -- that is disabled but not certain is left to the watcher (KeepLock).
        local open = needsHold and not locked and not (IsStillLocked() and StartWatching())
        if InCombatLockdown() or open then
            print(L.TURNIN_CHAT:format(GetTitle(kind, evaluation), GetSentence(kind, evaluation, locked)))
        end
        if open then
            TellNotLocked()
        end
    end
    if inFight then
        Refresh()
    end
    if needsHold then
        StartWatching()
    end
    ShowWarning()
end)

-- The fight is over. Present normally ran a moment ago as a waiting change
-- (Widgets.AfterCombat); if an error elsewhere kept it from running, it runs
-- now, so the lock never depends on another part of the addon.
ns.On("PLAYER_REGEN_ENABLED", function()
    if shown and not shown.presented then
        Present()
    else
        SyncLock()
    end
end)

--------------------------------------------------------------------------------
-- Watching the open window
--------------------------------------------------------------------------------

local function StopWatching()
    if watcher then
        watcher:Cancel()
        watcher = nil
    end
end

-- Whatever happened before, the button the addon disabled is enabled again.
local function CloseWarning()
    ns.TurnIn.CloseWindow()
    closing = false
    StopWatching()
    shown = nil
    if warning and InCombatLockdown() then
        warning.Sentence:SetText("") -- the window itself goes when the fight ends
    end
    UnlockCompleteButton()
    HideWarning()
end

-- The game can enable Complete again while the window is open, for example
-- when the player picks a reward. Outside a fight it is disabled again at
-- once. In a fight the chat says that it is open, and the lock comes back when
-- the fight ends.
--
-- A lock that is not certain gets a moment (UNCERTAIN_LOOKS): the quest window
-- may still be opening or closing. Then the chat says that it is not locked.
local function KeepLock()
    if not InCombatLockdown() then
        SyncLock()
    else
        local locked = IsLockCertain()
        if locked ~= shown.locked then
            shown.locked = locked
            Refresh()
        end
    end

    if shown.locked then
        shown.toldFight, shown.toldWindow, shown.looks = nil, nil, 0
        return
    end
    shown.looks = (shown.looks or 0) + 1
    local openInFight = InCombatLockdown() and not IsStillLocked()
        and IsPressable(_G.QuestFrameCompleteQuestButton)
    if openInFight and not shown.toldFight then
        TellNotLocked()
    elseif not openInFight and not shown.toldWindow and shown.looks >= UNCERTAIN_LOOKS then
        print(GetChatSummary())
        TellNotLocked()
    end
end

local function Look()
    if closing and not ns.TurnIn.IsRewardStillOpen() then
        CloseWarning()
    elseif shown and shown.needsHold and not shown.confirmed then
        KeepLock()
    elseif not closing then
        StopWatching()
    end
end

-- An error while looking ends the watch the safe way for the player: the
-- button is given back if the window was closing, else it stays as it is.
local function LookSafely()
    local succeeded, message = pcall(Look)
    if not succeeded then
        ns.ReportError(message)
        if closing then
            CloseWarning()
        end
        StopWatching()
    end
end

function StartWatching()
    if not watcher and C_Timer and C_Timer.NewTicker then
        watcher = C_Timer.NewTicker(WATCH_SECONDS, LookSafely)
    end
    return watcher ~= nil
end

-- The event can belong to the quest before the one that is open now. So the
-- lock and the warning stay while the reward window is on the screen, and go
-- as soon as it is not.
ns.On("QUEST_FINISHED", function()
    if shown and ns.TurnIn.IsRewardStillOpen() then
        closing = true
        StartWatching()
    else
        CloseWarning()
    end
end)

-- Registered here because Core\Profile.lua loads after Core\TurnIn.lua.
ns.Profile.OnChange(ns.TurnIn.OnSettingsChanged)

ns.XPGuard.OnEnterWorld(EnsureWarning)
