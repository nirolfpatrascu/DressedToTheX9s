-- The addon's page in the game options, built from our own widgets, and the
-- addon compartment entry. Every control reads and writes the saved tables
-- and takes effect at once. The /x9 commands keep working.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local LABEL_WIDTH = SIZES.settingsLabelWidth
local ROW_HEIGHT = SIZES.settingsRowHeight
local PADDING = SPACE.xl
local RESERVE_STEP = 500 -- XP per click of the reserve fields
local SCALE = Style.SCALE_PERCENT -- min, max, step and full (100) percent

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
    Widgets.PaintText(title, "title")
    y = y - ROW_HEIGHT

    local function AddLabel(text)
        local label = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
        label:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y - SIZES.labelTop)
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

    -- options: the choices, yes and no when not given
    local function AddChoice(text, read, write, options)
        AddLabel(text)
        local choice = Widgets.CreateChoiceButton(frame, write)
        choice:SetSize(SIZES.smallChoiceWidth, SIZES.buttonHeight)
        choice:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING + LABEL_WIDTH, y)
        choice:SetOptions(options or OnOff())
        table.insert(refreshers, function()
            if options then
                choice:SetValue(read())
            else
                choice:SetValue(read() == true)
            end
        end)
        y = y - ROW_HEIGHT
    end

    -- A scale in percent for a panel or window saved under name: a slider,
    -- or the number field it falls back to.
    local function AddScale(text, name)
        local slider = Widgets.CreateSlider(frame, SCALE.min, SCALE.max, SCALE.step, function(value)
            Widgets.SetPanelScale(name, value / SCALE.full)
        end)
        if not slider then
            return
        end
        AddLabel(text)
        slider:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING + LABEL_WIDTH, y)
        table.insert(refreshers, function()
            slider:SetValue(math.floor(Widgets.GetPanelScale(name) * SCALE.full + 0.5))
        end)
        y = y - ROW_HEIGHT
    end

    local themes = {}
    for _, id in ipairs(Style.THEME_ORDER) do
        table.insert(themes, { value = id, text = Style.THEME_NAMES[id] })
    end
    AddChoice(L.SETTINGS_THEME, Style.GetTheme, function(value)
        Style.SetTheme(value)
    end, themes)
    AddChoice(L.SETTINGS_ANIMATIONS, function()
        return ns.db.ui.animations ~= false
    end, function(value)
        Style.SetAnimations(value)
    end)
    AddChoice(L.SETTINGS_COMPACT, Widgets.IsCompact, function(value)
        Widgets.SetCompact(value)
    end)
    AddChoice(L.SETTINGS_CELEBRATIONS, function()
        return ns.db.ui.celebrations ~= false
    end, function(value)
        ns.db.ui.celebrations = value
    end)
    AddChoice(L.SETTINGS_QM, ns.Quartermaster.IsCardOn, function(value)
        ns.Quartermaster.SetCardOn(value)
    end)
    AddChoice(L.SETTINGS_SESSION, ns.Session.IsCardOn, function(value)
        ns.Session.SetCardOn(value)
    end)
    AddScale(L.SETTINGS_WINDOW_SCALE, "mainWindow")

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
    AddScale(L.SETTINGS_GUARD_SCALE, "guard")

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
    AddScale(L.SETTINGS_TRACKER_SCALE, "tracker")

    -- Step marks: one row, a button for each kind (map, minimap, arrow).
    AddLabel(L.SETTINGS_MARKS)
    local left = PADDING + LABEL_WIDTH
    for _, kind in ipairs(ns.Marks.KINDS) do
        local words = L.SETTINGS_MARK_CHOICES[kind]
        local choice = Widgets.CreateChoiceButton(frame, function(value)
            ns.Marks.Set(kind, value)
        end)
        choice:SetSize(SIZES.smallChoiceWidth, SIZES.buttonHeight)
        choice:SetPoint("TOPLEFT", frame, "TOPLEFT", left, y)
        choice:SetOptions({ { value = true, text = words.on }, { value = false, text = words.off } })
        table.insert(refreshers, function()
            choice:SetValue(ns.Marks.IsOn(kind))
        end)
        left = left + SIZES.smallChoiceWidth + SPACE.xs
    end
    y = y - ROW_HEIGHT

    if not editable then
        local note = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
        note:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y - SIZES.labelTop)
        note:SetText(L.SETTINGS_NO_EDIT)
        y = y - ROW_HEIGHT
    end

    y = y - ROW_HEIGHT / 2
    local restore = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    restore:SetSize(LABEL_WIDTH, SIZES.buttonHeight)
    restore:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y)
    restore:SetText(L.SETTINGS_RESTORE_SKIPPED)
    restore:SetScript("OnClick", function()
        ns.Route.RestoreAll() -- the Undo line says how many came back
    end)

    local setup = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    setup:SetSize(LABEL_WIDTH, SIZES.buttonHeight)
    setup:SetPoint("LEFT", restore, "RIGHT", PADDING, 0)
    setup:SetText(L.SETTINGS_OPEN_SETUP)
    setup:SetScript("OnClick", function()
        ns.MainWindow.Show("setup")
    end)
    y = y - ROW_HEIGHT

    local clear = Widgets.CreateHoldButton(frame, Style.TIMING.clearLogHold, function()
        ns.Log.Clear()
        print(L.LOG_CLEARED)
    end)
    clear:SetSize(LABEL_WIDTH, SIZES.buttonHeight)
    clear:SetPoint("TOPLEFT", frame, "TOPLEFT", PADDING, y)
    clear:SetText(L.SETTINGS_CLEAR_LOG)

    local undo = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    undo:SetSize(LABEL_WIDTH, SIZES.buttonHeight)
    undo:SetPoint("LEFT", clear, "RIGHT", PADDING, 0)
    undo:SetText(L.SETTINGS_UNDO)
    undo:SetScript("OnClick", function()
        local undone, text = ns.Undo.UndoLast()
        print((undone and L.UNDO_DONE or L.UNDO_FAILED):format(text))
    end)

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
Style.OnThemeChange(RefreshOpen)
Style.OnAnimationsChange(RefreshOpen)
Widgets.OnCompactChange(RefreshOpen)
ns.Marks.OnSettingsChange(RefreshOpen)
