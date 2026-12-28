-- Fills the Gear tab and owns its page. A view choice switches between the
-- Doll (UI\DollView.lua, the default), By slot and By source: the active
-- pack's items grouped by slot or by source type, with icon, name in the
-- quality colour, state, tier, source, XP cost and target enchant. The chosen
-- view is saved. Also adds one line to the tooltip of a pack item.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local ROW_HEIGHT = SIZES.rowHeight
local TOP_HEIGHT = SIZES.tabTopHeight

local VIEWS = { "doll", "slot", "source" }

local page, setChoice, viewChoice, summary, list, dollView
local tried = false
local isOpen = false
local view = "doll"
local setMode = "chosen"

ns.GearTab = {}

local COLLECTED = { equipped = true, owned = true, bank = true }

-- UNVERIFIED A09: C_Item.GetItemQualityColor(quality) returns the red, green
-- and blue parts of the quality's colour.
local function GetQualityColor(quality)
    if not (quality and C_Item and type(C_Item.GetItemQualityColor) == "function") then
        return nil
    end
    local called, r, g, b = pcall(C_Item.GetItemQualityColor, quality)
    if not called or ns.IsSecret(r) or ns.IsSecret(g) or ns.IsSecret(b) then
        return nil
    end
    if type(r) == "number" and type(g) == "number" and type(b) == "number" then
        return { r = r, g = g, b = b }
    end
    return nil
end

--------------------------------------------------------------------------------
-- Rows
--------------------------------------------------------------------------------

local function InitHeader(row, entry)
    row:SetHeader(true)
    row:SetIcon(nil)
    row:SetLeftColor(Style.COLORS.title)
    row:SetLeft(entry.text)
    row:SetRight("")
    row:SetTag(nil)
end

-- Whether the item is the best pick of its slot for one of the sets shown:
-- the sets chosen in setup, or every set.
local function IsBestShown(item)
    if setMode ~= "chosen" then
        return ns.Gear.IsBest(item)
    end
    for setID in pairs(ns.Profile.Get().sets or {}) do
        if ns.Gear.IsBest(item, setID) then
            return true
        end
    end
    return false
end

-- "best, missing, must": the word best when it applies, the state, the tier.
-- words: other words to put first instead of the "best" test (the doll's
-- "pick" and "best" for its selected set).
local function GetRightText(item, words)
    local parts = {}
    if words then
        for _, word in ipairs(words) do
            table.insert(parts, word)
        end
    elseif IsBestShown(item) then
        table.insert(parts, L.GEAR_BEST)
    end
    table.insert(parts, L.GEAR_STATES[ns.Gear.GetItemState(item.id)])
    if L.GEAR_TIERS[item.tier] then
        table.insert(parts, L.GEAR_TIERS[item.tier])
    end
    return table.concat(parts, L.GEAR_PARTS_SEPARATOR)
end

local function InitItem(row, entry)
    local item = entry.item
    local info = ns.Packs.GetItemInfo(item.id)
    row:SetIcon(info and info.icon or nil)
    row:SetLeftColor(info and GetQualityColor(info.quality) or nil)
    row:SetLeft(info and info.name or L.ITEM_ID:format(item.id))
    row:SetRight(GetRightText(item, entry.words))
    row:SetTag(item.status or "unknown")
end

-- Where an item comes from, in words; "source not known yet" when the pack
-- does not say.
local function GetSourceWords(item)
    if not (item.source and item.source.type) then
        return L.SOURCE_NOT_KNOWN
    end
    return ns.Gear.GetSourceText(item)
end
ns.GearTab.GetSourceWords = GetSourceWords

local function InitDetail(row, entry)
    local item = entry.item
    row:SetIcon(nil)
    row:SetLeftColor(Style.COLORS.quiet)
    local text = L.GEAR_DETAIL:format(GetSourceWords(item))
    local cost, status = ns.Gear.GetXPCost(item)
    if cost then
        text = text .. L.GEAR_XP_COST:format(cost, L["STATUS_" .. string.upper(status or "unknown")] or L.UNKNOWN)
    elseif ns.Gear.GetUnknownCostLevel(item) then
        text = text .. L.GEAR_XP_COST_UNKNOWN:format(ns.Gear.GetUnknownCostLevel(item))
    else
        local unplanned, unplannedStatus, atLevel = ns.Gear.GetUnplannedCost(item)
        if unplanned then
            local label = L["STATUS_" .. string.upper(unplannedStatus or "unknown")] or L.UNKNOWN
            if atLevel then
                text = text .. L.GEAR_XP_COST_UNPLANNED_AT:format(unplanned, atLevel, label)
            else
                text = text .. L.GEAR_XP_COST_UNPLANNED:format(unplanned, label)
            end
        end
    end
    row:SetLeft(text)
    row:SetRight(ns.Gear.GetEnchantText(item) or "")
    row:SetTag(nil)
