-- Pack: hunter, Horde, target level 19. Schema version 1, see docs\PACK-SCHEMA.md.
--
-- The lists are empty on purpose: the data track fills them. Every item ID,
-- quest ID, area ID, spell ID and XP value that goes in must be verified in
-- Forever and carry its status. Forever's quest IDs are not Classic's.

local addonName, ns = ...

ns.RegisterPack({
    id = "horde-hunter-19",
    schema = 1,
    title = "Hunter 19 (Horde)",
    class = "HUNTER",
    faction = "Horde",
    targetLevel = 19,
    specs = {},
    dataBuild = 71427,
    dataDate = "2026-12-23",

    sets = {
        { id = "damage", title = "Max damage" },
        { id = "flag", title = "Flag carrying" },
        { id = "utility", title = "Utility and sustain" },
    },

    xpPerLevel = {},
    items = {},
    quests = {},
    neverTurnIn = {},
    dungeons = {},
    steps = {},

    prep = {
        professions = {},
        consumables = {},
        ammo = {},
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
})
