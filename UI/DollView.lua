-- The Doll view of the Gear tab: one button per set along the top, each with
-- a completion ring; the character in the middle (or the pack and set titles
-- without a model) with the plan's slots around it, each showing the selected
-- set's pick; and, on the right, the variants of the slot that was clicked.
-- UI\GearTab.lua owns the page and calls Create, Refresh and GetSummary.
--
-- The table POSITIONS is the only place that names equipment slots. A pack's
-- slot words are free text (schema 1): a word this table does not know lands
-- in the "Other" row, in pack order, with its own word as the label.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS = Style.SIZES, Style.SPACE, Style.COLORS

ns.DollView = {}

local SLOT = SIZES.iconSlot
local GAP = SPACE.xs
local MODEL_WIDTH, MODEL_HEIGHT = SIZES.dollModelWidth, SIZES.dollModelHeight

-- Doll positions: the slot words each accepts (compared without case), where
-- it sits, and the client's inventory slot name for its empty-slot art.
local POSITIONS = {
    { key = "HEAD", column = "left", row = 1, inventory = "HeadSlot" },
    { key = "NECK", column = "left", row = 2, inventory = "NeckSlot" },
    { key = "SHOULDER", column = "left", row = 3, inventory = "ShoulderSlot" },
    { key = "BACK", column = "left", row = 4, inventory = "BackSlot" },
    { key = "CHEST", column = "left", row = 5, inventory = "ChestSlot" },
    { key = "WRIST", column = "left", row = 6, inventory = "WristSlot" },
    { key = "HANDS", column = "right", row = 1, inventory = "HandsSlot" },
    { key = "WAIST", column = "right", row = 2, inventory = "WaistSlot" },
    { key = "LEGS", column = "right", row = 3, inventory = "LegsSlot" },
    { key = "FEET", column = "right", row = 4, inventory = "FeetSlot" },
    { key = "FINGER", column = "right", row = 5, inventory = "Finger0Slot" },
    { key = "TRINKET", column = "right", row = 6, inventory = "Trinket0Slot" },
    { key = "MAINHAND", column = "bottom", row = 1, inventory = "MainHandSlot" },
    { key = "OFFHAND", column = "bottom", row = 2, inventory = "SecondaryHandSlot" },
    { key = "RANGED", column = "bottom", row = 3, inventory = "RangedSlot" },
    { key = "AMMO", column = "bottom", row = 4, inventory = "AmmoSlot" },
}

local BOTTOM_COUNT = 4
local DOLL_WIDTH = 2 * SLOT + 2 * GAP + MODEL_WIDTH

-- UNVERIFIED UI08: GetInventorySlotInfo(name) returns the slot's number and
-- its empty-slot texture. Without it an empty position is a grey square with
-- the slot word.
local function GetSlotTexture(inventoryName)
    if type(GetInventorySlotInfo) ~= "function" or not inventoryName then
        return nil
    end
    local called, _, texture = pcall(GetInventorySlotInfo, inventoryName)
    if called and not ns.IsSecret(texture) and (type(texture) == "string" or type(texture) == "number") then
        return texture
    end
    return nil
end

-- The position of a pack slot word, or nil.
local function FindPosition(slot)
    local word = string.upper(slot or "")
    for _, position in ipairs(POSITIONS) do
        if position.key == word then
            return position
        end
    end
    return nil
end

local function GetPositionOffset(position)
    if position.column == "left" then
        return 0, -(position.row - 1) * (SLOT + GAP)
    elseif position.column == "right" then
        return SLOT + GAP + MODEL_WIDTH + GAP, -(position.row - 1) * (SLOT + GAP)
    end
    local rowWidth = BOTTOM_COUNT * SLOT + (BOTTOM_COUNT - 1) * GAP
    return (DOLL_WIDTH - rowWidth) / 2 + (position.row - 1) * (SLOT + GAP), -(MODEL_HEIGHT + GAP)
end

