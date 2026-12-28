-- The compact strip: one slim panel in place of the guard display and the
-- tracker while compact mode is on (/x9 compact). Level and target, the XP
-- bar, the guard's second line, the current step (one line, cut), and the
-- alarm line under them while an alarm is active. The texts are the guard
-- display's own (ns.GuardDisplay). No Skip or Done. It uses the guard
-- display's scale and lock, and is hidden when the guard display is switched
-- off.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local XPGuard = ns.XPGuard
local SIZES, SPACE = Style.SIZES, Style.SPACE

local PADDING = Widgets.PANEL_PADDING
local HEIGHT = SIZES.compactHeight
local ALARM_HEIGHT = SIZES.lineHeight
local GAP = SPACE.s

local panel -- nil before the first try, false when it could not be built

local function GetLevelText(guard)
    if guard.level == nil or ns.IsSecret(guard.level) then
        return ""
    elseif guard.target then
        return L.COMPACT_LEVEL_TARGET:format(guard.level, guard.target)
    end
    return L.COMPACT_LEVEL:format(guard.level)
end

-- The colour of the middle text: the state's own colour, red past the target.
local function GetMiddleColor(guard)
    if guard.state == "pastTarget" then
        return Style.COLORS.danger
    end
    local style = Style.GUARD_STATES[guard.state]
    return style and style.color or Style.COLORS.body
end

local function GetStepText()
    if not ns.Packs.GetActive() then
        return ""
    end
    local step = ns.Route.GetCurrent()
    if step then
        return (ns.Route.GetStepText(step))
    end
    local strictLevel = ns.Route.GetFreeGoal() -- levelling freely: the goal
    return strictLevel and L.FREE_GOAL:format(strictLevel) or ""
end

local function CreateStrip()
    local frame = Widgets.CreatePanel("compact", nil, { title = L.COMPACT_TITLE, lines = L.COMPACT_HELP })
    frame:SetSize(SIZES.compactWidth, HEIGHT)
    frame:SetDefaultPoint("TOP", UIParent, "TOP", 0, SIZES.guardDefaultY)

    -- The panel's title line is the left part: level and target.
    frame.Title:ClearAllPoints()
    frame.Title:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -(HEIGHT - SIZES.panelTitleHeight) / 2)
    frame.Title:SetWidth(SIZES.compactLevelWidth)

    frame.Bar = Widgets.CreateBar(frame)
    frame.Bar:SetSize(SIZES.compactBarWidth, SIZES.barHeight)
    frame.Bar:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING + SIZES.compactLevelWidth + GAP,
        -(HEIGHT - SIZES.barHeight) / 2)

    frame.Middle = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    frame.Middle:SetPoint("LEFT", frame.Bar, "RIGHT", GAP, 0)
    frame.Middle:SetWidth(SIZES.compactMiddleWidth)
    frame.Middle:SetJustifyH("LEFT")
    frame.Middle:SetWordWrap(false)

    -- The switch for all step marks and the settings button at the right end;
    -- the step ends before them.
    frame.Step = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    frame.Step:SetPoint("LEFT", frame.Middle, "RIGHT", GAP, 0)
    if ns.Marks then
        frame.MarkSwitch = ns.Marks.CreateSwitch(frame)
        frame.MarkSwitch:SetPoint("RIGHT", frame, "TOPRIGHT", -PADDING, -HEIGHT / 2)
        frame.Step:SetPoint("RIGHT", frame.MarkSwitch, "LEFT", -GAP, 0)
    else
        frame.Step:SetPoint("RIGHT", frame.SettingsButton, "LEFT", -GAP, 0)
    end
    frame.Step:SetJustifyH("LEFT")
    frame.Step:SetWordWrap(false)

    frame.Alarm = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    frame.Alarm:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, -HEIGHT)
    frame.Alarm:SetPoint("RIGHT", frame, "RIGHT", -PADDING, 0)
    frame.Alarm:SetJustifyH("LEFT")
    frame.Alarm:SetWordWrap(false)
    local danger = Style.COLORS.danger
    frame.Alarm:SetTextColor(danger.r, danger.g, danger.b)

    -- The strip has no room for a legend: the tooltip names each mark.
    frame.AddTooltipLines = function(_, addLine)
        ns.GuardDisplay.AddMarkLines(addLine, frame.Bar.marks)
    end
    return frame
end

-- Text and bar only, so this is fine in combat. The height follows the alarm
-- line outside combat.
local function Update()
    if not panel then
        return
    end
    local guard = XPGuard.GetState()
    local _, second = ns.GuardDisplay.GetLines(guard)
    local isPast = guard.state == "pastTarget"

    panel.Title:SetText(GetLevelText(guard))
    if guard.state == "hidden" then
        panel.Bar:SetValue(0, 1)
    else
        panel.Bar:SetValue(guard.xp, guard.xpMax)
    end
    panel.Bar:SetState(isPast and "hardReserve" or guard.state)
    panel.Bar.Text:SetText("") -- the state word is in the middle text
    panel.Bar:SetMarks(ns.GuardDisplay.GetMarks(guard))

    -- While a preview shows, its words replace the middle text.
    local ghostText, ghostColor, ghostXP, ghostState = ns.GuardDisplay.GetGhostView(guard, ns.Ghost.Get())
    local color = ghostColor or GetMiddleColor(guard)
    panel.Middle:SetText(ghostText or second)
    panel.Middle:SetTextColor(color.r, color.g, color.b)
    panel.Bar:SetGhost(ghostXP, ghostState)
    ns.GuardDisplay.ApplyBorder(panel, guard)
    panel.Step:SetText(GetStepText())

    local alarm = ns.GuardDisplay.GetAlarmText()
    panel.Alarm:SetText(alarm)
    if not InCombatLockdown() then
        panel:SetSize(SIZES.compactWidth, HEIGHT + (alarm ~= "" and ALARM_HEIGHT or 0))
    end
end

-- Shows the strip while compact mode is on and the guard display is wanted.
-- Does nothing in combat: the end of the fight calls it again.
local function ApplySettings()
    if InCombatLockdown() then
        return
    end
    local settings = XPGuard.GetSettings()
    local shown = settings.shown and Widgets.IsCompact()
    if shown and panel == nil then
        panel = false -- one try: a failed build is not repeated on every update
        panel = Widgets.IsSupported() and CreateStrip() or false
    end
    if not panel then
        return
    end
    panel:SetLocked(settings.locked)
    panel:SetScale(Widgets.GetPanelScale("guard"))
    Update()
    if shown then
        panel:Show()
    else
        panel:Hide()
    end
end

XPGuard.OnEnterWorld(ApplySettings)
ns.On("PLAYER_REGEN_ENABLED", ApplySettings)
Widgets.OnCompactChange(ApplySettings)
Widgets.OnPanelScaleChange(function(name)
    if name == "guard" then
        ApplySettings()
    end
end)
XPGuard.OnChange(function()
    Update()
    ApplySettings()
end)
ns.On("PLAYER_XP_UPDATE", Update)
ns.On("PLAYER_LEVEL_UP", Update)
ns.Alarms.OnChange(Update)
ns.Route.OnChange(Update)
ns.Packs.OnNameLoaded(Update)
ns.Ghost.OnChange(Update)
