-- Development pack for the in-game tests. It is not packaged: the TOC wraps it
-- in do-not-package lines and .pkgmeta ignores it.
--
-- Fill the constants below on the test character, then /reload. While CLASS,
-- FACTION or TARGET_LEVEL is nil this file registers nothing and prints
-- nothing. Every other constant is optional: the part of the pack that needs
-- it is left out while it is nil. Each constant names the command that shows
-- its value in game.

local addonName, ns = ...

-- Required ---------------------------------------------------------------------

-- /dump select(2, UnitClass("player"))
local CLASS = nil
-- /dump UnitFactionGroup("player")
local FACTION = nil
-- /dump UnitLevel("player")   (use that number, or a higher one)
local TARGET_LEVEL = nil

-- Optional ---------------------------------------------------------------------

-- A quest you can accept, finish and turn in nearby. With its offer window
-- open: /dump GetQuestID()
local QUEST_ID = nil
-- That quest's level, from a quest database for Forever. Left nil, the ledger
-- shows its XP as unknown.
local QUEST_LEVEL = nil
-- With its reward window open: /dump GetRewardXP()
local QUEST_XP = nil

-- A second quest, done after the first one and from a higher level, so the
-- road has two phases and two XP steps, one depending on the other. With its
-- offer window open: /dump GetQuestID()
local QUEST2_ID = nil
-- That quest's level, from a quest database for Forever.
local QUEST2_LEVEL = nil
-- With its reward window open: /dump GetRewardXP()
local QUEST2_XP = nil
-- A level above your character's, at most TARGET_LEVEL: the second quest's
-- phase. /dump UnitLevel("player")
local PHASE2_LEVEL = nil

-- A quest that the never-turn-in warning should cover. With its window open:
-- /dump GetQuestID()
local NEVER_QUEST_ID = nil

-- An item you can buy or loot. Put one in the first slot of your backpack:
-- /dump C_Container.GetContainerItemID(0, 1)
local ITEM_ID = nil
-- true marks that item as the best pick of its slot for the dev set (the
-- item's `best` field). Leave nil for a plain item.
local ITEM_BEST = nil
-- The doll's slot word for that item (HEAD, CHEST, FINGER, MAINHAND...: see
-- "Slot names the doll knows" in docs\PACK-SCHEMA.md). nil keeps TEST, which
-- lands in the doll's "Other" row.
local ITEM_SLOT = nil
-- A second item, in another slot, and its slot word. Put it in the first
-- slot of your backpack: /dump C_Container.GetContainerItemID(0, 1)
local ITEM2_ID = nil
local ITEM2_SLOT = nil
-- A third item: a second variant for ITEM_SLOT. Same /dump as above.
local ITEM3_ID = nil

-- An area you have not discovered yet. Before you walk in, with its name in
-- place of NAME: /run for id = 1, 20000 do if C_Map.GetAreaInfo(id) == "NAME" then print(id) end end
local AREA_ID = nil

-- A consumable for the Prep tab. Put one in the first slot of your backpack:
-- /dump C_Container.GetContainerItemID(0, 1)
local CONSUMABLE_ID = nil
-- How many the checklist wants: more than you have, so the row starts open.
-- /dump C_Item.GetItemCount(CONSUMABLE_ID)
local CONSUMABLE_COUNT = nil

-- A buff you can cast on yourself. With it active, as the only buff:
-- /dump C_UnitAuras.GetAuraDataByIndex("player", 1, "HELPFUL").spellId
local BUFF_SPELL_ID = nil

-- A profession you have. /dump GetProfessions() gives indexes, then
-- /dump GetProfessionInfo(<first index>): the seventh value is the skill line.
local SKILL_LINE = nil
-- A rank above your current one (the third value of GetProfessionInfo).
local SKILL_TARGET = nil

-- A dungeon. Inside it: /dump select(8, GetInstanceInfo())
local INSTANCE_ID = nil
-- The highest enemy level in that dungeon, from a database for Forever.
local ENEMY_MAX_LEVEL = nil

--------------------------------------------------------------------------------

if not (CLASS and FACTION and TARGET_LEVEL) then
    return
end