end

local INIT_BY_KIND = { header = InitHeader, item = InitItem, detail = InitDetail }

local function InitRow(row, entry)
    INIT_BY_KIND[entry.kind](row, entry)
end

-- The doll lists a slot's variants with these two-row entries.
ns.GearTab.InitRow = InitRow
ns.GearTab.GetQualityColor = GetQualityColor

-- The set mode of the tab's "Your sets / All sets" choice.
function ns.GearTab.GetSetMode()
    return setMode
end

--------------------------------------------------------------------------------
-- Views
--------------------------------------------------------------------------------

local function AddItem(entries, item)
    table.insert(entries, { kind = "item", item = item })
    table.insert(entries, { kind = "detail", item = item })
end

-- One group per slot, in the order slots first appear in the pack. Within a
-- slot, items that are best for a shown set come first, then pack order.
local function BuildBySlot(pack, items)
    local listed = {}
    for _, item in ipairs(items) do
        listed[item] = true
    end
    local entries, seenSlots = {}, {}
    for _, first in ipairs(pack.items or {}) do
        local slot = first.slot or ""
        if not seenSlots[slot] then
            seenSlots[slot] = true
            local group = {}
            for _, wantBest in ipairs({ true, false }) do
                for _, item in ipairs(pack.items) do
                    if (item.slot or "") == slot and listed[item] and IsBestShown(item) == wantBest then
                        table.insert(group, item)
                    end
                end
            end
            if #group > 0 then
                table.insert(entries, { kind = "header", text = slot ~= "" and slot or L.GEAR_NO_SLOT })
                for _, item in ipairs(group) do
                    AddItem(entries, item)
                end
            end
        end
    end
    return entries
end

-- One group per source type, in a fixed order, then the items without one.
local function BuildBySource(items)
    local entries = {}
    local function AddGroup(title, matches)
        local group = {}
        for _, item in ipairs(items) do
            if matches(item) then
                table.insert(group, item)
            end
        end
        if #group > 0 then
            table.insert(entries, { kind = "header", text = title })
            for _, item in ipairs(group) do
                AddItem(entries, item)
            end
        end
    end
    local known = {}
    for _, sourceType in ipairs(ns.Gear.SOURCE_ORDER) do
        known[sourceType] = true
        AddGroup(L.SOURCE_TYPES[sourceType], function(item)
            return item.source and item.source.type == sourceType
        end)
    end
    AddGroup(L.SOURCE_NONE, function(item)
        return not (item.source and known[item.source.type])
    end)
    return entries
end

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

