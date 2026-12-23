-- Fills the "XP log" tab of the main window.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local ROW_HEIGHT = SIZES.rowHeight

local tried = false
local page, total, list
local isOpen = false

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

local function FormatTime(when)
    if date then
        return date(L.LOG_TIME_FORMAT, when)
    end
    return tostring(when)
end

-- The quest title or ID, the area, or the zone.
local function GetDetail(entry)
    if entry.source == "quest" then
        local title = entry.questID and C_QuestLog.GetTitleForQuestID(entry.questID)
        return title or tostring(entry.questID or "")
    elseif entry.source == "discovery" then
        return entry.area or ""
    end
    return entry.zone or ""
end

local function InitRow(row, entry)
    local amount = entry.uncertain and L.LOG_AMOUNT_UNCERTAIN or L.LOG_AMOUNT
    row:SetIcon(nil)
    row:SetLeft(L.LOG_ROW:format(FormatTime(entry.time), L.LOG_SOURCES[entry.source], GetDetail(entry)))
    row:SetRight(amount:format(entry.amount, entry.level))
end

-- Rows are shown and hidden here, so a refresh waits until the fight is over.
local function Refresh()
    if not isOpen or InCombatLockdown() then
        return
    end

    local entries = ns.Log.GetEntries()
    local empty = #entries == 0
    page.Placeholder:SetText(L.LOG_EMPTY)
    SetShown(page.Placeholder, empty)
    SetShown(total, not empty)
    SetShown(list, not empty)
    if empty then
        return
    end

    local newestFirst = {}
    local sums = { quest = 0, discovery = 0, kill = 0, unknown = 0 }
    for i = #entries, 1, -1 do
        local entry = entries[i]
        table.insert(newestFirst, entry)
        sums[entry.source] = sums[entry.source] + entry.amount
    end

    total:SetText(L.LOG_TOTAL:format(#entries, sums.quest, sums.discovery, sums.kill, sums.unknown))
    list:SetData(newestFirst)
end

local function FillTab()
    if tried or InCombatLockdown() then
        return
    end
    tried = true
    if not Widgets.IsSupported() then
        return
    end

    page = ns.MainWindow.GetTabFrame("log")
    page.Placeholder:SetText(L.LOG_EMPTY)

    total = page:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    total:SetPoint("TOPLEFT", page, "TOPLEFT", SPACE.xs, -SPACE.xxs)

    local export = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    export:SetSize(SIZES.exportButtonWidth, SIZES.smallButtonHeight)
    export:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, 0)
    export:SetText(L.EXPORT_BUTTON)
    export:SetScript("OnClick", function()
        ns.ExportWindow.Open()
    end)

    list = Widgets.CreateList(page, ROW_HEIGHT, InitRow)
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -SIZES.tabSummaryOffset)
    list:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)

    page:SetScript("OnShow", function()
        isOpen = true
        Refresh()
    end)
    page:SetScript("OnHide", function()
        isOpen = false
    end)
end

ns.XPGuard.OnEnterWorld(FillTab)
ns.Log.OnEntry(Refresh)
ns.On("PLAYER_REGEN_ENABLED", function()
    FillTab()
    Refresh()
end)
