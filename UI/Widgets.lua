-- Shared building blocks for every window of the addon, and the widget page
-- (/x9 ui) that shows them all.
-- Build widgets only after ADDON_LOADED, because saved positions are read then.
-- Every size, gap, colour and time comes from UI\Style.lua.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local SIZES, SPACE, ALPHA, COLORS = Style.SIZES, Style.SPACE, Style.ALPHA, Style.COLORS

local Widgets = {}
ns.Widgets = Widgets

local PADDING = SPACE.xs
local ICON_SIZE = SIZES.iconSmall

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
-- Colours that follow the theme
--------------------------------------------------------------------------------

-- region -> { role, alpha, text }: everything painted with a colour role, so
-- a theme change paints it again. Colour changes are allowed in combat.
local painted = setmetatable({}, { __mode = "k" })

local function ApplyPaint(region, entry)
    local color = COLORS[entry.role]
    if entry.text then
        region:SetTextColor(color.r, color.g, color.b)
    else
        region:SetColorTexture(color.r, color.g, color.b, entry.alpha or color.a or 1)
    end
end

-- Colours a texture with a role of Style.COLORS (and an optional alpha).
function Widgets.PaintTexture(texture, role, alpha)
    painted[texture] = { role = role, alpha = alpha }
    ApplyPaint(texture, painted[texture])
end

-- Colours a font string with a role of Style.COLORS.
function Widgets.PaintText(text, role)
    painted[text] = { role = role, text = true }
    ApplyPaint(text, painted[text])
end

local redrawLists = setmetatable({}, { __mode = "k" }) -- lists to fill again on a theme change

Style.OnThemeChange(function()
    for region, entry in pairs(painted) do
        ApplyPaint(region, entry)
    end
    -- List rows take their colours when they are filled.
    Widgets.AfterCombat("themeLists", function()
        for list in pairs(redrawLists) do
            list:Redraw()
        end
    end)
end)

--------------------------------------------------------------------------------
-- Animations
--------------------------------------------------------------------------------

-- UNVERIFIED UI02: SetAlpha on frames and textures changes how opaque they
-- are. Without it the region stays fully visible.
local function SetAlpha(region, alpha)
    if region.SetAlpha then
        region:SetAlpha(alpha)
    end
end

-- UNVERIFIED UI01: region:CreateAnimationGroup(), group:CreateAnimation
-- ("Alpha"), SetFromAlpha, SetToAlpha, SetDuration, SetLooping("BOUNCE"),
-- Play, Stop and the OnFinished script behave as in the retail client.
-- Returns the group and its alpha animation, made once per region and key,
-- or nil when the client has no animations.
local function GetAlphaAnimation(region, key)
    region.x9Animations = region.x9Animations or {}
    local parts = region.x9Animations[key]
    if parts ~= nil then
        return parts or nil
    end
    region.x9Animations[key] = false
    if not (region.CreateAnimationGroup and region.SetAlpha) then
        return nil
    end
    local madeGroup, group = pcall(region.CreateAnimationGroup, region)
    if not (madeGroup and group and group.CreateAnimation and group.Play and group.Stop and group.SetScript) then
        return nil
    end
    local madeAnimation, animation = pcall(group.CreateAnimation, group, "Alpha")
    if not (madeAnimation and animation and animation.SetFromAlpha and animation.SetToAlpha
        and animation.SetDuration) then
        return nil
    end
    parts = { group = group, animation = animation }
    region.x9Animations[key] = parts
    return parts
end

-- UNVERIFIED UI09: the event PLAYER_REGEN_DISABLED fires when a fight starts.
-- Returns whether the client knows the event.
local function WatchFightStart(handler)
    return (pcall(ns.On, "PLAYER_REGEN_DISABLED", handler))
end

local fades = {} -- handle -> true, while running
local pulses = {} -- handle -> true, while wanted

-- Fades a region from one alpha to another and calls onDone() at the end.
-- With animations off, in combat, or without the animation methods, the
-- region takes its final alpha and onDone() runs at once. Returns a handle:
-- handle:Stop() ends it in its final state.
function Widgets.Fade(region, fromAlpha, toAlpha, seconds, onDone)
    if region.x9FadeHandle then
        region.x9FadeHandle:Stop()
    end
    local handle, finished = {}, false
    local parts

    local function Finish()
        if finished then
            return
        end
        finished = true
        fades[handle] = nil
        region.x9FadeHandle = nil
        SetAlpha(region, toAlpha)
        if onDone then
            onDone()
        end
    end

    function handle:Stop()
        if parts and not finished then
            parts.group:Stop()
        end
        Finish()
    end

    parts = Style.AnimationsOn() and GetAlphaAnimation(region, "fade") or nil
    if not parts then
        Finish()
        return handle
    end
    region.x9FadeHandle = handle
    fades[handle] = true
    parts.animation:SetFromAlpha(fromAlpha)
    parts.animation:SetToAlpha(toAlpha)
    parts.animation:SetDuration(seconds)
    parts.group:SetScript("OnFinished", Finish)
    SetAlpha(region, fromAlpha)
    parts.group:Play()
    return handle
end

local fightStartKnown -- set below, once the pulse functions exist

local function StartPulse(handle)
    local pulse = handle.pulse
    if pulse.playing or not (fightStartKnown and Style.AnimationsOn()) then
        return
    end
    local parts = GetAlphaAnimation(pulse.region, "pulse")
    if not (parts and parts.group.SetLooping) then
        return
    end
    parts.animation:SetFromAlpha(1)
    parts.animation:SetToAlpha(pulse.low)
    parts.animation:SetDuration(pulse.seconds / 2) -- there and back is one period
    parts.group:SetLooping("BOUNCE")
    parts.group:Play()
    pulse.playing = true
end

local function RestPulse(handle)
    local pulse = handle.pulse
    local parts = pulse.playing and GetAlphaAnimation(pulse.region, "pulse")
    if parts then
        parts.group:Stop()
    end
    pulse.playing = false
    SetAlpha(pulse.region, 1)
end

-- Pulses a region's alpha between 1 and lowAlpha, one period every seconds.
-- Never in combat, never with animations off, and never at all when the
-- client cannot say that a fight starts: the region then stays fully
-- visible. Returns a handle: handle:Stop() ends it and leaves the region
-- fully visible.
function Widgets.Pulse(region, lowAlpha, seconds)
    local handle = { pulse = { region = region, low = lowAlpha, seconds = seconds, playing = false } }
    function handle:Stop()
        pulses[handle] = nil
        RestPulse(handle)
    end
    pulses[handle] = true
    StartPulse(handle)
    return handle
end

-- A fight starts: every animation rests in its final, fully visible state.
fightStartKnown = WatchFightStart(function()
    for handle in pairs(fades) do
        handle:Stop()
    end
    for handle in pairs(pulses) do
        RestPulse(handle)
    end
end)

ns.On("PLAYER_REGEN_ENABLED", function()
    for handle in pairs(pulses) do
        StartPulse(handle)
    end
end)

Style.OnAnimationsChange(function(on)
    for handle in pairs(fades) do
        handle:Stop()
    end
    for handle in pairs(pulses) do
        if on then
            StartPulse(handle)
        else
            RestPulse(handle)
        end
    end
end)

--------------------------------------------------------------------------------
-- Compact mode: the strip in place of the guard display and the tracker
--------------------------------------------------------------------------------

