-- Fills the Setup tab: the ten setup questions (row 8 also asks for the role
-- when the pack offers more than one), then the target level and the reserves, the
-- switches for the sections of the box (ns.Box) and for the step pins on the
-- map and the minimap (ns.Marks),
-- and a "Finish setup" button until setup is finished. Opens
-- the main window on this tab at login while setup is not finished.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local LABEL_WIDTH = SIZES.setupLabelWidth
local LABEL_INSET = SPACE.xs -- left of the label, and kept free on its right
local LABEL_TOP = SIZES.labelTop
local INPUT_WIDTH = SIZES.setupInputWidth -- the room right of the labels while the tab's width is unknown
local MIN_INPUT_WIDTH = SIZES.setupMinInputWidth
local ROW_HEIGHT = SIZES.setupRowHeight
local ROW_SPACING = SPACE.xs -- under the lowest control of a row
local GAP = SPACE.xs
local RESERVE_STEP = 500 -- XP per click of the reserve fields

local page
local content -- the frame the rows sit in: the scroll area's child, or the page
local scrollArea -- nil when the client cannot scroll
local tried = false
local isOpen = false
local autoOpened = false
local Refresh -- defined below, called when the tab gets a new width

local rowOrder = {} -- every row, top to bottom
local planRow, packRows = nil, {} -- packRows: rows shown only with a pack
local planChoice, specChoice, carryChoice, goldChoice, materialsChoice, talentsChoice, variantChoice
local levellingChoice
local pinChoices = {} -- kind of mark -> its switch
local markKeyChoice -- the marker key
local sectionChoices = {} -- section of the box -> its switch
local helperField, targetField, hardField, reserveField
local crafterRow, setRow
local crafterToggles, setToggles = {}, {}
local roleChoice -- first in the set row, shown when the pack offers more than one role
local finishButton

local function YesNo()
    return {
        { value = true, text = L.CHOICE_YES },
        { value = false, text = L.CHOICE_NO },
    }
end

local GOLD_OPTIONS = {
    { value = "none", text = L.GOLD_NONE },
    { value = "some", text = L.GOLD_SOME },
    { value = "plenty", text = L.GOLD_PLENTY },
}

--------------------------------------------------------------------------------
-- Building
--------------------------------------------------------------------------------

-- A row: its label on the left, its controls on the right. row.controls lists
-- the controls in order; LayoutRow sizes and places the shown ones.
local function CreateRow(labelText, forPack)
    local row = CreateFrame("Frame", nil, content)
    row.height = ROW_HEIGHT
    row.controls = {}
    row:SetSize(LABEL_WIDTH + INPUT_WIDTH, ROW_HEIGHT)
    row.Label = row:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    Widgets.PaintText(row.Label, "title")
    row.Label:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_INSET, -LABEL_TOP)
    row.Label:SetJustifyH("LEFT")
    if row.Label.SetWidth then
        -- A long label wraps instead of running under the controls.
        row.Label:SetWidth(LABEL_WIDTH - 2 * LABEL_INSET)
        row.Label:SetWordWrap(true)
    end
    row.Label:SetText(labelText)
    table.insert(rowOrder, row)
    if forPack then
        table.insert(packRows, row)
    end
    return row
end

local function AddChoice(row, onChange)
    local choice = Widgets.CreateChoiceButton(row, onChange)
    table.insert(row.controls, choice)
    return choice
end

local function AddNumberField(row, minimum, maximum, step, onChange)
    local field = Widgets.CreateNumberField(row, minimum, maximum, step, onChange)
    table.insert(row.controls, field)
    return field
end

-- A yes/no question that writes one profile answer.
local function AddYesNo(row, key)
    local choice = AddChoice(row, function(value)
        ns.Profile.Set(key, value)
    end)
    choice:SetOptions(YesNo())
    return choice
end

-- The line shown in place of the toggles while the pack has none to offer.
local function AddNoneText(row)
    row.None = row:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    row.None:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_WIDTH, -LABEL_TOP)
    row.None:SetText(L.SETUP_NONE_IN_PLAN)
end

-- Prints the reason when a guard setting was refused. Returning false keeps
-- the field at its old value.
local function Guarded(accepted, reason)
    if not accepted then
        print(reason)
        return false
    end
end

