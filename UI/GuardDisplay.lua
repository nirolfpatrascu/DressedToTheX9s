-- The addon's one box. At the top the guard display: level, XP and headroom,
-- always visible, and the newest alarm under them. Below it two sections,
-- each switched by its toggle in the title line (Core\Box.lua): the next step
-- (UI\Tracker.lua) and where to go (UI\Marks.lua). The box is as high as what
-- it shows; its top edge stays in place. Hidden while compact mode is on: the
-- strip (UI\CompactStrip.lua) shows the guard's texts through ns.GuardDisplay.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local XPGuard = ns.XPGuard

local WIDTH = Style.SIZES.guardWidth
local PADDING = Widgets.PANEL_PADDING
local GAP = Style.SPACE.xs
local TITLE_SPACE = Widgets.PANEL_TITLE_HEIGHT + GAP -- the panel's title and a gap under it
local BAR_HEIGHT = Style.SIZES.barHeight
local LINE_HEIGHT = Style.SIZES.smallLineHeight

ns.GuardDisplay = {}

local panel -- nil before the first try, false when it could not be built

local function SetTextColor(text, color)
    text:SetTextColor(color.r, color.g, color.b)
end

-- Returns the text of both lines for a guard state. Shared with the strip.
local function GetLines(guard)
    if guard.state == "hidden" then
        return guard.level and L.GUARD_LEVEL:format(guard.level) or "", L.GUARD_XP_HIDDEN
    end

    local first = L.GUARD_LEVEL_XP:format(guard.level, guard.xp, guard.xpMax)
    if guard.state == "noTarget" then
        return first, L.GUARD_NO_TARGET
    elseif guard.state == "belowTarget" then
        local withTarget = L.GUARD_LEVEL_XP_TARGET:format(guard.level, guard.target, guard.xp, guard.xpMax)
        local toTarget = XPGuard.GetXPToTarget(guard)
        if toTarget then
            return withTarget, L.GUARD_XP_LEFT_TOTAL:format(guard.xpLeft, toTarget, guard.target)
        end
        return withTarget, L.GUARD_XP_LEFT:format(guard.xpLeft)
    elseif guard.state == "pastTarget" then
        return first, L.GUARD_PAST_TARGET
    end
    return first, L.GUARD_HEADROOM:format(guard.headroom, Style.GUARD_STATES[guard.state].word)
end

-- The newest raised alarm, with the number of others ("" without one).
-- Shared with the strip.
local function GetAlarmText()
    local alarms = ns.Alarms.GetActive()
    if #alarms == 0 then
        return ""
    elseif #alarms == 1 then
        return alarms[1].text
    end
    return L.GUARD_ALARM_MORE:format(alarms[1].text, #alarms - 1)
end

-- The reserve marks at the target level, where the reserves begin: at
-- xpMax - 1 - reserve, the arithmetic of the headroom. None below or past the
-- target level, none while the XP is hidden, none left of zero.
local function GetMarks(guard)
    if not Style.GUARD_STATES[guard.state] then
        return {}
    end
    local settings = XPGuard.GetSettings()
    local marks = {}
    local function Add(reserve, word, state)
        local at = guard.xpMax - 1 - reserve
        if at >= 0 then
            table.insert(marks, { at = at, word = word, state = state, reserve = reserve })
        end
    end
    Add(settings.targetReserve, L.MARK_TARGET, "targetReserve")
    Add(settings.hardReserve, L.MARK_HARD, "hardReserve")
    return marks
end

-- "| target reserve 6000  | hard reserve 2000", or "" without marks.
local function GetLegendText(marks)
    local parts = {}
    for _, mark in ipairs(marks) do
        table.insert(parts, L.LEGEND_MARK:format(mark.word, mark.reserve))
    end
    return table.concat(parts, L.LEGEND_SEPARATOR)
end

-- The words of the showing preview, their colour, and the bar's segment (its
-- XP, nil for none, and the state it would lead to). nil when nothing is
-- previewed. Never does math on an unknown or hidden value.
local function GetGhostView(guard, preview)
    if not preview then
        return nil
    elseif guard.state == "hidden" then
        return L.GHOST_HIDDEN, Style.COLORS.body
    end
    local xp = preview.xp
    if xp == nil then
        local word = (Style.STATUSES[preview.status] or Style.STATUSES.unknown).word
        return L.GHOST_UNKNOWN:format(word), Style.COLORS.body
    end
    if guard.headroom then -- at the target level
        local after = guard.headroom - xp
        if after < 0 then
            return L.GHOST_PAST:format(xp), Style.COLORS.danger, xp, "pastTarget"
        end
        local state = XPGuard.GetHeadroomState(after)
        return L.GHOST_AT_TARGET:format(xp, after, Style.GUARD_STATES[state].word), Style.COLORS.body, xp, state
    end
    if guard.xp + xp >= guard.xpMax then
        return L.GHOST_REACHES:format(xp, guard.level + 1), Style.COLORS.body, xp, nil
    end
    return L.GHOST_PLUS:format(xp), Style.COLORS.body, xp, nil