local compactHandlers = {}

function Widgets.IsCompact()
    return Widgets.GetSaved("compact").on == true
end

-- Calls handler() after compact mode is switched (outside combat).
function Widgets.OnCompactChange(handler)
    table.insert(compactHandlers, handler)
end

-- Saves the switch now; the panels change now, or after the fight with one
-- chat line.
function Widgets.SetCompact(on)
    Widgets.GetSaved("compact").on = on and true or false
    Widgets.AfterCombat("compact", function()
        for _, handler in ipairs(compactHandlers) do
            handler()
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
Widgets.AddScript = AddScript

-- A texture coloured with a theme role of Style.COLORS: painted again when
-- the theme changes.
local function AddPaintedTexture(frame, layer, role, alpha)
    local texture = frame:CreateTexture(nil, layer)
    Widgets.PaintTexture(texture, role, alpha)
    return texture
end

-- A texture in a fixed colour (one that no theme changes).
local function AddSolidTexture(frame, layer, color, alpha)
    local texture = frame:CreateTexture(nil, layer)
    texture:SetColorTexture(color.r, color.g, color.b, alpha or color.a or 1)
    return texture
end

local function FillFrame(region, frame)
    region:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    region:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
end

-- Blizzard's own small backdrop for a window without a template, or the
-- theme's panel background without it.
local function ApplyBackdrop(frame)
    if frame.SetBackdrop and type(BACKDROP_TUTORIAL_16_16) == "table" then
        frame:SetBackdrop(BACKDROP_TUTORIAL_16_16)
    else
        FillFrame(AddPaintedTexture(frame, "BACKGROUND", "panelBackground"), frame)
    end
end

-- Makes a frame movable by drag. Restores its saved scale and position, and
-- saves the position after each drag. frame.locked = true stops dragging.
-- Rewrites a saved place that hangs from the frame's middle or bottom so it
-- hangs from the top edge, at the same spot: the frame then grows downwards.
local function AnchorByTop(frame, saved)
    local point = saved.point
    local height = frame:GetHeight()
    if type(point) ~= "string" or point:sub(1, 3) == "TOP" or ns.IsSecret(height) or type(height) ~= "number" then
        return
    end
    local isBottom = point:sub(1, 6) == "BOTTOM"
    local side = point == "CENTER" and "" or (point:gsub("BOTTOM", ""))
    saved.point = "TOP" .. side
    saved.y = (saved.y or 0) + (isBottom and height or height / 2)
    frame:ClearAllPoints()
    frame:SetPoint(saved.point, UIParent, saved.relativePoint, saved.x, saved.y)
end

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
        if frame.x9GrowsDown then
            AnchorByTop(frame, saved)
        end
    end

    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    local function StartDrag()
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
    end
    frame:SetScript("OnDragStart", StartDrag)
    frame:SetScript("OnDragStop", StopDrag)
    frame.x9StartDrag, frame.x9StopDrag = StartDrag, StopDrag -- for its sections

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
--   panel:SetLocked(locked)        stops or allows dragging
--   panel:SetPanelScale(scale)     sets and saves the scale
--   panel:SetDefaultPoint(...)     like SetPoint, used until the player moves it
--   panel:SetBorderState(state)    nil for the theme's border, or a guard state
local panels = {} -- name -> panel or window
local scaleHandlers = {}

-- Space a panel keeps around its title. Content starts PANEL_PADDING +
-- PANEL_TITLE_HEIGHT below the panel's top edge.
Widgets.PANEL_PADDING = SPACE.m
Widgets.PANEL_TITLE_HEIGHT = SIZES.panelTitleHeight

-- The border colour role of each guard state: amber in the target reserve,
-- red in the hard reserve and past the target, the theme's border otherwise.
local BORDER_ROLES = { targetReserve = "caution", hardReserve = "danger", pastTarget = "danger" }

-- The global frame name of a panel, so /fstack names it: "guard" gives
-- DressedToTheX9sGuard.
local function GetPanelFrameName(name)
    return "DressedToTheX9s" .. name:sub(1, 1):upper() .. name:sub(2)
end

-- UNVERIFIED NEW: GameTooltip:AddLine(text, r, g, b, wrap) wraps a long line
-- when wrap is true. Without it the tooltip is only wider.
-- The panel's tooltip: its title, the lines panel:AddTooltipContent(addLine)
-- adds first (the full text of what it shows), what it does, how to move it
-- and how to hide it, then the lines panel:AddTooltipLines(addLine) adds.
local function ShowPanelTooltip(panel)
    if InCombatLockdown() or not panel.help then
        return
    end
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine) then
        return
    end
    local color = COLORS.body
    local function AddLine(text)
        GameTooltip:AddLine(text, color.r, color.g, color.b, true)
    end

    GameTooltip:SetOwner(panel, "ANCHOR_RIGHT")
    GameTooltip:SetText(panel.help.title)
    if panel.AddTooltipContent then
        panel:AddTooltipContent(AddLine)
    end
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

-- The saved scale of a panel or window, 1 when none was set.
function Widgets.GetPanelScale(name)
    return Widgets.GetSaved(name).scale or 1
end

-- Calls handler(name, scale) after a scale is saved.
function Widgets.OnPanelScaleChange(handler)
    table.insert(scaleHandlers, handler)
end

-- Saves a panel's or window's scale and applies it, now or after the fight.
-- One not built yet takes it when it is built.
function Widgets.SetPanelScale(name, scale)
    Widgets.GetSaved(name).scale = scale
    Widgets.AfterCombat("scale:" .. name, function()
        if panels[name] then
            panels[name]:SetPanelScale(scale)
        end
        for _, handler in ipairs(scaleHandlers) do
            handler(name, scale)
        end
    end)
end

-- The background and the four border edges of a panel, in the theme's
-- colours. The edges sit in panel.Border, a frame of their own, so a pulse
-- can fade the border alone.
local function AddPanelLook(panel)
    FillFrame(AddPaintedTexture(panel, "BACKGROUND", "panelBackground"), panel)

    local border = CreateFrame("Frame", nil, panel)
    FillFrame(border, panel)
    panel.Border = border
    panel.Edges = {}
    local width = SIZES.borderWidth
    local sides = {
        { "TOPLEFT", "TOPRIGHT", nil, width },
        { "BOTTOMLEFT", "BOTTOMRIGHT", nil, width },
        { "TOPLEFT", "BOTTOMLEFT", width, nil },
        { "TOPRIGHT", "BOTTOMRIGHT", width, nil },
    }
    for _, side in ipairs(sides) do
        local edge = AddPaintedTexture(border, "BORDER", "panelBorder")
        edge:SetPoint(side[1], border, side[1], 0, 0)
        edge:SetPoint(side[2], border, side[2], 0, 0)
        if side[3] then
            edge:SetWidth(side[3])
        else
            edge:SetHeight(side[4])
        end
        table.insert(panel.Edges, edge)
    end
end

Widgets.AddPanelLook = AddPanelLook -- the twink card draws its layout with it

-- UNVERIFIED UI05 (in the atlas list of Core\Probe.lua). Without it the icon is
-- drawn: three short bars, the usual sign for a menu.
local SETTINGS_ATLASES = { "GM-icon-settings" }