local function BuildRows()
    planRow = CreateRow(L.SETUP_PLAN)
    planChoice = AddChoice(planRow, function(value)
        ns.Profile.SelectPack(value)
    end)

    specChoice = AddChoice(CreateRow(L.SETUP_SPEC, true), function(value)
        ns.Profile.Set("spec", value)
    end)

    local carryRow = CreateRow(L.SETUP_CARRY, true)
    carryChoice = AddChoice(carryRow, function(value)
        ns.Profile.Set("carry", value)
    end)
    carryChoice:SetOptions(YesNo())
    local editable = Widgets.IsSupported("edit")
    if editable then
        helperField = AddNumberField(carryRow, 0, nil, 1, function(value)
            ns.Profile.Set("helperLevel", value)
        end)
    end

    goldChoice = AddChoice(CreateRow(L.SETUP_GOLD, true), function(value)
        ns.Profile.Set("gold", value)
    end)
    goldChoice:SetOptions(GOLD_OPTIONS)

    materialsChoice = AddYesNo(CreateRow(L.SETUP_MATERIALS, true), "materials")

    crafterRow = CreateRow(L.SETUP_CRAFTERS, true)
    crafterRow.controls = crafterToggles
    AddNoneText(crafterRow)

    talentsChoice = AddYesNo(CreateRow(L.SETUP_EXTRA_TALENTS, true), "extraTalents")

    setRow = CreateRow(L.SETUP_SETS, true)
    setRow.controls = setToggles
    AddNoneText(setRow)
    -- The role: a pack's roles each bring their sets. Asked only when there
    -- is a choice; the set toggles after it still change one set at a time.
    roleChoice = Widgets.CreateChoiceButton(setRow, function(value)
        ns.Profile.SelectRole(value)
    end)
    roleChoice:Hide()

    variantChoice = AddYesNo(CreateRow(L.SETUP_EVERY_VARIANT, true), "everyVariant")

    -- The quest steps below the strict level, while levelling freely. Off by default.
    levellingChoice = AddYesNo(CreateRow(L.SETUP_LEVELLING_ROUTE, true), "levellingRoute")

    if editable then
        targetField = AddNumberField(CreateRow(L.SETUP_TARGET), 1, nil, 1, function(value)
            return Guarded(ns.XPGuard.SetTarget(value))
        end)
        hardField = AddNumberField(CreateRow(L.SETUP_HARD_RESERVE), 0, nil, RESERVE_STEP,
            function(value)
                return Guarded(ns.XPGuard.SetHardReserve(value))
            end)
        reserveField = AddNumberField(CreateRow(L.SETUP_TARGET_RESERVE), 0, nil, RESERVE_STEP,
            function(value)
                return Guarded(ns.XPGuard.SetTargetReserve(value))
            end)
    end

    -- The sections of the box, the same switches as in its title line.
    for _, section in ipairs({ { "nextStep", L.SETUP_NEXT_STEP }, { "whereToGo", L.SETUP_WHERE_TO_GO } }) do
        local choice = AddChoice(CreateRow(section[2], true), function(value)
            ns.Box.Set(section[1], value)
        end)
        choice:SetOptions(YesNo())
        sectionChoices[section[1]] = choice
    end

    -- The step pins, on by default. The same settings as /x9 marks map|minimap.
    for _, pin in ipairs({ { "map", L.SETUP_PINS_MAP }, { "minimap", L.SETUP_PINS_MINIMAP } }) do
        local choice = AddChoice(CreateRow(pin[2], true), function(value)
            ns.Marks.Set(pin[1], value)
        end)
        choice:SetOptions(YesNo())
        pinChoices[pin[1]] = choice
    end

    -- The marker key, on by default. The same setting as /x9 marks targets.
    markKeyChoice = AddChoice(CreateRow(L.SETUP_MARK_TARGETS, true), ns.MarkKey.Set)
    markKeyChoice:SetOptions(YesNo())

    finishButton = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    finishButton:SetSize(SIZES.holdButtonWidth, SIZES.buttonHeight)
    finishButton:SetText(L.SETUP_FINISH)
    finishButton:SetScript("OnClick", function()
        ns.Profile.Finish()
        print(L.SETUP_FINISHED)
    end)
end

--------------------------------------------------------------------------------
-- Filling
--------------------------------------------------------------------------------

-- The profession names of the pack's item sources, in order of appearance.
local function GetCrafterEntries(pack)
    local entries, seen = {}, {}
    for _, item in ipairs(pack.items or {}) do
        local profession = item.source and item.source.profession
        if profession and not seen[profession] then
            seen[profession] = true
            table.insert(entries, { key = profession, text = profession })
        end
    end
    return entries
end

local function GetSetEntries(pack)
    local entries = {}
    for _, set in ipairs(pack.sets or {}) do
        -- A switch shows only while its needs hold (such as a carry).
        if not set.switch or ns.Profile.NeedsHold(set.needs) then
            table.insert(entries, { key = set.id, text = set.title })
        end
    end
    return entries
