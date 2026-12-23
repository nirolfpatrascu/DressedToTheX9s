-- Shared building blocks for every window of the addon, and the widget page
-- (/x9 ui) that shows them all.
-- Build widgets only after ADDON_LOADED, because saved positions are read then.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style

local Widgets = {}
ns.Widgets = Widgets

local PADDING = 4
local ICON_SIZE = 16
local TAG_WIDTH = 64
local ROW_BUTTON_WIDTH = 64
local BLACK = { r = 0, g = 0, b = 0 }
local BUTTON_HEIGHT = 22
local BUTTON_TEXT_PADDING = 12 -- on each side of a fitted button's label
local BUTTON_TEXT_PADDING_Y = 5 -- above and below a wrapped label
local FALLBACK_CHAR_WIDTH = 8 -- a generous guess per character when the client cannot measure text
local SCROLL_BAR_WIDTH = 4
local SCROLL_BAR_SPACE = 10 -- kept free on the right of a scroll area's content
local SCROLL_MIN_THUMB = 16
local WHEEL_STEP = 40

-- Whether the client has every widget method of a group in Core\Probe.lua.
-- The group is "basic" when not given: the methods every window calls
-- directly. Prints the first missing one.
local missingMethods = {} -- group -> first missing name, or false when none is missing
function Widgets.IsSupported(group)
    group = group or "basic"
    if missingMethods[group] == nil then
        missingMethods[group] = false
        ns.CheckWidgetMethods(function(name, exists)
            if not exists then
                missingMethods[group] = missingMethods[group] or name
            end
        end, group)
    end
    if missingMethods[group] then
        print(L.UI_UNSUPPORTED:format(missingMethods[group]))
    end
    return not missingMethods[group]
end

-- The saved table of one window or panel, for this character.
function Widgets.GetSaved(name)
    if not ns.charDB then
        return {}
    end
    ns.charDB.ui = ns.charDB.ui or {}
    ns.charDB.ui[name] = ns.charDB.ui[name] or {}
    return ns.charDB.ui[name]
end

--------------------------------------------------------------------------------
-- Combat: nothing is shown, hidden or moved during a fight
--------------------------------------------------------------------------------

local waiting = {} -- name -> change to make after the fight

-- Runs change() now, or after the fight with one chat line. A second change
-- with the same name replaces the first.
function Widgets.AfterCombat(name, change)
    if InCombatLockdown() then
        waiting[name] = change
        print(L.UI_IN_COMBAT)
    else
        change()
    end
end

ns.On("PLAYER_REGEN_ENABLED", function()
    local changes = waiting
    waiting = {}
    for _, change in pairs(changes) do
        change()
    end
end)

-- Opens or closes a window. getWindow() returns it and builds it on first use.
function Widgets.ToggleWindow(globalName, getWindow)
    if not Widgets.IsSupported() then
        return
    end

    local current = _G[globalName]
    local show = not (current and current:IsShown())
    Widgets.AfterCombat(globalName, function()
        local window = getWindow()
        if show then
            window:Show()
        else
            window:Hide()
        end
    end)
end

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

-- Adds a script without replacing the one the template brought along.
local function AddScript(frame, script, handler)
    if frame.HookScript then
        frame:HookScript(script, handler)
    else
        frame:SetScript(script, handler)
    end
end

local function AddSolidTexture(frame, layer, color, alpha)
    local texture = frame:CreateTexture(nil, layer)
    texture:SetColorTexture(color.r, color.g, color.b, alpha)
    return texture
end

-- Blizzard's own small backdrop, or a plain dark background without it.
local function ApplyBackdrop(frame)
    if frame.SetBackdrop and type(BACKDROP_TUTORIAL_16_16) == "table" then
        frame:SetBackdrop(BACKDROP_TUTORIAL_16_16)
    else
        local background = AddSolidTexture(frame, "BACKGROUND", BLACK, 0.8)
        background:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        background:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    end
end

