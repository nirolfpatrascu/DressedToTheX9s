-- Step marks: where the route's current step is, on the world map (an x9s
-- pin, and smaller pins for the other available steps), on the minimap (a pin
-- that moves to the edge when the place is out of range) and in the addon's
-- box (UI\GuardDisplay.lua): the where to go section, an arrow with the
-- direction, the distance and what it points at. While the next step section
-- is off it also has the step's name, its list of things to get and the place;
-- while that section is on they stand there, and only there. The
-- targets come from Core\Locate.lua; a target with a zone and no position
-- gets no pin.
--
-- Settings per character in ns.charDB.marking: map, minimap (both on by
-- default). The section's switch is Box.IsOn("whereToGo") (Core\Box.lua).
--
-- Combat: nothing is shown, hidden or moved in a fight. The minimap pin hides
-- as a fight starts (UNVERIFIED UI09: PLAYER_REGEN_DISABLED, before the
-- lockdown) and comes back after it; without that event it turns clear. The
-- section stays, so the box keeps its size: its arrow turns clear and it reads
-- "Paused until the fight ends". The
-- world map pins keep their places; when the map shown changes during a fight
-- they turn clear until it ends. Instances: no minimap pin and no arrow.
--
-- The marks are the addon's own frames. Nothing here sets, clears or replaces
-- a waypoint of the player's.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, TIMING, LEVELS = Style.SIZES, Style.SPACE, Style.TIMING, Style.LEVELS

local Marks = {}
ns.Marks = Marks

local KINDS = { "map", "minimap" }
Marks.KINDS = KINDS
local DEFAULTS = { map = true, minimap = true }

local GAP = SPACE.s
local LINE_HEIGHT = SIZES.lineHeight
local SMALL_LINE_HEIGHT = SIZES.smallLineHeight
local SECTORS = 8 -- direction words: ahead, ahead left, ... (and the compass's)

-- UNVERIFIED UI05: candidates, each in the atlas list of Core\Probe.lua. The
-- plain pins and the direction words are the designed look; the art is a bonus.
local ATLASES = {
    current = { "Navigation-Tracked-Icon", "Waypoint-MapPin-Tracked", "Waypoint-MapPin-Untracked" },
    also = { "QuestNormal", "QuestDaily" },
    arrow = { "Navigation-Tracked-Arrow", "MiniMap-QuestArrow" },
}

local settingsHandlers = {}
local atlases -- look -> atlas name or false, found once
local mapLayer -- nil before the first try, false when the world map takes no pins
local mapPins = {}
local mapShown = {} -- what the map pins were laid out for: mapID, width, height
local mapDirty = true
local mapClear = false -- true while the pins are clear in a fight
local mapTicker
local minimapPin -- nil before the first try, false without a minimap
local arrow -- the where to go section, nil until the box is built
local placeShown = false -- the next step section names the place
local withStep = true -- the section names the step and its place: the next step section is off
local ticker -- follows the character while the section or the minimap pin is out
local paused = false -- true while the marks wait for a fight to end
local pendingSwitch = false -- the switch was clicked in a fight: it acts when the fight ends
local switches = {} -- the switch buttons of the box and the strip

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    ns.charDB.marking = ns.charDB.marking or {}
    for key, value in pairs(DEFAULTS) do
        if ns.charDB.marking[key] == nil then
            ns.charDB.marking[key] = value
        end
    end
end)

--------------------------------------------------------------------------------
-- Settings
--------------------------------------------------------------------------------

function Marks.IsOn(kind)
    local settings = ns.charDB and ns.charDB.marking
    return settings == nil or settings[kind] ~= false
end

-- Whether any kind of mark is on.
function Marks.IsAnyOn()
    for _, kind in ipairs(KINDS) do
        if Marks.IsOn(kind) then
            return true
        end
    end
    return false
end

-- Calls handler() after a setting changed.
function Marks.OnSettingsChange(handler)
    table.insert(settingsHandlers, handler)
end

local function NotifySettings()
    for _, handler in ipairs(settingsHandlers) do
        handler()
    end
end

--------------------------------------------------------------------------------
-- Helpers
--------------------------------------------------------------------------------

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

local function IsInInstanceNow()
    if type(IsInInstance) ~= "function" then
        return false
    end
    local called, inInstance = pcall(IsInInstance)
    return called and not ns.IsSecret(inInstance) and inInstance == true