end

-- The border of a panel for a guard state: amber in the target reserve, red
-- with a slow pulse in the hard reserve, red without pulse past the target,
-- the theme's border otherwise. The pulse follows the animation rules (never
-- in combat, never with animations off): the border is then solid red.
local function ApplyBorder(frame, guard)
    frame:SetBorderState(guard.state)
    if guard.state == "hardReserve" then
        frame.x9Pulse = frame.x9Pulse
            or Widgets.Pulse(frame.Border, Style.ALPHA.pulseLow, Style.TIMING.pulsePeriod)
    elseif frame.x9Pulse then
        frame.x9Pulse:Stop()
        frame.x9Pulse = nil
    end
end

-- The tooltip lines that name each mark with its XP.
local function AddMarkLines(addLine, marks)
    for _, mark in ipairs(marks) do
        addLine(L.TIP_MARK:format(mark.word, mark.at))
    end
end

ns.GuardDisplay.GetLines = GetLines
ns.GuardDisplay.GetAlarmText = GetAlarmText
ns.GuardDisplay.GetMarks = GetMarks
ns.GuardDisplay.GetGhostView = GetGhostView
ns.GuardDisplay.ApplyBorder = ApplyBorder
ns.GuardDisplay.AddMarkLines = AddMarkLines

-- Puts the shown sections under the guard's lines, which end at height, and
-- returns the box's height with them.
local function PlaceSections(height)
    for _, key in ipairs(ns.Box.KEYS) do
        local section = panel.Sections[key]
        if section and section:IsShown() then
            local top = height - PADDING + Widgets.SECTION_GAP
            section:ClearAllPoints()
            section:SetPoint("TOPLEFT", panel, "TOPLEFT", PADDING, -top)
            height = top + section:GetHeight() + PADDING
        end
    end
    return height
end

-- Fits the height to the legend and alarm lines and the sections. Waits until
-- the fight is over.
local function Resize(alarmText, legendText)
    if InCombatLockdown() then
        return
    end
    local height = PADDING + TITLE_SPACE + BAR_HEIGHT + GAP + LINE_HEIGHT + PADDING
    if legendText ~= "" then
        height = height + LINE_HEIGHT
    end
    -- The alarm line sits under the legend when there is one.
    panel.Alarm:ClearAllPoints()
    panel.Alarm:SetPoint("TOPLEFT", legendText ~= "" and panel.Legend or panel.Second, "BOTTOMLEFT", 0, -GAP)
    panel.Alarm:SetPoint("RIGHT", panel, "RIGHT", -PADDING, 0)
    if alarmText ~= "" then
        local alarmHeight = LINE_HEIGHT
        if panel.Alarm.GetStringHeight then
            alarmHeight = math.max(LINE_HEIGHT, panel.Alarm:GetStringHeight())
        end
        height = height + GAP + alarmHeight
    end
    panel:SetSize(WIDTH, PlaceSections(height))
end

-- A section was shown, hidden or changed its height.
function ns.GuardDisplay.Refit()
    if panel then
        Resize(panel.Alarm:GetText() or "", panel.Legend:GetText() or "")
    end
end

-- Text and bar only, so this is fine in combat.
local function Update()
    if not panel then
        return
    end

    local guard = XPGuard.GetState()
    local first, second = GetLines(guard)
    local isPast = guard.state == "pastTarget"

    if guard.state == "hidden" then
        panel.Bar:SetValue(0, 1)
    else
        panel.Bar:SetValue(guard.xp, guard.xpMax)
    end
    panel.Bar:SetState(isPast and "hardReserve" or guard.state)
    panel.Bar.Text:SetText(first) -- the state word is in the second line

    local marks = GetMarks(guard)
    panel.Bar:SetMarks(marks)
    local legendText = GetLegendText(marks)
    panel.Legend:SetText(legendText)

    -- While a preview shows, its words replace the second line.
    local ghostText, ghostColor, ghostXP, ghostState = GetGhostView(guard, ns.Ghost.Get())
    if ghostText then
        panel.Second:SetText(ghostText)
        SetTextColor(panel.Second, ghostColor)
    else
        panel.Second:SetText(second)
        SetTextColor(panel.Second, isPast and Style.GUARD_STATES.hardReserve.color or Style.COLORS.body)
    end
    panel.Bar:SetGhost(ghostXP, ghostState)
    ApplyBorder(panel, guard)

    panel.Rested:SetText((guard.rested or 0) > 0 and L.GUARD_RESTED or "")
    local alarmText = GetAlarmText()
    panel.Alarm:SetText(alarmText)
    Resize(alarmText, legendText)
