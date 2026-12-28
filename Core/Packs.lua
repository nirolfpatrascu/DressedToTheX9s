-- Packs: plans as data. Registration, validation against schema version 1,
-- the common pack (rows every class shares, copied into the class packs that
-- refer to them), and matching to the character (class, faction or factions,
-- races; the target level picks among the matching packs). The schema is in
-- docs\PACK-SCHEMA.md.

local addonName, ns = ...
local L = ns.L

local Packs = {}
ns.Packs = Packs

local SCHEMA = 1

local function Set(list)
    local set = {}
    for _, value in ipairs(list) do
        set[value] = true
    end
    return set
end

local STATUSES = Set({ "measured", "confirmed", "reported", "baseline", "conflicting", "unknown" })
local VERIFIED = Set({ "measured", "confirmed" })
local STEP_TYPES = Set({ "quest", "item", "dungeon", "craft", "buy", "explore", "level", "skill",
    "reputation", "train", "tame", "note" })
local ACTIONS = Set({ "turnin", "accept", "complete" })
local TIERS = Set({ "must", "want", "optional" })
local SOURCE_TYPES = Set({ "quest", "dungeon", "world", "craft", "vendor", "reputation", "pvp", "event" })
local ENCHANT_KINDS = Set({ "spell", "item" })
local GOLD = Set({ "some", "plenty" })

-- needs key -> what its value must be (faction: addition of 25 December 2026)
local NEEDS = {
    carry = "boolean", gold = "gold", materials = "boolean", crafter = "string",
    extraTalents = "boolean", set = "set", race = "string", faction = "string", spec = "spec",
    notRace = "races", -- addition of 28 December 2026 (second): every race but these
}

-- The needs keys an item can have (addition of 25 December 2026): the
-- character's race and faction, each -> its place in Packs.GetCharacter().
local ITEM_NEEDS = { race = 2, faction = 3 }

-- doneWhen key -> what its value must be (addition of 24 December 2026)
local DONE_WHEN = {
    learned = "names", dropped = "string", profession = "string", rank = "number", maxRank = "number",
    zone = "string", flightMap = "boolean", level = "number", tooltip = "number",
}

-- A location's points (addition of 24 December 2026)
local POINTS = Set({ "giver", "objective", "turnin", "trainer", "vendor", "flightmaster", "entrance" })
local COORDINATE_MAX = 100

-- prep list -> the ID field of its entries
local PREP_LISTS = {
    consumables = "item", ammo = "item", petFood = "item", buffs = "spell", campBuffs = "spell",
}

local TYPE_WORDS = {
    number = L.PACK_TYPE_NUMBER,
    string = L.PACK_TYPE_STRING,
    table = L.PACK_TYPE_TABLE,
    boolean = L.PACK_TYPE_BOOLEAN,
}

local registered = {} -- valid packs, in the order they registered
local byID = {}
local refusals = {} -- { id, faults }, printed after login

--------------------------------------------------------------------------------
-- Validation
--------------------------------------------------------------------------------

