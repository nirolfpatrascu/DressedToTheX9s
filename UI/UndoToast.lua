-- The Undo toast: one small panel that says what the player just changed (a
-- skip, a Done press, a restore, an applied What if, the sets or the role)
-- with an Undo button, for a few seconds. Its tooltip lists the short history
-- of Core\Undo.lua. One chat line says the same, so the change is never told
-- by the panel alone.
--
-- It is not a confirmation and it never stands in for one of the guard's:
-- the turn-in warning's hold and block are not changes of the plan and never
-- bring it up. It sits in the MEDIUM strata, under the turn-in warning, and
-- does not open while that warning shows. In a fight nothing is shown or
-- hidden: the chat line comes at once, the panel stays as it is until the
-- fight ends.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, TIMING = Style.SIZES, Style.SPACE, Style.TIMING

local WIDTH = SIZES.undoWidth
local PADDING = Widgets.PANEL_PADDING
local TEXT_WIDTH = WIDTH - 2 * PADDING

local panel -- nil before the first try, false when it could not be built
local stayTicker
local wanted = false -- whether the panel should show; applied outside combat

local function StopTicker()
    if stayTicker then
        stayTicker:Cancel()
        stayTicker = nil
    end
end

local function CreateToast()
    local frame = Widgets.CreatePanel("undo", nil, { title = L.UNDO_TITLE, lines = L.UNDO_HELP })
    frame:SetWidth(WIDTH)
    frame:SetDefaultPoint("TOP", UIParent, "TOP", 0, SIZES.undoDefaultY)
    if frame.SetFrameStrata then
        frame:SetFrameStrata("MEDIUM") -- under the turn-in warning's DIALOG strata
    end

    frame.Text = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    frame.Text:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -SPACE.xs)
    frame.Text:SetJustifyH("LEFT")
    if frame.Text.SetJustifyV then
        frame.Text:SetJustifyV("TOP")
    end

    frame.Undo = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Undo:SetText(L.UNDO_BUTTON)
    frame.Undo:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, PADDING)
    frame.Undo:SetScript("OnClick", function()
        local undone, text = ns.Undo.UndoLast()
        print((undone and L.UNDO_DONE or L.UNDO_FAILED):format(text))
    end)

    frame.Close = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Close:SetText(L.UI_CLOSE)
    frame.Close:SetPoint("RIGHT", frame.Undo, "LEFT", -SPACE.xs, 0)

    -- The tooltip lists the history, newest first.
    frame.AddTooltipContent = function(_, addLine)
        local history = ns.Undo.GetHistory()
        for index = #history, 1, -1 do
            addLine(L.UNDO_LIST_LINE:format(#history - index + 1, history[index].text))
        end
    end
    return frame
end

-- Shows or hides the panel as wanted. Does nothing in a fight: the end of
-- the fight calls it again.
local function Apply()
    if InCombatLockdown() then
        return
    end
    local entry = wanted and ns.Undo.GetLast()
    local warning = _G.DressedToTheX9sTurnInWarning
    if entry and warning and warning:IsShown() then
        entry, wanted = nil, false -- never beside a turn-in warning; the chat line was printed
    end
    if not entry then
        wanted = false
        StopTicker()
        if panel then
            panel:Hide()
        end
        return
    end
    if panel == nil then
        panel = false -- one try: a failed build is not repeated
        panel = Widgets.IsSupported() and CreateToast() or false
        if panel then
            panel.Close:SetScript("OnClick", function()
                wanted = false
                Apply()
            end)
        end
    end
    if not panel then
        return
    end
    panel.Text:SetText(entry.text)
    local textHeight = Widgets.FitWrapped(panel.Text, TEXT_WIDTH, SIZES.lineHeight, SIZES.undoMaxLines)
    local _, undoHeight = Widgets.FitButton(panel.Undo, { L.UNDO_BUTTON }, TEXT_WIDTH / 2)
    Widgets.FitButton(panel.Close, { L.UI_CLOSE }, TEXT_WIDTH / 2)
    panel:SetHeight(2 * PADDING + Widgets.PANEL_TITLE_HEIGHT + textHeight + undoHeight + 2 * SPACE.xs)
    panel:Show()
end

-- A new entry: one chat line, and the panel for a while. An undo or a new
-- pack: the panel follows the history.
ns.Undo.OnChange(function(entry)
    if not entry then
        wanted = false -- the change is taken back, or the history ended
        Apply()
        return
    end
    print(L.UNDO_CHAT:format(entry.text))
    wanted = true
    StopTicker()
    if C_Timer and C_Timer.NewTicker then
        -- Without a timer the panel stays until Undo or Close is clicked.
        stayTicker = C_Timer.NewTicker(TIMING.undoStay, function()
            stayTicker = nil
            wanted = false
            Apply()
        end, 1)
    end
    Apply()
end)

ns.On("PLAYER_REGEN_ENABLED", Apply)
