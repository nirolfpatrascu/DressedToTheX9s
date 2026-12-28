-- The Find window: one box to type in and the results of Core\Find.lua
-- under it: steps, items and quests of the active plan, and settings. A
-- result's button opens the tab that shows it. /x9 find opens the window,
-- /x9 find <words> searches at once; the main window's title bar has a
-- button for it.
--
-- UNVERIFIED NEW: a single-line EditBox without a template fires
-- OnTextChanged(self, userInput) as the player types (the multi-line one of
-- the bug report does, on the same "edit" group of Core\Probe.lua). Without
-- edit boxes /x9 find <words> prints the results to chat instead.
-- Built, shown and filled outside combat only.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS, ALPHA = Style.SIZES, Style.SPACE, Style.COLORS, Style.ALPHA

local WINDOW_NAME = "DressedToTheX9sFind"
local SAVED_NAME = "find"

local FindWindow = {}
ns.FindWindow = FindWindow

local window, box, list, status
local query = ""

local function InitRow(row, result)
    row:SetIcon(nil)
    row:SetLeftColor(nil)
    row:SetHighlight(false)
    row:SetHeader(false)
    row:SetLeft(L.FIND_ROW:format(L.FIND_KINDS[result.kind], result.text))
    row:SetRight(result.detail)
    if result.tab then
        row:SetButton(L.FIND_OPEN, function()
            ns.MainWindow.Show(result.tab)
        end)
    else
        row:SetButton(nil)
    end
end

local function Refresh()
    if not window or InCombatLockdown() then
        return
    end
    local results, cut = ns.Find.Search(query)
    if not results then
        status:SetText(L.FIND_HINT:format(ns.Find.MIN_LETTERS))
        list:SetData({})
    elseif #results == 0 then
        status:SetText(L.FIND_NONE:format(query))
        list:SetData({})
    else
        status:SetText((cut and L.FIND_COUNT_CUT or L.FIND_COUNT):format(#results))
        list:SetData(results)
    end
end

local function GetWindow()
    if window then
        return window
    end
    window = Widgets.CreateWindow(WINDOW_NAME, SAVED_NAME, L.FIND_TITLE, SIZES.findWindowWidth,
        SIZES.findWindowHeight)
    local content = window.Content

    box = CreateFrame("EditBox", nil, content)
    box:SetAutoFocus(false)
    box:SetMaxLetters(SIZES.findMaxLetters)
    box:SetFontObject(Style.FONTS.body)
    box:SetJustifyH("LEFT")
    box:SetHeight(SIZES.buttonHeight)
    box:SetPoint("TOPLEFT", content, "TOPLEFT", SPACE.s, -SPACE.xs)
    box:SetPoint("TOPRIGHT", content, "TOPRIGHT", -SPACE.s, -SPACE.xs)
    local background = box:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", box, "TOPLEFT", -SPACE.xs, 0)
    background:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", SPACE.xs, 0)
    background:SetColorTexture(COLORS.black.r, COLORS.black.g, COLORS.black.b, ALPHA.inputBackground)
    box:SetScript("OnTextChanged", function(self)
        query = self:GetText() or ""
        Refresh()
    end)
    box:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
    end)
    box:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)

    status = content:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    status:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -SPACE.xs)
    status:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -SPACE.xs)
    status:SetJustifyH("LEFT")

    list = Widgets.CreateList(content, SIZES.rowHeight, InitRow)
    list:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -SIZES.findTopHeight)
    list:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)

    Widgets.AddScript(window, "OnShow", Refresh)
    return window
end

-- The results as chat lines, for a client without edit boxes.
local function PrintResults(words)
    local results, cut = ns.Find.Search(words)
    if not results then
        print(L.FIND_CHAT_HINT:format(ns.Find.MIN_LETTERS))
        return
    end
    print((#results == 0 and L.FIND_NONE or cut and L.FIND_COUNT_CUT or L.FIND_COUNT):format(
        #results == 0 and words or #results))
    for _, result in ipairs(results) do
        print(L.FIND_CHAT_ROW:format(L.FIND_KINDS[result.kind], result.text, result.detail))
    end
end

-- Opens the window, with words already typed when given (after the fight
-- when in one).
function FindWindow.Open(words)
    words = words or ""
    if not Widgets.IsSupported() then
        return
    end
    if not Widgets.IsSupported("edit") then
        PrintResults(words)
        return
    end
    Widgets.AfterCombat(WINDOW_NAME, function()
        GetWindow()
        if words ~= "" then
            query = words
            box:SetText(words)
        end
        window:Show()
        Refresh()
        box:SetFocus()
    end)
end

-- Names load a moment after they are asked for, and a step changes state:
-- the open window follows.
ns.Route.OnChange(function()
    if window and window:IsShown() then
        Refresh()
    end
end)