local pack = {
    id = "dev-test",
    schema = 1,
    title = "Dev test",
    class = CLASS,
    faction = FACTION,
    targetLevel = TARGET_LEVEL,
    dataBuild = 71427,
    dataDate = "2026-12-23",
    sets = { { id = "dev", title = "Dev set" } },
    -- A second set, "dev2", is added below when ITEM2_ID or ITEM3_ID is filled.
    items = {},
    quests = {},
    neverTurnIn = {},
    dungeons = {},
    steps = {},
    prep = { professions = {}, consumables = {}, buffs = {} },
}

local function AddStep(step)
    step.phase = step.phase or 1
    table.insert(pack.steps, step)
    return step.id
end

local explore, quest, item
if AREA_ID then
    explore = AddStep({ id = "dev-explore", type = "explore", area = AREA_ID })
end
if QUEST_ID then
    pack.quests[QUEST_ID] = { level = QUEST_LEVEL, xp = { value = QUEST_XP, status = "unknown" } }
    quest = AddStep({ id = "dev-quest", type = "quest", quest = QUEST_ID, after = { explore } })
end
if ITEM_ID then
    table.insert(pack.items, { id = ITEM_ID, slot = ITEM_SLOT or "TEST", sets = { "dev" }, tier = "must",
        best = ITEM_BEST and { "dev" } or nil, source = { type = "vendor" }, status = "unknown" })
    item = AddStep({ id = "dev-item", type = "item", item = ITEM_ID })
end
-- The second set holds the third item (also a variant in the dev set) and the
-- second item.
-- With two sets the pack offers three roles, so setup asks for the role:
-- both sets first (the default, as before roles), then one set each.
if ITEM2_ID or ITEM3_ID then
    table.insert(pack.sets, { id = "dev2", title = "Dev set 2" })
    pack.roles = {
        { id = "dev-both", title = "Dev both", sets = { "dev", "dev2" } },
        { id = "dev-one", title = "Dev one", sets = { "dev" } },
        { id = "dev-two", title = "Dev two", sets = { "dev2" } },
    }
end
if ITEM3_ID then
    table.insert(pack.items, { id = ITEM3_ID, slot = ITEM_SLOT or "TEST", sets = { "dev", "dev2" }, tier = "want",
        source = { type = "vendor" }, status = "unknown" })
    AddStep({ id = "dev-item3", type = "item", item = ITEM3_ID })
end
if ITEM2_ID then
    table.insert(pack.items, { id = ITEM2_ID, slot = ITEM2_SLOT or "TEST", sets = { "dev2" }, tier = "must",
        source = { type = "vendor" }, status = "unknown" })
    AddStep({ id = "dev-item2", type = "item", item = ITEM2_ID })
end
if QUEST2_ID then
    pack.quests[QUEST2_ID] = { level = QUEST2_LEVEL, xp = { value = QUEST2_XP, status = "unknown" } }
    AddStep({ id = "dev-quest2", type = "quest", quest = QUEST2_ID, phase = PHASE2_LEVEL, after = { quest } })
end
AddStep({ id = "dev-note", type = "note", note = "Dev test: press Done.", after = { quest or item } })
AddStep({ id = "dev-level", type = "level", level = TARGET_LEVEL })
if SKILL_LINE and SKILL_TARGET then
    AddStep({ id = "dev-skill", type = "skill", skillLine = SKILL_LINE, skill = SKILL_TARGET })
    table.insert(pack.prep.professions, { skillLine = SKILL_LINE, targets = { [TARGET_LEVEL] = SKILL_TARGET } })
end
AddStep({ id = "dev-at-target", type = "note", note = "Dev test: left for the target level.",
    phase = TARGET_LEVEL, atTarget = true })

if NEVER_QUEST_ID then
    table.insert(pack.neverTurnIn, NEVER_QUEST_ID)
end
if CONSUMABLE_ID then
    table.insert(pack.prep.consumables, { item = CONSUMABLE_ID, count = CONSUMABLE_COUNT or 1 })
end
if BUFF_SPELL_ID then
    table.insert(pack.prep.buffs, { spell = BUFF_SPELL_ID })
end
if INSTANCE_ID and ENEMY_MAX_LEVEL then
    pack.dungeons.DEV = { enemyMaxLevel = ENEMY_MAX_LEVEL, instanceID = INSTANCE_ID, status = "unknown" }
end

ns.RegisterPack(pack)
