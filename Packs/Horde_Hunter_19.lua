-- Pack: hunter, Horde, target level 19. Schema version 1, see docs\PACK-SCHEMA.md.
--
-- The data is research, not measurement. Every ID, level and XP value comes
-- from the research files hunter-19-pack-data-batch1.md, -batch2.md, -batch3.md
-- and hunter-19-bis-and-profession-order.md (23 December 2026), none of it
-- checked in game. Run /x9 packcheck and the in-game checks C1 to C18 of
-- those files before trusting any of it. What stayed out, and why, is listed
-- in briefs\P-missing.md.
--
-- Sets: damage (max damage), utility (utility and sustain), flag (flag
-- carrying). Within a slot, best items come first, then the runner-up the
-- research names, then the rest.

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

    xpPerLevel = {
        [18] = { value = 19400, status = "reported" },
        [19] = { value = 21300, status = "reported" },
    },

    items = {
        -- Head
        { id = 4373, slot = "HEAD", sets = { "damage" }, best = { "damage" },
            source = { type = "craft", profession = "Engineering" }, status = "reported" },
        { id = 19972, slot = "HEAD", sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 8221 }, status = "reported" },

        -- Neck
        { id = 20442, slot = "NECK", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "reputation" },
            enchant = { kind = "spell", id = 1249059, status = "reported" }, status = "confirmed" },
        { id = 277204, slot = "NECK", sets = { "flag" }, best = { "flag" },
            tier = "optional", source = { type = "quest", quest = 78150 },
            enchant = { kind = "spell", id = 1249059, status = "reported" }, status = "reported" },

        -- Shoulder
        { id = 5404, slot = "SHOULDER", sets = { "damage" }, best = { "damage" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 10657, slot = "SHOULDER", sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "quest", quest = 3369 }, status = "reported" },
        { id = 4314, slot = "SHOULDER", sets = { "flag" }, best = { "flag" }, status = "reported" },

        -- Back
        { id = 6449, slot = "BACK", sets = { "damage" }, best = { "damage" },
            source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 2059, slot = "BACK", sets = { "damage", "utility" }, best = { "utility" },
            tier = "must", source = { type = "world" }, status = "confirmed" },
        { id = 6629, slot = "BACK", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 20427, slot = "BACK", tier = "optional", source = { type = "reputation" }, status = "reported" },
        { id = 5193, slot = "BACK", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },

        -- Chest
        { id = 252491, slot = "CHEST", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "craft", profession = "Leatherworking" },
            enchant = { kind = "spell", id = 20025, status = "reported" }, status = "reported" },
        { id = 10399, slot = "CHEST", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "DM" },
            enchant = { kind = "spell", id = 20025, status = "reported" }, status = "reported" },

        -- Wrist
        { id = 270032, slot = "WRIST", sets = { "damage", "utility", "flag" }, best = { "damage", "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 6561 }, status = "reported" },

        -- Hands
        { id = 10413, slot = "HANDS", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "world" },
            enchant = { kind = "spell", id = 25080, status = "reported" }, status = "reported" },
        { id = 6586, slot = "HANDS", sets = { "flag" }, best = { "flag" },
            enchant = { kind = "spell", id = 25080, status = "reported" }, status = "reported" },

        -- Waist
        { id = 10403, slot = "WAIST", sets = { "damage" }, best = { "damage" },
            source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 10412, slot = "WAIST", sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 6468, slot = "WAIST", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "craft", profession = "Leatherworking" }, status = "reported" },
        { id = 16987, slot = "WAIST", source = { type = "quest" }, status = "reported" },

        -- Legs
        { id = 10410, slot = "LEGS", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 270260, slot = "LEGS", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "Hall of Thanes" }, status = "reported" },

        -- Feet
        { id = 10411, slot = "FEET", sets = { "damage", "utility" }, best = { "damage" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" },
            enchant = { kind = "spell", id = 1328948, status = "reported" }, status = "reported" },
        { id = 19969, slot = "FEET", sets = { "utility", "flag" }, best = { "flag" },
            tier = "want", source = { type = "quest", quest = 8225 },
            enchant = { kind = "spell", id = 1328948, status = "reported" }, status = "reported" },

        -- Finger (worn twice: both rings can be best in one set)
        { id = 6414, slot = "FINGER", sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 1014 }, status = "reported" },
        { id = 284715, slot = "FINGER", sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 20429, slot = "FINGER", tier = "optional", source = { type = "reputation" }, status = "reported" },
        { id = 20426, slot = "FINGER", tier = "optional", source = { type = "reputation" }, status = "reported" },

        -- Trinket (worn twice)
        { id = 274444, slot = "TRINKET", sets = { "damage", "utility", "flag" }, best = { "damage", "utility", "flag" },
            tier = "must", source = { type = "pvp" }, status = "reported" },
        { id = 273298, slot = "TRINKET", sets = { "damage" }, best = { "damage" },
            tier = "optional", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 4381, slot = "TRINKET", sets = { "utility", "flag" }, best = { "utility", "flag" },
            tier = "want", source = { type = "craft", profession = "Engineering" }, status = "reported" },

        -- Main hand
        { id = 6505, slot = "MAINHAND", sets = { "damage" }, best = { "damage" },
            source = { type = "quest" }, status = "reported" },
        { id = 1937, slot = "MAINHAND", sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 271204, slot = "MAINHAND", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" }, status = "reported" },

        -- Ranged
        { id = 13136, slot = "RANGED", sets = { "damage" }, best = { "damage" },
            source = { type = "world" },
            enchant = { kind = "spell", id = 1217206, status = "reported" }, status = "reported" },
        { id = 6469, slot = "RANGED", sets = { "utility" }, best = { "utility" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" },
            enchant = { kind = "spell", id = 1217206, status = "reported" }, status = "reported" },
        { id = 20437, slot = "RANGED", sets = { "flag" }, best = { "flag" },
            tier = "optional", source = { type = "reputation" },
            enchant = { kind = "spell", id = 1217206, status = "reported" }, status = "reported" },

        -- Quiver and ammunition
        { id = 5439, slot = "QUIVER", sets = { "damage", "utility", "flag" },
            tier = "must", source = { type = "vendor" }, status = "reported" },
        { id = 3464, slot = "AMMO", sets = { "utility", "flag" },
            tier = "want", source = { type = "world" }, status = "unknown" },
    },

    quests = {
        [1014] = { level = 27, minLevel = 18, dungeon = "SFK",
            xp = { value = 8850, low = 3300, status = "conflicting" } },
        [6561] = { level = 27, minLevel = 18, dungeon = "BFD",
            xp = { value = 7850, low = 3300, status = "conflicting" } },
        [6981] = { minLevel = 15, dungeon = "WC",
            xp = { value = 7700, low = 2650, status = "conflicting" } },
        [3369] = { level = 25, minLevel = 15, xp = { value = 2000, status = "reported" } },
        [8221] = { xp = { value = 0, status = "reported" } },
        [8225] = { xp = { value = 0, status = "reported" } },
        [78150] = { level = 20, xp = { status = "unknown" } },
    },

    neverTurnIn = {},

    dungeons = {
        RFC = { enemyMaxLevel = 16, status = "reported" },
        WC = { enemyMaxLevel = 24, status = "conflicting" },
        DM = { enemyMaxLevel = 21, status = "conflicting" },
        SFK = { enemyMaxLevel = 26, status = "reported" },
        BFD = { enemyMaxLevel = 28, status = "reported" },
        ["Hall of Thanes"] = { enemyMaxLevel = 20, status = "conflicting" },
        ["Ruins of Lordaeron"] = { enemyMaxLevel = 20, status = "conflicting" },
    },

    steps = {
        -- The profession route (order A): Leatherworking, craft the chest,
        -- check it, drop Leatherworking, then Engineering.
        { id = "prof-learn-lw-skinning", type = "train", manual = true, phase = 5,
            note = "Learn Leatherworking and Skinning. Leatherworking is only for the Trapper's chest "
                .. "and is dropped later; Skinning stays." },
        { id = "prof-lw-50", type = "note", phase = 10, after = { "prof-learn-lw-skinning" },
            note = "Leatherworking to 50, then train Journeyman Leatherworking (needs character level 10)." },
        { id = "prof-trapper-pattern", type = "item", item = 252772, after = { "prof-lw-50" },
            note = "Pattern: Trapper's Leather Armor. Sources disagree: Sneed in the Deadmines (Wowhead "
                .. "Forever) or Gilnid (earlier notes), or the auction house if it can be traded." },
        { id = "prof-lw-80", type = "note", phase = 10, after = { "prof-trapper-pattern" },
            note = "Leatherworking to 80, the skill Trapper's Leather Armor needs (sources say 75 or 80: "
                .. "plan the higher)." },
        { id = "craft-trapper-chest", type = "craft", item = 252491, phase = 15, after = { "prof-lw-80" },
            note = "Craft Trapper's Leather Armor, and any other bind-on-pickup Trapper's piece you want "
                .. "before Leatherworking is dropped." },
        { id = "prof-check-chest", type = "note", phase = 15, after = { "craft-trapper-chest" },
            note = "Read the chest's tooltip. If it has a line 'Requires Leatherworking', keep "
                .. "Leatherworking, skip the next step, and skip Skinning instead." },
        { id = "prof-drop-lw", type = "note", phase = 15, after = { "prof-check-chest" },
            note = "Unlearn Leatherworking. This cannot be undone: every Leatherworking recipe is lost." },
        { id = "prof-learn-engineering", type = "train", manual = true, phase = 15, after = { "prof-drop-lw" },
            note = "Learn Engineering, and keep it: the Engineering items need the skill to be used." },
        { id = "prof-engineering-150", type = "note", phase = 15, after = { "prof-learn-engineering" },
            note = "Engineering to 150. Journeyman needs level 10; Expert needs level 20, so 150 is the "
                .. "cap at 19." },

        -- Gear and quests, by phase
        { id = "dungeon-direhammer-leggings", type = "dungeon", item = 270260, phase = 13,
            dungeon = "Hall of Thanes", needs = { carry = true } },
        { id = "buy-gloves-of-the-fang", type = "buy", item = 10413, phase = 14, needs = { gold = "some" } },
        { id = "quest-glowing-shard", type = "quest", quest = 6981, phase = 15, needs = { carry = true } },
        { id = "quest-in-nightmares", type = "quest", quest = 3369, phase = 15, after = { "quest-glowing-shard" } },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15,
            dungeon = "Ruins of Lordaeron", needs = { carry = true } },
        { id = "dungeon-belt-of-the-fang", type = "dungeon", item = 10412, phase = 16, dungeon = "WC",
            needs = { carry = true } },
        { id = "buy-lil-timmys-peashooter", type = "buy", item = 13136, phase = 16, needs = { gold = "some" } },
        { id = "dungeon-leggings-of-the-fang", type = "dungeon", item = 10410, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-footpads-of-the-fang", type = "dungeon", item = 10411, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-belt", type = "dungeon", item = 10403, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "note-arrive-at-18", type = "note", phase = 17,
            note = "Arrive at level 18 with at most 2,699 XP in the bar: the two level 18 quests (8,850 and "
                .. "7,850 XP planned) then leave you just below level 19." },

        { id = "dungeon-serpents-shoulders", type = "dungeon", item = 5404, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-glowing-lizardscale-cloak", type = "dungeon", item = 6449, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-buzz-saw", type = "dungeon", item = 1937, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        { id = "craft-deviate-scale-belt", type = "craft", item = 6468, phase = 18 },
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18, after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18,
            after = { "prof-engineering-150" } },
        { id = "rep-outriders-bow", type = "item", item = 20437, phase = 18 },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18 },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18 },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18 },
        { id = "buy-small-quiver", type = "buy", item = 5439, phase = 18 },
        { id = "buy-feathered-arrow", type = "buy", item = 3464, phase = 18, needs = { gold = "some" } },
        { id = "quest-friend-of-the-library", type = "quest", quest = 78150, phase = 18 },
        -- The two level 18 quests come last, then the ding.
        { id = "quest-arugal-must-die", type = "quest", quest = 1014, phase = 18, needs = { carry = true } },
        { id = "quest-blackfathom-villainy", type = "quest", quest = 6561, phase = 18, needs = { carry = true } },
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "quest-arugal-must-die", "quest-blackfathom-villainy" } },

        -- Left for the target level: level 19 items and no-XP steps placed at 19
        { id = "dungeon-venomstrike", type = "dungeon", item = 6469, phase = 19, atTarget = true, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-cape-of-the-brotherhood", type = "dungeon", item = 5193, phase = 19, atTarget = true,
            dungeon = "DM", needs = { carry = true } },
        { id = "buy-sentry-cloak", type = "buy", item = 2059, phase = 19, atTarget = true, needs = { gold = "some" } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 19, atTarget = true },
        { id = "pvp-greater-insignia", type = "item", item = 274444, phase = 19, atTarget = true },
        { id = "quest-fishing-hat", type = "quest", quest = 8221, phase = 19, atTarget = true },
        { id = "quest-fishing-boots", type = "quest", quest = 8225, phase = 19, atTarget = true },
    },

    prep = {
        professions = {},
        consumables = {
            { item = 929, count = 5 },
            { item = 3385, count = 5 },
            { item = 2459, count = 5 },
            { item = 21151, count = 5 },
            { item = 3390, count = 5 },
            { item = 3389, count = 5 },
            { item = 2454, count = 5 },
            { item = 7676, count = 5 },
        },
        ammo = { { item = 3464, count = 1000 } },
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
})
