-- The export window: the measured values as plain text to copy out of the game.
--
-- The text separates its fields with tabs, which the game's fonts draw as
-- boxes. So the window has two edit boxes: "view", which shows the text with
-- " | " in place of each tab, and "box", which holds the real text, is
-- invisible and takes the keyboard. Ctrl+C copies the real text. Because the
-- game's own selection cannot be seen then, a tint and the line above the text
-- say that everything is selected. Without SetAlpha the real text shows, as
-- before.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

ns.ExportWindow = {}

local WINDOW_NAME = "DressedToTheX9sExportWindow"
local SAVED_NAME = "exportWindow"
local WHEEL_STEP = 40

local window
local box -- the edit box with the real text, the one that is copied
local view -- the edit box the player sees; box itself when it cannot be hidden
local text = "" -- what box holds; typing puts it back

local FIELD_SEPARATOR = " | "

-- The text as the window shows it. Only for the eye: never copied.
local function GetReadable(exported)
    return (exported:gsub("\t", FIELD_SEPARATOR))
end

-- UNVERIFIED NEW: a ScrollFrame and a multi-line EditBox, both without a
-- template, show, scroll and copy long text: the edit box grows with its text
-- as the scroll child, and the methods of the "edit" group in Core\Probe.lua
-- behave as their names say.
local function CreateEditBox(parent)
    local edit = CreateFrame("EditBox", nil, parent)
    edit:SetAutoFocus(false)
    edit:SetMultiLine(true)
    edit:SetMaxLetters(0)
    edit:SetFontObject(Style.FONTS.body)
    edit:SetWidth(1)
    return edit
end

-- UNVERIFIED NEW: an edit box with SetAlpha(0) and without the mouse still
-- takes the keyboard focus, and Ctrl+C copies its selected text, tabs
-- included.
-- onSelected(selected) is called when the text gets selected or not any more.
-- Returns the scroll frame, the visible box and the box that is copied.
local function CreateCopyBox(parent, onSelected)
    local scroll = CreateFrame("ScrollFrame", nil, parent)
    local shown = CreateEditBox(scroll)
    scroll:SetScrollChild(shown)

    local edit = shown
    if shown.SetAlpha then
        edit = CreateEditBox(scroll)
        edit:SetAlpha(0)
        edit:EnableMouse(false)
        edit:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, 0)
        shown:EnableMouse(false) -- a click goes to the scroll frame, which selects
    end

    -- The edit box takes the width of the scroll frame, so lines wrap there.
    scroll:SetScript("OnSizeChanged", function(_, width)
        shown:SetWidth(width)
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

    -- Keeps the cursor in view while it moves. An invisible box has none.
    edit:SetScript("OnCursorChanged", function(_, _, y, _, height)
        if edit ~= shown then
            return
        end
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
        onSelected(true)
    end)
    edit:SetScript("OnEditFocusLost", function()
        onSelected(false)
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
    return scroll, shown, edit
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

    local scroll, tint
    scroll, view, box = CreateCopyBox(content, function(selected)
        if view == box then
            return -- the game shows the selection itself
        end
        hint:SetText(selected and L.EXPORT_SELECTED or L.EXPORT_HINT)
        if selected then
            tint:Show()
        else
            tint:Hide()
        end
    end)
    tint = scroll:CreateTexture(nil, "BACKGROUND")
    Widgets.PaintTexture(tint, "accent", Style.ALPHA.rowHighlight)
    tint:SetPoint("TOPLEFT", scroll, "TOPLEFT", 0, 0)
    tint:SetPoint("BOTTOMRIGHT", scroll, "BOTTOMRIGHT", 0, 0)
    tint:Hide()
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
        if view ~= box then
            view:SetText(GetReadable(text))
        end
        window:Show()
        box:SetFocus()
    end)
end