end

local function GetAtlas(look)
    if not atlases then
        atlases = {}
        local probe = UIParent:CreateTexture(nil, "ARTWORK")
        probe:Hide()
        for key, names in pairs(ATLASES) do
            atlases[key] = probe.SetAtlas and Widgets.FindAtlas(names) or false
        end
    end
    return atlases[look] or nil
end

-- UNVERIFIED NEW: Texture:SetRotation(radians) turns a texture
-- counterclockwise, and the arrow art points up when not turned. The arrow
-- art is used only with it.
local function CanRotate(texture)
    return texture ~= nil and type(texture.SetRotation) == "function" and GetAtlas("arrow") ~= nil
end

-- UNVERIFIED UI02: SetVertexColor or SetAlpha makes an art texture clear.
local function SetArtClear(texture, clear)
    if texture.SetVertexColor then
        texture:SetVertexColor(1, 1, 1, clear and 0 or 1)
    elseif texture.SetAlpha then
        texture:SetAlpha(clear and 0 or 1)
    end
end

-- "Giver: <person>", "Turn in", or nil.
local function DescribePoint(target)
    local word = target.point and L.MARK_POINTS[target.point]
    if word and target.npc then
        return L.MARK_POINT_NPC:format(word, target.npc)
    end
    return word or target.npc
end

-- The word for a direction in radians counterclockwise: one of eight.
local function SectorWord(words, angle)
    local full = 2 * math.pi
    angle = angle % full
    local sector = math.floor((angle + math.pi / SECTORS) / (full / SECTORS)) % SECTORS + 1
    return words[sector]
end

--------------------------------------------------------------------------------
-- Pins (world map and minimap)
--------------------------------------------------------------------------------

local function HideTooltip()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

local function ShowPinTooltip(pin)
    local target = pin.target
    if InCombatLockdown() or not target or not (GameTooltip and GameTooltip.SetOwner and GameTooltip.AddLine) then
        return
    end
    local color = Style.COLORS.body
    local function AddLine(text)
        if text then
            GameTooltip:AddLine(text, color.r, color.g, color.b, true)
        end
    end
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    GameTooltip:SetText(L.MARK_TIP_TITLE:format((ns.Route.GetStepText(target.step))))
    AddLine(pin.isCurrent and L.MARK_CURRENT or L.MARK_ALSO)
    AddLine(DescribePoint(target))
    AddLine(ns.Locate.DescribePlace(target))
    if target.source == "game" then
        AddLine(L.MARK_FROM_GAME)
    else
        local status = Style.STATUSES[target.status] or Style.STATUSES.unknown
        AddLine(L.MARK_FROM_PACK:format(status.word))
    end
    if pin.isEdge then
        AddLine(L.MARK_TIP_EDGE)
    end
    GameTooltip:Show()
end

