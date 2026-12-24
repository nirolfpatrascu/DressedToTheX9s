-- Locate: where the route's current step sends the character, for the map
-- pins, the minimap pin and the arrow (UI\Marks.lua). Pack-blind: zone names
-- come from the pack's step locations (docs\PACK-SCHEMA.md, steps[].location).
--
-- Where a step points, in this order:
--   1. a quest step whose quest is in the log: the game's own position for it
--      (the quest's mark on the map): the objective while it is open, the
--      turn-in once it is complete
--   2. the pack's location: for a quest step the giver before the quest is
--      taken, then the objective, then the turn-in; for any other step its
--      first point
--   3. neither: the zone name, without a position
-- A zone's map is found by its name, from the game, at runtime. When that
-- fails, the target keeps its zone name and has no position.
--
-- Nothing here sets, clears or reads a waypoint of the player's: the marks
-- are the addon's own.

local addonName, ns = ...

local Locate = {}
ns.Locate = Locate

local EMPTY = {}
local MAX_DEPTH = 10 -- parents walked up from the character's map to the top
local PERCENT = 100 -- pack coordinates are 0 to 100, the client's 0 to 1

-- The point a quest step goes to in each state. "accept" steps always go to
-- the giver.
local QUEST_POINTS = { available = "giver", upcoming = "giver", inProgress = "objective", ready = "turnin" }

local changeHandlers = {}
local mapIndex = {} -- zone name -> map ID, filled from every top map searched
local zoneMaps = {} -- zone name -> true when its map is of the zone type
local searchedTops = {} -- top map ID -> true once its maps are in the index
local cache -- { current = target or nil, also = { target, ... } }; nil when stale
local notifyTimer

--------------------------------------------------------------------------------
-- Safe calls
--------------------------------------------------------------------------------

local function Plain(value)
    if ns.IsSecret(value) then
        return nil
    end
    return value
end

local function Returns(called, ...)
    if not called then
        return nil
    end
    return ...
end

-- Calls a client function. Returns everything it returned, or nil when it is
-- missing or fails. The caller passes each value through Plain.
local function Call(func, ...)
    if type(func) ~= "function" then
        return nil
    end
    return Returns(pcall(func, ...))
end

local function Number(value)
    value = Plain(value)
    return type(value) == "number" and value or nil
end

-- The x and y of a client position (a table with x and y, or GetXY).
local function ReadXY(position)
    if type(position) ~= "table" then
        return nil
    end
    local x, y
    if type(position.GetXY) == "function" then
        x, y = Call(position.GetXY, position)
    else
        x, y = position.x, position.y
    end
    x, y = Number(x), Number(y)
    if x and y then
        return x, y
    end
    return nil
end

--------------------------------------------------------------------------------
-- Maps by zone name
--------------------------------------------------------------------------------

-- UNVERIFIED A07: C_Map.GetBestMapForUnit("player") returns the map the
-- character is on.
local function GetPlayerMap()
    return Number(Call(C_Map and C_Map.GetBestMapForUnit, "player"))
end

-- UNVERIFIED NEW: C_Map.GetMapInfo(mapID) returns a table with name, mapType
-- and parentMapID, and C_Map.GetMapChildrenInfo(mapID, nil, true) returns such
-- tables, with mapID, for every map under it. Enum.UIMapType.Zone is a zone's
-- map type (a zone wins over another map of the same name). Without them no
-- zone is found: targets keep their zone name and get no position.
local function SearchFrom(mapID)
    if not (C_Map and type(C_Map.GetMapInfo) == "function" and type(C_Map.GetMapChildrenInfo) == "function") then
        return
    end
    local top = mapID
    for _ = 1, MAX_DEPTH do
        local info = Call(C_Map.GetMapInfo, top)
        local parent = type(info) == "table" and Number(info.parentMapID)
        if not parent or parent == 0 then
            break
        end
        top = parent
    end
    if searchedTops[top] then
        return
    end
    searchedTops[top] = true

    local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone
    local function Add(info, id)
        if type(info) ~= "table" then
            return
        end
        local name = Plain(info.name)
        id = id or Number(info.mapID)
        if type(name) ~= "string" or not id then
            return
        end
        local isZone = zoneType ~= nil and Plain(info.mapType) == zoneType
        if mapIndex[name] == nil or (isZone and not zoneMaps[name]) then
            mapIndex[name], zoneMaps[name] = id, isZone
        end
    end
    Add(Call(C_Map.GetMapInfo, top), top)
    local children = Call(C_Map.GetMapChildrenInfo, top, nil, true)
    for _, info in ipairs(type(children) == "table" and children or EMPTY) do
        Add(info)
    end
end

-- The map ID of a zone, by its name as the game writes it, or nil.
function Locate.FindMap(zone)
    if type(zone) ~= "string" then
        return nil
    end
    if mapIndex[zone] == nil then
        local playerMap = GetPlayerMap()
        if playerMap then
            SearchFrom(playerMap)
        end
    end
    return mapIndex[zone]
end

-- The name the game gives a map, or nil.
function Locate.GetMapName(mapID)
    local info = Call(C_Map and C_Map.GetMapInfo, mapID)
    local name = type(info) == "table" and Plain(info.name)
    return type(name) == "string" and name or nil
end

--------------------------------------------------------------------------------
-- Positions
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: C_Map.GetPlayerMapPosition(mapID, "player") returns the
-- character's position on that map, x and y from 0 to 1 (nothing in an
-- instance). Returns the map, x and y, or nil.
function Locate.GetPlayerPosition()
    local mapID = GetPlayerMap()
    if not mapID then
        return nil
    end
    local x, y = ReadXY(Call(C_Map.GetPlayerMapPosition, mapID, "player"))
    if not x then
        return nil
    end
    return mapID, x, y
