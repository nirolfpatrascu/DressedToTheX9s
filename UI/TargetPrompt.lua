-- The target question: a character no pack serves has no pack to bring a
-- target level, and without one the turn-in warning only previews. One small
-- panel asks for it at login (Core\Profile.lua decides when), until the
-- player answers: a level, or no target. Never in a fight: it waits for its
-- end. Like the strict level's warning it sits in the HIGH strata, under the
-- turn-in warning's DIALOG, so it never covers a turn-in warning.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE = Style.SIZES, Style.SPACE

local WIDTH = SIZES.targetPromptWidth
local PADDING = Widgets.PANEL_PADDING
local TEXT_WIDTH = WIDTH - 2 * PADDING

local panel -- nil before the first try, false when it could not be built

local function SetTarget()
    local level = panel.suggested
    if panel.Field then
        panel.Field:Commit()
        level = panel.Field:GetValue()
    end
    -- Accepting closes the question through XPGuard.OnChange.
    local accepted, reason = ns.XPGuard.SetTarget(level)
    print(accepted and L.TARGET_SET:format(level) or reason)
end

local function CreatePrompt()
    local frame = Widgets.CreatePanel("targetPrompt", nil,
        { title = L.TARGET_PROMPT_PANEL, lines = L.TARGET_PROMPT_HELP })
    frame:SetWidth(WIDTH)
    frame:SetDefaultPoint("CENTER", UIParent, "CENTER", 0, SIZES.targetPromptDefaultY)
    if frame.SetFrameStrata then
        frame:SetFrameStrata("HIGH") -- under the turn-in warning's DIALOG strata
    end

    frame.Text = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    frame.Text:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -SPACE.xs)
    frame.Text:SetJustifyH("LEFT")
    if frame.Text.SetJustifyV then
        frame.Text:SetJustifyV("TOP")
    end

    -- Without edit boxes the button sets the suggested level.
    if Widgets.IsSupported("edit") then
        frame.Field = Widgets.CreateNumberField(frame, 1, nil, 1, function() end)
        frame.Field:SetPoint("TOPLEFT", frame.Text, "BOTTOMLEFT", 0, -SPACE.xs)
    end

    frame.OK = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.OK:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, PADDING)
    frame.OK:SetScript("OnClick", SetTarget)

    frame.None = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.None:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", PADDING, PADDING)
    frame.None:SetText(L.TARGET_PROMPT_NONE)
    frame.None:SetScript("OnClick", function()
        ns.Profile.CloseTargetQuestion()
        print(L.TARGET_PROMPT_DECLINED)
    end)
    return frame
end

-- Fills and sizes the panel. Outside combat only.
local function Fill()
    panel.suggested = ns.Profile.GetSuggestedTarget()
    panel.Text:SetText(L.TARGET_PROMPT_TEXT)
    local height = Widgets.FitWrapped(panel.Text, TEXT_WIDTH, SIZES.smallLineHeight, SIZES.targetPromptMaxLines)
    local okText = L.TARGET_PROMPT_OK
    if panel.Field then
        panel.Field:SetValue(panel.suggested)
        height = height + SIZES.buttonHeight + SPACE.xs
    else
        okText = L.TARGET_PROMPT_OK_LEVEL:format(panel.suggested)
    end
    panel.OK:SetText(okText)
    local half = (TEXT_WIDTH - SPACE.xs) / 2
    local _, okHeight = Widgets.FitButton(panel.OK, { okText }, half)
    local _, noneHeight = Widgets.FitButton(panel.None, { L.TARGET_PROMPT_NONE }, half)
    panel:SetHeight(2 * PADDING + Widgets.PANEL_TITLE_HEIGHT + height + math.max(okHeight, noneHeight)
        + 3 * SPACE.xs)
end

-- Shows the question while it is open, hides it once answered. Does nothing
-- in a fight: the end of the fight calls it again. A panel already on screen
-- is not filled again, so a level being chosen stays.
local function Update()
    if InCombatLockdown() then
        return
    end
    if ns.Profile.IsTargetQuestionOpen() then
        if panel == nil then
            panel = false -- one try: a failed build is not repeated
            panel = Widgets.IsSupported() and CreatePrompt() or false
        end
        if panel and not panel:IsShown() then
            Fill()
            panel:Show()
        end
    elseif panel then
        panel:Hide()
    end
end

ns.XPGuard.OnEnterWorld(Update)
ns.On("PLAYER_REGEN_ENABLED", Update)
ns.XPGuard.OnChange(Update)
ns.Profile.OnChange(Update)