end

-- After the panel's own tooltip lines (what it does, moving, hiding): the
-- settings and the commands.
local function AddTooltipLines(_, addLine)
    AddMarkLines(addLine, panel and panel.Bar.marks or {})
    local settings = XPGuard.GetSettings()
    addLine(settings.target and L.TIP_TARGET:format(settings.target) or L.TIP_NO_TARGET)
    addLine(L.TIP_HARD_RESERVE:format(settings.hardReserve))
    addLine(L.TIP_TARGET_RESERVE:format(settings.targetReserve))
    for _, command in ipairs(L.TIP_COMMANDS) do
        addLine(command)
    end
end

--------------------------------------------------------------------------------
-- The sections and their toggles
--------------------------------------------------------------------------------

local function ShowToggleTooltip(button)
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine) then
        return
    end
    local color = Style.COLORS.body
    local on = ns.Box.IsOn(button.x9Key)
    GameTooltip:SetOwner(button, "ANCHOR_BOTTOMRIGHT")
    GameTooltip:SetText(L.BOX_SECTIONS[button.x9Key])
    GameTooltip:AddLine(on and L.BOX_TOGGLE_ON or L.BOX_TOGGLE_OFF, color.r, color.g, color.b, true)
    GameTooltip:AddLine(L.BOX_TIPS[button.x9Key], color.r, color.g, color.b, true)
    GameTooltip:Show()
end

-- Filled square and bright word: on. Hollow square and quiet word: off. Colour
-- only, so it may change in a fight.
local function ShowToggleState(button)
    local on = ns.Box.IsOn(button.x9Key)
    Widgets.PaintTexture(button.Hole, "black", on and 0 or nil)
    Widgets.PaintText(button.Word, on and "body" or "quiet")
    if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(button) then
        ShowToggleTooltip(button)
    end
end

local function CreateToggle(display, key)
    local button = CreateFrame("Button", nil, display)
    local mark = Style.SIZES.boxToggleMark
    button.x9Key = key
    button.Fill = button:CreateTexture(nil, "ARTWORK", nil, 1)
    button.Fill:SetSize(mark, mark)
    button.Fill:SetPoint("LEFT", button, "LEFT", 0, 0)
    Widgets.PaintTexture(button.Fill, "accent")
    button.Hole = button:CreateTexture(nil, "ARTWORK", nil, 2)
    local hole = mark - 2 * Style.SIZES.borderWidth
    button.Hole:SetSize(hole, hole)
    button.Hole:SetPoint("CENTER", button.Fill, "CENTER", 0, 0)
    button.Word = button:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    button.Word:SetPoint("LEFT", button.Fill, "RIGHT", Style.SPACE.xxs, 0)
    button.Word:SetText(L.BOX_SECTIONS[key])
    button:SetSize(mark + Style.SPACE.xxs + math.ceil(Widgets.MeasureText(button.Word)), Widgets.PANEL_TITLE_HEIGHT)
    button:EnableMouse(true)
    button:SetScript("OnClick", function()
        if InCombatLockdown() then
            print(L.UI_IN_COMBAT)
        end
        ns.Box.Toggle(key)
    end)
    button:SetScript("OnEnter", ShowToggleTooltip)
    button:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    ShowToggleState(button)
    return button
end

-- Each section is built by its own file. One that fails is reported and left
-- out: the guard's lines never depend on it.
local function BuildSections()
    local width = WIDTH - 2 * PADDING
    for key, owner in pairs({ nextStep = ns.Tracker, whereToGo = ns.Marks }) do
        local built, result = pcall(owner.CreateSection, panel, width)
        if built then
            panel.Sections[key] = result
        else
            ns.ReportError(result)
        end
    end
end

local function RefreshSections()
    for _, owner in pairs({ nextStep = ns.Tracker, whereToGo = ns.Marks }) do
        local succeeded, message = pcall(owner.Refresh)
        if not succeeded then
            ns.ReportError(message)
        end
    end
end