end

-- One yes/no button per entry, every one of them; the pool is the row's
-- controls, so LayoutRow places them. Unused buttons are hidden.
local function FillToggles(row, pool, entries, profileKey)
    local chosen = ns.Profile.Get()[profileKey]
    for index, entry in ipairs(entries) do
        local toggle = pool[index]
        if not toggle then
            toggle = Widgets.CreateChoiceButton(row, function(value)
                ns.Profile.SetMember(profileKey, pool[index].entryKey, value)
            end)
            pool[index] = toggle
        end
        toggle.entryKey = entry.key
        toggle:SetOptions({
            { value = true, text = L.TOGGLE_ON:format(entry.text) },
            { value = false, text = L.TOGGLE_OFF:format(entry.text) },
        })
        toggle:SetValue(chosen[entry.key] == true)
        toggle:Show()
    end
    for index = #entries + 1, #pool do
        pool[index]:Hide()
    end
    if #entries == 0 then
        row.None:Show()
    else
        row.None:Hide()
    end
end

-- Places the row's shown controls left to right after the label, each sized
-- to its text, and starts a new line when the next one does not fit in
-- inputWidth. Sets and returns the row's height: enough for its controls and
-- for its label.
local function LayoutRow(row, inputWidth)
    local x, y, lineHeight = 0, 0, 0
    for _, control in ipairs(row.controls) do
        if control:IsShown() then
            local width, height
            if control.Fit then
                width, height = control:Fit(inputWidth)
            else
                width, height = control:GetWidth(), control:GetHeight()
            end
            if x > 0 and x + width > inputWidth then
                x, y, lineHeight = 0, y + lineHeight + GAP, 0
            end
            control:ClearAllPoints()
            control:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_WIDTH + x, -y)
            x = x + width + GAP
            lineHeight = math.max(lineHeight, height)
        end
    end

    local labelHeight = 0
    if row.Label.GetStringHeight then
        local measured = row.Label:GetStringHeight()
        if not ns.IsSecret(measured) and type(measured) == "number" then
            labelHeight = measured
        end
    end
    row.height = math.ceil(math.max(ROW_HEIGHT, y + lineHeight + ROW_SPACING, LABEL_TOP + labelHeight + ROW_SPACING))
    row:SetSize(LABEL_WIDTH + inputWidth, row.height)
    return row.height
end

-- The room right of the labels: the tab's width less the labels, or the
-- fixed default while the tab's width is not known yet.
local function GetInputWidth()
    local width = scrollArea and scrollArea:GetContentWidth() or page:GetWidth()
    if ns.IsSecret(width) or type(width) ~= "number" or width < LABEL_WIDTH + MIN_INPUT_WIDTH then
        return INPUT_WIDTH
    end
    return width - LABEL_WIDTH
end

local function FillPlan(matching)
    local options = {}
    for _, pack in ipairs(matching) do
        table.insert(options, { value = pack.id, text = pack.title })
    end
    table.insert(options, { value = false, text = L.SETUP_GUARD_ONLY })
    planChoice:SetOptions(options)
    planChoice:SetValue(ns.Profile.Get().packID or false)
end

local function FillPackRows(pack)
    local profile = ns.Profile.Get()

    local specs = {}
    for _, spec in ipairs(pack.specs or {}) do
        table.insert(specs, { value = spec, text = spec })
    end
    if #specs == 0 then
        specs[1] = { value = nil, text = L.SETUP_ANY_SPEC }
    end
    specChoice:SetOptions(specs)
    specChoice:SetValue(profile.spec)

    carryChoice:SetValue(profile.carry == true)
    if helperField then
        helperField:SetValue(profile.helperLevel or 0)
    end
    goldChoice:SetValue(profile.gold)
    materialsChoice:SetValue(profile.materials == true)
    talentsChoice:SetValue(profile.extraTalents == true)
    variantChoice:SetValue(profile.everyVariant == true)
    levellingChoice:SetValue(profile.levellingRoute == true)
    for key, choice in pairs(sectionChoices) do
        choice:SetValue(ns.Box.IsOn(key))
    end
    markKeyChoice:SetValue(ns.MarkKey.IsOn())
    for kind, choice in pairs(pinChoices) do
        choice:SetValue(ns.Marks.IsOn(kind))
    end
    FillToggles(crafterRow, crafterToggles, GetCrafterEntries(pack), "crafters")
    FillToggles(setRow, setToggles, GetSetEntries(pack), "sets")

    -- The role button leads the set row when the pack offers two roles or more.
    local roles = pack.roles or {}
    setRow.controls = setToggles
    if #roles > 1 then
        local options = {}
        for _, role in ipairs(roles) do
            table.insert(options, { value = role.id, text = L.SETUP_ROLE:format(role.title) })
        end
        roleChoice:SetOptions(options)
        roleChoice:SetValue(profile.role)
        roleChoice:Show()
        setRow.controls = { roleChoice }
        for _, toggle in ipairs(setToggles) do
            table.insert(setRow.controls, toggle)
        end
        setRow.Label:SetText(L.SETUP_ROLE_AND_SETS)
    else
        roleChoice:Hide()
        setRow.Label:SetText(L.SETUP_SETS)
    end