-- Makes a frame movable by drag. Restores its saved scale and position, and
-- saves the position after each drag. frame.locked = true stops dragging.
local function MakeMovable(frame, savedName)
    local saved = Widgets.GetSaved(savedName)

    local function StopDrag()
        if not frame.dragging then
            return
        end
        frame.dragging = false
        frame:SetScript("OnUpdate", nil)
        frame:StopMovingOrSizing()

        local point, _, relativePoint, x, y = frame:GetPoint()
        saved.point, saved.relativePoint, saved.x, saved.y = point, relativePoint, x, y
    end

    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function()
        if frame.locked or InCombatLockdown() then
            return
        end
        frame.dragging = true
        frame:StartMoving()
        -- Let go when a fight starts during the drag.
        frame:SetScript("OnUpdate", function()
            if InCombatLockdown() then
                StopDrag()
            end
        end)
    end)
    frame:SetScript("OnDragStop", StopDrag)

    if saved.scale then
        frame:SetScale(saved.scale)
    end
    if saved.point then
        frame:SetPoint(saved.point, UIParent, saved.relativePoint, saved.x, saved.y)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
end

--------------------------------------------------------------------------------
-- Panel
--------------------------------------------------------------------------------

-- A small movable panel that remembers its place and scale under its name.
--   panel:SetLocked(locked)      stops or allows dragging
--   panel:SetPanelScale(scale)   sets and saves the scale
--   panel:SetDefaultPoint(...)   like SetPoint, used until the player moves it
local panels = {} -- name -> panel

-- Space a panel keeps around its title. Content starts PANEL_PADDING +
-- PANEL_TITLE_HEIGHT below the panel's top edge.
Widgets.PANEL_PADDING = 8
Widgets.PANEL_TITLE_HEIGHT = 14

-- The global frame name of a panel, so /fstack names it: "guard" gives
-- DressedToTheX9sGuard.
local function GetPanelFrameName(name)
    return "DressedToTheX9s" .. name:sub(1, 1):upper() .. name:sub(2)
end

-- UNVERIFIED NEW: GameTooltip:AddLine(text, r, g, b, wrap) wraps a long line
-- when wrap is true. Without it the tooltip is only wider.
-- The panel's tooltip: its title, what it does, how to move it and how to hide
-- it, then the lines panel:AddTooltipLines(addLine) adds, if it has that.
local function ShowPanelTooltip(panel)
    if InCombatLockdown() or not panel.help then
        return
    end
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine) then
        return
    end
    local color = Style.COLORS.body
    local function AddLine(text)
        GameTooltip:AddLine(text, color.r, color.g, color.b, true)
    end

    GameTooltip:SetOwner(panel, "ANCHOR_RIGHT")
    GameTooltip:SetText(panel.help.title)
    for _, line in ipairs(panel.help.lines) do
        AddLine(line)
    end
    if panel.AddTooltipLines then
        panel:AddTooltipLines(AddLine)
    end
    GameTooltip:Show()
end

local function HidePanelTooltip()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

-- The saved scale of a panel, 1 when none was set.
function Widgets.GetPanelScale(name)
    return Widgets.GetSaved(name).scale or 1
end

-- Saves a panel's scale and applies it, now or after the fight. A panel not
-- built yet takes it when it is built.
function Widgets.SetPanelScale(name, scale)
    Widgets.GetSaved(name).scale = scale
    if panels[name] then
        Widgets.AfterCombat("scale:" .. name, function()
            panels[name]:SetPanelScale(scale)
        end)
    end
end

-- The panel starts hidden: show it once it is filled, so a panel that fails
-- to build never stands empty on the screen.
-- help = { title = text, lines = { what it does, how to move it, how to hide it } }
-- puts the title at the top (panel.Title, its text may change later) and
-- gives the panel a tooltip.
function Widgets.CreatePanel(name, parent, help)
    local panel = CreateFrame("Frame", GetPanelFrameName(name), parent or UIParent, "BackdropTemplate")
    panel:Hide()
    panels[name] = panel
    panel:SetSize(200, 50)
    ApplyBackdrop(panel)
    MakeMovable(panel, name)

    if help then
        panel.help = help
        panel.Title = panel:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
        panel.Title:SetPoint("TOPLEFT", panel, "TOPLEFT", Widgets.PANEL_PADDING, -Widgets.PANEL_PADDING)
        panel.Title:SetPoint("RIGHT", panel, "RIGHT", -Widgets.PANEL_PADDING, 0)
        panel.Title:SetJustifyH("LEFT")
        panel.Title:SetWordWrap(false)
        panel.Title:SetText(help.title)
        AddScript(panel, "OnEnter", ShowPanelTooltip)
        AddScript(panel, "OnLeave", HidePanelTooltip)
    end

    function panel:SetLocked(locked)
        self.locked = locked
    end

    function panel:SetPanelScale(scale)
        Widgets.GetSaved(name).scale = scale
        self:SetScale(scale)
    end

    function panel:SetDefaultPoint(...)
        if not Widgets.GetSaved(name).point then
            self:ClearAllPoints()
            self:SetPoint(...)
        end
    end

    return panel