-- Rows are shown and hidden here, so a refresh waits until the fight is over.
local function Refresh()
    if not (page and isOpen) or InCombatLockdown() then
        return
    end

    local pack = ns.Packs.GetActive()
    local empty = not pack or #(pack.items or {}) == 0
    page.Placeholder:SetText(pack and L.GEAR_EMPTY or L.GEAR_NO_PACK)
    SetShown(page.Placeholder, empty)
    SetShown(setChoice, not empty)
    SetShown(viewChoice, not empty)
    SetShown(summary, not empty)
    SetShown(list, not empty and view ~= "doll")
    if dollView then
        SetShown(dollView, not empty and view == "doll")
    end
    if empty then
        return
    end

    viewChoice:SetValue(view)
    if view == "doll" and dollView then
        dollView:Refresh()
        summary:SetText(dollView:GetSummary())
        return
    end

    local items = ns.Gear.GetItems(setMode == "chosen" and ns.Profile.Get().sets or nil)
    local collected = 0
    for _, item in ipairs(items) do
        if COLLECTED[ns.Gear.GetItemState(item.id)] then
            collected = collected + 1
        end
    end
    summary:SetText(L.GEAR_SUMMARY:format(collected, #items))
    list:SetData(view == "source" and BuildBySource(items) or BuildBySlot(pack, items))
end

-- The saved view, or the doll.
local function GetSavedView()
    local saved = Widgets.GetSaved("mainWindow").gearView
    for _, id in ipairs(VIEWS) do
        if id == saved then
            return id
        end
    end
    return "doll"
end

local function FillTab()
    if tried or InCombatLockdown() then
        return
    end
    tried = true
    if not Widgets.IsSupported() then
        return
    end

    page = ns.MainWindow.GetTabFrame("gear")

    setChoice = Widgets.CreateChoiceButton(page, function(value)
        setMode = value
        Refresh()
    end)
    setChoice:SetSize(SIZES.tabChoiceWidth, SIZES.buttonHeight)
    setChoice:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
    setChoice:SetOptions({
        { value = "chosen", text = L.GEAR_YOUR_SETS },
        { value = "all", text = L.GEAR_ALL_SETS },
    })

    viewChoice = Widgets.CreateChoiceButton(page, function(value)
        view = value
        Widgets.GetSaved("mainWindow").gearView = value
        Refresh()
    end)
    viewChoice:SetSize(SIZES.viewButtonWidth, SIZES.buttonHeight)
    viewChoice:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, 0)
    local options = {}
    for _, id in ipairs(VIEWS) do
        table.insert(options, { value = id, text = L.GEAR_VIEWS[id] })
    end
    viewChoice:SetOptions(options)

    -- The twink card opens from here, as from /x9 card.
    local cardButton = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    cardButton:SetText(L.CARD_BUTTON)
    Widgets.FitButton(cardButton, { L.CARD_BUTTON }, SIZES.viewButtonWidth)
    cardButton:SetPoint("RIGHT", viewChoice, "LEFT", -SPACE.xs, 0)
    cardButton:SetScript("OnClick", function()
        ns.TwinkCard.Open()
    end)

    summary = page:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    summary:SetPoint("LEFT", setChoice, "RIGHT", SPACE.s, 0)
    summary:SetPoint("RIGHT", cardButton, "LEFT", -SPACE.s, 0)
    summary:SetJustifyH("LEFT")

    list = Widgets.CreateList(page, ROW_HEIGHT, InitRow)
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
    list:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)

    -- The doll, of its own file, built now that every file is loaded.
    dollView = ns.DollView and ns.DollView.Create(page)
    if dollView then
        dollView:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
        dollView:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
        dollView:Hide()
    end
    view = GetSavedView()
    if view == "doll" and not dollView then
        view = "slot"
    end

    page:SetScript("OnShow", function()
        isOpen = true
        Refresh()
    end)
    page:SetScript("OnHide", function()
        isOpen = false
    end)
end

--------------------------------------------------------------------------------
-- Tooltip
--------------------------------------------------------------------------------

-- "x9s: <sets>, <slot>" for a pack item, "x9s: best for <sets>, <slot>" when
-- it is the best pick of a set, else nil.
local function GetTooltipText(itemID)
    local item = ns.Gear.FindItem(itemID)
    if not item then
        return nil
    end
    local parts = {}
    if ns.Gear.IsBest(item) then
        table.insert(parts, L.TOOLTIP_BEST:format(ns.Gear.GetSetTitles(item, item.best)))
    else
        local sets = ns.Gear.GetSetTitles(item)
        if sets ~= "" then
            table.insert(parts, sets)
        end
    end
    if item.slot then
        table.insert(parts, item.slot)
    end
    return L.TOOLTIP_LINE:format(table.concat(parts, L.TOOLTIP_SEPARATOR))
end

-- UNVERIFIED A14: TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType
-- .Item, callback) calls callback(tooltip, data) after an item tooltip is
-- built, with the item ID in data.id, and tooltip:AddLine adds a line.
local function AddItemTooltipLine()
    if not (TooltipDataProcessor and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
        and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item) then
        return
    end
    pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(tooltip, data)
        pcall(function()
            if type(data) ~= "table" or ns.IsSecret(data.id) or type(data.id) ~= "number" then
                return
            end
            local text = GetTooltipText(data.id)
            if text and tooltip and type(tooltip.AddLine) == "function" then
                tooltip:AddLine(text)
            end
        end)
    end)
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon == addonName then
        AddItemTooltipLine()
    end
end)
ns.XPGuard.OnEnterWorld(FillTab)
ns.On("PLAYER_REGEN_ENABLED", function()
    FillTab()
    Refresh()
end)
ns.Route.OnChange(Refresh)
ns.Profile.OnChange(Refresh)
ns.Packs.OnNameLoaded(Refresh)
