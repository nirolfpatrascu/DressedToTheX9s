-- The export window: the measured values as plain text to copy out of the game.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

ns.ExportWindow = {}

local WINDOW_NAME = "DressedToTheX9sExportWindow"
local SAVED_NAME = "exportWindow"
local WHEEL_STEP = 40

local window
local box -- the edit box
local text = "" -- what the edit box shows; typing puts it back

-- UNVERIFIED NEW: a ScrollFrame and a multi-line EditBox, both without a
-- template, show, scroll and copy long text: the edit box grows with its text
-- as the scroll child, and the methods of the "edit" group in Core\Probe.lua
-- behave as their names say.
local function CreateCopyBox(parent)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetAutoFocus(false)
    edit:SetMultiLine(true)
    edit:SetMaxLetters(0)
    edit:SetFontObject(Style.FONTS.body)
    edit:SetWidth(1)
    scroll:SetScrollChild(edit)

    -- The edit box takes the width of the scroll frame, so lines wrap there.
    scroll:SetScript("OnSizeChanged", function(_, width)
        edit:SetWidth(width)
    end)

    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        local offset = scroll:GetVerticalScroll() - delta * WHEEL_STEP
        offset = math.max(0, math.min(offset, scroll:GetVerticalScrollRange()))
        scroll:SetVerticalScroll(offset)
    end)
    scroll:SetScript("OnMouseDown", function()
        edit:SetFocus()
    end)

    -- Keeps the cursor in view while it moves.
    edit:SetScript("OnCursorChanged", function(_, _, y, _, height)
        local top = -y
        local offset = scroll:GetVerticalScroll()
        local visible = scroll:GetHeight()
        if top < offset then
            scroll:SetVerticalScroll(top)
        elseif top + height > offset + visible then
            scroll:SetVerticalScroll(math.min(top + height - visible, scroll:GetVerticalScrollRange()))
        end
    end)

    edit:SetScript("OnEditFocusGained", function()
        edit:HighlightText()
    end)
    edit:SetScript("OnTextChanged", function(_, userInput)
        if userInput then
            edit:SetText(text)
            edit:HighlightText()
        end
    end)
    edit:SetScript("OnEscapePressed", function()
        edit:ClearFocus()
        Widgets.AfterCombat(WINDOW_NAME, function()
            window:Hide()
        end)
    end)
    return scroll, edit
end

local function GetWindow()
    if window then
        return window
    end
    window = Widgets.CreateWindow(WINDOW_NAME, SAVED_NAME, L.EXPORT_TITLE, 560, 420 + ns.Feedback.GetHeight())
    local content = window.Content

    local hint = content:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    hint:SetPoint("TOPLEFT", content, "TOPLEFT", 2, -2)
    hint:SetText(L.EXPORT_HINT)

    local scroll
    scroll, box = CreateCopyBox(content)
    scroll:SetPoint("TOPLEFT", content, "TOPLEFT", 2, -20)
    scroll:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -2, 2 + ns.Feedback.GetHeight())
    ns.Feedback.AddLines(content)
    return window
end

-- Opens the window with fresh text, or shows the fresh text if it is open.
function ns.ExportWindow.Open()
    if not (Widgets.IsSupported() and Widgets.IsSupported("edit")) then
        return
    end
    Widgets.AfterCombat(WINDOW_NAME, function()
        GetWindow()
        text = ns.Measure.BuildExport()
        box:SetText(text)
        window:Show()
        box:SetFocus()
    end)
end