end

local function FillGuardRows()
    if not targetField then
        return
    end
    local settings = ns.XPGuard.GetSettings()
    local level = UnitLevel("player")
    targetField:SetValue(settings.target or (not ns.IsSecret(level) and level) or 1)
    hardField:SetValue(settings.hardReserve)
    reserveField:SetValue(settings.targetReserve)
end

-- Rows are shown, hidden, sized and moved here, so this waits until the fight
-- is over.
function Refresh()
    if not (page and isOpen) or InCombatLockdown() then
        return
    end

    local matching = ns.Packs.GetMatching()
    if #matching == 0 then
        page.Placeholder:SetText(L.SETUP_NO_PACK)
        page.Placeholder:Show()
        for _, row in ipairs(rowOrder) do
            row:Hide()
        end
        finishButton:Hide()
        if scrollArea then
            scrollArea:SetContentHeight(0)
        end
        return
    end
    page.Placeholder:Hide()

    local pack = ns.Packs.GetActive()
    local withPack = {}
    for _, row in ipairs(packRows) do
        withPack[row] = true
    end

    FillPlan(matching)
    if pack then
        FillPackRows(pack)
    end
    FillGuardRows()

    -- Each row takes the height its controls need, and the rows below move
    -- down to match.
    local inputWidth = GetInputWidth()
    local y = 0
    for _, row in ipairs(rowOrder) do
        if pack or not withPack[row] then
            row:Show()
            LayoutRow(row, inputWidth)
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            y = y + row.height
        else
            row:Hide()
        end
    end

    if ns.Profile.Get().done then
        finishButton:Hide()
    else
        local _, height = Widgets.FitButton(finishButton, { L.SETUP_FINISH }, inputWidth)
        finishButton:ClearAllPoints()
        finishButton:SetPoint("TOPLEFT", content, "TOPLEFT", LABEL_WIDTH, -y - GAP)
        finishButton:Show()
        y = y + GAP + height
    end

    if scrollArea then
        scrollArea:SetContentHeight(y + GAP)
    end
end

local function FillTab()
    if tried or InCombatLockdown() then
        return
    end
    tried = true
    if not Widgets.IsSupported() then
        return
    end

    page = ns.MainWindow.GetTabFrame("setup")
    -- Rows taller than the tab scroll. Without a scroll area they sit on the
    -- page as before.
    scrollArea = Widgets.CreateScrollArea(page, function()
        Refresh()
    end)
    if scrollArea then
        scrollArea:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
        scrollArea:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
        content = scrollArea.Child
    else
        content = page
    end
    BuildRows()
    ns.Box.OnChange(Refresh)
    ns.MarkKey.OnChange(Refresh)
    ns.Marks.OnSettingsChange(Refresh) -- /x9 marks and the pin switch on the panels
    page:SetScript("OnShow", function()
        isOpen = true
        Refresh()
    end)
    page:SetScript("OnHide", function()
        isOpen = false
    end)
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

-- At login, while setup is not finished and a pack matches: the main window
-- on this tab, once per session. After "Finish setup" it does not open by
-- itself again. A plan already in use gets the where you left off card
-- instead, which asks to finish setup (with the card switched off: this tab).
local function AutoOpen()
    if autoOpened or ns.Profile.Get().done or #ns.Packs.GetMatching() == 0 then
        return
    end
    if ns.Session.IsCardOn() and ns.Session.IsPlanInUse() then
        return
    end
    autoOpened = true
    ns.MainWindow.Show("setup")
end

ns.XPGuard.OnEnterWorld(function()
    FillTab()
    AutoOpen()
end)
ns.On("PLAYER_REGEN_ENABLED", function()
    FillTab()
    Refresh()
end)
ns.Profile.OnChange(Refresh)
ns.XPGuard.OnChange(Refresh)