end

--------------------------------------------------------------------------------
-- Tag and row
--------------------------------------------------------------------------------

-- The small label that says how much a number can be trusted.
--   tag:SetStatus(status)
function Widgets.CreateTag(parent, status)
    local tag = CreateFrame("Frame", nil, parent)
    tag:SetSize(TAG_WIDTH, 14)
    tag.Text = tag:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    tag.Text:SetPoint("LEFT", tag, "LEFT", 0, 0)

    function tag:SetStatus(newStatus)
        local style = Style.STATUSES[newStatus] or Style.STATUSES.unknown
        self.Text:SetText(style.word)
        self.Text:SetTextColor(style.color.r, style.color.g, style.color.b)
    end

    tag:SetStatus(status)
    return tag
end

-- Turns a plain frame into a list row.
local function AddRowParts(row)
    local icon = AddSolidTexture(row, "ARTWORK", Style.COLORS.disabled, 0.4)
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("LEFT", row, "LEFT", PADDING, 0)

    local right = row:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    right:SetJustifyH("RIGHT")
    right:SetPoint("RIGHT", row, "RIGHT", -PADDING, 0)

    local left = row:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    left:SetJustifyH("LEFT")
    left:SetWordWrap(false)
    left:SetPoint("LEFT", icon, "RIGHT", PADDING, 0)
    left:SetPoint("RIGHT", right, "LEFT", -PADDING, 0)

    function row:SetLeft(text)
        left:SetText(text)
    end

    function row:SetRight(text)
        right:SetText(text)
    end

    -- nil returns to the body colour
    function row:SetLeftColor(color)
        color = color or Style.COLORS.body
        left:SetTextColor(color.r, color.g, color.b)
    end

    -- nil removes the icon slot
    function row:SetIcon(texture)
        if texture then
            icon:SetTexture(texture)
            icon:Show()
            left:SetPoint("LEFT", icon, "RIGHT", PADDING, 0)
        else
            icon:Hide()
            left:SetPoint("LEFT", self, "LEFT", PADDING, 0)
        end
    end

    local hasTag, hasButton = false, false

    -- From the right edge: the button, the tag, then the right text.
    local function Arrange()
        local edge, edgePoint = row, "RIGHT"
        if hasButton then
            row.Button:ClearAllPoints()
            row.Button:SetPoint("RIGHT", edge, edgePoint, -PADDING, 0)
            edge, edgePoint = row.Button, "LEFT"
        end
        if hasTag then
            row.Tag:ClearAllPoints()
            row.Tag:SetPoint("RIGHT", edge, edgePoint, -PADDING, 0)
            edge, edgePoint = row.Tag, "LEFT"
        end
        right:SetPoint("RIGHT", edge, edgePoint, -PADDING, 0)
    end

    -- nil removes the tag
    function row:SetTag(status)
        hasTag = status ~= nil
        if status then
            if not self.Tag then
                self.Tag = Widgets.CreateTag(self, status)
            end
            self.Tag:SetStatus(status)
            self.Tag:Show()
        elseif self.Tag then
            self.Tag:Hide()
        end
        Arrange()
    end

    -- A small button at the right end. nil text removes it.
    function row:SetButton(text, onClick)
        hasButton = text ~= nil
        if text then
            if not self.Button then
                self.Button = CreateFrame("Button", nil, self, "UIPanelButtonTemplate")
                self.Button:SetSize(ROW_BUTTON_WIDTH, ICON_SIZE + 2)
            end
            self.Button:SetText(text)
            self.Button:SetScript("OnClick", onClick)
            self.Button:Show()
        elseif self.Button then
            self.Button:Hide()
        end
        Arrange()
    end
end

-- One list row: icon slot, left text, right text, optional tag and button.
-- The icon slot is an empty grey square until row:SetIcon is called.
function Widgets.CreateRow(parent)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(200, 18)
    AddRowParts(row)
    return row
end

