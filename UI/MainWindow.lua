-- The main window with its five tabs. Later sprints fill the tabs.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

ns.MainWindow = {}

local SIZES, SPACE = Style.SIZES, Style.SPACE

local WINDOW_NAME = "DressedToTheX9sMainWindow"
local SAVED_NAME = "mainWindow"
local PLACEHOLDER_INSET = SPACE.xxl

local TABS = {
    { key = "route", text = L.TAB_ROUTE },
    { key = "gear", text = L.TAB_GEAR },
    { key = "prep", text = L.TAB_PREP },
    { key = "log", text = L.TAB_LOG },
    { key = "setup", text = L.TAB_SETUP },
}

local window
local buttons = {} -- tab key -> tab button
local pages = {} -- tab key -> content frame

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

-- An unknown key, or none, selects the first tab.
local function SelectTab(key)
    local selected = 1
    for index, tab in ipairs(TABS) do
        if tab.key == key then
            selected = index
        end
    end

    for index, tab in ipairs(TABS) do
        SetShown(pages[tab.key], index == selected)
        if buttons[tab.key].Marker then
            SetShown(buttons[tab.key].Marker, index == selected)
        end
    end

    if PanelTemplates_SetTab then
        PanelTemplates_SetTab(window, selected)
    end
end

local function CreateTabButton(index, tab, previous)
    -- The name lets Blizzard's tab functions find the button.
    local button = CreateFrame("Button", WINDOW_NAME .. "Tab" .. index, window, "PanelTabButtonTemplate")
    button:SetText(tab.text)
    if PanelTemplates_TabResize then
        PanelTemplates_TabResize(button)
    else
        button:SetSize(SIZES.tabFallbackWidth, SIZES.tabFallbackHeight)
    end

    if previous then
        button:SetPoint("TOPLEFT", previous, "TOPRIGHT", SIZES.tabGap, 0)
    else
        button:SetPoint("TOPLEFT", window, "BOTTOMLEFT", SIZES.tabFirstX, SIZES.tabFirstY)
    end

    -- Without Blizzard's selected look: a line under the selected tab.
    if not PanelTemplates_SetTab then
        button.Marker = button:CreateTexture(nil, "OVERLAY")
        Widgets.PaintTexture(button.Marker, "accent")
        button.Marker:SetSize(SIZES.tabMarkerWidth, SIZES.tabMarkerHeight)
        button.Marker:SetPoint("BOTTOM", button, "BOTTOM", 0, SPACE.xs)
    end

    button:SetScript("OnClick", function()
        Widgets.AfterCombat("mainWindowTab", function()
            Widgets.GetSaved(SAVED_NAME).tab = tab.key
            SelectTab(tab.key)
        end)
    end)
    return button
end

local function CreateTabPage()
    local page = CreateFrame("Frame", nil, window.Content)
    page:SetPoint("TOPLEFT", window.Content, "TOPLEFT", 0, 0)
    page:SetPoint("BOTTOMRIGHT", window.Content, "BOTTOMRIGHT", 0, 0)

    -- One sentence when the tab is empty: why, and what to do next. The tab's
    -- own file sets a better one once it is built.
    page.Placeholder = page:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    page.Placeholder:SetPoint("LEFT", page, "LEFT", PLACEHOLDER_INSET, 0)
    page.Placeholder:SetPoint("RIGHT", page, "RIGHT", -PLACEHOLDER_INSET, 0)
    page.Placeholder:SetJustifyH("CENTER")
    page.Placeholder:SetWordWrap(true)
    page.Placeholder:SetText(L.TAB_EMPTY)
    return page
end

local function GetWindow()
    if window then
        return window
    end

    window = Widgets.CreateWindow(WINDOW_NAME, SAVED_NAME, L.ADDON_TITLE, SIZES.mainWindowWidth,
        SIZES.mainWindowHeight)
    local previous
    for index, tab in ipairs(TABS) do
        pages[tab.key] = CreateTabPage()
        buttons[tab.key] = CreateTabButton(index, tab, previous)
        previous = buttons[tab.key]
    end
    PanelTemplates_SetNumTabs(window, #TABS)
    SelectTab(Widgets.GetSaved(SAVED_NAME).tab)

    -- "Report a bug" in the title bar's left end (the portrait is hidden),
    -- clear of the centred title and the close button.
    local bug = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    bug:SetText(L.BUG_BUTTON)
    local width = Widgets.FitButton(bug, { L.BUG_BUTTON }, SIZES.bugButtonMaxWidth)
    bug:SetSize(width, SIZES.bugButtonHeight)
    bug:SetPoint("TOPLEFT", window, "TOPLEFT", SPACE.s, -SPACE.xxs)
    bug:SetScript("OnClick", function()
        ns.BugReport.Open()
    end)
    window.BugButton = bug

    -- "Find" next to it.
    local find = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    find:SetText(L.FIND_BUTTON)
    find:SetSize(Widgets.FitButton(find, { L.FIND_BUTTON }, SIZES.findButtonMaxWidth), SIZES.bugButtonHeight)
    find:SetPoint("LEFT", bug, "RIGHT", SPACE.xs, 0)
    find:SetScript("OnClick", function()
        ns.FindWindow.Open()
    end)
    window.FindButton = find
    return window
end

-- The content frame of one tab: "route", "gear", "prep", "log" or "setup".
-- Hide its Placeholder when you fill it. Call this only after ADDON_LOADED.
function ns.MainWindow.GetTabFrame(key)
    GetWindow()
    return pages[key]
end

function ns.MainWindow.Toggle()
    Widgets.ToggleWindow(WINDOW_NAME, GetWindow)
end

-- Opens the window on one tab, now or after the fight.
function ns.MainWindow.Show(key)
    if not Widgets.IsSupported() then
        return
    end
    Widgets.AfterCombat(WINDOW_NAME, function()
        GetWindow()
        Widgets.GetSaved(SAVED_NAME).tab = key
        SelectTab(key)
        window:Show()
    end)
end