function ns.DollView.Create(parent)
    local frame = CreateFrame("Frame", nil, parent)
    local selectedSet, selectedSlot
    local setButtons = {}
    local otherButtons = {}
    local summaryText = ""

    local setRow = CreateFrame("Frame", nil, frame)
    setRow:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    setRow:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    setRow:SetHeight(SIZES.setButtonHeight)

    local doll = CreateFrame("Frame", nil, frame)
    doll:SetPoint("TOPLEFT", setRow, "BOTTOMLEFT", 0, -GAP)
    doll:SetSize(DOLL_WIDTH, MODEL_HEIGHT + GAP + SLOT)

    -- The model, or the titles in its place.
    local modelHolder = CreateFrame("Frame", nil, doll)
    modelHolder:SetSize(MODEL_WIDTH, MODEL_HEIGHT)
    modelHolder:SetPoint("TOPLEFT", doll, "TOPLEFT", SLOT + GAP, 0)
    local model = Widgets.CreateModel(modelHolder)
    if model then
        model:SetPoint("TOPLEFT", modelHolder, "TOPLEFT", 0, 0)
        model:SetPoint("BOTTOMRIGHT", modelHolder, "BOTTOMRIGHT", 0, 0)
    end
    local packTitle = modelHolder:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    packTitle:SetPoint("CENTER", modelHolder, "CENTER", 0, SPACE.m)
    packTitle:SetWidth(MODEL_WIDTH)
    packTitle:SetWordWrap(false)
    Widgets.PaintText(packTitle, "title")
    local setTitle = modelHolder:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    setTitle:SetPoint("TOP", packTitle, "BOTTOM", 0, -SPACE.xxs)
    setTitle:SetWidth(MODEL_WIDTH)
    setTitle:SetWordWrap(false)
    if model then
        packTitle:Hide()
        setTitle:Hide()
    end

    -- The positions around the figure.
    local positionButtons = {}
    for _, position in ipairs(POSITIONS) do
        local button = Widgets.CreateItemButton(doll, SLOT)
        local x, y = GetPositionOffset(position)
        button:SetPoint("TOPLEFT", doll, "TOPLEFT", x, y)
        button.position = position
        positionButtons[position.key] = button
    end

    local otherLabel = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    otherLabel:SetPoint("TOPLEFT", doll, "BOTTOMLEFT", 0, -GAP)
    otherLabel:SetText(L.DOLL_OTHER)

    -- The variants, on the right.
    local variants = CreateFrame("Frame", nil, frame)
    variants:SetPoint("TOPLEFT", setRow, "BOTTOMLEFT", DOLL_WIDTH + SPACE.l, -GAP)
    variants:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    local header = variants:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    header:SetPoint("TOPLEFT", variants, "TOPLEFT", 0, 0)
    header:SetPoint("RIGHT", variants, "RIGHT", 0, 0)
    header:SetJustifyH("LEFT")
    header:SetWordWrap(false)
    Widgets.PaintText(header, "title")
    local hint = variants:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    hint:SetPoint("TOPLEFT", variants, "TOPLEFT", 0, -SIZES.roadHeaderHeight)
    hint:SetPoint("RIGHT", variants, "RIGHT", 0, 0)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.DOLL_HINT)
    local list = Widgets.CreateList(variants, SIZES.rowHeight, function(row, entry)
        ns.GearTab.InitRow(row, entry)
    end)
    list:SetPoint("TOPLEFT", variants, "TOPLEFT", 0, -SIZES.roadHeaderHeight)
    list:SetPoint("BOTTOMRIGHT", variants, "BOTTOMRIGHT", 0, 0)

    -- The sets shown: those chosen in setup, or all, as the tab's choice says.
    local function GetShownSets()
        local pack = ns.Packs.GetActive()
        local chosen = ns.GearTab.GetSetMode() == "chosen" and ns.Profile.Get().sets or nil
        local sets = {}
        for _, set in ipairs(pack and pack.sets or {}) do
            if not chosen or chosen[set.id] then
                table.insert(sets, set)
            end
        end
        return sets
    end

    -- The item shown for a slot: the selected set's pick, or, for a pack
    -- without sets, the slot's first item that is not skipped.
    local function GetShownItem(slot)
        if selectedSet then
            return ns.Gear.GetPick(slot, selectedSet)
        end
        for _, variant in ipairs(ns.Gear.GetVariants(slot, nil)) do
            if variant.state ~= "skipped" then
                return variant.item
            end
        end
        return nil
    end

    local function FillButton(button, slot, emptyWord, emptyTexture)
        local item = slot and GetShownItem(slot)
        if item then
            local info = ns.Packs.GetItemInfo(item.id)
            local state = ns.Gear.GetItemState(item.id)
            button:SetItem(item.id, info and ns.GearTab.GetQualityColor(info.quality))
            button:SetState(state)
            local lines = { info and info.name or L.ITEM_ID:format(item.id), L.GEAR_STATES[state] }
            if L.GEAR_TIERS[item.tier] then
                table.insert(lines, L.GEAR_TIERS[item.tier])
            end
            table.insert(lines, ns.Gear.GetSourceText(item))
            button:SetTooltipLines(lines)
        else
            button:SetEmpty(emptyWord, emptyTexture)
            button:SetTooltipLines({ emptyWord })
        end
        button:SetSelected(slot ~= nil and slot == selectedSlot)
    end

    local function SelectSlot(slot)
        if InCombatLockdown() or not slot then
            return
        end
        selectedSlot = (selectedSlot ~= slot) and slot or nil
        frame:Refresh()
    end

    for _, button in pairs(positionButtons) do
        button:SetScript("OnClick", function(self)
            SelectSlot(self.packSlot)
        end)
    end

    -- A set change cross-fades the item buttons; the model is not faded.
    local function SwitchSet(setID)
        if InCombatLockdown() or setID == selectedSet then
            return
        end
        Widgets.GetSaved("mainWindow").gearSet = setID
        local buttons = {}
        for _, button in pairs(positionButtons) do
            table.insert(buttons, button)
        end
        for _, button in ipairs(otherButtons) do
            if button:IsShown() then
                table.insert(buttons, button)
            end
        end
        local left = #buttons
        local function OneFadedOut()
            left = left - 1
            if left > 0 then
                return
            end
            selectedSet = setID
            frame:Refresh()
            for _, button in ipairs(buttons) do
                Widgets.Fade(button, 0, 1, Style.TIMING.crossFade)
            end
        end
        for _, button in ipairs(buttons) do
            Widgets.Fade(button, 1, 0, Style.TIMING.crossFade, OneFadedOut)
        end
        if left == 0 then
            selectedSet = setID
            frame:Refresh()
        end
    end

    local function GetSetButton(index)
        if setButtons[index] then
            return setButtons[index]
        end
        local button = CreateFrame("Button", nil, setRow)
        button:SetHeight(SIZES.setButtonHeight)
        local background = button:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
        background:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0)
        Widgets.PaintTexture(background, "panelBackground")
        button.Edges = {}
        for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
            { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
            local edge = button:CreateTexture(nil, "BORDER")
            edge:SetPoint(side[1], button, side[1], 0, 0)
            edge:SetPoint(side[2], button, side[2], 0, 0)
            if side[2] == "BOTTOMLEFT" or side[1] == "TOPRIGHT" then
                edge:SetWidth(SIZES.roadEdge)
            else
                edge:SetHeight(SIZES.roadEdge)
            end
            table.insert(button.Edges, edge)
        end
        button.Ring = Widgets.CreateRing(button)
        button.Ring:SetPoint("LEFT", button, "LEFT", SPACE.xxs, 0)
        button.Title = button:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
        button.Title:SetPoint("LEFT", button.Ring, "RIGHT", SPACE.xs, 0)
        button.Title:SetPoint("RIGHT", button, "RIGHT", -SPACE.xs, 0)
        button.Title:SetJustifyH("LEFT")
        button.Title:SetWordWrap(false)
        button:SetScript("OnClick", function(self)
            SwitchSet(self.setID)
        end)
        setButtons[index] = button
        return button
    end

    local function GetOtherButton(index)
        if not otherButtons[index] then
            local button = Widgets.CreateItemButton(frame, SLOT)
            button:SetScript("OnClick", function(self)
                SelectSlot(self.packSlot)
            end)
            otherButtons[index] = button
        end
        return otherButtons[index]
    end

    -- Outside combat only (UI\GearTab.lua refreshes after a fight).
    function frame:Refresh()
        if InCombatLockdown() then
            return
        end
        local pack = ns.Packs.GetActive()
        local sets = GetShownSets()

        -- The selected set: the saved one if it is shown, else the first.
        local saved = Widgets.GetSaved("mainWindow").gearSet
        selectedSet = nil
        for _, set in ipairs(sets) do
            if set.id == saved then
                selectedSet = set.id
            end
        end
        selectedSet = selectedSet or (sets[1] and sets[1].id)

        -- Set buttons, equal widths across the row.
        local width = setRow:GetWidth()
        if ns.IsSecret(width) or type(width) ~= "number" or width <= 0 then
            width = SIZES.mainWindowWidth
        end
        local buttonWidth = #sets > 0 and (width - (#sets - 1) * GAP) / #sets or 0
        local selectedTitle = L.DOLL_NO_SET
        for index, set in ipairs(sets) do
            local button = GetSetButton(index)
            button.setID = set.id
            button:SetWidth(buttonWidth)
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", setRow, "TOPLEFT", (index - 1) * (buttonWidth + GAP), 0)
            button.Title:SetText(set.title)
            local flags = {}
            for _, entry in ipairs(ns.Gear.GetSetProgress(set.id).slots) do
                table.insert(flags, entry.collected)
            end
            button.Ring:SetProgress(flags)
            for _, edge in ipairs(button.Edges) do
                Widgets.PaintTexture(edge, set.id == selectedSet and "accent" or "panelBorder")
            end
            if set.id == selectedSet then
                selectedTitle = set.title
            end
            button:Show()
        end
        for index = #sets + 1, #setButtons do
            setButtons[index]:Hide()
        end
        packTitle:SetText(pack and pack.title or "")
        setTitle:SetText(selectedTitle)

        -- Which pack slot each position shows, and the slots the doll does
        -- not know.
        local unknown = {}
        for _, button in pairs(positionButtons) do
            button.packSlot = nil
        end
        for _, slot in ipairs(ns.Gear.GetSlots()) do
            local position = FindPosition(slot)
            if position then
                positionButtons[position.key].packSlot = positionButtons[position.key].packSlot or slot
            else
                table.insert(unknown, slot)
            end
        end
        for _, position in ipairs(POSITIONS) do
            local button = positionButtons[position.key]
            FillButton(button, button.packSlot, L.DOLL_SLOTS[position.key], GetSlotTexture(position.inventory))
        end

        -- The "Other" row.
        for index, slot in ipairs(unknown) do
            local button = GetOtherButton(index)
            button.packSlot = slot
            button:ClearAllPoints()
            button:SetPoint("TOPLEFT", otherLabel, "BOTTOMLEFT", (index - 1) * (SLOT + GAP), -SPACE.xxs)
            FillButton(button, slot, slot)
            button:Show()
        end
        for index = #unknown + 1, #otherButtons do
            otherButtons[index]:Hide()
        end
        if #unknown > 0 then
            otherLabel:Show()
        else
            otherLabel:Hide()
        end

        -- The selected slot's variants.
        local entries = {}
        if selectedSlot then
            local found = ns.Gear.GetVariants(selectedSlot, selectedSet)
            header:SetText(L.DOLL_VARIANTS:format(selectedSlot, #found))
            for _, variant in ipairs(found) do
                local words = {}
                if variant.isPick then
                    table.insert(words, L.DOLL_PICK)
                end
                if selectedSet and ns.Gear.IsBest(variant.item, selectedSet) then
                    table.insert(words, L.GEAR_BEST)
                end
                table.insert(entries, { kind = "item", item = variant.item, words = words })
                table.insert(entries, { kind = "detail", item = variant.item })
            end
            hint:Hide()
            list:Show()
        else
            header:SetText("")
            hint:Show()
            list:Hide()
        end
        list:SetData(entries)

        -- The summary line of the tab: the selected set's collected count.
        if selectedSet then
            local progress = ns.Gear.GetSetProgress(selectedSet)
            summaryText = L.GEAR_SUMMARY:format(progress.collected, progress.total)
        else
            summaryText = ""
        end
    end

    function frame:GetSummary()
        return summaryText
    end

    return frame
end
