-- The addon's page in the game options, built from our own widgets, and the
-- addon compartment entry. Every control reads and writes the saved tables
-- and takes effect at once. The /x9 commands keep working.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local LABEL_WIDTH = 200
local ROW_HEIGHT = 28
local PADDING = 16
local RESERVE_STEP = 500
local SCALE_MIN, SCALE_MAX, SCALE_STEP = 50, 200, 10 -- percent
local PERCENT = 100
local CLEAR_HOLD_SECONDS = 2

local canvas
local built = false
local refreshers = {} -- functions that show the saved values again

--------------------------------------------------------------------------------
-- Building
--------------------------------------------------------------------------------

local function Guarded(accepted, reason)
    if not accepted then
        print(reason)
        return false
    end
end

local function OnOff()
    return {
        { value = true, text = L.CHOICE_YES },
        { value = false, text = L.CHOICE_NO },
    }
end

local function BuildCanvas()
    local frame = CreateFrame("Frame", nil, UIParent)
    frame:Hide()
    local y = -PADDING

    local title = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    title:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y)
    title:SetText(L.ADDON_TITLE)
    y = y - ROW_HEIGHT

    local function AddLabel(text)
        local label = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
        label:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y - 5)
        label:SetText(text)
    end

    local editable = Widgets.IsSupported("edit")
    local function AddNumber(text, minimum, maximum, step, read, write)
        if not editable then
            return
        end
        AddLabel(text)
        local field = Widgets.CreateNumberField(frame, minimum, maximum, step, write)
        field:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING + LABEL_WIDTH, y)
        table.insert(refreshers, function()
            field:SetValue(read())
        end)
        y = y - ROW_HEIGHT
    end

    local function AddChoice(text, read, write)
        AddLabel(text)
        local choice = Widgets.CreateChoiceButton(frame, write)
        choice:SetSize(100, 22)
        choice:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING + LABEL_WIDTH, y)
        choice:SetOptions(OnOff())
        table.insert(refreshers, function()
            choice:SetValue(read() == true)
        end)
        y = y - ROW_HEIGHT
    end

    local guard = ns.XPGuard.GetSettings
    local tracker = ns.Tracker.GetSettings

    AddNumber(L.SETUP_TARGET, 1, nil, 1, function()
        local level = UnitLevel("player")
        return guard().target or (not ns.IsSecret(level) and level) or 1
    end, function(value)
        return Guarded(ns.XPGuard.SetTarget(value))
    end)
    AddNumber(L.SETUP_HARD_RESERVE, 0, nil, RESERVE_STEP, function()
        return guard().hardReserve
    end, function(value)
        return Guarded(ns.XPGuard.SetHardReserve(value))
    end)
    AddNumber(L.SETUP_TARGET_RESERVE, 0, nil, RESERVE_STEP, function()
        return guard().targetReserve
    end, function(value)
        return Guarded(ns.XPGuard.SetTargetReserve(value))
    end)
    AddNumber(L.SETTINGS_HOLD, 1, nil, 1, function()
        return guard().holdSeconds
    end, function(value)
        return Guarded(ns.XPGuard.SetHoldSeconds(value))
    end)
    AddChoice(L.SETTINGS_SOUND, function()
        return guard().sound
    end, function(value)
        ns.XPGuard.SetSound(value)
    end)

    AddChoice(L.SETTINGS_GUARD_SHOWN, function()
        return guard().shown
    end, function(value)
        if value ~= (guard().shown == true) then
            ns.XPGuard.ToggleShown()
        end
    end)
    AddChoice(L.SETTINGS_GUARD_LOCKED, function()
        return guard().locked
    end, function(value)
        if value ~= (guard().locked == true) then
            ns.XPGuard.ToggleLocked()
        end
    end)
    AddNumber(L.SETTINGS_GUARD_SCALE, SCALE_MIN, SCALE_MAX, SCALE_STEP, function()
        return math.floor(Widgets.GetPanelScale("guard") * PERCENT + 0.5)
    end, function(value)
        Widgets.SetPanelScale("guard", value / PERCENT)
    end)

    AddChoice(L.SETTINGS_TRACKER_SHOWN, function()
        return tracker().shown
    end, function(value)
        if value ~= (tracker().shown == true) then
            ns.Tracker.ToggleShown()
        end
    end)
    AddChoice(L.SETTINGS_TRACKER_LOCKED, function()
        return tracker().locked
    end, function(value)
        if value ~= (tracker().locked == true) then
            ns.Tracker.ToggleLocked()
        end
    end)
    AddNumber(L.SETTINGS_TRACKER_SCALE, SCALE_MIN, SCALE_MAX, SCALE_STEP, function()
        return math.floor(Widgets.GetPanelScale("tracker") * PERCENT + 0.5)
    end, function(value)
        Widgets.SetPanelScale("tracker", value / PERCENT)
    end)

    if not editable then
        local note = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
        note:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y - 5)
        note:SetText(L.SETTINGS_NO_EDIT)
        y = y - ROW_HEIGHT
    end

    y = y - ROW_HEIGHT / 2
    local restore = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    restore:SetSize(LABEL_WIDTH, 22)
    restore:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y)
    restore:SetText(L.SETTINGS_RESTORE_SKIPPED)
    restore:SetScript("OnClick", function()
        print(L.SETTINGS_RESTORED:format(ns.Route.RestoreAll()))
    end)

    local setup = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    setup:SetSize(LABEL_WIDTH, 22)
    setup:SetPoint("LEFT", restore, "RIGHT", PADDING, 0)
    setup:SetText(L.SETTINGS_OPEN_SETUP)
    setup:SetScript("OnClick", function()
        ns.MainWindow.Show("setup")
    end)
    y = y - ROW_HEIGHT

    local clear = Widgets.CreateHoldButton(frame, CLEAR_HOLD_SECONDS, function()
        ns.Log.Clear()
        print(L.LOG_CLEARED)
    end)
    clear:SetSize(LABEL_WIDTH, 22)
    clear:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y)
    clear:SetText(L.SETTINGS_CLEAR_LOG)

    frame:SetScript("OnShow", function()
        for _, refresh in ipairs(refreshers) do
            refresh()
        end
    end)
    return frame