-- Returns the list of faults of a pack, each one readable line. Empty when the
-- pack is valid.
local function Validate(pack)
    local faults = {}

    local function Fault(path, text)
        table.insert(faults, L.PACK_FAULT:format(path, text))
    end

    local function Path(parent, key)
        if type(key) == "number" then
            return ("%s[%d]"):format(parent, key)
        end
        return parent == "" and tostring(key) or ("%s.%s"):format(parent, tostring(key))
    end

    -- Each check returns whether the value is there and has the right type.
    local function IsType(path, value, expected)
        if type(value) ~= expected then
            Fault(path, L.PACK_FAULT_TYPE:format(TYPE_WORDS[expected]))
            return false
        end
        return true
    end

    local function Optional(path, value, expected)
        return value ~= nil and IsType(path, value, expected)
    end

    local function Required(path, value, expected)
        if value == nil then
            Fault(path, L.PACK_FAULT_MISSING)
            return false
        end
        return IsType(path, value, expected)
    end

    -- A list of texts, not empty.
    local function TextList(path, value)
        if IsType(path, value, "table") then
            if #value == 0 then
                Fault(path, L.PACK_FAULT_EMPTY)
            end
            for index, entry in ipairs(value) do
                IsType(Path(path, index), entry, "string")
            end
        end
    end

    local function OneOf(path, value, allowed)
        if Optional(path, value, "string") and not allowed[value] then
            Fault(path, L.PACK_FAULT_UNKNOWN:format(value))
        end
    end

    local function XPField(path, xp)
        if Optional(path, xp, "table") then
            Optional(Path(path, "value"), xp.value, "number")
            Optional(Path(path, "low"), xp.low, "number")
            OneOf(Path(path, "status"), xp.status, STATUSES)
        end
    end

    if type(pack) ~= "table" then
        Fault(L.PACK_PATH_PACK, L.PACK_FAULT_TYPE:format(TYPE_WORDS.table))
        return faults
    end

    -- Header
    Required("id", pack.id, "string")
    if Required("schema", pack.schema, "number") and pack.schema > SCHEMA then
        Fault("schema", L.PACK_FAULT_SCHEMA:format(pack.schema, SCHEMA))
        return faults -- a newer schema may mean anything: no further checks
    end
    Required("title", pack.title, "string")
    Required("class", pack.class, "string")
    -- Addition of 25 December 2026: faction may be a list of faction groups,
    -- and races (optional) limits the pack to those races.
    if type(pack.faction) == "table" then
        TextList("faction", pack.faction)
    else
        Required("faction", pack.faction, "string")
    end
    if pack.races ~= nil then
        TextList("races", pack.races)
    end
    Required("targetLevel", pack.targetLevel, "number")
    -- Addition of 24 December 2026: the level from which the route is played step
    -- by step; below it the character levels freely. Without it, it is computed.
    if Optional("strictFrom", pack.strictFrom, "number") and type(pack.targetLevel) == "number"
        and (pack.strictFrom < 1 or pack.strictFrom > pack.targetLevel) then
        Fault("strictFrom", L.PACK_FAULT_STRICT_FROM:format(pack.targetLevel))
    end
    Required("dataBuild", pack.dataBuild, "number")
    Required("dataDate", pack.dataDate, "string")

    local specs = {}
    if Optional("specs", pack.specs, "table") then
        for index, spec in ipairs(pack.specs) do
            if IsType(Path("specs", index), spec, "string") then
                specs[spec] = true
            end
        end
    end

    local sets = {}
    if Optional("sets", pack.sets, "table") then
        for index, set in ipairs(pack.sets) do
            local path = Path("sets", index)
            if IsType(path, set, "table") then
                if Required(Path(path, "id"), set.id, "string") then
                    sets[set.id] = true
                end
                Required(Path(path, "title"), set.title, "string")
                -- Addition of 28 December 2026: a set that is only a switch in
                -- Setup (no gear), shown there while its needs hold.
                Optional(Path(path, "switch"), set.switch, "boolean")
                if Optional(Path(path, "needs"), set.needs, "table") then
                    for key, value in pairs(set.needs) do
                        if key == "carry" or key == "materials" or key == "extraTalents" then
                            IsType(Path(Path(path, "needs"), key), value, "boolean")
                        else
                            Fault(Path(path, "needs"), L.PACK_FAULT_UNKNOWN_KEY:format(tostring(key)))
                        end
                    end
                end
            end
        end
    end

    local function SetID(path, value)
        if IsType(path, value, "string") and not sets[value] then
            Fault(path, L.PACK_FAULT_NO_SET:format(value))
        end
    end

    -- Addition of 25 December 2026: the roles the pack offers, each with the
    -- sets that belong to it.
    if Optional("roles", pack.roles, "table") then
        local roleIDs = {}
        for index, role in ipairs(pack.roles) do
            local path = Path("roles", index)
            if IsType(path, role, "table") then
                if Required(Path(path, "id"), role.id, "string") then
                    if roleIDs[role.id] then
                        Fault(Path(path, "id"), L.PACK_FAULT_DUPLICATE_ROLE:format(role.id))
                    end
                    roleIDs[role.id] = true
                end
                Required(Path(path, "title"), role.title, "string")
                if Required(Path(path, "sets"), role.sets, "table") then
                    if #role.sets == 0 then
                        Fault(Path(path, "sets"), L.PACK_FAULT_EMPTY)
                    end
                    for setIndex, setID in ipairs(role.sets) do
                        SetID(Path(Path(path, "sets"), setIndex), setID)
                    end
                end
            end
        end
    end

    if Optional("xpPerLevel", pack.xpPerLevel, "table") then
        for level, xp in pairs(pack.xpPerLevel) do
            local path = Path("xpPerLevel", level)
            if IsType(path, level, "number") then
                XPField(path, xp)
            end
        end
    end

    -- Items
    if Optional("items", pack.items, "table") then
        for index, item in ipairs(pack.items) do
            local path = Path("items", index)
            if IsType(path, item, "table") then
                Required(Path(path, "id"), item.id, "number")
                Optional(Path(path, "slot"), item.slot, "string")
                local itemSets = {}
                if Optional(Path(path, "sets"), item.sets, "table") then
                    for setIndex, setID in ipairs(item.sets) do
                        SetID(Path(Path(path, "sets"), setIndex), setID)
                        itemSets[setID] = true
                    end
                end
                -- Addition to version 1 (23 December 2026): the sets in which
                -- this item is the best pick for its slot.
                if Optional(Path(path, "best"), item.best, "table") then
                    for bestIndex, setID in ipairs(item.best) do
                        local bestPath = Path(Path(path, "best"), bestIndex)
                        SetID(bestPath, setID)
                        if type(setID) == "string" and sets[setID] and not itemSets[setID] then
                            Fault(bestPath, L.PACK_FAULT_BEST_NOT_IN_SETS:format(setID))
                        end
                    end
                end
                OneOf(Path(path, "tier"), item.tier, TIERS)
                local source = item.source
                if Optional(Path(path, "source"), source, "table") then
                    local sourcePath = Path(path, "source")
                    OneOf(Path(sourcePath, "type"), source.type, SOURCE_TYPES)
                    Optional(Path(sourcePath, "quest"), source.quest, "number")
                    Optional(Path(sourcePath, "dungeon"), source.dungeon, "string")
                    Optional(Path(sourcePath, "profession"), source.profession, "string")
                    -- Addition of 28 December 2026 (second): the quests before the source quest.
                    if Optional(Path(sourcePath, "chain"), source.chain, "table") then
                        for chainIndex, questID in ipairs(source.chain) do
                            IsType(Path(Path(sourcePath, "chain"), chainIndex), questID, "number")
                        end
                    end
                end
                local enchant = item.enchant
                if Optional(Path(path, "enchant"), enchant, "table") then
                    local enchantPath = Path(path, "enchant")
                    OneOf(Path(enchantPath, "kind"), enchant.kind, ENCHANT_KINDS)
                    Optional(Path(enchantPath, "id"), enchant.id, "number")
                    OneOf(Path(enchantPath, "status"), enchant.status, STATUSES)
                end
                -- Addition of 28 December 2026: another enchant for some sets.
                if Optional(Path(path, "enchantFor"), item.enchantFor, "table") then
                    for setID, other in pairs(item.enchantFor) do
                        local otherPath = Path(Path(path, "enchantFor"), setID)
                        SetID(otherPath, setID)
                        if IsType(otherPath, other, "table") then
                            OneOf(Path(otherPath, "kind"), other.kind, ENCHANT_KINDS)
                            Optional(Path(otherPath, "id"), other.id, "number")
                            OneOf(Path(otherPath, "status"), other.status, STATUSES)
                        end
                    end
                end
                Optional(Path(path, "count"), item.count, "number")
                OneOf(Path(path, "status"), item.status, STATUSES)
                -- Addition of 25 December 2026: the characters the item is for.
                if Optional(Path(path, "needs"), item.needs, "table") then
                    local needsPath = Path(path, "needs")
                    for key, value in pairs(item.needs) do
                        if ITEM_NEEDS[key] then
                            IsType(Path(needsPath, key), value, "string")
                        else
                            Fault(needsPath, L.PACK_FAULT_UNKNOWN_KEY:format(tostring(key)))
                        end
                    end
                end
            end
        end
    end

    -- Quests
    local quests = {}
    if Optional("quests", pack.quests, "table") then
        for questID, quest in pairs(pack.quests) do
            local path = Path("quests", questID)
            if IsType(path, questID, "number") and IsType(path, quest, "table") then
                quests[questID] = true
                Optional(Path(path, "level"), quest.level, "number")
                -- Addition of 28 December 2026 (third): the level is a proposal, no reduction from it.
                Optional(Path(path, "levelProposed"), quest.levelProposed, "boolean")
                Optional(Path(path, "minLevel"), quest.minLevel, "number")
                Optional(Path(path, "dungeon"), quest.dungeon, "string")
                XPField(Path(path, "xp"), quest.xp)
            end
        end
    end

    if Optional("neverTurnIn", pack.neverTurnIn, "table") then
        for index, questID in ipairs(pack.neverTurnIn) do
            IsType(Path("neverTurnIn", index), questID, "number")
        end
    end

    if Optional("dungeons", pack.dungeons, "table") then
        for key, dungeon in pairs(pack.dungeons) do
            local path = Path("dungeons", key)
            if IsType(path, key, "string") and IsType(path, dungeon, "table") then
                Optional(Path(path, "enemyMaxLevel"), dungeon.enemyMaxLevel, "number")
                Optional(Path(path, "instanceID"), dungeon.instanceID, "number")
                OneOf(Path(path, "status"), dungeon.status, STATUSES)
                -- Addition of 25 December 2026: the level to enter, and a note on
                -- carrying (data only; nothing shows them yet).
                Optional(Path(path, "entryLevel"), dungeon.entryLevel, "number")
                Optional(Path(path, "carryNote"), dungeon.carryNote, "string")
            end
        end
    end

    -- Steps
    local stepIDs = {}
    local afterLists = {} -- path -> after list, checked once every ID is known
    if Optional("steps", pack.steps, "table") then
        for index, step in ipairs(pack.steps) do
            local path = Path("steps", index)
            if IsType(path, step, "table") then
                if Required(Path(path, "id"), step.id, "string") then
                    if stepIDs[step.id] then
                        Fault(Path(path, "id"), L.PACK_FAULT_DUPLICATE:format(step.id))
                    end
                    stepIDs[step.id] = true
                end
                if Required(Path(path, "type"), step.type, "string") and not STEP_TYPES[step.type] then
                    Fault(Path(path, "type"), L.PACK_FAULT_UNKNOWN:format(step.type))
                end
                Optional(Path(path, "phase"), step.phase, "number")
                OneOf(Path(path, "action"), step.action, ACTIONS)

                if step.type == "quest" then
                    if Required(Path(path, "quest"), step.quest, "number") and not quests[step.quest] then
                        Fault(Path(path, "quest"), L.PACK_FAULT_NO_QUEST:format(step.quest))
                    end
                else
                    Optional(Path(path, "quest"), step.quest, "number")
                end
                for _, field in ipairs({ "item", "count", "area", "level", "skillLine", "skill",
                    "faction", "standing" }) do
                    Optional(Path(path, field), step[field], "number")
                end
                Optional(Path(path, "manual"), step.manual, "boolean")
                Optional(Path(path, "atTarget"), step.atTarget, "boolean")
                Optional(Path(path, "note"), step.note, "string")
                Optional(Path(path, "dungeon"), step.dungeon, "string")
                -- spells: the abilities a training step teaches, checked in the
                -- spellbook; ranks (addition of 24 December 2026): higher ranks it
                -- teaches, listed but never checked (a rank has the spell's name).
                for _, field in ipairs({ "spells", "ranks" }) do
                    if Optional(Path(path, field), step[field], "table") then
                        for nameIndex, name in ipairs(step[field]) do
                            IsType(Path(Path(path, field), nameIndex), name, "string")
                        end
                    end
                end
                XPField(Path(path, "xp"), step.xp)

                -- Addition to version 1 (24 December 2026): evidence that
                -- completes a step its type cannot detect.
                local doneWhen = step.doneWhen
                if Optional(Path(path, "doneWhen"), doneWhen, "table") then
                    local donePath = Path(path, "doneWhen")
                    for key, value in pairs(doneWhen) do
                        local keyPath = Path(donePath, key)
                        local kind = DONE_WHEN[key]
                        if not kind then
                            Fault(donePath, L.PACK_FAULT_UNKNOWN_KEY:format(tostring(key)))
                        elseif kind == "names" then
                            if IsType(keyPath, value, "table") then
                                for nameIndex, name in ipairs(value) do
                                    IsType(Path(keyPath, nameIndex), name, "string")
                                end
                            end
                        else
                            IsType(keyPath, value, kind)
                        end
                    end
                    if (doneWhen.rank ~= nil or doneWhen.maxRank ~= nil) and doneWhen.profession == nil then
                        Fault(Path(donePath, "profession"), L.PACK_FAULT_MISSING)
                    end
                    if doneWhen.flightMap ~= nil and doneWhen.zone == nil then
                        Fault(Path(donePath, "zone"), L.PACK_FAULT_MISSING)
                    end
                end

                -- Addition to version 1 (24 December 2026): where to go.
                if Optional(Path(path, "location"), step.location, "table") then
                    local locationPath = Path(path, "location")
                    for spotIndex, spot in ipairs(step.location) do
                        local spotPath = Path(locationPath, spotIndex)
                        if IsType(spotPath, spot, "table") then
                            if Required(Path(spotPath, "point"), spot.point, "string")
                                and not POINTS[spot.point] then
                                Fault(Path(spotPath, "point"), L.PACK_FAULT_UNKNOWN:format(spot.point))
                            end
                            Required(Path(spotPath, "zone"), spot.zone, "string")
                            for _, axis in ipairs({ "x", "y" }) do
                                local value = spot[axis]
                                if Optional(Path(spotPath, axis), value, "number")
                                    and (value < 0 or value > COORDINATE_MAX) then
                                    Fault(Path(spotPath, axis), L.PACK_FAULT_COORDINATE)
                                end
                            end
                            if (spot.x == nil) ~= (spot.y == nil) then
                                Fault(spotPath, L.PACK_FAULT_COORDINATE_PAIR)
                            end
                            Optional(Path(spotPath, "place"), spot.place, "string")
                            Optional(Path(spotPath, "npc"), spot.npc, "string")
                            Optional(Path(spotPath, "npcID"), spot.npcID, "number")
                            OneOf(Path(spotPath, "status"), spot.status, STATUSES)
                        end
                    end
                end

                if Optional(Path(path, "needs"), step.needs, "table") then
                    local needsPath = Path(path, "needs")
                    for key, value in pairs(step.needs) do
                        local keyPath = Path(needsPath, key)
                        local kind = NEEDS[key]
                        if not kind then
                            Fault(needsPath, L.PACK_FAULT_UNKNOWN_KEY:format(tostring(key)))
                        elseif kind == "gold" then
                            OneOf(keyPath, value, GOLD)
                        elseif kind == "set" then
                            -- Addition of 28 December 2026: one set ID, or a list of them.
                            if type(value) == "table" then
                                if #value == 0 then
                                    Fault(keyPath, L.PACK_FAULT_EMPTY)
                                end
                                for setIndex, setID in ipairs(value) do
                                    SetID(Path(keyPath, setIndex), setID)
                                end
                            else
                                SetID(keyPath, value)
                            end
                        elseif kind == "races" then
                            if IsType(keyPath, value, "table") then
                                if #value == 0 then
                                    Fault(keyPath, L.PACK_FAULT_EMPTY)
                                end
                                for raceIndex, race in ipairs(value) do
                                    IsType(Path(keyPath, raceIndex), race, "string")
                                end
                            end
                        elseif kind == "spec" then
                            if IsType(keyPath, value, "string") and not specs[value] then
                                Fault(keyPath, L.PACK_FAULT_NO_SPEC:format(value))
                            end
                        else
                            IsType(keyPath, value, kind)
                        end
                    end
                end

                if Optional(Path(path, "after"), step.after, "table") then
                    afterLists[Path(path, "after")] = step.after
                end
            end
        end
    end
    for path, after in pairs(afterLists) do
        for index, stepID in ipairs(after) do
            local itemPath = Path(path, index)
            if IsType(itemPath, stepID, "string") and not stepIDs[stepID] then
                Fault(itemPath, L.PACK_FAULT_NO_STEP:format(stepID))
            end
        end
    end

    -- Prep
    if Optional("prep", pack.prep, "table") then
        local prep = pack.prep
        if Optional("prep.professions", prep.professions, "table") then
            for index, profession in ipairs(prep.professions) do
                local path = Path("prep.professions", index)
                if IsType(path, profession, "table") then
                    Required(Path(path, "skillLine"), profession.skillLine, "number")
                    if Optional(Path(path, "targets"), profession.targets, "table") then
                        for level, rank in pairs(profession.targets) do
                            local targetPath = Path(Path(path, "targets"), level)
                            if IsType(targetPath, level, "number") then
                                IsType(targetPath, rank, "number")
                            end
                        end
                    end
                end
            end
        end
        for listName, idField in pairs(PREP_LISTS) do
            local listPath = Path("prep", listName)
            if Optional(listPath, prep[listName], "table") then
                for index, entry in ipairs(prep[listName]) do
                    local path = Path(listPath, index)
                    if IsType(path, entry, "table") then
                        Required(Path(path, idField), entry[idField], "number")
                        Optional(Path(path, "count"), entry.count, "number")
                        -- Addition of 25 December 2026 (data only): the level to use it.
                        Optional(Path(path, "minLevel"), entry.minLevel, "number")
                        OneOf(Path(path, "status"), entry.status, STATUSES)
                    end
                end
            end
        end
    end

    -- Materials (addition of 28 December 2026, optional): what the character
    -- should hold for its crafts, for the Quartermaster's lists.
    if Optional("materials", pack.materials, "table") then
        for index, entry in ipairs(pack.materials) do
            local path = Path("materials", index)
            if IsType(path, entry, "table") then
                Required(Path(path, "item"), entry.item, "number")
                Optional(Path(path, "count"), entry.count, "number")
                Optional(Path(path, "note"), entry.note, "string")
                OneOf(Path(path, "status"), entry.status, STATUSES)
            end
        end
    end

    -- The common pack's own tables (addition of 25 December 2026): enchants by
    -- their ID, and profession caps by their ID.
    if Optional("enchants", pack.enchants, "table") then
        for key, enchant in pairs(pack.enchants) do
            local path = Path("enchants", key)
            if IsType(path, key, "number") and IsType(path, enchant, "table") then
                OneOf(Path(path, "kind"), enchant.kind, ENCHANT_KINDS)
                Required(Path(path, "id"), enchant.id, "number")
                OneOf(Path(path, "status"), enchant.status, STATUSES)
            end
        end
    end
    if Optional("professionCaps", pack.professionCaps, "table") then
        for key, cap in pairs(pack.professionCaps) do
            local path = Path("professionCaps", key)
            if IsType(path, key, "string") and IsType(path, cap, "table") then
                Required(Path(path, "maxRank"), cap.maxRank, "number")
                Optional(Path(path, "minLevel"), cap.minLevel, "number")
                Optional(Path(path, "minSkill"), cap.minSkill, "number")
                OneOf(Path(path, "status"), cap.status, STATUSES)
            end
        end
    end

    return faults
end

--------------------------------------------------------------------------------
-- The common pack
--------------------------------------------------------------------------------

-- Rows that are the same for every class (Packs\Common.lua): level sizes,
-- dungeons, quests, items, enchants, prep entries and profession caps. A class
-- pack refers to a row by its ID instead of repeating it:
--   xpPerLevel = "common"                  the common level sizes
--   quests[id] = "common", dungeons[key] = "common"
--   an item, an item's enchant or a prep entry with common = true: the fields
--   it does not have come from the common row with the same id (item id,
--   enchant id, prep item or spell)
--   a doneWhen rank or maxRank that is text: the maxRank of that profession cap
-- The rows are copied into the class pack when it registers, before it is
-- checked, so the rest of the addon reads one complete pack.
local REFERENCE = "common"
local COMMON_ID = "common"
local common -- the common pack once it registered
local commonItems = {} -- item id -> common item row
local commonPrep = {} -- prep list name -> id -> common entry

local function Copy(value)
    if type(value) ~= "table" then
        return value
    end
    local copy = {}
    for key, inner in pairs(value) do
        copy[key] = Copy(inner)
    end
    return copy
end

-- The row's own fields come first; the fields it does not have come from the
-- common row.
local function FillFrom(row, shared)
    for key, value in pairs(shared) do
        if row[key] == nil then
            row[key] = Copy(value)
        end
    end
    row.common = nil
end

-- Replaces a class pack's references with copies of the common rows. Returns
-- the faults: each reference to a row the common pack does not have, or one
-- fault (the first reference) while the common pack is not loaded.
local function Resolve(pack)
    local faults = {}
    if type(pack) ~= "table" then
        return faults
    end
    local shared = common or {}

    local function Fault(path, id)
        if common then
            table.insert(faults, L.PACK_FAULT:format(path, L.PACK_FAULT_NO_COMMON:format(tostring(id))))
        elseif #faults == 0 then
            table.insert(faults, L.PACK_FAULT:format(path, L.PACK_FAULT_NO_COMMON_PACK))
        end
    end

    local function Path(parent, key)
        if type(key) == "number" then
            return ("%s[%d]"):format(parent, key)
        end
        return ("%s.%s"):format(parent, tostring(key))
    end

    if pack.xpPerLevel == REFERENCE then
        if shared.xpPerLevel then
            pack.xpPerLevel = Copy(shared.xpPerLevel)
        else
            Fault("xpPerLevel", REFERENCE)
        end
    end

    for _, field in ipairs({ "quests", "dungeons" }) do
        local rows = type(pack[field]) == "table" and pack[field]
        for key, row in pairs(rows or {}) do
            if row == REFERENCE then
                local found = shared[field] and shared[field][key]
                if found then
                    rows[key] = Copy(found)
                else
                    Fault(Path(field, key), key)
                end
            end
        end
    end

    for index, item in ipairs(type(pack.items) == "table" and pack.items or {}) do
        if type(item) == "table" then
            local path = Path("items", index)
            if item.common == true then
                local found = commonItems[item.id]
                if found then
                    FillFrom(item, found)
                else
                    Fault(path, item.id)
                end
            end
            local enchant = item.enchant
            if type(enchant) == "table" and enchant.common == true then
                local found = shared.enchants and shared.enchants[enchant.id]
                if found then
                    FillFrom(enchant, found)
                else
                    Fault(Path(path, "enchant"), enchant.id)
                end
            end
            for setID, other in pairs(type(item.enchantFor) == "table" and item.enchantFor or {}) do
                if type(other) == "table" and other.common == true then
                    local found = shared.enchants and shared.enchants[other.id]
                    if found then
                        FillFrom(other, found)
                    else
                        Fault(Path(Path(path, "enchantFor"), setID), other.id)
                    end
                end
            end
        end
    end

    local prep = type(pack.prep) == "table" and pack.prep or {}
    for listName, idField in pairs(PREP_LISTS) do
        for index, entry in ipairs(type(prep[listName]) == "table" and prep[listName] or {}) do
            if type(entry) == "table" and entry.common == true then
                local found = commonPrep[listName] and commonPrep[listName][entry[idField]]
                if found then
                    FillFrom(entry, found)
                else
                    Fault(Path("prep." .. listName, index), entry[idField])
                end
            end
        end
    end

    for index, step in ipairs(type(pack.steps) == "table" and pack.steps or {}) do
        local doneWhen = type(step) == "table" and type(step.doneWhen) == "table" and step.doneWhen
        for _, key in ipairs(doneWhen and { "rank", "maxRank" } or {}) do
            local cap = doneWhen[key]
            if type(cap) == "string" then
                local found = shared.professionCaps and shared.professionCaps[cap]
                if found then
                    doneWhen[key] = found.maxRank
                else
                    Fault(Path(Path("steps", index), "doneWhen") .. "." .. key, cap)
                end
            end
        end
    end
    return faults
end

-- The common pack is checked as a pack would be (with placeholders for the
-- header fields it does not have), then indexed.
local function ValidateCommon(data)
    if type(data) ~= "table" then
        return { L.PACK_FAULT:format(L.PACK_PATH_PACK, L.PACK_FAULT_TYPE:format(TYPE_WORDS.table)) }
    end
    return Validate({
        id = COMMON_ID, schema = data.schema, title = COMMON_ID, class = COMMON_ID, faction = COMMON_ID,
        targetLevel = 1, dataBuild = data.dataBuild, dataDate = data.dataDate,
        xpPerLevel = data.xpPerLevel, dungeons = data.dungeons, quests = data.quests, items = data.items,
        prep = data.prep, enchants = data.enchants, professionCaps = data.professionCaps,
    })
end

-- Registers the common pack (once, before the class packs in the TOC). A
-- faulty one is refused like a pack, and the packs that refer to it are then
-- refused too. Returns whether it registered.
function ns.RegisterCommon(data)
    local checked, faults = pcall(ValidateCommon, data)
    if not checked then
        faults = { L.PACK_FAULT_BROKEN }
    end
    if #faults == 0 and common then
        faults = { L.PACK_FAULT_DUPLICATE_PACK:format(COMMON_ID) }
    end
    if #faults > 0 then
        table.insert(refusals, { id = COMMON_ID, faults = faults })
        return false
    end
    common = data
    for _, item in ipairs(data.items or {}) do
        commonItems[item.id] = commonItems[item.id] or item
    end
    for listName, idField in pairs(PREP_LISTS) do
        commonPrep[listName] = {}
        for _, entry in ipairs(data.prep and data.prep[listName] or {}) do
            commonPrep[listName][entry[idField]] = entry
        end
    end
    return true
end

--------------------------------------------------------------------------------
-- Registration
--------------------------------------------------------------------------------

-- Copies in the common rows the pack refers to, validates it and registers
-- it. A faulty pack is refused: its faults are printed after login, one chat
-- line each. Returns whether it registered.
function ns.RegisterPack(pack)
    local checked, faults = pcall(Resolve, pack)
    if not checked then
        faults = { L.PACK_FAULT_BROKEN }
    elseif #faults == 0 then
        checked, faults = pcall(Validate, pack)
        if not checked then
            faults = { L.PACK_FAULT_BROKEN }
        end
    end

    local id = type(pack) == "table" and type(pack.id) == "string" and pack.id or nil
    if #faults == 0 and byID[id] then
        faults = { L.PACK_FAULT_DUPLICATE_PACK:format(id) }
    end
    if #faults > 0 then
        table.insert(refusals, { id = id, faults = faults })
        return false
    end

    table.insert(registered, pack)
    byID[id] = pack
    return true
end

local refusalsPrinted = false
ns.XPGuard.OnEnterWorld(function()
    if refusalsPrinted then
        return
    end
    refusalsPrinted = true
    for _, refusal in ipairs(refusals) do
        for _, fault in ipairs(refusal.faults) do
            print(L.PACK_REFUSED:format(refusal.id or L.PACK_NO_ID, fault))
        end
    end
end)

--------------------------------------------------------------------------------
-- Matching
--------------------------------------------------------------------------------

-- The character, as packs spell it. Each read is nil when its function is
-- missing or the value is secret or not text: without a class or a faction no
-- pack matches and the guard works alone; without a race, a pack limited to
-- races does not match and a row limited to a race does not apply.

-- UNVERIFIED ID01: the second value of UnitClass("player") is the class file
-- name (in capitals, language-neutral), spelled as a pack's class.
local function GetPlayerClass()
    if type(UnitClass) ~= "function" then
        return nil
    end
    local _, class = UnitClass("player")
    if ns.IsSecret(class) or type(class) ~= "string" then
        return nil
    end
    return class
end

-- UNVERIFIED ID02: the second value of UnitRace("player") is the race file
-- name (language-neutral), spelled as a pack's races and a row's needs.race.
local function GetPlayerRace()
    if type(UnitRace) ~= "function" then
        return nil
    end
    local _, race = UnitRace("player")
    if ns.IsSecret(race) or type(race) ~= "string" then
        return nil
    end
    return race
end

-- UNVERIFIED ID03: the first value of UnitFactionGroup("player") is the
-- faction group (language-neutral), spelled as a pack's faction and a row's
-- needs.faction.
local function GetPlayerFaction()
    if type(UnitFactionGroup) ~= "function" then
        return nil
    end
    local faction = UnitFactionGroup("player")
    if ns.IsSecret(faction) or type(faction) ~= "string" then
        return nil
    end
    return faction
end

-- The character's class, race and faction, each nil when it cannot be read.
function Packs.GetCharacter()
    return GetPlayerClass(), GetPlayerRace(), GetPlayerFaction()
end

-- Whether value is the text allowed, or one of the list of texts allowed.
local function IsAmong(value, allowed)
    if type(allowed) == "table" then
        for _, entry in ipairs(allowed) do
            if entry == value then
                return true
            end
        end
        return false
    end
    return value == allowed
end

-- Whether a pack serves this character: its class, one of its factions, and
-- one of its races when it names races. The target level is not part of it,
-- so a pack the player chose stays theirs past its target level.
local function IsMatching(pack, class, race, faction)
    return class ~= nil and faction ~= nil and pack.class == class and IsAmong(faction, pack.faction)
        and (pack.races == nil or (race ~= nil and IsAmong(race, pack.races)))
end

-- Every registered pack, in order.
function Packs.GetAll()
    return registered
end

function Packs.Get(id)
    return byID[id]
end

-- The registered packs that serve this character, in order.
function Packs.GetMatching()
    local class, race, faction = Packs.GetCharacter()
    local matching = {}
    for _, pack in ipairs(registered) do
        if IsMatching(pack, class, race, faction) then
            table.insert(matching, pack)
        end
    end
    return matching
end

-- The pack to start with when none is chosen: among the matching packs, the
-- one whose target level is the guard's target; else the one with the lowest
-- target level at or above the character's level (the first matching pack
-- when the level cannot be read). nil when no pack serves the character.
function Packs.GetBest()
    local matching = Packs.GetMatching()
    local target = ns.XPGuard.GetSettings().target
    for _, pack in ipairs(matching) do
        if target and pack.targetLevel == target then
            return pack
        end
    end
    local level = UnitLevel("player")
    if ns.IsSecret(level) or type(level) ~= "number" then
        return matching[1]
    end
    local best
    for _, pack in ipairs(matching) do
        if pack.targetLevel >= level and (best == nil or pack.targetLevel < best.targetLevel) then
            best = pack
        end
    end
    return best
