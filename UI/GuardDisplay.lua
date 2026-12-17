-- The small guard display: level, XP and headroom, always visible.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local XPGuard = ns.XPGuard

local WIDTH = 250
local PADDING = 8

local panel -- nil before the first try, false when the client cannot show it

local function SetTextColor(text, color)
    text:SetTextColor(color.r, color.g, color.b)
end

-- Returns the text of both lines for a guard state.
local function GetLines(guard)
    if guard.state == "hidden" then
        return guard.level and L.GUARD_LEVEL:format(guard.level) or "", L.GUARD_XP_HIDDEN
    end

    local first = L.GUARD_LEVEL_XP:format(guard.level, guard.xp, guard.xpMax)
    if guard.state == "noTarget" then
        return first, L.GUARD_NO_TARGET
    elseif guard.state == "belowTarget" then
        return L.GUARD_LEVEL_XP_TARGET:format(guard.level, guard.target, guard.xp, guard.xpMax),
            L.GUARD_XP_LEFT:format(guard.xpLeft)
    elseif guard.state == "pastTarget" then
        return first, L.GUARD_PAST_TARGET
    end
    return first, L.GUARD_HEADROOM:format(guard.headroom, Style.GUARD_STATES[guard.state].word)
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

    panel.Second:SetText(second)
    SetTextColor(panel.Second, isPast and Style.GUARD_STATES.hardReserve.color or Style.COLORS.body)
    panel.Rested:SetText((guard.rested or 0) > 0 and L.GUARD_RESTED or "")
end

local function ShowTooltip()
    if InCombatLockdown() then
        return
    end
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine) then
        return
    end

    local settings = XPGuard.GetSettings()
    local color = Style.COLORS.body
    local function AddLine(text)
        GameTooltip:AddLine(text, color.r, color.g, color.b)
    end

    GameTooltip:SetOwner(panel, "ANCHOR_RIGHT")
    GameTooltip:SetText(L.ADDON_TITLE)
    AddLine(settings.target and L.TIP_TARGET:format(settings.target) or L.TIP_NO_TARGET)
    AddLine(L.TIP_HARD_RESERVE:format(settings.hardReserve))
    AddLine(L.TIP_TARGET_RESERVE:format(settings.targetReserve))
    for _, command in ipairs(L.TIP_COMMANDS) do
        AddLine(command)
    end
    GameTooltip:Show()
end

local function HideTooltip()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

local function CreateDisplay()
    local display = Widgets.CreatePanel("guard")
    display:SetSize(WIDTH, 48)
    display:SetDefaultPoint("TOP", UIParent, "TOP", 0, -120)

    display.Bar = Widgets.CreateBar(display)
    display.Bar:SetSize(WIDTH - 2 * PADDING, 16)
    display.Bar:SetPoint("TOP", display, "TOP", 0, -PADDING)

    display.Rested = display:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    display.Rested:SetPoint("BOTTOMRIGHT", display, "BOTTOMRIGHT", -PADDING, PADDING)

    display.Second = display:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    display.Second:SetPoint("BOTTOMLEFT", display, "BOTTOMLEFT", PADDING, PADDING)

    display:SetScript("OnEnter", ShowTooltip)
    display:SetScript("OnLeave", HideTooltip)
    return display
end

-- Makes the display match the settings. Does nothing in combat: the end of the
-- fight calls it again.
local function ApplySettings()
    if InCombatLockdown() then
        return
    end

    local settings = XPGuard.GetSettings()
    if settings.shown and panel == nil then
        panel = Widgets.IsSupported() and CreateDisplay()
    end
    if not panel then
        return
    end

    panel:SetLocked(settings.locked)
    Update()
    if settings.shown then
        panel:Show()
    else
        panel:Hide()
    end
end

XPGuard.OnEnterWorld(ApplySettings)
ns.On("PLAYER_REGEN_ENABLED", ApplySettings)
XPGuard.OnChange(function()
    Update()
    ApplySettings()
end)

ns.On("PLAYER_XP_UPDATE", Update)
ns.On("PLAYER_LEVEL_UP", Update)