end

-- UNVERIFIED A15: Settings.RegisterCanvasLayoutCategory(frame, name) returns
-- a category, and Settings.RegisterAddOnCategory(category) lists the frame
-- under AddOns in the game options.
local function RegisterPage(frame)
    if not (Settings and type(Settings.RegisterCanvasLayoutCategory) == "function"
        and type(Settings.RegisterAddOnCategory) == "function") then
        return false
    end
    local called, category = pcall(Settings.RegisterCanvasLayoutCategory, frame, L.ADDON_TITLE)
    if not called or not category then
        return false
    end
    return (pcall(Settings.RegisterAddOnCategory, category))
end

local function Build()
    if built or InCombatLockdown() then
        return
    end
    built = true
    if not Widgets.IsSupported() then
        return
    end
    canvas = BuildCanvas()
    RegisterPage(canvas)
end

-- A change made elsewhere (a command, the Setup tab) shows on the open page.
local function RefreshOpen()
    if canvas and canvas:IsShown() then
        for _, refresh in ipairs(refreshers) do
            refresh()
        end
    end
end

--------------------------------------------------------------------------------
-- Addon compartment
--------------------------------------------------------------------------------

-- UNVERIFIED A15: the client calls the global function named in the TOC's
-- AddonCompartmentFunc line when the addon's compartment entry is clicked.
function DressedToTheX9s_OnCompartmentClick()
    ns.MainWindow.Toggle()
end

ns.XPGuard.OnEnterWorld(Build)
ns.On("PLAYER_REGEN_ENABLED", Build)
ns.XPGuard.OnChange(RefreshOpen)