end

-- One pack can hold rows for several races and factions. The character's
-- copy of a pack is the pack itself, or, when some of its items are limited
-- (needs.race, needs.faction) to another race or faction, a table that reads
-- as the pack with only the items that apply. A limit that cannot be checked
-- (the race unknown) does not hold. Steps are limited the same way in the
-- route (ns.Profile.NeedsHold). Built once per pack and character.
local views = setmetatable({}, { __mode = "k" }) -- pack -> { race, faction, view }

local function ItemApplies(item, character)
    if type(item.needs) ~= "table" then
        return true
    end
    for key, value in pairs(item.needs) do
        if character[ITEM_NEEDS[key]] ~= value then
            return false
        end
    end
    return true
end

local function GetView(pack, class, race, faction)
    local cached = views[pack]
    if cached and cached.race == race and cached.faction == faction then
        return cached.view
    end
    local character = { class, race, faction }
    local items, leftOut = {}, false
    for _, item in ipairs(pack.items or {}) do
        if ItemApplies(item, character) then
            table.insert(items, item)
        else
            leftOut = true
        end
    end
    local view = pack
    if leftOut then
        view = setmetatable({ items = items }, { __index = pack })
    end
    views[pack] = { race = race, faction = faction, view = view }
    return view
end

-- The pack chosen in setup, while it is registered and matches this
-- character, as this character's copy (see above). nil for none, or for
-- "guard only".
function Packs.GetActive()
    local profile = ns.charDB and ns.charDB.profile
    local pack = profile and profile.packID and byID[profile.packID]
    local class, race, faction = Packs.GetCharacter()
    if pack and IsMatching(pack, class, race, faction) then
        return GetView(pack, class, race, faction)
    end
    return nil