local function ShowSettingsTooltip(button)
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine) then
        return
    end
    local color = COLORS.body
    GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
    GameTooltip:SetText(L.PANEL_SETTINGS_TITLE)
    GameTooltip:AddLine(L.PANEL_SETTINGS_TIP, color.r, color.g, color.b, true)
    GameTooltip:Show()
end

-- The small button at the right end of a panel's title line: it opens the main
-- window on the Setup tab, after the fight when in one. The icon sits at its
-- right end; the space left of the icon belongs to it too.
local function CreateSettingsButton(panel)
    local button = CreateFrame("Button", nil, panel)
    local icon = SIZES.panelSettingsIcon
    button:SetSize(icon + SPACE.xs, SIZES.panelTitleHeight)
    local atlas = Widgets.FindAtlas(SETTINGS_ATLASES)
    local art = button:CreateTexture(nil, "ARTWORK")
    if atlas and art.SetAtlas then
        art:SetSize(icon, icon)
        art:SetPoint("RIGHT", button, "RIGHT", 0, 0)
        art:SetAtlas(atlas)
    else
        art:Hide()
        local thick = SIZES.panelSettingsBar
        for index = -1, 1 do
            local bar = button:CreateTexture(nil, "ARTWORK")
            bar:SetSize(icon, thick)
            bar:SetPoint("RIGHT", button, "RIGHT", 0, index * 2 * thick)
            Widgets.PaintTexture(bar, "accent")
        end
    end
    button:EnableMouse(true)
    button:SetScript("OnClick", function()
        if InCombatLockdown() then
            print(L.UI_IN_COMBAT)
        end
        ns.MainWindow.Show("setup")
    end)
    button:SetScript("OnEnter", ShowSettingsTooltip)
    button:SetScript("OnLeave", HidePanelTooltip)
    return button
end

-- The panel starts hidden: show it once it is filled, so a panel that fails
-- to build never stands empty on the screen.
-- help = { title = text, lines = { what it does, how to move it, how to hide it } }
-- puts the title at the top (panel.Title, its text may change later) and
-- gives the panel a tooltip and the settings button at the end of the title
-- line (panel.SettingsButton).
function Widgets.CreatePanel(name, parent, help)
    local panel = CreateFrame("Frame", GetPanelFrameName(name), parent or UIParent)
    panel:Hide()
    panels[name] = panel
    panel:SetSize(SIZES.panelDefaultWidth, SIZES.panelDefaultHeight)
    AddPanelLook(panel)
    MakeMovable(panel, name)

    if help then
        panel.help = help
        panel.Title = panel:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
        panel.Title:SetPoint("TOPLEFT", panel, "TOPLEFT", Widgets.PANEL_PADDING, -Widgets.PANEL_PADDING)
        panel.SettingsButton = CreateSettingsButton(panel)
        panel.SettingsButton:SetPoint("RIGHT", panel, "TOPRIGHT", -Widgets.PANEL_PADDING,
            -Widgets.PANEL_PADDING - Widgets.PANEL_TITLE_HEIGHT / 2)
        panel.Title:SetPoint("RIGHT", panel.SettingsButton, "LEFT", 0, 0)
        panel.Title:SetJustifyH("LEFT")
        panel.Title:SetWordWrap(false)
        panel.Title:SetText(help.title)
        Widgets.PaintText(panel.Title, "title")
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

    -- Colour only, so it may change in combat.
    function panel:SetBorderState(state)
        local role = BORDER_ROLES[state] or "panelBorder"
        for _, edge in ipairs(self.Edges) do
            Widgets.PaintTexture(edge, role)
        end
        self.borderState = state
    end

    return panel
end

-- Keeps the panel's top edge in place when its height changes. Call it once,
-- after the panel has its first size.
function Widgets.GrowDown(panel, name)
    panel.x9GrowsDown = true
    AnchorByTop(panel, Widgets.GetSaved(name))
end

-- The room above a section, with the line that divides it from what is above.
Widgets.SECTION_GAP = 2 * SPACE.xs + SIZES.borderWidth

-- A part of a panel with its own tooltip (help, as for CreatePanel). Dragging
-- it drags the panel. It starts hidden; the panel's owner places it and the
-- section's owner sets its height.
function Widgets.CreateSection(panel, width, help)
    local section = CreateFrame("Frame", nil, panel)
    section:Hide()
    section:SetSize(width, SIZES.lineHeight)
    section.help = help
    local rule = AddPaintedTexture(section, "ARTWORK", "panelBorder")
    rule:SetHeight(SIZES.borderWidth)
    rule:SetPoint("BOTTOMLEFT", section, "TOPLEFT", 0, SPACE.xs)
    rule:SetPoint("BOTTOMRIGHT", section, "TOPRIGHT", 0, SPACE.xs)
    section:EnableMouse(true)
    section:RegisterForDrag("LeftButton")
    section:SetScript("OnDragStart", panel.x9StartDrag)
    section:SetScript("OnDragStop", panel.x9StopDrag)
    AddScript(section, "OnEnter", ShowPanelTooltip)
    AddScript(section, "OnLeave", HidePanelTooltip)
    return section
end

--------------------------------------------------------------------------------
-- Tag and row
--------------------------------------------------------------------------------