--------------------------------------------------------------------------------
-- Bar
--------------------------------------------------------------------------------

-- A status bar.
--   bar:SetValue(current, max)
--   bar:SetState(state)   a guard state of ns.Style, or nil for a neutral bar
function Widgets.CreateBar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetSize(200, 14)

    local background = AddSolidTexture(bar, "BACKGROUND", BLACK, 0.6)
    background:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    background:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 0, 0)

    local fill = bar:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    fill:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)

    bar.Text = bar:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    bar.Text:SetPoint("CENTER", bar, "CENTER", 0, 0)

    local fraction = 0
    local function UpdateFill()
        local width = bar:GetWidth() * fraction
        if width > 0 then
            fill:SetWidth(width)
            fill:Show()
        else
            fill:Hide()
        end
    end

    function bar:SetValue(current, max)
        fraction = 0
        if max > 0 then
            fraction = math.min(1, math.max(0, current / max))
        end
        UpdateFill()
    end

    function bar:SetState(state)
        local style = Style.GUARD_STATES[state]
        local color = style and style.color or Style.COLORS.disabled
        fill:SetColorTexture(color.r, color.g, color.b, 0.7)
        self.Text:SetText(style and style.word or "")
    end

    bar:SetScript("OnSizeChanged", UpdateFill)
    bar:SetState(nil)
    UpdateFill()
    return bar
end

--------------------------------------------------------------------------------
-- Hold button
--------------------------------------------------------------------------------

-- A button that must be held down for some seconds. onConfirmed() runs once
-- when the time is reached. Releasing early starts over.
--   button:SetSeconds(seconds)   changes the time to hold
function Widgets.CreateHoldButton(parent, seconds, onConfirmed)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(160, 22)

    local fill = AddSolidTexture(button, "BORDER", Style.COLORS.title, 0.4)
    fill:SetPoint("TOPLEFT", button, "TOPLEFT", 3, -3)
    fill:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 3, 3)
    fill:Hide()

    local held = 0

    local function Stop()
        held = 0
        button:SetScript("OnUpdate", nil)
        fill:Hide()
    end

    local function Advance(_, elapsed)
        held = held + elapsed
        if held >= seconds then
            Stop()
            onConfirmed()
        else
            fill:SetWidth((button:GetWidth() - 6) * held / seconds)
            fill:Show()
        end
    end

    AddScript(button, "OnMouseDown", function(_, mouseButton)
        if mouseButton == "LeftButton" then
            held = 0
            button:SetScript("OnUpdate", Advance)
        end
    end)
    AddScript(button, "OnMouseUp", Stop)
    AddScript(button, "OnHide", Stop)

    function button:SetSeconds(newSeconds)
        Stop()
        seconds = newSeconds
    end

    return button
end

--------------------------------------------------------------------------------
-- Fitting a button to its text
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: Button:GetFontString() returns the button's label, the
-- label's GetStringWidth() returns the width its text needs on one line once
-- SetWidth(0) has lifted any width limit, and GetStringHeight() returns the
-- height of the wrapped text after SetWidth(width) and SetWordWrap(true).
-- Returns the label, or nil when the client cannot measure it.
local function GetMeasurableLabel(button)
    local label = button.GetFontString and button:GetFontString()
    if label and label.GetStringWidth and label.GetStringHeight and label.SetWidth then
        return label
    end
    return nil
end

-- A number read from the client, or nil when it is secret or not a number.
local function ReadSize(value)
    if ns.IsSecret(value) or type(value) ~= "number" then
        return nil
    end
    return value
end