-- A pin: its art when the client has it, else a plain square. Looks: current
-- (filled), also (hollow and smaller), edge (hollow: the place is out of the
-- minimap's range; with art, an arrow turned towards it). Shape and size tell
-- the looks apart, never colour alone, and the tooltip names them.
local function CreatePin(parent)
    local pin = CreateFrame("Button", nil, parent)
    pin.Fill = pin:CreateTexture(nil, "ARTWORK", nil, 1)
    pin.Hole = pin:CreateTexture(nil, "ARTWORK", nil, 2)
    pin.Art = pin:CreateTexture(nil, "ARTWORK", nil, 3)
    for _, texture in ipairs({ pin.Fill, pin.Hole, pin.Art }) do
        texture:SetPoint("CENTER", pin, "CENTER", 0, 0)
    end
    Widgets.PaintTexture(pin.Fill, "accent")
    Widgets.PaintTexture(pin.Hole, "black")
    pin:EnableMouse(true)
    pin:SetScript("OnEnter", ShowPinTooltip)
    pin:SetScript("OnLeave", HideTooltip)

    -- Not in combat: it sizes the pin.
    function pin:SetLook(look, size, angle)
        self:SetSize(size, size)
        self.isEdge = look == "edge"
        local atlas = GetAtlas(look == "edge" and "arrow" or look)
        if look == "edge" and not CanRotate(self.Art) then
            atlas = nil
        end
        SetShown(self.Art, atlas ~= nil)
        SetShown(self.Fill, atlas == nil)
        SetShown(self.Hole, atlas == nil and look ~= "current")
        if atlas then
            self.Art:SetAtlas(atlas)
            self.Art:SetSize(size, size)
            if look == "edge" then
                self.Art:SetRotation(angle or 0)
            elseif self.Art.SetRotation then
                self.Art:SetRotation(0)
            end
        else
            self.Fill:SetSize(size, size)
            local hole = size - 2 * SIZES.markPinHole
            self.Hole:SetSize(hole, hole)
        end
    end

    -- Colour only, so it may change in combat.
    function pin:SetClear(clear)
        Widgets.PaintTexture(self.Fill, "accent", clear and 0 or nil)
        Widgets.PaintTexture(self.Hole, "black", clear and 0 or nil)
        SetArtClear(self.Art, clear)
    end
    return pin
end

--------------------------------------------------------------------------------
-- World map
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: WorldMapFrame (Blizzard's map) has GetCanvas(), the frame
-- the map is drawn on, which takes the map's size, and GetMapID(), the map
-- shown. The pins are children of the canvas. Without them: no map pins.
local function GetWorldMap()
    local map = WorldMapFrame
    if type(map) ~= "table" or type(map.GetCanvas) ~= "function" or type(map.GetMapID) ~= "function" then
        return nil
    end
    local called, canvas = pcall(map.GetCanvas, map)
    if not (called and type(canvas) == "table" and canvas.GetWidth and canvas.GetHeight) then
        return nil
    end
    return map, canvas
end

local function GetShownMap(map)
    local called, mapID = pcall(map.GetMapID, map)
    if called and not ns.IsSecret(mapID) and type(mapID) == "number" then
        return mapID
    end
    return nil
end

local function SetMapPinsClear(clear)
    if mapClear == clear then
        return
    end
    mapClear = clear
    for _, pin in ipairs(mapPins) do
        pin:SetClear(clear)
    end
end

-- Places a pin on the shown map for the current step and each other
-- available step with a position on it. Not in combat.
local function LayOutMap()
    if not mapLayer or InCombatLockdown() then
        return
    end
    local map, canvas = GetWorldMap()
    if not map then
        return
    end
    local mapID = GetShownMap(map)
    local width, height = canvas:GetWidth(), canvas:GetHeight()
    local entries = {}
    if Marks.IsOn("map") and mapID then
        local marks = ns.Locate.GetMarks()
        for _, target in ipairs(marks.also) do
            table.insert(entries, { target = target, look = "also", size = SIZES.markPinOther })
        end
        if marks.current and marks.current.x then -- last, so it stands over the others
            table.insert(entries, { target = marks.current, look = "current", size = SIZES.markPinCurrent })
        end
    end
    local used = 0
    for _, entry in ipairs(entries) do
        local x, y = ns.Locate.PlaceOnMap(entry.target, mapID)
        if x then
            used = used + 1
            local pin = mapPins[used]
            if not pin then
                pin = CreatePin(mapLayer)
                mapPins[used] = pin
            end
            pin.target, pin.isCurrent = entry.target, entry.look == "current"
            pin:SetLook(entry.look, entry.size)
            pin:SetClear(false)
            pin:ClearAllPoints()
            pin:SetPoint("CENTER", mapLayer, "TOPLEFT", x * width, -y * height)
            pin:Show()
        end
    end
    for index = used + 1, #mapPins do
        mapPins[index]:Hide()
    end
    mapClear = false
    mapShown = { mapID = mapID, width = width, height = height }
    mapDirty = false
end

-- While the map is open: a new map, a new zoom or new targets lay the pins
-- out again; in a fight the pins turn clear instead, until it ends.
local function CheckMap()
    local map, canvas = GetWorldMap()
    if not map then
        return
    end
    local changed = mapDirty or GetShownMap(map) ~= mapShown.mapID or canvas:GetWidth() ~= mapShown.width
        or canvas:GetHeight() ~= mapShown.height
    if not changed then
        return
    end
    if InCombatLockdown() then
        SetMapPinsClear(true)
    else
        LayOutMap()
    end
end

local function StopMapWatch()
    if mapTicker then
        mapTicker:Cancel()
        mapTicker = nil
    end
end

local function StartMapWatch()
    CheckMap()
    if not mapTicker and C_Timer and C_Timer.NewTicker then
        mapTicker = C_Timer.NewTicker(TIMING.mapCheck, CheckMap)
    end
end

local function CreateMapLayer()
    local map, canvas = GetWorldMap()
    if not map then
        return false
    end
    local layer = CreateFrame("Frame", "DressedToTheX9sMapPins", canvas)
    layer:SetPoint("TOPLEFT", canvas, "TOPLEFT", 0, 0)
    layer:SetPoint("BOTTOMRIGHT", canvas, "BOTTOMRIGHT", 0, 0)
    if layer.SetFrameLevel and canvas.GetFrameLevel then
        layer:SetFrameLevel(canvas:GetFrameLevel() + LEVELS.markMap)
    end
    -- The layer shows and hides with the map, so its own scripts tell when
    -- the map opens and closes.
    layer:SetScript("OnShow", StartMapWatch)
    layer:SetScript("OnHide", StopMapWatch)
    return layer
end

--------------------------------------------------------------------------------
-- Minimap
--------------------------------------------------------------------------------

local function Number(value)
    if ns.IsSecret(value) or type(value) ~= "number" then
        return nil
    end
    return value
end

-- UNVERIFIED NEW: C_Minimap.GetViewRadius() returns how many yards the
-- minimap shows from its middle to its edge. Without it: no minimap pin.
local function GetMinimapRadius()
    if not (C_Minimap and type(C_Minimap.GetViewRadius) == "function") then
        return nil
    end
    local called, radius = pcall(C_Minimap.GetViewRadius)
    radius = called and Number(radius)
    return radius and radius > 0 and radius or nil
end

-- UNVERIFIED NEW: GetMinimapShape() (defined by addons that reshape the
-- minimap) returns "SQUARE" for a square one; without it the minimap is
-- round. GetCVar("rotateMinimap") returns "1" when the minimap turns with the
-- character.
local function IsMinimapSquare()
    if type(GetMinimapShape) ~= "function" then
        return false
    end
    local called, shape = pcall(GetMinimapShape)
    return called and shape == "SQUARE"
end

local function IsMinimapTurning()
    local getter = (C_CVar and C_CVar.GetCVar) or GetCVar
    if type(getter) ~= "function" then
        return false
    end
    local called, value = pcall(getter, "rotateMinimap")
    return called and value == "1"
end

local function CreateMinimapPin()
    if type(Minimap) ~= "table" or not (Minimap.GetWidth and Minimap.GetFrameLevel) then
        return false
    end
    local pin = CreatePin(Minimap)
    pin:Hide()
    pin.isCurrent = true
    if pin.SetFrameLevel then
        pin:SetFrameLevel(Minimap:GetFrameLevel() + LEVELS.markMinimap)
    end
    return pin
end

-- Puts the pin where the target is on the minimap, or at its edge when the
-- target is out of range. Returns false when it cannot be placed. Not in combat.
local function PlaceMinimapPin(target, distance, bearing)
    local radius = GetMinimapRadius()
    if not (radius and distance and bearing) then
        return false
    end
    local angle = bearing
    if IsMinimapTurning() then
        local facing = ns.Locate.GetFacing()
        if not facing then
            return false
        end
        angle = bearing - facing
    end
    local half = Minimap:GetWidth() / 2
    local scale = half / radius
    local x, y = -math.sin(angle) * distance * scale, math.cos(angle) * distance * scale
    local limit = half - SIZES.minimapEdge
    local reach = IsMinimapSquare() and math.max(math.abs(x), math.abs(y)) or math.sqrt(x * x + y * y)
    local edge = reach > limit
    if edge then
        x, y = x * limit / reach, y * limit / reach
    end
    minimapPin.target = target
    minimapPin:SetLook(edge and "edge" or "current", SIZES.minimapPin, angle)
    minimapPin:SetClear(false)
    minimapPin:ClearAllPoints()
    minimapPin:SetPoint("CENTER", Minimap, "CENTER", x, y)
    return true
end

--------------------------------------------------------------------------------
-- Arrow
--------------------------------------------------------------------------------

local ARROW_LINES = { "Way", "Step", "Items", "Where" } -- top to bottom
local NEWLINE = "\n"

-- Builds the section on the box, width wide. Called once by the box.
function Marks.CreateSection(box, width)
    local panel = Widgets.CreateSection(box, width, { title = L.MARK_ARROW_TITLE, lines = L.MARK_ARROW_HELP })
    local withArt = CanRotate(panel:CreateTexture(nil, "ARTWORK"))
    local left = 0
    if withArt then
        panel.Art = panel:CreateTexture(nil, "ARTWORK")
        panel.Art:SetSize(SIZES.arrowArt, SIZES.arrowArt)
        panel.Art:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, 0)
        panel.Art:SetAtlas(GetAtlas("arrow"))
        left = SIZES.arrowArt + GAP
    end
    panel.x9Left = left
    panel.x9TextWidth = width - left

    -- Way: which way and how far. Step: the step's name, or "Train 1/3". Items:
    -- its list, one line per thing. Where: the point and the place.
    local fonts = { Way = Style.FONTS.body }
    local roles = { Step = "title", Items = "body", Where = "quiet" }
    for _, key in ipairs(ARROW_LINES) do
        local line = panel:CreateFontString(nil, "OVERLAY", fonts[key] or Style.FONTS.small)
        line:SetPoint("TOPLEFT", panel, "TOPLEFT", left, 0)
        line:SetWidth(panel.x9TextWidth)
        line:SetJustifyH("LEFT")
        -- UNVERIFIED NEW (as on the tracker): SetJustifyV("TOP") keeps a cut
        -- line's first lines. Without it the text sits in the middle.
        if line.SetJustifyV then
            line:SetJustifyV("TOP")
        end
        if roles[key] then
            Widgets.PaintText(line, roles[key])
        end
        line.x9LineHeight = key == "Way" and LINE_HEIGHT or SMALL_LINE_HEIGHT
        line.x9MaxLines = key == "Items" and SIZES.stepListMaxLines or SIZES.arrowMaxLines
        panel[key] = line
    end

    -- Every line wraps and the section grows; the tooltip has the whole text of
    -- a line that is longer than its most lines.
    panel.AddTooltipContent = function(_, addLine)
        for _, key in ipairs(ARROW_LINES) do
            local text = panel[key]:GetText()
            if text and text ~= "" then
                addLine(text)
            end
        end
    end
    arrow = panel
    return panel
end

-- Stacks the section's lines, each wrapped to its width, leaves an empty one
-- out and sizes the section, and the box, to fit. Not in a fight, nor from the
-- moment one starts (the box keeps its size), and only when a text changed
-- since the last time (the ticker fills the text ten times a second).
local function LayOutArrow()
    if not arrow or paused or InCombatLockdown() then
        return
    end
    local texts = {}
    for _, key in ipairs(ARROW_LINES) do
        table.insert(texts, arrow[key]:GetText() or "")
    end
    local key = table.concat(texts, NEWLINE)
    if key == arrow.x9LaidOut then
        return
    end
    arrow.x9LaidOut = key
    local y = 0
    for _, lineKey in ipairs(ARROW_LINES) do
        local line = arrow[lineKey]
        local text = line:GetText()
        if text == nil or text == "" then
            line:Hide()
        else
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", arrow, "TOPLEFT", arrow.x9Left, y)
            y = y - Widgets.FitWrapped(line, arrow.x9TextWidth, line.x9LineHeight, line.x9MaxLines)
            line:Show()
        end
    end
    local height = math.max(-y, arrow.Art and SIZES.arrowArt or 0)
    if height ~= arrow.x9Height then
        arrow.x9Height = height
        arrow:SetHeight(height)
        ns.GuardDisplay.Refit()
    end
end

-- The way in words when the direction is not known. The zone is named only
-- while the next step section does not name it.
local function DescribeNoWay(target)
    local isThere = not target.x and ns.Detect.GetZoneName() == target.zone
    if not withStep then
        return isThere and L.MARK_NO_POSITION or L.MARK_NO_DIRECTION
    end
    return (isThere and L.MARK_IN_ZONE or L.MARK_GO_TO):format(target.zone or "")
end

-- The section's lines and its art's turn. target: nil when no place is known
-- for the step. Text and texture only; outside combat the lines are laid out
-- again when a text changed.
local function FillArrow(step, target, distance, bearing)
    if not arrow then
        return
    end
    local way
    local turn -- the art's turn in radians, nil to clear it
    if not target then
        way = L.MARK_NO_PLACE
    elseif paused then
        way = L.MARK_PAUSED
    elseif not target.x or not bearing then
        way = DescribeNoWay(target)
    elseif distance and distance < SIZES.markArriveYards then
        way = L.MARK_HERE
    else
        local facing = ns.Locate.GetFacing()
        local word
        if facing then
            turn = bearing - facing
            word = SectorWord(L.MARK_DIRECTIONS, turn)
        else
            word = SectorWord(L.MARK_COMPASS, bearing)
        end
        way = distance and L.MARK_WAY:format(word, L.MARK_DISTANCE:format(math.floor(distance + 0.5))) or word
    end
    arrow.Way:SetText(way)
    local text, items
    if withStep then
        text, items = ns.Route.GetStepDetail(step)
    end
    arrow.Step:SetText(text or "")
    arrow.Items:SetText(items and table.concat(items, NEWLINE) or "")
    local point = target and DescribePoint(target)
    -- The next step section names a dungeon step's dungeon instead of its
    -- place: the place then stays here.
    local place = target and not placeShown and ns.Locate.DescribePlace(target)
    arrow.Where:SetText(point and place and L.MARK_PLACE:format(point, place) or point or place or "")
    if arrow.Art then
        SetArtClear(arrow.Art, turn == nil)
        if turn then
            arrow.Art:SetRotation(turn)
        end
    end
    LayOutArrow()
end

--------------------------------------------------------------------------------
-- Following the character
--------------------------------------------------------------------------------

local function StopTicker()
    if ticker then
        ticker:Cancel()
        ticker = nil
    end
end

-- In a fight: the art turns clear and the arrow says it waits. Text and
-- colour only; the end of the fight puts everything back.
local function Pause()
    paused = true
    StopTicker()
    if minimapPin then
        minimapPin:SetClear(true)
    end
    local target = ns.Locate.GetMarks().current
    if arrow and target then
        FillArrow(target.step, target)
    end
end

-- Moves the minimap pin and turns the arrow. Runs on the ticker, outside
-- combat and instances.
local function Follow()
    if InCombatLockdown() then
        Pause()
        return
    end
    local target = ns.Locate.GetMarks().current
    if not target then
        return
    end
    local distance, bearing = ns.Locate.GetDirection(target)
    if minimapPin and Marks.IsOn("minimap") and target.x then
        SetShown(minimapPin, PlaceMinimapPin(target, distance, bearing))
    end
    if arrow and arrow:IsVisible() then
        FillArrow(target.step, target, distance, bearing)
    end
end

-- Builds, shows, hides and places every mark for the current settings and
-- targets. In a fight it waits: the end of the fight calls it again.
local function Apply()
    if InCombatLockdown() then
        return
    end
    paused = false
    local target = ns.Locate.GetMarks().current
    local outside = not IsInInstanceNow()

    if arrow then
        local pack = ns.Packs.GetActive()
        local step
        if pack and not ns.Route.GetFreeGoal() then
            step = ns.Route.GetCurrent()
        end
        withStep = not ns.Tracker.IsWanted()
        placeShown = not withStep and target ~= nil
            and ns.Tracker.GetWhere(target.step, pack) == ns.Locate.DescribePlace(target)
        -- A step without a known place says so only when nothing else names it.
        local wantArrow = ns.Box.IsOn("whereToGo") and step ~= nil and outside and (target ~= nil or withStep)
        if wantArrow then
            FillArrow(step, target, ns.Locate.GetDirection(target))
        end
        SetShown(arrow, wantArrow)
        ns.GuardDisplay.Refit()
    end

    local wantPin = Marks.IsOn("minimap") and target ~= nil and target.x ~= nil and outside
    if wantPin and minimapPin == nil then
        minimapPin = CreateMinimapPin()
    end
    if minimapPin then
        SetShown(minimapPin, wantPin and PlaceMinimapPin(target, ns.Locate.GetDirection(target)))
    end

    if mapLayer == nil then
        mapLayer = CreateMapLayer()
    end
    mapDirty = true
    if mapLayer and mapLayer:IsVisible() then
        LayOutMap()
    end

    local follow = target ~= nil and target.x ~= nil and outside
        and ((arrow and arrow:IsVisible()) or (minimapPin and wantPin))
    if follow and not ticker and C_Timer and C_Timer.NewTicker then
        ticker = C_Timer.NewTicker(TIMING.markUpdate, Follow)
    elseif not follow then
        StopTicker()
    end
end
Marks.Refresh = Apply

-- Switches one kind of mark on or off, now or after the fight.
function Marks.Set(kind, on)
    if DEFAULTS[kind] == nil or not (ns.charDB and ns.charDB.marking) then
        return
    end
    ns.charDB.marking[kind] = on and true or false
    Widgets.AfterCombat("marks", Apply)
    NotifySettings()
end

--------------------------------------------------------------------------------
-- The switch for all marks (item 3)
--------------------------------------------------------------------------------

-- The kinds that are on, or that a click would turn back on, as words.
local function ListKinds(test)
    local words = {}
    for _, kind in ipairs(KINDS) do
        if test(kind) then
            table.insert(words, L.MARK_KINDS[kind])
        end
    end
    return table.concat(words, L.MARK_LIST_SEPARATOR)
end

-- What a click turns back on: the kinds that were on before the last click
-- that turned them off, or all of them.
local function GetRestore()
    local restore = ns.charDB and ns.charDB.marking and ns.charDB.marking.restore
    if type(restore) == "table" then
        for _, kind in ipairs(KINDS) do
            if restore[kind] then
                return restore
            end
        end
    end
    return DEFAULTS
end

-- One click: every kind off, remembering which were on; the next click puts
-- those back. In a fight the click waits for the fight to end (a second click
-- in the same fight takes it back).
function Marks.ToggleAll()
    local settings = ns.charDB and ns.charDB.marking
    if not settings then
        return
    end
    if InCombatLockdown() then
        pendingSwitch = not pendingSwitch
        print(pendingSwitch and L.MARK_SWITCH_LATER or L.MARK_SWITCH_CANCELLED)
        NotifySettings()
        return
    end
    pendingSwitch = false
    if Marks.IsAnyOn() then
        settings.restore = {}
        for _, kind in ipairs(KINDS) do
            settings.restore[kind] = Marks.IsOn(kind)
            settings[kind] = false
        end
    else
        local restore = GetRestore()
        for _, kind in ipairs(KINDS) do
            settings[kind] = restore[kind] == true
        end
        settings.restore = nil
    end
    Apply()
    NotifySettings()
end

local function HideTooltipNow()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

local function ShowSwitchTooltip(button)
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.AddLine) then
        return
    end
    local color = Style.COLORS.body
    local function AddLine(text)
        GameTooltip:AddLine(text, color.r, color.g, color.b, true)
    end
    local on = Marks.IsAnyOn()
    GameTooltip:SetOwner(button, "ANCHOR_BOTTOMRIGHT")
    GameTooltip:SetText(L.MARK_SWITCH_TITLE)
    AddLine(on and L.MARK_SWITCH_STATE_ON:format(ListKinds(Marks.IsOn)) or L.MARK_SWITCH_STATE_OFF)
    local restore = GetRestore()
    local action = on and L.MARK_SWITCH_CLICK_OFF or L.MARK_SWITCH_CLICK_ON:format(ListKinds(function(kind)
        return restore[kind] == true
    end))
    if pendingSwitch then
        AddLine(on and L.MARK_SWITCH_PENDING_OFF or L.MARK_SWITCH_PENDING_ON)
    else
        AddLine(action)
        if InCombatLockdown() then
            AddLine(L.MARK_SWITCH_FIGHT)
        end
    end
    AddLine(L.MARK_SWITCH_MORE)
    GameTooltip:Show()
