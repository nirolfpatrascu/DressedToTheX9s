-- Gear collection: the active pack's items, their state, their source in
-- words, the pick for each slot and set, and what an item costs in XP.

local addonName, ns = ...
local L = ns.L

local Gear = {}
ns.Gear = Gear

local EMPTY = {}

-- Source types in the order of the "by source" view.
Gear.SOURCE_ORDER = { "quest", "dungeon", "world", "craft", "vendor", "reputation", "pvp", "event" }

-- The first pack item with this ID, or nil.
function Gear.FindItem(itemID)
    local pack = ns.Packs.GetActive()
    for _, item in ipairs(pack and pack.items or EMPTY) do
        if item.id == itemID then
            return item
        end
    end
    return nil
end

-- The step that gets the item: a step with this item, else the quest step of
-- its source quest. nil when the route has none.
function Gear.GetSourceStep(item)
    local quest = item.source and item.source.type == "quest" and item.source.quest
    local questStep
    for _, step in ipairs(ns.Route.GetSteps()) do
        if step.item == item.id then
            return step
        end
        if quest and step.type == "quest" and step.quest == quest and not questStep then
            questStep = step
        end
    end
    return questStep
end

-- Whether the player skipped the step that gets the item.
function Gear.IsSkipped(item)
    local step = Gear.GetSourceStep(item)
    return step ~= nil and ns.Route.GetState(step) == "skipped"
end

-- equipped, owned, bank, skipped or missing. An item the game shows is never
-- skipped. When the client cannot tell, the item counts as missing.
function Gear.GetItemState(itemID)
    local item = Gear.FindItem(itemID)
    local place = ns.Detect.GetItemPlace(itemID, item and item.count)
    if place == "equipped" then
        return "equipped"
    elseif place == "bags" then
        return "owned"
    elseif place == "bank" then
        return "bank"
    elseif item and Gear.IsSkipped(item) then
        return "skipped"
    end
    return "missing"
end

local function IsInSet(item, setID)
    for _, id in ipairs(item.sets or EMPTY) do
        if id == setID then
            return true
        end
    end
    return false
end

-- Whether the item is the best pick of its slot for the set (the item's
-- optional `best` list). Without setID: for any set.
function Gear.IsBest(item, setID)
    for _, id in ipairs(item.best or EMPTY) do
        if setID == nil or id == setID then
            return true
        end
    end
    return false
end

-- The pick for a slot in a set: the first item of that slot and set, in pack
-- order, that is best for the set and not skipped; if there is none, the
-- first that is not skipped. So skipping the best item's step moves the pick
-- to the next variant.
function Gear.GetPick(slot, setID)
    local pack = ns.Packs.GetActive()
    local first
    for _, item in ipairs(pack and pack.items or EMPTY) do
        if item.slot == slot and IsInSet(item, setID) and not Gear.IsSkipped(item) then
            if Gear.IsBest(item, setID) then
                return item
            end
            first = first or item
        end
    end
    return first
end

-- The items to list for a set of set IDs (nil: every set). Without "every
-- variant", an item is listed when it is the pick of one of its sets, or when
-- it was skipped. Items without a set are always listed.
function Gear.GetItems(setFilter)
    local pack = ns.Packs.GetActive()
    local everyVariant = ns.Profile.Get().everyVariant
    local items = {}
    for _, item in ipairs(pack and pack.items or EMPTY) do
        local sets = item.sets or EMPTY
        local wanted = #sets == 0
        for _, setID in ipairs(sets) do
            if not setFilter or setFilter[setID] then
                if everyVariant or Gear.IsSkipped(item) or Gear.GetPick(item.slot, setID) == item then
                    wanted = true
                end
            end
        end
        if wanted then
            table.insert(items, item)
        end
    end
    return items
end

-- The titles of an item's sets, joined. setIDs: another list of set IDs to
-- name instead, such as item.best.
function Gear.GetSetTitles(item, setIDs)
    local pack = ns.Packs.GetActive()
    local titles = {}
    for _, setID in ipairs(setIDs or item.sets or EMPTY) do
        for _, set in ipairs(pack and pack.sets or EMPTY) do
            if set.id == setID then
                table.insert(titles, set.title)
            end
        end
    end
    return table.concat(titles, L.LIST_SEPARATOR)
end

-- Where the item comes from, in words, with the quest title, the dungeon key
-- or the profession.
function Gear.GetSourceText(item)
    local source = item.source or EMPTY
    if source.type == "quest" and source.quest then
        return L.SOURCE_QUEST:format(ns.Packs.GetQuestTitle(source.quest) or L.QUEST_ID:format(source.quest))
    elseif source.type == "dungeon" and source.dungeon then
        return L.SOURCE_DUNGEON:format(source.dungeon)
    elseif source.type == "craft" and source.profession then
        return L.SOURCE_CRAFT:format(source.profession)
    end
    return L.SOURCE_TYPES[source.type] or L.UNKNOWN
end

-- The XP the item's source step brings, and its status, when that step
-- carries XP.
function Gear.GetXPCost(item)
    local step = Gear.GetSourceStep(item)
    local row = step and ns.Ledger.GetExpected(step)
    if row and row.xpGained then
        return row.xpGained, row.status
    end
    return nil
end

-- The target enchant's name from the client, or its ID in words.
function Gear.GetEnchantText(item)
    local enchant = item.enchant
    if not enchant then
        return nil
    end
    local name
    if enchant.kind == "item" then
        local info = ns.Packs.GetItemInfo(enchant.id)
        name = info and info.name or L.ITEM_ID:format(enchant.id)
    else
        name = ns.Packs.GetSpellName(enchant.id) or L.SPELL_ID:format(enchant.id)
    end
    return L.GEAR_ENCHANT:format(name, L["STATUS_" .. string.upper(enchant.status or "unknown")] or L.UNKNOWN)
end
