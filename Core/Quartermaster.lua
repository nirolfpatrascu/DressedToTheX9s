-- Quartermaster: what a planned character still needs that another of the
-- player's characters could make, buy or send. No frames here;
-- UI\QuartermasterCard.lua shows it.
--
-- A character with a finished setup writes its list to the account's saved
-- table, ns.db.quartermaster[<name>-<realm>]:
--   name, realm, faction, title (the plan's), at (time()), needs = list of
--   { kind, item, count, profession }, kinds:
--     craft     an open craft step of the route (profession from the item's
--               source, when the pack names one), unless this character
--               has that profession itself
--     buy       an open buy step of the route
--     supply    a row of the Prep lists for items that is short (count)
--     material  a row of the pack's optional materials list that is short
--     bags      count empty bag slots (no item)
-- Every other character of the account reads those lists. Only IDs and
-- counts from the pack and the game are kept: no material is guessed, so a
-- pack without a materials list has no material rows.
--
-- The names stay in this account's saved variables on this computer. The
-- bug report never reads this table.
--
-- UNVERIFIED NEW: UnitName("player") and GetRealmName() (as in
-- Core\Events.lua); C_Container.GetContainerNumSlots(bag) returns 0 for an
-- empty bag slot, bags 1 to 4. Probes:
--   /dump UnitName("player"), GetRealmName()
--   /run for b=1,4 do print(b, C_Container.GetContainerNumSlots(b)) end
-- Without them: no list is saved (no name), or no bags row.
--
-- Reads only, outside combat. Nothing here changes the plan or the guard.

local addonName, ns = ...

local Quartermaster = {}
ns.Quartermaster = Quartermaster

local EMPTY = {}
local BAG_SLOTS = 4
local SUPPLY_LISTS = { "consumables", "ammo", "petFood" }

local handlers = {}
local entered = false

-- Calls handler() when a list changed.
function Quartermaster.OnChange(handler)
    table.insert(handlers, handler)
end

local function Text(value)
    if ns.IsSecret(value) or type(value) ~= "string" or value == "" then
        return nil
    end
    return value
end

-- This character's key, name and realm; nil when the client does not say.
local function GetSelf()
    local name = type(UnitName) == "function" and Text((UnitName("player")))
    local realm = type(GetRealmName) == "function" and Text((GetRealmName()))
    if not name or not realm then
        return nil
    end
    return name .. "-" .. realm, name, realm
end

local function GetStore(create)
    if not ns.db then
        return nil
    end
    if create then
        ns.db.quartermaster = ns.db.quartermaster or {}
    end
    return ns.db.quartermaster
end

local function CountEmptyBagSlots()
    if not (C_Container and type(C_Container.GetContainerNumSlots) == "function") then
        return nil
    end
    local empty = 0
    for bag = 1, BAG_SLOTS do
        local called, slots = pcall(C_Container.GetContainerNumSlots, bag)
        if not called or ns.IsSecret(slots) or type(slots) ~= "number" then
            return nil
        end
        if slots == 0 then
            empty = empty + 1
        end
    end
    return empty
end

-- What this character still needs from others, from its plan as it stands.
function Quartermaster.BuildNeeds()
    local needs = {}
    local pack = ns.Packs.GetActive()
    if not pack then
        return needs
    end
    for _, step in ipairs(ns.Route.GetSteps() or EMPTY) do
        if (step.type == "craft" or step.type == "buy") and step.item and not ns.Route.IsClosed(step) then
            local item = step.type == "craft" and ns.Gear.FindItem(step.item)
            local source = item and item.source or EMPTY
            local profession = source.type == "craft" and source.profession or nil
            -- A craft of a profession this character has is its own work.
            if not (profession and ns.Detect.FindProfession(profession)) then
                table.insert(needs, { kind = step.type, item = step.item, profession = profession })
            end
        end
    end
    for _, listName in ipairs(SUPPLY_LISTS) do
        for _, row in ipairs(ns.Prep.GetList(listName)) do
            if row.item and row.have ~= nil and row.have < row.wanted then
                table.insert(needs, { kind = "supply", item = row.item, count = row.wanted - row.have })
            end
        end
    end
    for _, entry in ipairs(pack.materials or EMPTY) do
        local have = ns.Detect.CountItem(entry.item, true)
        local wanted = entry.count or 1
        if have ~= nil and have < wanted then
            table.insert(needs, { kind = "material", item = entry.item, count = wanted - have })
        end
    end
    local emptyBags = CountEmptyBagSlots()
    if emptyBags and emptyBags > 0 then
        table.insert(needs, { kind = "bags", count = emptyBags })
    end
    return needs
end

local function Same(a, b)
    if #a ~= #b then
        return false
    end
    for index, need in ipairs(a) do
        local other = b[index]
        if need.kind ~= other.kind or need.item ~= other.item or need.count ~= other.count
            or need.profession ~= other.profession then
            return false
        end
    end
    return true
end

local function Notify()
    for _, handler in ipairs(handlers) do
        local succeeded, message = pcall(handler)
        if not succeeded and ns.ReportError then
            ns.ReportError(message)
        end
    end
end

-- Writes this character's list, when it has a finished setup. A character
-- whose plan is gone (no pack, or setup not finished) loses its entry.
local function Update()
    if not entered or InCombatLockdown() then
        return
    end
    local key, name, realm = GetSelf()
    local store = key and GetStore(true)
    if not store then
        return
    end
    local pack = ns.Packs.GetActive()
    local profile = ns.Profile.Get()
    if not pack or not profile or not profile.done then
        if store[key] then
            store[key] = nil
            Notify()
        end
        return
    end
    local needs = Quartermaster.BuildNeeds()
    local entry = store[key]
    local _, _, faction = ns.Packs.GetCharacter()
    if entry and entry.title == pack.title and entry.faction == faction and Same(entry.needs or EMPTY, needs) then
        return
    end
    store[key] = { name = name, realm = realm, faction = faction, title = pack.title,
        at = time and time() or nil, needs = needs }
    Notify()
end

-- The lists to show on this character: every other character's, most
-- recent first, each { key, name, realm, faction, title, at, needs,
-- otherRealm, otherFaction }; with includeSelf, this character's own first
-- (isSelf). Entries without needs are left out.
function Quartermaster.GetLists(includeSelf)
    local lists = {}
    local selfKey, _, selfRealm = GetSelf()
    local _, _, selfFaction = ns.Packs.GetCharacter()
    for key, entry in pairs(GetStore() or EMPTY) do
        local isSelf = key == selfKey
        if type(entry) == "table" and #(entry.needs or EMPTY) > 0 and (includeSelf or not isSelf) then
            table.insert(lists, { key = key, name = entry.name, realm = entry.realm, faction = entry.faction,
                title = entry.title, at = entry.at, needs = entry.needs, isSelf = isSelf,
                otherRealm = selfRealm ~= nil and entry.realm ~= selfRealm,
                otherFaction = selfFaction ~= nil and entry.faction ~= nil and entry.faction ~= selfFaction })
        end
    end
    table.sort(lists, function(a, b)
        if a.isSelf ~= b.isSelf then
            return a.isSelf
        end
        if (a.at or 0) ~= (b.at or 0) then
            return (a.at or 0) > (b.at or 0)
        end
        return a.key < b.key
    end)
    return lists
end

-- What this character has for a need: for an item, how many it carries
-- (bags and bank); for a craft, its rank in the profession (nil without
-- it). Each nil when it cannot be told.
function Quartermaster.GetOwn(need)
    local carried = need.item and ns.Detect.CountItem(need.item, true) or nil
    local rank
    if need.kind == "craft" and need.profession then
        local profession = ns.Detect.FindProfession(need.profession)
        rank = profession and profession.rank or nil
    end
    return carried, rank
end

-- Forgets a character's list (a deleted or renamed character). name: the
-- character's name, or name-realm, any case. Returns how many were removed.
function Quartermaster.Forget(name)
    local store = GetStore()
    local removed = 0
    name = tostring(name or ""):lower()
    for key, entry in pairs(store or EMPTY) do
        if key:lower() == name or (type(entry) == "table" and tostring(entry.name):lower() == name) then
            store[key] = nil
            removed = removed + 1
        end
    end
    if removed > 0 then
        Notify()
    end
    return removed
end

-- Whether the card shows at login.
function Quartermaster.IsCardOn()
    local ui = ns.db and ns.db.ui
    return ui == nil or ui.quartermasterCard ~= false
end

function Quartermaster.SetCardOn(on)
    ns.db.ui = ns.db.ui or {}
    ns.db.ui.quartermasterCard = on and true or false
end

ns.XPGuard.OnEnterWorld(function()
    entered = true
    Update()
end)
ns.Route.OnChange(Update)
ns.Prep.OnChange(Update)
ns.Profile.OnChange(Update)
ns.On("BAG_UPDATE_DELAYED", Update)
ns.On("PLAYER_REGEN_ENABLED", Update)