end

-- The number of packs refused at load.
function Packs.GetRefusedCount()
    return #refusals
end

--------------------------------------------------------------------------------
-- Values
--------------------------------------------------------------------------------

-- The value to plan with, and whether it is verified (measured or confirmed).
-- An unverified value is planned at its highest, which is `value`.
function Packs.PlannedXP(xp)
    if type(xp) ~= "table" or type(xp.value) ~= "number" then
        return nil, false
    end
    return xp.value, VERIFIED[xp.status] == true
end

-- Whether the quest is on the active pack's never-turn-in list.
function Packs.IsNeverTurnIn(questID)
    local pack = Packs.GetActive()
    if not (pack and pack.neverTurnIn) then
        return false
    end
    for _, neverID in ipairs(pack.neverTurnIn) do
        if neverID == questID then
            return true
        end
    end
    return false
end

--------------------------------------------------------------------------------
-- Client names for the IDs a pack uses
--------------------------------------------------------------------------------

local requestedQuests = {}
local requestedItems = {}

-- UNVERIFIED NEW: C_QuestLog.GetTitleForQuestID(questID) returns the title once
-- the quest's data is cached, nil before, and C_QuestLog.RequestLoadQuestByID
-- asks the client to load it.
function Packs.GetQuestTitle(questID)
    if not (C_QuestLog and type(C_QuestLog.GetTitleForQuestID) == "function") then
        return nil
    end
    local title = C_QuestLog.GetTitleForQuestID(questID)
    if not ns.IsSecret(title) and type(title) == "string" and title ~= "" then
        requestedQuests[questID] = nil
        return title
    end
    if requestedQuests[questID] == nil and type(C_QuestLog.RequestLoadQuestByID) == "function" then
        requestedQuests[questID] = true
        pcall(C_QuestLog.RequestLoadQuestByID, questID)
    end
    return nil
