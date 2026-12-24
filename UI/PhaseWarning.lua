-- The warning at the strict level (Core\Phase.lua): one panel on screen, one
-- chat line and the alert sound, until the player presses "Understood".
-- Never in a fight: all three wait for its end. The panel sits in the HIGH
-- strata, under the turn-in warning's DIALOG, so it never covers a turn-in
-- warning; the guard display, the tracker and the alarms are untouched.
-- The warning line keeps the caution colour in every theme, with the word
-- "Warning" in front.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE = Style.SIZES, Style.SPACE

local WIDTH = SIZES.phaseWarningWidth
local PADDING = Widgets.PANEL_PADDING
local TEXT_WIDTH = WIDTH - 2 * PADDING
local LINE_HEIGHT = SIZES.lineHeight

local panel -- nil before the first try, false when it could not be built
local announced -- the strict level whose chat line and sound came this session

local function CreateWarning()
    local frame = Widgets.CreatePanel("phaseWarning", nil,
        { title = L.PHASE_WARNING_PANEL, lines = L.PHASE_WARNING_HELP })
    frame:SetWidth(WIDTH)
    frame:SetDefaultPoint("CENTER", UIParent, "CENTER", 0, SIZES.phaseWarningDefaultY)
    if frame.SetFrameStrata then
        frame:SetFrameStrata("HIGH") -- under the turn-in warning's DIALOG strata
    end

    frame.Warning = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    frame.Warning:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -SPACE.xs)
    frame.Warning:SetJustifyH("LEFT")
    local caution = Style.COLORS.caution -- a status colour: never themed
    frame.Warning:SetTextColor(caution.r, caution.g, caution.b)

    frame.Text = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    frame.Text:SetPoint("TOPLEFT", frame.Warning, "BOTTOMLEFT", 0, -SPACE.xs)
    frame.Text:SetJustifyH("LEFT")
    if frame.Text.SetJustifyV then
        frame.Text:SetJustifyV("TOP")
    end

    frame.OK = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.OK:SetText(L.PHASE_WARNING_OK)
    frame.OK:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, PADDING)
    frame.OK:SetScript("OnClick", function()
        ns.Phase.Acknowledge()
    end)
    return frame
end

-- Fills and sizes the panel. Outside combat only.
local function Fill(strictLevel)
    panel.Warning:SetText(L.PHASE_WARNING_TITLE:format(strictLevel))
    local warningHeight = Widgets.FitWrapped(panel.Warning, TEXT_WIDTH, LINE_HEIGHT, SIZES.phaseWarningMaxLines)
    panel.Text:SetText(L.PHASE_WARNING_TEXT)
    local textHeight = Widgets.FitWrapped(panel.Text, TEXT_WIDTH, SIZES.smallLineHeight, SIZES.phaseWarningMaxLines)
    local _, buttonHeight = Widgets.FitButton(panel.OK, { L.PHASE_WARNING_OK }, TEXT_WIDTH)
    panel:SetHeight(2 * PADDING + Widgets.PANEL_TITLE_HEIGHT + warningHeight + textHeight + buttonHeight
        + 3 * SPACE.xs)
end

-- Shows the warning while it waits, hides it once acknowledged. Does nothing
-- in a fight: the end of the fight calls it again.
local function Update()
    if InCombatLockdown() then
        return
    end
    local strictLevel = ns.Phase.GetPendingWarning()
    if strictLevel then
        if announced ~= strictLevel then
            announced = strictLevel
            print(L.PHASE_WARNING_CHAT)
            ns.Toast.PlayAlertSound()
        end
        if panel == nil then
            panel = false -- one try: a failed build is not repeated
            panel = Widgets.IsSupported() and CreateWarning() or false
        end
        if panel then
            Fill(strictLevel)
            panel:Show()
        end
    elseif panel then
        panel:Hide()
    end
end

ns.Phase.OnChange(Update)
ns.On("PLAYER_REGEN_ENABLED", Update)
ns.XPGuard.OnEnterWorld(Update)
ns.Profile.OnChange(function(key)
    if key == "packID" then
        Update()
    end
end)