local function CreateDisplay()
    local display = Widgets.CreatePanel("guard", nil, { title = L.GUARD_PANEL_TITLE, lines = L.GUARD_HELP })
    display:SetSize(WIDTH, PADDING + TITLE_SPACE + BAR_HEIGHT + GAP + LINE_HEIGHT + PADDING)
    display:SetDefaultPoint("TOP", UIParent, "TOP", 0, Style.SIZES.guardDefaultY)
    Widgets.GrowDown(display, "guard")
    display.AddTooltipLines = AddTooltipLines
    display.Sections = {}

    display.Bar = Widgets.CreateBar(display)
    display.Bar:SetSize(WIDTH - 2 * PADDING, BAR_HEIGHT)
    display.Bar:SetPoint("TOP", display, "TOP", 0, -PADDING - TITLE_SPACE)

    -- The title line, from the right: the settings button, the toggles of the
    -- sections, the switch for the step pins, then "rested", centred on the
    -- line so it never runs into the line under the bar ("... to level 19");
    -- the title ends before them.
    local titleMiddle = -PADDING - Widgets.PANEL_TITLE_HEIGHT / 2
    local previous = display.SettingsButton
    display.SettingsButton:ClearAllPoints()
    display.SettingsButton:SetPoint("RIGHT", display, "TOPRIGHT", -PADDING, titleMiddle)
    display.Toggles = {}
    for index = #ns.Box.KEYS, 1, -1 do
        local key = ns.Box.KEYS[index]
        local toggle = CreateToggle(display, key)
        toggle:SetPoint("RIGHT", previous, "LEFT", -GAP, 0)
        display.Toggles[key] = toggle
        previous = toggle
    end
    if ns.Marks then
        display.MarkSwitch = ns.Marks.CreateSwitch(display, true)
        display.MarkSwitch:SetPoint("RIGHT", previous, "LEFT", -Style.SPACE.m, 0)
        previous = display.MarkSwitch
    end
    display.Rested = display:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    display.Rested:SetPoint("RIGHT", previous, "LEFT", -GAP, 0)
    display.Rested:SetJustifyH("RIGHT")
    display.Title:SetPoint("RIGHT", display.Rested, "LEFT", -GAP, 0)

    display.Second = display:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    display.Second:SetPoint("TOPLEFT", display.Bar, "BOTTOMLEFT", 0, -GAP)

    display.Legend = display:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    display.Legend:SetPoint("TOPLEFT", display.Second, "BOTTOMLEFT", 0, 0)
    display.Legend:SetPoint("RIGHT", display, "RIGHT", -PADDING, 0)
    display.Legend:SetJustifyH("LEFT")
    display.Legend:SetWordWrap(false)
    SetTextColor(display.Legend, Style.COLORS.quiet)

    display.Alarm = display:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    display.Alarm:SetPoint("TOPLEFT", display.Legend, "BOTTOMLEFT", 0, -GAP)
    display.Alarm:SetPoint("RIGHT", display, "RIGHT", -PADDING, 0)
    display.Alarm:SetJustifyH("LEFT")
    display.Alarm:SetWordWrap(true)
    SetTextColor(display.Alarm, Style.COLORS.danger)
    return display
end

-- Makes the display match the settings. Does nothing in combat: the end of the
-- fight calls it again.
local function ApplySettings()
    if InCombatLockdown() then
        return
    end

    local settings = XPGuard.GetSettings()
    local shown = settings.shown and not Widgets.IsCompact()
    local isNew = shown and panel == nil
    if isNew then
        panel = false -- one try: a failed build is not repeated on every update
        panel = Widgets.IsSupported() and CreateDisplay() or false
        if panel then
            BuildSections()
        end
    end
    if not panel then
        return
    end

    panel:SetLocked(settings.locked)
    Update()
    if not isNew and shown == panel:IsShown() then
        return
    end
    if shown then
        panel:Show()
    else
        panel:Hide()
    end
    RefreshSections() -- the arrow follows the character only while it can be seen
end

ns.Box.OnChange(function()
    if panel then
        for _, toggle in pairs(panel.Toggles) do
            ShowToggleState(toggle)
        end
    end
    if not InCombatLockdown() then
        RefreshSections()
    end
end)

XPGuard.OnEnterWorld(ApplySettings)
ns.On("PLAYER_REGEN_ENABLED", ApplySettings)
Widgets.OnCompactChange(ApplySettings)
XPGuard.OnChange(function()
    Update()
    ApplySettings()
end)

ns.On("PLAYER_XP_UPDATE", Update)
ns.On("PLAYER_LEVEL_UP", Update)
ns.Alarms.OnChange(Update)
ns.Ghost.OnChange(Update)