end

-- UNVERIFIED A07: C_Map.GetAreaInfo(areaID) returns the area's name, spelled
-- as the discovery message spells it.
function Packs.GetAreaName(areaID)
    if not (C_Map and type(C_Map.GetAreaInfo) == "function") then
        return nil
    end
    local called, name = pcall(C_Map.GetAreaInfo, areaID)
    if called and not ns.IsSecret(name) and type(name) == "string" and name ~= "" then
        return name
    end
    return nil
end

-- UNVERIFIED A09: C_Item.GetItemInfo(itemID) returns the name first, the
-- quality third and the icon tenth once the item's data is cached, nil
-- before, and C_Item.RequestLoadItemDataByID asks the client to load it.
-- Returns { name, quality, icon }, or nil until the data is there.
function Packs.GetItemInfo(itemID)
    if not (C_Item and type(C_Item.GetItemInfo) == "function") then
        return nil
    end
    local name, _, quality, _, _, _, _, _, _, icon = C_Item.GetItemInfo(itemID)
    if not ns.IsSecret(name) and type(name) == "string" and name ~= "" then
        requestedItems[itemID] = nil
        return {
            name = name,
            quality = not ns.IsSecret(quality) and type(quality) == "number" and quality or nil,
            icon = not ns.IsSecret(icon) and icon or nil,
        }
    end
    if requestedItems[itemID] == nil and type(C_Item.RequestLoadItemDataByID) == "function" then
        requestedItems[itemID] = true
        pcall(C_Item.RequestLoadItemDataByID, itemID)
    end
    return nil
