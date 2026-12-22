-- Fills the Setup tab: the nine setup questions, then the target level and
-- the reserves, and a "Finish setup" button until setup is finished. Opens
-- the main window on this tab at login while setup is not finished.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local LABEL_WIDTH = 180
local INPUT_WIDTH = 260
local ROW_HEIGHT = 26
local GAP = 4
local TOGGLES_PER_LINE = 3
local RESERVE_STEP = 500

local page
local tried = false
local isOpen = false

local rowOrder = {} -- every row, top to bottom
local planRow, packRows = nil, {} -- packRows: rows shown only with a pack
local planChoice, specChoice, carryChoice, goldChoice, materialsChoice, talentsChoice, variantChoice
local helperField, targetField, hardField, reserveField
local crafterRow, setRow
local crafterToggles, setToggles = {}, {}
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

local function CreateRow(labelText, forPack)
    local row = CreateFrame("Frame", nil, page)
    row.height = ROW_HEIGHT
    row:SetSize(LABEL_WIDTH + INPUT_WIDTH, ROW_HEIGHT)
    row.Label = row:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    row.Label:SetPoint("TOPLEFT", row, "TOPLEFT", 4, -5)
    row.Label:SetText(labelText)
    table.insert(rowOrder, row)
    if forPack then
        table.insert(packRows, row)
    end
    return row
end

local function AddChoice(row, onChange, width, x)
    local choice = Widgets.CreateChoiceButton(row, onChange)
    choice:SetSize(width or INPUT_WIDTH, 22)
    choice:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_WIDTH + (x or 0), 0)
    return choice
end

local function AddNumberField(row, minimum, maximum, step, onChange, x)
    local field = Widgets.CreateNumberField(row, minimum, maximum, step, onChange)
    field:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_WIDTH + (x or 0), 0)
    return field
end

-- A yes/no question that writes one profile answer.
local function AddYesNo(row, key)
    local choice = AddChoice(row, function(value)
        ns.Profile.Set(key, value)
    end, 100)
    choice:SetOptions(YesNo())
    return choice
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
    end, 100)
    carryChoice:SetOptions(YesNo())
    local editable = Widgets.IsSupported("edit")
    if editable then
        helperField = AddNumberField(carryRow, 0, nil, 1, function(value)
            ns.Profile.Set("helperLevel", value)
        end, 110)
    end

    goldChoice = AddChoice(CreateRow(L.SETUP_GOLD, true), function(value)
        ns.Profile.Set("gold", value)
    end, 100)
    goldChoice:SetOptions(GOLD_OPTIONS)

    materialsChoice = AddYesNo(CreateRow(L.SETUP_MATERIALS, true), "materials")

    crafterRow = CreateRow(L.SETUP_CRAFTERS, true)
    crafterRow.None = crafterRow:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    crafterRow.None:SetPoint("TOPLEFT", crafterRow, "TOPLEFT", LABEL_WIDTH, -5)
    crafterRow.None:SetText(L.SETUP_NONE_IN_PLAN)

    talentsChoice = AddYesNo(CreateRow(L.SETUP_EXTRA_TALENTS, true), "extraTalents")

    setRow = CreateRow(L.SETUP_SETS, true)
    setRow.None = setRow:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    setRow.None:SetPoint("TOPLEFT", setRow, "TOPLEFT", LABEL_WIDTH, -5)
    setRow.None:SetText(L.SETUP_NONE_IN_PLAN)

    variantChoice = AddYesNo(CreateRow(L.SETUP_EVERY_VARIANT, true), "everyVariant")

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

    finishButton = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    finishButton:SetSize(160, 24)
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
        table.insert(entries, { key = set.id, text = set.title })
    end
    return entries
end

-- One yes/no button per entry, three to a line. The row grows to fit.
local function FillToggles(row, pool, entries, profileKey)
    local chosen = ns.Profile.Get()[profileKey]
    local width = math.floor((INPUT_WIDTH - (TOGGLES_PER_LINE - 1) * GAP) / TOGGLES_PER_LINE)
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
        toggle:SetSize(width, 22)
        local line, column = math.floor((index - 1) / TOGGLES_PER_LINE), (index - 1) % TOGGLES_PER_LINE
        toggle:ClearAllPoints()
        toggle:SetPoint("TOPLEFT", row, "TOPLEFT", LABEL_WIDTH + column * (width + GAP), -line * ROW_HEIGHT)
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
    row.height = math.max(1, math.ceil(#entries / TOGGLES_PER_LINE)) * ROW_HEIGHT
    row:SetSize(LABEL_WIDTH + INPUT_WIDTH, row.height)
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
    FillToggles(crafterRow, crafterToggles, GetCrafterEntries(pack), "crafters")
    FillToggles(setRow, setToggles, GetSetEntries(pack), "sets")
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

-- Rows are shown, hidden and moved here, so this waits until the fight is
-- over.
local function Refresh()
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

    local y = 0
    for _, row in ipairs(rowOrder) do
        if pack or not withPack[row] then
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -y)
            row:Show()
            y = y + row.height
        else
            row:Hide()
        end
    end

    finishButton:ClearAllPoints()
    finishButton:SetPoint("TOPLEFT", page, "TOPLEFT", LABEL_WIDTH, -y - GAP)
    if ns.Profile.Get().done then
        finishButton:Hide()
    else
        finishButton:Show()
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
    BuildRows()
    page:SetScript("OnShow", function()
        isOpen = true
        Refresh()
    end)
    page:SetScript("OnHide", function()
        isOpen = false
    end)
    isOpen = page:IsShown() and page:IsVisible()
    Refresh()
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

-- The first login with a matching pack, while setup is not finished: the main
-- window on this tab. It does not open by itself again.
local function AutoOpen()
    local saved = Widgets.GetSaved("setupTab")
    if saved.autoOpened or ns.Profile.Get().done or #ns.Packs.GetMatching() == 0 then
        return
    end
    saved.autoOpened = true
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