end

-- UNVERIFIED NEW: CreateVector2D(x, y) makes a map position, and
-- C_Map.GetWorldPosFromMapPos(mapID, position) returns the continent and the
-- world position in yards (x to the north, y to the west). Returns the
-- continent, north and west, or nil.
function Locate.ToWorld(mapID, x, y)
    if type(CreateVector2D) ~= "function" or not (C_Map and C_Map.GetWorldPosFromMapPos) then
        return nil
    end
    local position = Call(CreateVector2D, x, y)
    if not position then
        return nil
    end
    local continent, world = Call(C_Map.GetWorldPosFromMapPos, mapID, position)
    local north, west = ReadXY(world)
    continent = Plain(continent)
    if not north or continent == nil then
        return nil
    end
    return continent, north, west
end

-- UNVERIFIED NEW: C_Map.GetMapRectOnMap(mapID, otherMapID) returns where a
-- map lies on another, as minX, maxX, minY, maxY from 0 to 1. Returns where
-- a target is on the map shown, or nil when it is not on it.
function Locate.PlaceOnMap(target, mapID)
    if not (target and target.mapID and target.x) then
        return nil
    end
    local x, y = target.x, target.y
    if target.mapID ~= mapID then
        local minX, maxX, minY, maxY = Call(C_Map and C_Map.GetMapRectOnMap, target.mapID, mapID)
        minX, maxX, minY, maxY = Number(minX), Number(maxX), Number(minY), Number(maxY)
        if not (minX and maxX and minY and maxY) or maxX <= minX or maxY <= minY then
            return nil
        end
        x, y = minX + x * (maxX - minX), minY + y * (maxY - minY)
    end
    if x < 0 or x > 1 or y < 0 or y > 1 then
        return nil
    end
    return x, y
end

-- UNVERIFIED NEW: GetPlayerFacing() returns where the character faces, in
-- radians counterclockwise from north (nothing where the client hides it).
function Locate.GetFacing()
    return Number(Call(GetPlayerFacing))
end

-- How far and which way a target is: yards (nil when only the direction is
-- known) and the bearing in radians counterclockwise from north. nil when the
-- client cannot tell (another continent, an instance, no positions).
function Locate.GetDirection(target)
    if not (target and target.mapID and target.x) then
        return nil
    end
    local playerMap, px, py = Locate.GetPlayerPosition()
    if not playerMap then
        return nil
    end
    local playerContinent, playerNorth, playerWest = Locate.ToWorld(playerMap, px, py)
    local continent, north, west = Locate.ToWorld(target.mapID, target.x, target.y)
    if playerContinent ~= nil and continent ~= nil then
        if continent ~= playerContinent then
            return nil
        end
        local dNorth, dWest = north - playerNorth, west - playerWest
        return math.sqrt(dNorth * dNorth + dWest * dWest), math.atan2(dWest, dNorth)
    end
    -- Without world positions, on the same map: the direction from the map
    -- (east is +x, south is +y), no distance.
    if playerMap == target.mapID then
        local dEast, dSouth = target.x - px, target.y - py
        if dEast == 0 and dSouth == 0 then
            return nil
        end
        return nil, math.atan2(-dEast, -dSouth)
    end
    return nil
end

--------------------------------------------------------------------------------
-- The game's own quest positions
--------------------------------------------------------------------------------

-- UNVERIFIED NEW: C_QuestLog.GetQuestsOnMap(mapID) returns, for the quests in
-- the log with a mark on that map, tables with questID, x and y from 0 to 1.
local function FindQuestOnMap(questID, mapID)
    local list = Call(C_QuestLog and C_QuestLog.GetQuestsOnMap, mapID)
    for _, entry in ipairs(type(list) == "table" and list or EMPTY) do
        if type(entry) == "table" and Plain(entry.questID) == questID then
            local x, y = Number(entry.x), Number(entry.y)
            if x and y then
                return x, y
            end
        end
    end
    return nil
end