end

-- UNVERIFIED NEW: C_Spell.GetSpellName(spellID) returns the spell's name.
function Packs.GetSpellName(spellID)
    if not (C_Spell and type(C_Spell.GetSpellName) == "function") then
        return nil
    end
    local called, name = pcall(C_Spell.GetSpellName, spellID)
    if called and not ns.IsSecret(name) and type(name) == "string" and name ~= "" then
        return name
    end
    return nil
end

--------------------------------------------------------------------------------
-- Name check (/x9 packcheck)
--------------------------------------------------------------------------------

-- Whether the client has the function that names each kind of ID. The same
-- tests as GetItemInfo, GetQuestTitle and GetSpellName above.
local function CanName(kind)
    if kind == "item" then
        return C_Item ~= nil and type(C_Item.GetItemInfo) == "function"
    elseif kind == "quest" then
        return C_QuestLog ~= nil and type(C_QuestLog.GetTitleForQuestID) == "function"
    end
    return C_Spell ~= nil and type(C_Spell.GetSpellName) == "function"
end

-- Every item, quest and spell ID of a pack, each once, in the order found:
-- items, item enchants, prep items, item steps; quests; spell enchants, prep
-- buffs.
local function CollectIDs(pack)
    local found, seen = {}, { item = {}, quest = {}, spell = {} }
    local function Add(kind, id)
        if type(id) == "number" and not seen[kind][id] then
            seen[kind][id] = true
            table.insert(found, { kind = kind, id = id })
        end
    end
    for _, item in ipairs(pack.items or {}) do
        Add("item", item.id)
        local enchant = item.enchant
        if enchant then
            Add(enchant.kind == "item" and "item" or "spell", enchant.id)
        end
        local setIDs = {}
        for setID in pairs(item.enchantFor or {}) do
            table.insert(setIDs, setID)
        end
        table.sort(setIDs)
        for _, setID in ipairs(setIDs) do
            local other = item.enchantFor[setID]
            Add(other.kind == "item" and "item" or "spell", other.id)
        end
    end
    local prep = pack.prep or {}
    for _, listName in ipairs({ "consumables", "ammo", "petFood" }) do
        for _, entry in ipairs(prep[listName] or {}) do
            Add("item", entry.item)
        end
    end
    for _, step in ipairs(pack.steps or {}) do
        Add("item", step.item)
    end
    for _, entry in ipairs(pack.materials or {}) do
        Add("item", entry.item)
    end
    for questID in pairs(pack.quests or {}) do
        Add("quest", questID)
    end
    for _, listName in ipairs({ "buffs", "campBuffs" }) do
        for _, entry in ipairs(prep[listName] or {}) do
            Add("spell", entry.spell)
        end
    end
    return found