-- The small label that says how much a number can be trusted.
--   tag:SetStatus(status)
function Widgets.CreateTag(parent, status)
    local tag = CreateFrame("Frame", nil, parent)
    tag:SetSize(SIZES.tagWidth, SIZES.tagHeight)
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
    -- Behind everything: the stripe of every second row and the header band.
    row.Stripe = AddPaintedTexture(row, "BACKGROUND", "rowStripe")
    FillFrame(row.Stripe, row)
    row.Stripe:Hide()
    row.HeaderBand = AddPaintedTexture(row, "BACKGROUND", "headerBackground")
    FillFrame(row.HeaderBand, row)
    row.HeaderBand:Hide()
    row.Highlight = row:CreateTexture(nil, "BACKGROUND", nil, 1)
    Widgets.PaintTexture(row.Highlight, "accent", ALPHA.rowHighlight)
    FillFrame(row.Highlight, row)
    row.Highlight:Hide()
    row.HighlightEdge = AddPaintedTexture(row, "BORDER", "accent")
    row.HighlightEdge:SetWidth(SIZES.markWidth)
    row.HighlightEdge:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    row.HighlightEdge:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
    row.HighlightEdge:Hide()

    local icon = AddSolidTexture(row, "ARTWORK", COLORS.disabled, ALPHA.iconPlaceholder)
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
        color = color or COLORS.body
        left:SetTextColor(color.r, color.g, color.b)
    end

    local indent = 0

    -- nil removes the icon slot
    function row:SetIcon(texture)
        if texture then
            icon:SetTexture(texture)
            icon:Show()
            left:SetPoint("LEFT", icon, "RIGHT", PADDING, 0)
        else
            icon:Hide()
            left:SetPoint("LEFT", self, "LEFT", PADDING + indent, 0)
        end
    end

    -- Room on the left of the text, for a control laid over the icon slot.
    -- Takes effect at the next SetIcon(nil).
    function row:SetIndent(width)
        indent = width or 0
    end

    -- A group header: the theme's header band behind the row.
    function row:SetHeader(isHeader)
        if isHeader then
            self.HeaderBand:Show()
        else
            self.HeaderBand:Hide()
        end
    end

    function row:SetStripe(striped)
        if striped then
            self.Stripe:Show()
        else
            self.Stripe:Hide()
        end
    end

    -- The accent band and left edge of a highlighted row (the caller says
    -- why in the row's text too, so colour is never the only sign).
    function row:SetHighlight(on)
        if on then
            self.Highlight:Show()
            self.HighlightEdge:Show()
        else
            self.Highlight:Hide()
            self.HighlightEdge:Hide()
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
                self.Button:SetSize(SIZES.rowButtonWidth, ICON_SIZE + SPACE.xxs)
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
    row:SetSize(SIZES.panelDefaultWidth, SIZES.rowHeight)
    AddRowParts(row)
    return row
end

--------------------------------------------------------------------------------
-- Bar
--------------------------------------------------------------------------------

-- A status bar.
--   bar:SetValue(current, max)
--   bar:SetState(state)   a guard state of ns.Style, or nil for a neutral bar
--   bar:SetMarks(list)    thin lines across the bar: { at = <value in the bar>,
--                         word = <text>, state = <guard state> } each; nil or
--                         an empty list removes them. bar.marks keeps the list
--                         for tooltips and legends (never colour alone)
--   bar:SetGhost(xp, state)  a translucent segment from the fill to fill + xp,
--                         in the colour of state ("pastTarget": red; nil:
--                         grey). It stops at the end of the bar, and then
--                         bar.GhostFull is true. nil removes it
-- Marks and ghost are placed again on every size change and SetValue, as the
-- fill is. Colours and positions only, so all of it may change in combat.
function Widgets.CreateBar(parent)
    local bar = CreateFrame("Frame", nil, parent)
    bar:SetSize(SIZES.panelDefaultWidth, SIZES.barHeight)

    FillFrame(AddSolidTexture(bar, "BACKGROUND", COLORS.black, ALPHA.barBackground), bar)

    local fill = bar:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
    fill:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", 0, 0)
    bar.Fill = fill

    local ghost = bar:CreateTexture(nil, "ARTWORK", nil, 1)
    ghost:SetPoint("TOP", bar, "TOP", 0, 0)
    ghost:SetPoint("BOTTOM", bar, "BOTTOM", 0, 0)
    ghost:Hide()

    local markTextures = {}

    bar.Text = bar:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    bar.Text:SetPoint("CENTER", bar, "CENTER", 0, 0)

    local current, maximum = 0, 0
    local ghostXP, ghostState
    bar.marks = {}
    bar.GhostFull = false

    local function StateColor(state)
        if state == "pastTarget" then
            return COLORS.danger
        end
        local style = Style.GUARD_STATES[state]
        return style and style.color or COLORS.disabled
    end

    local function Layout()
        local width = bar:GetWidth()
        local fraction = maximum > 0 and math.min(1, math.max(0, current / maximum)) or 0
        if width * fraction > 0 then
            fill:SetWidth(width * fraction)
            fill:Show()
        else
            fill:Hide()
        end

        bar.GhostFull = false
        if ghostXP and maximum > 0 then
            local after = (current + ghostXP) / maximum
            if after >= 1 then
                after = 1
                bar.GhostFull = true
            end
            local left, right = width * fraction, width * math.max(fraction, after)
            local color = StateColor(ghostState)
            ghost:SetColorTexture(color.r, color.g, color.b, ALPHA.ghost)
            ghost:ClearAllPoints()
            ghost:SetPoint("TOPLEFT", bar, "TOPLEFT", left, 0)
            ghost:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", left, 0)
            ghost:SetWidth(math.max(SIZES.markWidth, right - left))
            ghost:Show()
        else
            ghost:Hide()
        end

        for index, mark in ipairs(bar.marks) do
            local texture = markTextures[index]
            if not texture then
                texture = bar:CreateTexture(nil, "OVERLAY")
                texture:SetWidth(SIZES.markWidth)
                markTextures[index] = texture
            end
            local color = StateColor(mark.state)
            texture:SetColorTexture(color.r, color.g, color.b, 1)
            local x = maximum > 0 and width * math.min(1, math.max(0, mark.at / maximum)) or 0
            texture:ClearAllPoints()
            texture:SetPoint("TOP", bar, "TOPLEFT", x, SPACE.xxs)
            texture:SetPoint("BOTTOM", bar, "BOTTOMLEFT", x, -SPACE.xxs)
            texture:Show()
        end
        for index = #bar.marks + 1, #markTextures do
            markTextures[index]:Hide()
        end
    end

    function bar:SetValue(newCurrent, newMax)
        current, maximum = newCurrent, newMax
        Layout()
    end

    function bar:SetState(state)
        local style = Style.GUARD_STATES[state]
        local color = style and style.color or COLORS.disabled
        fill:SetColorTexture(color.r, color.g, color.b, ALPHA.barFill)
        self.Text:SetText(style and style.word or "")
    end

    function bar:SetMarks(list)
        self.marks = list or {}
        Layout()
    end

    function bar:SetGhost(xp, state)
        ghostXP, ghostState = xp, state
        Layout()
    end

    bar:SetScript("OnSizeChanged", Layout)
    bar:SetState(nil)
    Layout()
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
    button:SetSize(SIZES.holdButtonWidth, SIZES.buttonHeight)

    local inset = SIZES.holdFillInset
    local fill = AddPaintedTexture(button, "BORDER", "accent", ALPHA.holdFill)
    fill:SetPoint("TOPLEFT", button, "TOPLEFT", inset, -inset)
    fill:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", inset, inset)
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
            fill:SetWidth((button:GetWidth() - 2 * inset) * held / seconds)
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
    local padding, paddingY = SIZES.buttonTextPadding, SIZES.buttonTextPaddingY
    local room = math.max(1, maxWidth - 2 * padding)
    local label = GetMeasurableLabel(button)

    local widest = 0
    if label then
        label:SetWidth(0)
        label:SetWordWrap(false)
        for _, text in ipairs(texts) do
            button:SetText(text)
            widest = math.max(widest, ReadSize(label:GetStringWidth()) or #text * SIZES.fallbackCharWidth)
        end
    else
        for _, text in ipairs(texts) do
            widest = math.max(widest, #text * SIZES.fallbackCharWidth)
        end
    end

    local width, height = math.ceil(widest) + 2 * padding, SIZES.buttonHeight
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
            height = math.max(SIZES.buttonHeight, math.ceil(tallest) + 2 * paddingY)
        end
    end

    button:SetText(shownText or "")
    button:SetSize(width, height)
    return width, height
end

-- The width a font string's text needs on one line (the measuring above is
-- UNVERIFIED NEW), or a guess from its length when the client cannot say.
-- Lifts the string's width limit; the caller sets its width afterwards.
function Widgets.MeasureText(text)
    if text.SetWidth and text.GetStringWidth then
        text:SetWidth(0)
        if text.SetWordWrap then
            text:SetWordWrap(false)
        end
        local width = ReadSize(text:GetStringWidth())
        if width then
            return math.ceil(width)
        end
    end
    return #(text:GetText() or "") * SIZES.fallbackCharWidth
end

-- UNVERIFIED NEW: a wrapping font string with a fixed height leaves out the
-- lines that do not fit (the caller shows the full text elsewhere).
-- Wraps a font string at width and gives it the height of its text, at most
-- maxLines lines of lineHeight. Returns that height. Without the client's
-- measure, the height is a guess from the text's length. Not in combat.
-- While the string is measured it has room for every line: the client counts
-- only the lines that fit its height, so with the height of a shorter text
-- before it a long text stayed cut at that (seen in game, build 71619).
function Widgets.FitWrapped(text, width, lineHeight, maxLines)
    local guess = math.ceil(Widgets.MeasureText(text) / math.max(1, width)) * lineHeight
    text:SetWidth(width)
    text:SetWordWrap(true)
    text:SetHeight(maxLines * lineHeight)
    local height = text.GetStringHeight and ReadSize(text:GetStringHeight()) or guess
    height = math.max(lineHeight, math.min(math.ceil(height), maxLines * lineHeight))
    text:SetHeight(height)
    return height
end

--------------------------------------------------------------------------------
-- Choice button, number field and slider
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
    button:SetSize(SIZES.choiceButtonWidth, SIZES.buttonHeight)

    local options = {}
    local index = 1
    local showNext = false

    -- The chosen option's text, or the next one's when the button names what
    -- a click switches to.
    local function ShowOption()
        local option = options[index]
        if showNext and #options > 0 then
            option = options[index % #options + 1]
        end
        button:SetText(option and option.text or "")
    end

    -- true: the button shows the option a click switches to, not the chosen one.
    function button:SetShowNext(on)
        showNext = on
        ShowOption()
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
    box:SetMaxLetters(SIZES.numberMaxLetters)
    box:SetFontObject(Style.FONTS.body)
    box:SetJustifyH("CENTER")
    FillFrame(AddSolidTexture(box, "BACKGROUND", COLORS.black, ALPHA.inputBackground), box)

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
--   field:Commit()   takes a number still being typed
-- maximum may be nil for no upper bound. onChange(value) runs when the player
-- changes the number. When it returns false the value is refused and the
-- field shows the old one again.
-- Check Widgets.IsSupported("edit") before building one.
function Widgets.CreateNumberField(parent, minimum, maximum, step, onChange)
    local field = CreateFrame("Frame", nil, parent)
    field:SetSize(SIZES.numberFieldWidth, SIZES.buttonHeight)

    local minus = CreateFrame("Button", nil, field, "UIPanelButtonTemplate")
    minus:SetSize(SIZES.numberStepWidth, SIZES.buttonHeight)
    minus:SetPoint("LEFT", field, "LEFT", 0, 0)
    minus:SetText(L.FIELD_MINUS)

    local plus = CreateFrame("Button", nil, field, "UIPanelButtonTemplate")
    plus:SetSize(SIZES.numberStepWidth, SIZES.buttonHeight)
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
    box:SetSize(SIZES.numberBoxWidth, SIZES.numberBoxHeight)
    box:SetPoint("LEFT", minus, "RIGHT", SPACE.xs, 0)
    box:SetPoint("RIGHT", plus, "LEFT", -SPACE.xs, 0)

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

    -- Takes a number still being typed: a click on another button does not
    -- take the keyboard from the box.
    function field:Commit()
        if box.typing then
            Apply(tonumber(box:GetText()) or value)
            box:ClearFocus()
        end
    end

    ShowValue()
    return field
end

local CHECK_TEMPLATES = { "UICheckButtonTemplate", "InterfaceOptionsCheckButtonTemplate",
    "ChatConfigCheckButtonTemplate" }

-- UNVERIFIED UI10: a CheckButton made from one of CHECK_TEMPLATES has
-- SetChecked and GetChecked and calls its OnClick script when clicked.
-- Returns a check box of Style.SIZES.checkSize, or nil when no template works:
-- callers then show a row button reading [x] or [ ].
function Widgets.CreateCheck(parent)
    for _, template in ipairs(CHECK_TEMPLATES) do
        local created, check = pcall(CreateFrame, "CheckButton", nil, parent, template)
        if created and check then
            if check.SetChecked and check.GetChecked then
                check:SetSize(SIZES.checkSize, SIZES.checkSize)
                return check
            end
            check:Hide()
        end
    end
    return nil
end

local SLIDER_TEMPLATES = { "OptionsSliderTemplate", "UISliderTemplate", "HorizontalSliderTemplate" }

-- UNVERIFIED UI03: a Slider made from one of SLIDER_TEMPLATES has
-- SetMinMaxValues, SetValueStep, SetObeyStepOnDrag, SetValue and GetValue,
-- and calls its OnValueChanged script with the new value when it moves.
-- Returns the slider, or nil when no template works.
local function CreateSliderFrame(parent)
    for _, template in ipairs(SLIDER_TEMPLATES) do
        local created, slider = pcall(CreateFrame, "Slider", nil, parent, template)
        if created and slider then
            if slider.SetMinMaxValues and slider.SetValueStep and slider.SetValue and slider.GetValue then
                return slider
            end
            slider:Hide()
        end
    end
    return nil
end

-- A slider between minimum and maximum in steps, with its value written
-- beside it. The same calls as Widgets.CreateNumberField (SetValue,
-- GetValue, and onChange returning false to refuse). Without a slider
-- template it returns a number field, or nil when neither can be built.
function Widgets.CreateSlider(parent, minimum, maximum, step, onChange)
    local field = CreateFrame("Frame", nil, parent)
    local slider = CreateSliderFrame(field)
    if not slider then
        field:Hide()
        if not Widgets.IsSupported("edit") then
            return nil
        end
        return Widgets.CreateNumberField(parent, minimum, maximum, step, onChange)
    end
    field:SetSize(SIZES.sliderWidth + SPACE.m + SIZES.sliderValueWidth, SIZES.buttonHeight)
    slider:SetSize(SIZES.sliderWidth, SIZES.sliderHeight)
    slider:SetPoint("LEFT", field, "LEFT", 0, 0)
    slider:SetMinMaxValues(minimum, maximum)
    slider:SetValueStep(step)
    if slider.SetObeyStepOnDrag then
        slider:SetObeyStepOnDrag(true)
    end

    local text = field:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    text:SetPoint("LEFT", slider, "RIGHT", SPACE.m, 0)

    local value = minimum
    local setting = false

    slider:SetScript("OnValueChanged", function(_, newValue)
        if setting or type(newValue) ~= "number" then
            return
        end
        newValue = minimum + math.floor((newValue - minimum) / step + 0.5) * step
        if newValue ~= value and onChange(newValue) ~= false then
            value = newValue
        end
        text:SetText(tostring(value))
    end)

    function field:SetValue(newValue)
        value = newValue
        setting = true
        slider:SetValue(newValue)
        setting = false
        text:SetText(tostring(value))
    end

    function field:GetValue()
        return value
    end

    field:SetValue(minimum)
    return field
end

--------------------------------------------------------------------------------
-- List
--------------------------------------------------------------------------------

-- Fills one row: the stripe of every second row, then the caller's part.
local function FillRow(row, wrapped, initRow)
    if not row.SetLeft then
        AddRowParts(row)
    end
    row:SetHeader(false)
    row:SetStripe(wrapped.index % 2 == 0)
    initRow(row, wrapped.item)
end

-- Blizzard's scrolling list. Returns a function that shows an array of
-- wrapped items, or nil when the client lacks a part of it.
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
    scrollBox:SetPoint("BOTTOMRIGHT", list, "BOTTOMRIGHT", -SIZES.scrollBoxBarSpace, 0)
    scrollBar:SetPoint("TOPLEFT", scrollBox, "TOPRIGHT", SPACE.xs, 0)
    scrollBar:SetPoint("BOTTOMLEFT", scrollBox, "BOTTOMRIGHT", SPACE.xs, 0)

    view:SetElementExtent(rowHeight)
    view:SetElementInitializer("BackdropTemplate", function(row, wrapped)
        FillRow(row, wrapped, initRow)
    end)
    ScrollUtil.InitScrollBoxListWithScrollBar(scrollBox, scrollBar, view)

    return function(wrappedArray)
        scrollBox:SetDataProvider(CreateDataProvider(wrappedArray))
    end
end

-- Without the scrolling list: as many of the first rows as fit, and a line
-- that says the list is cut.
local function CreateCutList(list, rowHeight, initRow)
    local rows = {}
    local items = {}

    local notice = list:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    notice:SetPoint("BOTTOM", list, "BOTTOM", 0, SPACE.xxs)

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
            FillRow(rows[i], items[i], initRow)
            rows[i]:Show()
        end
        for i = shown + 1, #rows do
            rows[i]:Hide()
        end
    end

    list:SetScript("OnSizeChanged", Fill)
    return function(wrappedArray)
        items = wrappedArray
        Fill()
    end
end

-- A list of rows. initRow(row, item) fills one row (see CreateRow) from one
-- table of the array given to list:SetData(array). Every second row has the
-- theme's stripe; a caller marks a header with row:SetHeader(true).
function Widgets.CreateList(parent, rowHeight, initRow)
    local list = CreateFrame("Frame", nil, parent)
    local showArray = CreateScrollBox(list, rowHeight, initRow)
        or CreateCutList(list, rowHeight, initRow)
    local lastArray

    function list:SetData(array)
        lastArray = array
        local wrapped = {}
        for index, item in ipairs(array) do
            wrapped[index] = { item = item, index = index }
        end
        showArray(wrapped)
    end

    -- Fills the rows again from the last array, for new theme colours.
    function list:Redraw()
        if lastArray and self:IsShown() then
            self:SetData(lastArray)
        end
    end

    redrawLists[list] = true
    return list
end

--------------------------------------------------------------------------------
-- Model, item button and ring
--------------------------------------------------------------------------------

-- UNVERIFIED UI07: CreateFrame("PlayerModel") makes a frame that shows a unit
-- with SetUnit("player"), and SetPortraitZoom(0) frames the whole figure.
-- Returns the model, or nil. Build and change it outside combat only. It shows
-- the character as it is: nothing is tried on or changed on it.
function Widgets.CreateModel(parent)
    if InCombatLockdown() then
        return nil
    end
    local created, model = pcall(CreateFrame, "PlayerModel", nil, parent)
    if not (created and model and model.SetUnit) then
        if created and model and model.Hide then
            model:Hide()
        end
        return nil
    end
    if not pcall(model.SetUnit, model, "player") then
        model:Hide()
        return nil
    end
    if model.SetPortraitZoom then
        pcall(model.SetPortraitZoom, model, 0)
    end
    return model
end

-- UNVERIFIED UI05: C_Texture.GetAtlasInfo names an atlas, and Texture:SetAtlas
-- draws it. Returns the first atlas of the list the client knows, or nil.
local function FindAtlas(names)
    if not (C_Texture and C_Texture.GetAtlasInfo) then
        return nil
    end
    for _, name in ipairs(names) do
        local called, info = pcall(C_Texture.GetAtlasInfo, name)
        if called and info ~= nil then
            return name
        end
    end
    return nil
end
Widgets.FindAtlas = FindAtlas

local GLOW_ATLASES = { "loottoast-glow", "bags-glow-white", "GarrLanding-CircleGlow" }

-- UNVERIFIED UI02: Texture:SetDesaturated(true) and SetAlpha draw an icon grey
-- and faint. Returns whether it worked; without it a grey overlay dims it.
local function Desaturate(texture, on)
    if not (texture.SetDesaturated and texture.SetAlpha) then
        return false
    end
    texture:SetDesaturated(on)
    texture:SetAlpha(on and ALPHA.dim or 1)
    return true
end

-- UNVERIFIED NEW: GameTooltip:SetItemByID(itemID) shows the game's own
-- tooltip of an item (the A14 hook then adds the x9s line). Returns whether it
-- did; otherwise the caller's own lines are shown.
local function ShowGameItemTooltip(owner, itemID)
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetItemByID and itemID) then
        return false
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    if not pcall(GameTooltip.SetItemByID, GameTooltip, itemID) then
        return false
    end
    GameTooltip:Show()
    return true
end

-- The marks on an item button, by state: never brightness alone.
local ITEM_MARKS = {
    equipped = { text = L.ITEM_MARK_HAVE, color = COLORS.good },
    owned = { text = L.ITEM_MARK_HAVE, color = COLORS.good },
    bank = { text = L.ITEM_MARK_HAVE, color = COLORS.quiet },
    skipped = { text = L.ITEM_MARK_SKIPPED, color = COLORS.danger },
}

-- A square for one item:
--   button:SetItem(itemID)        icon and quality border from Packs.GetItemInfo
--                                 (the ID as text until the name loads)
--   button:SetState(state)        equipped, owned, bank, missing or skipped
--   button:SetSelected(on)
--   button:SetEmpty(word, texture)  no item: a grey square with the slot word,
--                                 or the slot's own empty texture
--   button:SetTooltipLines(lines) shown when the game cannot show the item
-- The state's word is in the tooltip and in the variant list; the mark sits on
-- the button.
function Widgets.CreateItemButton(parent, size)
    size = size or SIZES.iconSlot
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(size, size)

    local background = AddSolidTexture(button, "BACKGROUND", COLORS.disabled, ALPHA.iconPlaceholder)
    FillFrame(background, button)
    local inset = SIZES.borderWidth
    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", button, "TOPLEFT", inset, -inset)
    icon:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -inset, inset)
    icon:Hide()
    local dimmer = AddSolidTexture(button, "ARTWORK", COLORS.black, ALPHA.dimOverlay)
    FillFrame(dimmer, button)
    dimmer:Hide()

    local glow = button:CreateTexture(nil, "OVERLAY")
    glow:SetPoint("TOPLEFT", button, "TOPLEFT", -SPACE.xs, SPACE.xs)
    glow:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", SPACE.xs, -SPACE.xs)
    glow:Hide()
    local glowAtlas = FindAtlas(GLOW_ATLASES)
    if glowAtlas and glow.SetAtlas then
        glow:SetAtlas(glowAtlas)
    else
        glowAtlas = nil
    end

    local edges = {}
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
        { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local edge = button:CreateTexture(nil, "OVERLAY")
        edge:SetPoint(side[1], button, side[1], 0, 0)
        edge:SetPoint(side[2], button, side[2], 0, 0)
        if side[2] == "BOTTOMLEFT" or side[1] == "TOPRIGHT" then
            edge:SetWidth(SIZES.borderWidth)
        else
            edge:SetHeight(SIZES.borderWidth)
        end
        table.insert(edges, edge)
    end

    local word = button:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    word:SetPoint("CENTER", button, "CENTER", 0, 0)
    word:SetWidth(size)
    word:SetWordWrap(false)
    local mark = button:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    mark:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", 0, 0)

    local itemID, state, selected, quality = nil, "missing", false, nil
    local tooltipLines = {}

    local function PaintEdges()
        local color
        if selected then
            color = COLORS.accent
        elseif not itemID then
            color = COLORS.panelBorder
        elseif state == "bank" then
            color = COLORS.quiet
        elseif state == "missing" or state == "skipped" then
            color = COLORS.disabled
        else
            color = quality or COLORS.good
        end
        for _, edge in ipairs(edges) do
            edge:SetColorTexture(color.r, color.g, color.b, 1)
        end
    end

    function button:SetItem(newItemID, newQuality)
        itemID, quality = newItemID, newQuality
        local info = itemID and ns.Packs.GetItemInfo(itemID)
        if info and info.icon then
            icon:SetTexture(info.icon)
            icon:Show()
            word:SetText("")
        else
            icon:Hide()
            word:SetText(itemID and tostring(itemID) or "")
        end
        PaintEdges()
    end

    function button:SetState(newState)
        state = newState or "missing"
        local dim = state == "missing" or state == "skipped"
        if not (icon:IsShown() and Desaturate(icon, dim)) then
            if dim then
                dimmer:Show()
            else
                dimmer:Hide()
            end
        end
        local m = ITEM_MARKS[state]
        mark:SetText(m and m.text or "")
        if m then
            mark:SetTextColor(m.color.r, m.color.g, m.color.b)
        end
        if glowAtlas and state == "equipped" then
            glow:Show()
        else
            glow:Hide()
        end
        PaintEdges()
    end

    function button:SetSelected(on)
        selected = on and true or false
        PaintEdges()
    end

    function button:SetEmpty(slotWord, texture)
        itemID = nil
        mark:SetText("")
        glow:Hide()
        dimmer:Hide()
        if texture then
            icon:SetTexture(texture)
            Desaturate(icon, false)
            icon:Show()
            word:SetText("")
        else
            icon:Hide()
            word:SetText(slotWord or "")
        end
        PaintEdges()
    end

    function button:SetTooltipLines(lines)
        tooltipLines = lines or {}
    end

    button:SetScript("OnEnter", function(self)
        if InCombatLockdown() or not GameTooltip then
            return
        end
        if itemID and ShowGameItemTooltip(self, itemID) then
            return
        end
        if #tooltipLines == 0 or not GameTooltip.SetOwner then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(tooltipLines[1])
        for index = 2, #tooltipLines do
            GameTooltip:AddLine(tooltipLines[index], COLORS.body.r, COLORS.body.g, COLORS.body.b, true)
        end
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    PaintEdges()
    return button
end

-- A completion ring: one small dot per entry on a circle, filled when true and
-- hollow when false, with "collected/total" in the middle. Placed with
-- SetPoint and plain arithmetic: no rotation, no art. With more entries than
-- Style.SIZES.ringDotsMax it shows the count and a short bar instead.
--   ring:SetProgress(list)   list of true or false
function Widgets.CreateRing(parent)
    local size, dotSize = SIZES.ringSize, SIZES.ringDot
    local ring = CreateFrame("Frame", nil, parent)
    ring:SetSize(size, size)
    local dots = {}
    local count = ring:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    count:SetPoint("CENTER", ring, "CENTER", 0, 0)
    local barBack = AddSolidTexture(ring, "ARTWORK", COLORS.disabled, ALPHA.iconPlaceholder)
    barBack:SetPoint("TOPLEFT", count, "BOTTOMLEFT", 0, -SIZES.borderWidth)
    barBack:SetPoint("TOPRIGHT", count, "BOTTOMRIGHT", 0, -SIZES.borderWidth)
    barBack:SetHeight(SIZES.ringBarHeight)
    local barFill = AddSolidTexture(ring, "ARTWORK", COLORS.good)
    barFill:SetPoint("TOPLEFT", barBack, "TOPLEFT", 0, 0)
    barFill:SetHeight(SIZES.ringBarHeight)

    local function GetDot(index)
        if dots[index] then
            return dots[index]
        end
        local dot = CreateFrame("Frame", nil, ring)
        dot:SetSize(dotSize, dotSize)
        dot.Fill = dot:CreateTexture(nil, "ARTWORK")
        FillFrame(dot.Fill, dot)
        dot.Hole = AddSolidTexture(dot, "ARTWORK", COLORS.black)
        dot.Hole:SetPoint("TOPLEFT", dot, "TOPLEFT", SIZES.borderWidth, -SIZES.borderWidth)
        dot.Hole:SetPoint("BOTTOMRIGHT", dot, "BOTTOMRIGHT", -SIZES.borderWidth, SIZES.borderWidth)
        dots[index] = dot
        return dot
    end

    function ring:SetProgress(list)
        local total, collected = #list, 0
        for _, have in ipairs(list) do
            if have then
                collected = collected + 1
            end
        end
        count:SetText(L.RING_COUNT:format(collected, total))
        local asDots = total > 0 and total <= SIZES.ringDotsMax
        local radius = (size - dotSize) / 2
        for index = 1, asDots and total or 0 do
            local dot = GetDot(index)
            local angle = (index - 1) / total * 2 * math.pi
            local color = list[index] and COLORS.good or COLORS.disabled
            dot.Fill:SetColorTexture(color.r, color.g, color.b, 1)
            if list[index] then
                dot.Hole:Hide()
            else
                dot.Hole:Show()
            end
            dot:ClearAllPoints()
            dot:SetPoint("CENTER", ring, "CENTER", radius * math.sin(angle), radius * math.cos(angle))
            dot:Show()
        end
        for index = (asDots and total or 0) + 1, #dots do
            dots[index]:Hide()
        end
        if not asDots and total > 0 then
            barBack:Show()
            barFill:SetWidth(math.max(SIZES.borderWidth, (count:GetWidth() or 0) * collected / total))
            barFill:Show()
        else
            barBack:Hide()
            barFill:Hide()
        end
    end

    ring:SetProgress({})
    return ring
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

    local track = AddSolidTexture(area, "BACKGROUND", COLORS.black, ALPHA.scrollTrack)
    track:SetWidth(SIZES.scrollBarWidth)
    track:SetPoint("TOPRIGHT", area, "TOPRIGHT", 0, 0)
    track:SetPoint("BOTTOMRIGHT", area, "BOTTOMRIGHT", 0, 0)
    local thumb = AddPaintedTexture(area, "ARTWORK", "accent", ALPHA.scrollThumb)
    thumb:SetWidth(SIZES.scrollBarWidth)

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
        local thumbHeight = math.max(SIZES.scrollMinThumb, height * height / contentHeight)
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
        return math.max(0, self:GetWidth() - SIZES.scrollBarSpace)
    end

    -- Scrolls to an offset from the top, kept inside the content.
    function area:ScrollTo(offset)
        ScrollTo(offset)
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
        ScrollTo(area:GetVerticalScroll() - delta * SIZES.wheelStep)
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
-- by Escape, hidden at first. window.Content is the area to fill; only it
-- takes the theme's background. The Blizzard frame is never recoloured.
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
        text:SetPoint("TOP", holder, "TOP", 0, -SIZES.windowTitleInset)
        text:SetText(title)
    end

    if not window.CloseButton then
        local close = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
        close:SetSize(SIZES.windowCloseWidth, SIZES.buttonHeight)
        close:SetPoint("TOPRIGHT", window, "TOPRIGHT", -SPACE.xs, -SPACE.xs)
        close:SetText(L.UI_CLOSE)
        close:SetScript("OnClick", function()
            window:Hide()
        end)
    end

    window.Content = CreateFrame("Frame", nil, window)
    if window.Inset then
        window.Content:SetPoint("TOPLEFT", window.Inset, "TOPLEFT", SPACE.s, -SPACE.s)
        window.Content:SetPoint("BOTTOMRIGHT", window.Inset, "BOTTOMRIGHT", -SPACE.s, SPACE.s)
    else
        window.Content:SetPoint("TOPLEFT", window, "TOPLEFT", SIZES.windowContentLeft, -SIZES.windowContentTop)
        window.Content:SetPoint("BOTTOMRIGHT", window, "BOTTOMRIGHT", -SPACE.l, SPACE.l)
    end
    FillFrame(AddPaintedTexture(window.Content, "BACKGROUND", "contentBackground"), window.Content)

    MakeMovable(window, savedName)
    table.insert(UISpecialFrames, globalName)

    -- The window's scale can be set like a panel's.
    function window:SetPanelScale(scale)
        Widgets.GetSaved(savedName).scale = scale
        self:SetScale(scale)
    end
    panels[savedName] = window
    return window
end

--------------------------------------------------------------------------------
-- Widget page, for development
--------------------------------------------------------------------------------

local PAGE_NAME = "DressedToTheX9sWidgetPage"

local function CreatePage()
    local page = Widgets.CreateWindow(PAGE_NAME, "widgetPage", L.PAGE_TITLE, SIZES.widgetPageWidth,
        SIZES.widgetPageHeight)
    local content = page.Content
    local rowHeight = SIZES.rowHeight
    local y = 0

    local panel = Widgets.CreatePanel("widgetPagePanel", content,
        { title = L.PAGE_PANEL_TITLE, lines = L.PAGE_PANEL_HELP })
    panel:SetSize(SIZES.widgetPagePanelWidth, 2 * Widgets.PANEL_PADDING + 2 * Widgets.PANEL_TITLE_HEIGHT)
    panel:SetDefaultPoint("TOP", content, "TOP", 0, 0)
    local panelText = panel:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    panelText:SetPoint("TOPLEFT", panel.Title, "BOTTOMLEFT", 0, 0)
    panelText:SetText(L.PAGE_PANEL)
    panel:Show()
    y = y - (2 * Widgets.PANEL_PADDING + 2 * Widgets.PANEL_TITLE_HEIGHT) - SPACE.m

    -- Each row has its own tag, and a second tag stands next to it.
    local tags = {
        { "measured", "confirmed" },
        { "reported", "baseline" },
        { "conflicting", "unknown" },
    }
    for i, pair in ipairs(tags) do
        local row = Widgets.CreateRow(content)
        row:SetSize(SIZES.widgetPageRowWidth, rowHeight)
        row:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        row:SetLeft(L.PAGE_ROW:format(i))
        row:SetRight(tostring(i))
        row:SetTag(pair[1])
        row:SetStripe(i % 2 == 0)
        local tag = Widgets.CreateTag(content, pair[2])
        tag:SetPoint("LEFT", row, "RIGHT", SPACE.m, 0)
        y = y - rowHeight
    end
    y = y - SPACE.m

    for i, state in ipairs({ "safe", "targetReserve", "hardReserve" }) do
        local bar = Widgets.CreateBar(content)
        bar:SetSize(SIZES.widgetPageBarWidth, SIZES.barHeight)
        bar:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        bar:SetState(state)
        bar:SetValue(i, #tags)
        y = y - rowHeight
    end
    y = y - SPACE.m

    -- One panel per border state: calm, amber, red.
    local stateX = 0
    for _, state in ipairs({ "safe", "targetReserve", "hardReserve" }) do
        local statePanel = Widgets.CreatePanel("widgetPageBorder" .. state, content)
        statePanel:SetSize(SIZES.widgetPageStatePanelWidth, SIZES.widgetPageStatePanelHeight)
        statePanel:ClearAllPoints()
        statePanel:SetPoint("TOPLEFT", content, "TOPLEFT", stateX, y)
        statePanel:SetLocked(true)
        statePanel:SetBorderState(state)
        local word = statePanel:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
        word:SetPoint("CENTER", statePanel, "CENTER", 0, 0)
        word:SetText(Style.GUARD_STATES[state].word)
        statePanel:Show()
        stateX = stateX + SIZES.widgetPageStatePanelWidth + SPACE.xs
    end
    y = y - SIZES.widgetPageStatePanelHeight - SPACE.m

    -- Slider (or the number field it falls back to), fade and pulse samples.
    local range = Style.SCALE_PERCENT
    local slider = Widgets.CreateSlider(content, range.min, range.max, range.step, function(value)
        print(L.PAGE_SLIDER:format(value))
    end)
    if slider then
        slider:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
        slider:SetValue(range.full)
    end
    y = y - SIZES.buttonHeight - SPACE.m

    local sample = SIZES.widgetPageSampleSize
    local fadeSquare = AddPaintedTexture(content, "ARTWORK", "accent")
    fadeSquare:SetSize(sample, sample)
    fadeSquare:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
    local fadeButton = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    fadeButton:SetText(L.PAGE_FADE)
    Widgets.FitButton(fadeButton, { L.PAGE_FADE }, SIZES.holdButtonWidth)
    fadeButton:SetPoint("LEFT", fadeSquare, "RIGHT", SPACE.m, 0)
    fadeButton:SetScript("OnClick", function()
        Widgets.Fade(fadeSquare, 1, 0, Style.TIMING.fadeOut, function()
            Widgets.Fade(fadeSquare, 0, 1, Style.TIMING.fadeIn)
        end)
    end)

    local pulseHolder = CreateFrame("Frame", nil, content)
    pulseHolder:SetSize(sample, sample)
    pulseHolder:SetPoint("LEFT", fadeButton, "RIGHT", SPACE.xl, 0)
    FillFrame(AddSolidTexture(pulseHolder, "ARTWORK", COLORS.danger), pulseHolder)
    local pulseLabel = content:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    pulseLabel:SetPoint("LEFT", pulseHolder, "RIGHT", SPACE.xs, 0)
    pulseLabel:SetText(L.PAGE_PULSE)
    local pulse
    pulseHolder:SetScript("OnShow", function()
        pulse = Widgets.Pulse(pulseHolder, ALPHA.pulseLow, Style.TIMING.pulsePeriod)
    end)
    pulseHolder:SetScript("OnHide", function()
        if pulse then
            pulse:Stop()
            pulse = nil
        end
    end)
    y = y - sample - SPACE.m

    local hold = Widgets.CreateHoldButton(content, Style.TIMING.widgetPageHold, function()
        print(L.PAGE_CONFIRMED)
    end)
    hold:SetText(L.PAGE_HOLD)
    hold:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
    y = y - SIZES.buttonHeight - SPACE.m

    local list = Widgets.CreateList(content, rowHeight, function(row, item)
        row:SetIcon(nil)
        row:SetLeft(L.PAGE_ROW:format(item.number))
        row:SetRight(tostring(item.number))
    end)
    list:SetPoint("TOPLEFT", content, "TOPLEFT", 0, y)
    list:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", 0, 0)
    local items = {}
    for i = 1, SIZES.widgetPageListItems do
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