-- UNVERIFIED NEW: C_QuestLog.GetNextWaypoint(questID) returns a map ID, x and
-- y for a quest in the log whose next stop is on another map.
-- Returns the map, x and y of a quest in the log, or nil.
local function GetGamePosition(questID, maps)
    for _, mapID in ipairs(maps) do
        local x, y = FindQuestOnMap(questID, mapID)
        if x then
            return mapID, x, y
        end
    end
    local mapID, x, y = Call(C_QuestLog and C_QuestLog.GetNextWaypoint, questID)
    mapID, x, y = Number(mapID), Number(x), Number(y)
    if mapID and x and y then
        return mapID, x, y
    end
    return nil
end

--------------------------------------------------------------------------------
-- Targets
--------------------------------------------------------------------------------

-- A target: step, point ("giver", "objective", ...), zone, place, npc, status
-- (of the pack's point; nil for the game's own position), source ("game" or
-- "pack"), and mapID, x, y (0 to 1) when it has a position.

-- The first point of that kind with a position, else the first of that kind.
-- Any kind when point is nil.
local function PickSpot(location, point)
    local found
    for _, spot in ipairs(location) do
        if point == nil or spot.point == point then
            if spot.x and spot.y then
                return spot
            end
            found = found or spot
        end
    end
    return found
end

-- The zone every point of the location names, or nil.
local function GetSharedZone(location)
    local zone
    for _, spot in ipairs(location) do
        if zone and spot.zone ~= zone then
            return nil
        end
        zone = spot.zone
    end
    return zone
end

local function FromSpot(step, spot)
    local target = { step = step, point = spot.point, zone = spot.zone, place = spot.place, npc = spot.npc,
        status = spot.status or "unknown", source = "pack" }
    if spot.x and spot.y then
        local mapID = Locate.FindMap(spot.zone)
        if mapID then
            target.mapID, target.x, target.y = mapID, spot.x / PERCENT, spot.y / PERCENT
        end
    end
    return target
end

-- Where a step points now, or nil (done, skipped, or nothing known).
function Locate.GetTarget(step)
    local state = ns.Route.GetState(step)
    if state == "done" or state == "skipped" then
        return nil
    end
    local location = type(step.location) == "table" and step.location or EMPTY
    local point
    if step.type == "quest" then
        point = step.action == "accept" and "giver" or QUEST_POINTS[state] or "giver"
        if state == "inProgress" or state == "ready" then
            local spot = PickSpot(location, point)
            local maps = {}
            local playerMap = GetPlayerMap()
            if playerMap then
                table.insert(maps, playerMap)
            end
            local spotMap = spot and Locate.FindMap(spot.zone)
            if spotMap and spotMap ~= playerMap then
                table.insert(maps, spotMap)
            end
            local mapID, x, y = GetGamePosition(step.quest, maps)
            if mapID then
                local target = spot and FromSpot(step, spot) or { step = step }
                target.point, target.source, target.status = point, "game", nil
                target.mapID, target.x, target.y = mapID, x, y
                target.zone = Locate.GetMapName(mapID) or target.zone
                return target
            end
        end
    end
    local spot = PickSpot(location, point)
    if spot then
        return FromSpot(step, spot)
    end
    -- No point of that kind: the zone alone, when every point is in one zone.
    local zone = GetSharedZone(location)
    if zone then
        return { step = step, point = point, zone = zone, source = "pack", status = "unknown" }
    end
    return nil
end

-- "<zone>, <place>", "<zone>", or nil.
function Locate.DescribePlace(target)
    if not (target and target.zone) then
        return nil
    end
    if target.place then
        return ns.L.MARK_PLACE:format(target.zone, target.place)
    end
    return target.zone
end

-- The current step's target (nil without one) and the targets of the other
-- available steps that have a position.
function Locate.GetMarks()
    if cache then
        return cache
    end
    local current, also = nil, {}
    if ns.Packs.GetActive() then
        local step, others = ns.Route.GetCurrent()
        current = step and Locate.GetTarget(step)
        for _, other in ipairs(others or EMPTY) do
            local target = Locate.GetTarget(other)
            if target and target.x then
                table.insert(also, target)
            end
        end
    end
    cache = { current = current, also = also }
    return cache
end

--------------------------------------------------------------------------------
-- Changes
--------------------------------------------------------------------------------

-- Calls handler() once after the targets may have changed (route, quest log,
-- zone, login).
function Locate.OnChange(handler)
    table.insert(changeHandlers, handler)
end

local function Notify()
    notifyTimer = nil
    for _, handler in ipairs(changeHandlers) do
        local succeeded, message = pcall(handler)
        if not succeeded and ns.ReportError then
            ns.ReportError(message)
        end
    end
end

-- Several changes in one frame cause one notice, on the next frame.
local function Changed()
    cache = nil
    if notifyTimer then
        return
    end
    if C_Timer and C_Timer.NewTicker then
        notifyTimer = C_Timer.NewTicker(0, Notify, 1)
    else
        Notify()
    end
end

ns.Route.OnChange(Changed)
ns.XPGuard.OnEnterWorld(Changed)
ns.On("ZONE_CHANGED_NEW_AREA", Changed)
ns.On("QUEST_LOG_UPDATE", Changed)