end

-- Asks the client for the name of every ID of the active pack, which also
-- requests the data. Calls report(kind, id) for each ID it does not name.
-- Returns the number found, the total, and a set of the kinds the client
-- cannot name at all; or nil when no pack is active. Reads only.
function Packs.CheckNames(report)
    local pack = Packs.GetActive()
    if not pack then
        return nil
    end
    local named, total, unchecked = 0, 0, {}
    for _, entry in ipairs(CollectIDs(pack)) do
        total = total + 1
        local name
        if not CanName(entry.kind) then
            unchecked[entry.kind] = true
        elseif entry.kind == "item" then
            local info = Packs.GetItemInfo(entry.id)
            name = info and info.name
        elseif entry.kind == "quest" then
            name = Packs.GetQuestTitle(entry.id)
        else
            name = Packs.GetSpellName(entry.id)
        end
        if name then
            named = named + 1
        elseif report and CanName(entry.kind) then
            report(entry.kind, entry.id)
        end
    end
    return named, total, unchecked
end

-- Names arrive after a request. Calls handler() once per frame in which data
-- arrived while a requested name was still missing.
local nameHandlers = {}
local nameTimer

local function NotifyNames()
    nameTimer = nil
    for _, handler in ipairs(nameHandlers) do
        handler()
    end
end

local function OnDataLoaded()
    if nameTimer or (next(requestedQuests) == nil and next(requestedItems) == nil) then
        return
    end
    if C_Timer and C_Timer.NewTicker then
        nameTimer = C_Timer.NewTicker(0, NotifyNames, 1)
    else
        NotifyNames()
    end
end

function Packs.OnNameLoaded(handler)
    table.insert(nameHandlers, handler)
end

-- UNVERIFIED NEW: QUEST_DATA_LOAD_RESULT fires when quest data asked for with
-- C_QuestLog.RequestLoadQuestByID arrives.
local function OnQuestDataLoaded(handler)
    pcall(ns.On, "QUEST_DATA_LOAD_RESULT", handler)
end

ns.On("ITEM_DATA_LOAD_RESULT", OnDataLoaded)
OnQuestDataLoaded(OnDataLoaded)