-- Sizes a button to the widest of texts plus padding, never wider than
-- maxWidth. A text too wide for that wraps inside the button, which grows
-- taller, so no label runs past its button. The button keeps showing the text
-- it showed before. Returns the width and height. Not for use in combat.
function Widgets.FitButton(button, texts, maxWidth)
    local shownText = button.GetText and button:GetText() or nil
    local room = math.max(1, maxWidth - 2 * BUTTON_TEXT_PADDING)
    local label = GetMeasurableLabel(button)

    local widest = 0
    if label then
        label:SetWidth(0)
        label:SetWordWrap(false)
        for _, text in ipairs(texts) do
            button:SetText(text)
            widest = math.max(widest, ReadSize(label:GetStringWidth()) or #text * FALLBACK_CHAR_WIDTH)
        end
    else
        for _, text in ipairs(texts) do
            widest = math.max(widest, #text * FALLBACK_CHAR_WIDTH)
        end
    end

    local width, height = math.ceil(widest) + 2 * BUTTON_TEXT_PADDING, BUTTON_HEIGHT
    if widest > room then
        width = maxWidth
        if label then
            label:SetWidth(room)
            label:SetWordWrap(true)
            local tallest = 0
            for _, text in ipairs(texts) do
                button:SetText(text)
                tallest = math.max(tallest, ReadSize(label:GetStringHeight()) or 0)
            end
            height = math.max(BUTTON_HEIGHT, math.ceil(tallest) + 2 * BUTTON_TEXT_PADDING_Y)
        end
    end

    button:SetText(shownText or "")
    button:SetSize(width, height)
    return width, height
end

--------------------------------------------------------------------------------
-- Choice button and number field
--------------------------------------------------------------------------------

-- A button that steps through its options, one per click.
--   button:SetOptions(options)   options: list of { value = ..., text = ... }
--   button:SetValue(value)       shows the option with that value
--   button:GetValue()
--   button:Fit(maxWidth)         sizes it to its widest option (Widgets.FitButton),
--                                so a click never needs a new size
-- onChange(value) runs after each click.
function Widgets.CreateChoiceButton(parent, onChange)
    local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(160, 22)

    local options = {}
    local index = 1

    local function ShowOption()
        local option = options[index]
        button:SetText(option and option.text or "")
    end

    function button:SetOptions(newOptions)
        options = newOptions
        index = 1
        ShowOption()
    end

    function button:SetValue(value)
        index = 1
        for optionIndex, option in ipairs(options) do
            if option.value == value then
                index = optionIndex
            end
        end
        ShowOption()
    end

    function button:GetValue()
        return options[index] and options[index].value
    end

    function button:Fit(maxWidth)
        local texts = {}
        for _, option in ipairs(options) do
            table.insert(texts, option.text)
        end
        return Widgets.FitButton(self, texts, maxWidth)
    end

    button:SetScript("OnClick", function()
        if #options == 0 then
            return
        end
        index = index % #options + 1
        ShowOption()
        onChange(options[index].value)
    end)
    return button
end

-- UNVERIFIED NEW: an EditBox without a template takes typed numbers with
-- SetNumeric, fires OnEnterPressed, OnEscapePressed, OnEditFocusGained and
-- OnEditFocusLost, and the methods of the "edit" group in Core\Probe.lua
-- behave as their names say.
-- onCommit(number or nil) runs when the box loses focus, onEscape() on Escape.
-- box.typing is true while the box has the keyboard.
local function CreateNumberBox(parent, onCommit, onEscape)
    local box = CreateFrame("EditBox", nil, parent)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(7)
    box:SetFontObject(Style.FONTS.body)
    box:SetJustifyH("CENTER")
    local background = AddSolidTexture(box, "BACKGROUND", BLACK, 0.5)
    background:SetPoint("TOPLEFT", box, "TOPLEFT", 0, 0)
    background:SetPoint("BOTTOMRIGHT", box, "BOTTOMRIGHT", 0, 0)

    box.typing = false
    box:SetScript("OnEnterPressed", function()
        box:ClearFocus()
    end)
    box:SetScript("OnEscapePressed", function()
        onEscape()
        box:ClearFocus()
    end)
    box:SetScript("OnEditFocusGained", function()
        box.typing = true
    end)
    box:SetScript("OnEditFocusLost", function()
        box.typing = false
        onCommit(tonumber(box:GetText()))
    end)
    return box
end

-- A number field: an edit box for numbers between a minus and a plus button.
--   field:SetValue(number)
--   field:GetValue()
-- maximum may be nil for no upper bound. onChange(value) runs when the player
-- changes the number. When it returns false the value is refused and the
-- field shows the old one again.
-- Check Widgets.IsSupported("edit") before building one.
function Widgets.CreateNumberField(parent, minimum, maximum, step, onChange)
    local field = CreateFrame("Frame", nil, parent)
    field:SetSize(120, 22)

    local minus = CreateFrame("Button", nil, field, "UIPanelButtonTemplate")
    minus:SetSize(22, 22)
    minus:SetPoint("LEFT", field, "LEFT", 0, 0)
    minus:SetText(L.FIELD_MINUS)

    local plus = CreateFrame("Button", nil, field, "UIPanelButtonTemplate")
    plus:SetSize(22, 22)
    plus:SetPoint("RIGHT", field, "RIGHT", 0, 0)
    plus:SetText(L.FIELD_PLUS)

    local value = minimum
    local box

    local function ShowValue()
        box:SetText(tostring(value))
    end

    local function Apply(newValue)
        newValue = math.max(minimum, maximum and math.min(maximum, newValue) or newValue)
        if newValue ~= value and onChange(newValue) ~= false then
            value = newValue
        end
        ShowValue()
    end

    box = CreateNumberBox(field, function(number)
        Apply(number or value)
    end, ShowValue)
    box:SetSize(60, 20)
    box:SetPoint("LEFT", minus, "RIGHT", 4, 0)
    box:SetPoint("RIGHT", plus, "LEFT", -4, 0)

    minus:SetScript("OnClick", function()
        Apply(value - step)
    end)
    plus:SetScript("OnClick", function()
        Apply(value + step)
    end)

    -- While the player types, the new value waits until the box loses focus.
    function field:SetValue(newValue)
        value = newValue
        if not box.typing then
            ShowValue()
        end
    end

    function field:GetValue()
        return value
    end

    ShowValue()
    return field
end

--------------------------------------------------------------------------------
-- List
--------------------------------------------------------------------------------

-- Blizzard's scrolling list. Returns a function that shows an array, or nil
-- when the client lacks a part of it.
local function CreateScrollBox(list, rowHeight, initRow)
    if not (CreateDataProvider and CreateScrollBoxListLinearView
        and ScrollUtil and ScrollUtil.InitScrollBoxListWithScrollBar) then
        return nil
    end

    local view = CreateScrollBoxListLinearView()
    if not (view.SetElementExtent and view.SetElementInitializer) then
        return nil
    end

    local hasBox, scrollBox = pcall(CreateFrame, "Frame", nil, list, "WowScrollBoxList")
    if not hasBox then
        return nil
    end
    local hasBar, scrollBar = pcall(CreateFrame, "EventFrame", nil, list, "MinimalScrollBar")
    if not (hasBar and scrollBox.SetDataProvider) then
        scrollBox:Hide()
        return nil
    end

    scrollBox:SetPoint("TOPLEFT", list, "TOPLEFT", 0, 0)
    scrollBox:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", -18, 0)
    scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", 5, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", 5, 0)

    view:SetElementExtent(rowHeight)
    view:SetElementInitializer("BackdropTemplate", function(row, item)
        if not row.SetLeft then
            AddRowParts(row)
        end
        initRow(row, item)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    return function(array)
        scrollBox:SetDataProvider(CreateDataProvider(array))
    end
end

-- Without the scrolling list: as many of the first rows as fit, and a line
-- that says the list is cut.
local function CreateCutList(list, rowHeight, initRow)
    local rows = {}
    local items = {}

    local notice = list:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    notice:SetPoint("BOTTOM", list, "BOTTOM", 0, 2)

    local function Fill()
        local shown = math.min(#items, math.floor(list:GetHeight() / rowHeight))
        if shown < #items then
            shown = math.max(0, shown - 1) -- room for the notice
            notice:SetText(L.LIST_CUT:format(shown, #items))
            notice:Show()
        else
            notice:Hide()
        end

        for i = 1, shown do
            if not rows[i] then
                rows[i] = Widgets.CreateRow(list)
                rows[i]:SetSize(0, rowHeight) -- the two points below set the width
                rows[i]:SetPoint("TOPLEFT", list, "TOPLEFT", 0, -(i - 1) * rowHeight)
                rows[i]:SetPoint("TOPRIGHT", list, "TOPRIGHT", 0, -(i - 1) * rowHeight)
            end
            initRow(rows[i], items[i])
            rows[i]:Show()
        end
        for i = shown + 1, #rows do
            rows[i]:Hide()
        end
    end

    list:SetScript("OnSizeChanged", Fill)
    return function(array)
        items = array
        Fill()
    end
end

-- A list of rows. initRow(row, item) fills one row (see CreateRow) from one
-- table of the array given to list:SetData(array).
function Widgets.CreateList(parent, rowHeight, initRow)
    local list = CreateFrame("Frame", nil, parent)
    local showArray = CreateScrollBox(list, rowHeight, initRow)
        or CreateCutList(list, rowHeight, initRow)

    function list:SetData(array)
        showArray(array)
    end

    return list
end

--------------------------------------------------------------------------------
-- Scroll area
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: a ScrollFrame without a template scrolls a plain Frame set
-- as its scroll child, clips it to its own edges, and calls OnSizeChanged with
-- its new width; its methods of the "edit" group in Core\Probe.lua behave as
-- their names say.
-- An area for content that may be taller than the space it has. Put the
-- content in area.Child, as wide as area:GetContentWidth(), and call
-- area:SetContentHeight(height) after each layout. Out of combat the mouse
-- wheel scrolls it, and a thin bar on the right shows where you are while the
-- content is taller than the area. onWidthChanged() runs when the area gets a
-- new width, to lay the content out again. Returns nil when the client lacks a
-- part of it.
function Widgets.CreateScrollArea(parent, onWidthChanged)
    local area = CreateFrame("ScrollFrame", nil, parent)
    if not (area.SetScrollChild and area.SetVerticalScroll and area.GetVerticalScroll
        and area.EnableMouseWheel) then
        area:Hide()
        return nil
    end

    local child = CreateFrame("Frame", nil, area)
    child:SetSize(1, 1)
    area:SetScrollChild(child)
    area.Child = child

    local track = AddSolidTexture(area, "BACKGROUND", BLACK, 0.4)
    track:SetWidth(SCROLL_BAR_WIDTH)
    track:SetPoint("TOPRIGHT", area, "TOPRIGHT", 0, 0)
    track:SetPoint("BOTTOMRIGHT", area, "BOTTOMRIGHT", 0, 0)
    local thumbColor = Style.COLORS.title
    local thumb = AddSolidTexture(area, "ARTWORK", thumbColor, 0.8)
    thumb:SetWidth(SCROLL_BAR_WIDTH)

    local contentHeight = 0

    local function GetRange()
        return math.max(0, contentHeight - area:GetHeight())
    end

    local function UpdateBar()
        local range = GetRange()
        if range <= 0 then
            track:Hide()
            thumb:Hide()
            return
        end
        local height = area:GetHeight()
        local thumbHeight = math.max(SCROLL_MIN_THUMB, height * height / contentHeight)
        thumb:ClearAllPoints()
        thumb:SetHeight(thumbHeight)
        thumb:SetPoint("TOPRIGHT", area, "TOPRIGHT", 0, -(height - thumbHeight) * area:GetVerticalScroll() / range)
        track:Show()
        thumb:Show()
    end

    local function ScrollTo(offset)
        area:SetVerticalScroll(math.max(0, math.min(offset, GetRange())))
        UpdateBar()
    end

    function area:GetContentWidth()
        return math.max(0, self:GetWidth() - SCROLL_BAR_SPACE)
    end

    function area:SetContentHeight(height)
        contentHeight = height
        child:SetSize(math.max(1, self:GetContentWidth()), math.max(1, height))
        ScrollTo(self:GetVerticalScroll())
    end

    area:EnableMouseWheel(true)
    area:SetScript("OnMouseWheel", function(_, delta)
        if InCombatLockdown() then
            return
        end
        ScrollTo(area:GetVerticalScroll() - delta * WHEEL_STEP)
    end)
    area:SetScript("OnSizeChanged", function()
        child:SetWidth(math.max(1, area:GetContentWidth()))
        ScrollTo(area:GetVerticalScroll())
        if onWidthChanged then
            onWidthChanged()
        end
    end)

    UpdateBar()
    return area
end

--------------------------------------------------------------------------------
-- Window
--------------------------------------------------------------------------------

-- A standard window: Blizzard border, title and close button. Movable, closed
-- by Escape, hidden at first. window.Content is the area to fill.
function Widgets.CreateWindow(globalName, savedName, title, width, height)
    local window, template
    for _, name in ipairs({ "ButtonFrameTemplate", "PortraitFrameTemplate" }) do
        local created, frame = pcall(CreateFrame, "Frame", globalName, UIParent, name)
        if created then
            window, template = frame, name
            break
        end
    end
    if not window then
        window = CreateFrame("Frame", globalName, UIParent, "BackdropTemplate")
        ApplyBackdrop(window)
    end

    window:Hide()
    window:SetSize(width, height)
    if window.SetToplevel then
        window:SetToplevel(true)
    end

    -- No bottom button bar, no empty strip under the title, no portrait.
    if template == "ButtonFrameTemplate" then
        if ButtonFrameTemplate_HideButtonBar then
            ButtonFrameTemplate_HideButtonBar(window)
        end
        if ButtonFrameTemplate_HideAttic then
            ButtonFrameTemplate_HideAttic(window)
        end
        if ButtonFrameTemplate_HidePortrait then
            ButtonFrameTemplate_HidePortrait(window)
        end
    end

    if window.SetTitle then
        window:SetTitle(title)
    else
        local holder = window.TitleContainer or window
        local text = holder:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
        text:SetPoint("TOP", holder, "TOP", 0, -5)
        text:SetText(title)
    end

    if not window.CloseButton then
        local close = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
        close:SetSize(60, 22)
        close:SetPoint("TOPRIGHT", window, "TOPRIGHT", -4, -4)
        close:SetText(L.UI_CLOSE)
        close:SetScript("OnClick", function()
            window:Hide()
        end)
    end

    window.Content = CreateFrame("Frame", nil, window)
    if window.Inset then
        window.Content:SetPoint("TOPLEFT", window.Inset, "TOPLEFT", 6, -6)
        window.Content:SetPoint("BOTTOMRIGHT", window.Inset, "BOTTOMRIGHT", -6, 6)
    else
        window.Content:SetPoint("TOPLEFT", window, "TOPLEFT", 12, -32)
        window.Content:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -12, 12)
    end

    MakeMovable(window, savedName)
    table.insert(UISpecialFrames, globalName)
    return window
end

--------------------------------------------------------------------------------
-- Widget page, for development
--------------------------------------------------------------------------------

local PAGE_NAME = "DressedToTheX9sWidgetPage"

local function CreatePage()
    local page = Widgets.CreateWindow(PAGE_NAME, "widgetPage", L.PAGE_TITLE, 460, 520)
    local content = page.Content

    local panel = Widgets.CreatePanel("widgetPagePanel", content,
        { title = L.PAGE_PANEL_TITLE, lines = L.PAGE_PANEL_HELP })
    panel:SetSize(220, 2 * Widgets.PANEL_PADDING + 2 * Widgets.PANEL_TITLE_HEIGHT)
    panel:SetDefaultPoint("TOP", content, "TOP", 0, 0)
    local panelText = panel:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    panelText:SetPoint("TOPLEFT", panel.Title, "BOTTOMLEFT", 0, 0)
    panelText:SetText(L.PAGE_PANEL)
    panel:Show()

    -- Each row has its own tag, and a second tag stands next to it.
    local tags = {
        { "measured", "confirmed" },
        { "reported", "baseline" },
        { "conflicting", "unknown" },
    }
    for i, pair in ipairs(tags) do
        local row = Widgets.CreateRow(content)
        row:SetSize(330, 18)
        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -28 - i * 18)
        row:SetLeft(L.PAGE_ROW:format(i))
        row:SetRight(tostring(i * 100))
        row:SetTag(pair[1])
        local tag = Widgets.CreateTag(content, pair[2])
        tag:SetPoint("LEFT", row, "RIGHT", 8, 0)
    end

    for i, state in ipairs({ "safe", "targetReserve", "hardReserve" }) do
        local bar = Widgets.CreateBar(content)
        bar:SetSize(400, 14)
        bar:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -90 - i * 18)
        bar:SetState(state)
        bar:SetValue(i, 3)
    end

    local hold = Widgets.CreateHoldButton(content, 1.5, function()
        print(L.PAGE_CONFIRMED)
    end)
    hold:SetText(L.PAGE_HOLD)
    hold:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -170)

    local list = Widgets.CreateList(content, 18, function(row, item)
        row:SetIcon(nil)
        row:SetLeft(L.PAGE_ROW:format(item.number))
        row:SetRight(tostring(item.number))
    end)
    list:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -204)
    list:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)
    local items = {}
    for i = 1, 50 do
        items[i] = { number = i }
    end
    list:SetData(items)

    return page
end

local page
function Widgets.TogglePage()
    Widgets.ToggleWindow(PAGE_NAME, function()
        page = page or CreatePage()
        return page
    end)
end