end

-- Shows the state on one switch: the pin filled and the word "on", or the
-- pin hollow (its art faded) and the word "off". Text and colour only, so it
-- may change in a fight.
local function ShowSwitchState(button)
    local on = Marks.IsAnyOn()
    button.Word:SetText(on and L.MARK_ON or L.MARK_OFF)
    Widgets.PaintText(button.Word, on and "body" or "quiet")
    if button.Art then
        SetArtClear(button.Art, false)
        if button.Art.SetDesaturated then
            button.Art:SetDesaturated(not on)
        end
        if button.Art.SetAlpha then
            button.Art:SetAlpha(on and 1 or Style.ALPHA.dim)
        end
    else
        Widgets.PaintTexture(button.Hole, "black", on and 0 or nil)
    end
    if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(button) then
        ShowSwitchTooltip(button)
    end
end

-- A small map-pin button for a panel's title line: one click turns every
-- mark off, the next turns them back on. Fixed size (the longer word fits),
-- so nothing moves when it changes. The caller anchors it. Not in combat.
-- At the right end of a title line, where the panel's settings button is, it
-- takes that button in at its own right end: the two then stand side by side,
-- wherever the caller puts the switch. alone: the caller places both.
function Marks.CreateSwitch(parent, alone)
    local button = CreateFrame("Button", nil, parent)
    local icon = SIZES.markSwitchIcon
    local atlas = GetAtlas("current")
    if atlas then
        button.Art = button:CreateTexture(nil, "ARTWORK")
        button.Art:SetSize(icon, icon)
        button.Art:SetPoint("LEFT", button, "LEFT", 0, 0)
        button.Art:SetAtlas(atlas)
    else
        button.Fill = button:CreateTexture(nil, "ARTWORK", nil, 1)
        button.Fill:SetSize(icon, icon)
        button.Fill:SetPoint("LEFT", button, "LEFT", 0, 0)
        Widgets.PaintTexture(button.Fill, "accent")
        button.Hole = button:CreateTexture(nil, "ARTWORK", nil, 2)
        local hole = icon - 2 * SIZES.markPinHole
        button.Hole:SetSize(hole, hole)
        button.Hole:SetPoint("CENTER", button.Fill, "CENTER", 0, 0)
    end
    button.Word = button:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    button.Word:SetPoint("LEFT", button, "LEFT", icon + SPACE.xxs, 0)
    button.Word:SetJustifyH("LEFT")
    local widest = 0
    for _, word in ipairs({ L.MARK_ON, L.MARK_OFF }) do
        button.Word:SetText(word)
        widest = math.max(widest, Widgets.MeasureText(button.Word))
    end
    button.Word:SetWidth(widest)
    local width = icon + SPACE.xxs + widest
    local settings = not alone and parent.SettingsButton
    if settings then
        width = width + settings:GetWidth()
        settings:ClearAllPoints()
        settings:SetPoint("RIGHT", button, "RIGHT", 0, 0)
        if settings.SetFrameLevel and button.GetFrameLevel then
            settings:SetFrameLevel(button:GetFrameLevel() + 1) -- a click on it is not one on the switch
        end
    end
    button:SetSize(width, SIZES.markSwitchHeight)
    button:EnableMouse(true)
    if button.RegisterForClicks then
        button:RegisterForClicks("LeftButtonUp")
    end
    button:SetScript("OnClick", function()
        Marks.ToggleAll()
    end)
    button:SetScript("OnEnter", ShowSwitchTooltip)
    button:SetScript("OnLeave", HideTooltipNow)
    table.insert(switches, button)
    ShowSwitchState(button)
    return button
end

Marks.OnSettingsChange(function()
    for _, button in ipairs(switches) do
        ShowSwitchState(button)
    end
end)

-- UNVERIFIED UI09 (as the animations): PLAYER_REGEN_DISABLED fires as a fight
-- starts, before the lockdown, so the addon's own frames may still hide.
-- Should the lockdown already hold, the marks pause instead.
local function OnFightStart()
    if InCombatLockdown() then
        Pause()
        return
    end
    Pause()
    if minimapPin then
        minimapPin:Hide()
    end
end

ns.XPGuard.OnEnterWorld(Apply)
ns.Locate.OnChange(function()
    mapDirty = true
    Apply()
end)
ns.On("PLAYER_REGEN_ENABLED", function()
    if pendingSwitch then
        Marks.ToggleAll() -- the click made in the fight; it applies the marks too
    else
        Apply()
    end
end)
pcall(ns.On, "PLAYER_REGEN_DISABLED", OnFightStart)
-- Blizzard's map may load after this addon: try the map pins again then.
ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName and mapLayer == false and GetWorldMap() then
        mapLayer = nil
        Widgets.AfterCombat("marks", Apply)
    end
end)
