-- The common pack: rows that are the same for every class. Schema version 1,
-- see docs\PACK-SCHEMA.md ("The common pack").
--
-- A class pack takes a row from here by its ID: xpPerLevel = "common",
-- quests[id] = "common", dungeons[key] = "common", common = true on an item,
-- on an item's enchant or on a prep entry, and a profession cap's ID as a
-- doneWhen rank or maxRank. The rows are copied into the class pack when it
-- registers, so a value corrected here is corrected in every pack that refers
-- to it. This file must load before the class packs (see the TOC).
--
-- Only class-neutral data lives here, moved out of the Hunter 19 (Horde) pack
-- on 25 December 2026 with its values unchanged. Like that pack, it is
-- research, not measurement, from the files in briefs\resources\pack-data\
-- (23 December 2026), none of it checked in game:
--   level sizes      hunter-19-orc-route-1-to-12.md, section 3 (levels 1 to 13);
--                    levels 14 to 17 given by Florin (Classic curve);
--                    levels 18 and 19 from hunter-19-pack-data-batch1.md, section 5
--   dungeons         batch1, section 4; the two new dungeons from batch2, section 1
--   quests           batch1, section 3; the Wailing Caverns quests and the
--                    Leaders of the Fang chain from hunter-19-barrens-route-12-to-17.md, section 3
--   items            batch2, section 2 (Warsong Outriders)
--   enchants         batch1, section 6
--   consumables      batch1, section 6
--   profession caps  hunter-19-bis-and-profession-order.md, section 1
-- What the files have no ID for stays out (briefs\P-missing.md).

local addonName, ns = ...

ns.RegisterCommon({
    schema = 1,
    dataBuild = 71427,
    dataDate = "2026-12-23",

    -- The XP from the start of each level to the next. Levels 1 to 17: the Classic
    -- curve. The client's own size replaces each one on reaching that level.
    xpPerLevel = {
        [1] = { value = 400, status = "baseline" },
        [2] = { value = 900, status = "baseline" },
        [3] = { value = 1400, status = "baseline" },
        [4] = { value = 2100, status = "baseline" },
        [5] = { value = 2800, status = "baseline" },
        [6] = { value = 3600, status = "baseline" },
        [7] = { value = 4500, status = "baseline" },
        [8] = { value = 5400, status = "baseline" },
        [9] = { value = 6500, status = "baseline" },
        [10] = { value = 7600, status = "baseline" },
        [11] = { value = 8800, status = "baseline" },
        [12] = { value = 10100, status = "baseline" },
        [13] = { value = 11400, status = "baseline" },
        [14] = { value = 12900, status = "baseline" },
        [15] = { value = 14400, status = "baseline" },
        [16] = { value = 16000, status = "baseline" },
        [17] = { value = 17700, status = "baseline" },
        [18] = { value = 19400, status = "reported" },
        [19] = { value = 21300, status = "reported" },
    },

    -- enemyMaxLevel is the highest enemy level, for the carry rule (a helper more
    -- than 12 levels above the enemies gets you no kill XP: CONFIRMED). carryNote is
    -- the helper level the research gives. No research file gives entry levels
    -- (entryLevel) or instance IDs (check C5).
    dungeons = {
        RFC = { enemyMaxLevel = 16, status = "reported",
            carryNote = "A helper at level 29 or higher keeps your kill XP at zero." },
        WC = { enemyMaxLevel = 24, status = "conflicting",
            carryNote = "A helper at level 35 or higher keeps your kill XP at zero; 37 if the enemies "
                .. "reach 24 (sources say 22 or 24)." },
        DM = { enemyMaxLevel = 21, status = "conflicting",
            carryNote = "A helper at level 34 or higher keeps your kill XP at zero (sources say the "
                .. "enemies reach 20 or 21)." },
        SFK = { enemyMaxLevel = 26, status = "reported",
            carryNote = "A helper at level 39 or higher keeps your kill XP at zero." },
        BFD = { enemyMaxLevel = 28, status = "reported",
            carryNote = "A helper at level 41 or higher keeps your kill XP at zero." },
        ["Hall of Thanes"] = { enemyMaxLevel = 20, status = "conflicting",
            carryNote = "The two new dungeons have enemies up to 18 and 20 (helper 31 and 33); "
                .. "the source does not say which is which, so plan a helper at 33." },
        ["Ruins of Lordaeron"] = { enemyMaxLevel = 20, status = "conflicting",
            carryNote = "The two new dungeons have enemies up to 18 and 20 (helper 31 and 33); "
                .. "the source does not say which is which, so plan a helper at 33." },
    },

    -- Gear quests any class can do, the quests done inside a dungeon, and the
    -- chain that leads to them. Dungeon quests are planned at their highest
    -- reported XP.
    quests = {
        -- Arugal Must Die (Seal of Sylvanas)
        [1014] = { level = 27, minLevel = 18, dungeon = "SFK",
            xp = { value = 8850, low = 3300, status = "conflicting" } },
        -- Blackfathom Villainy (Cultist's Armguards)
        [6561] = { level = 27, minLevel = 18, dungeon = "BFD",
            xp = { value = 7850, low = 3300, status = "conflicting" } },
        -- The Glowing Shard
        [6981] = { level = 26, minLevel = 15, dungeon = "WC",
            xp = { value = 7700, low = 2650, status = "conflicting" } },
        -- In Nightmares (Talbar Mantle)
        [3369] = { level = 25, minLevel = 15, dungeon = "WC", xp = { value = 2000, status = "reported" } },
        -- The fishing contest: Keefer's Angelfish (Lucky Fishing Hat) and Brownell's
        -- Blue Striped Racer (Nat Pagle's Extreme Anglin' Boots)
        [8221] = { xp = { value = 0, status = "reported" } },
        [8225] = { xp = { value = 0, status = "reported" } },
        -- Friend of the Library (Erudite's Amulet)
        [78150] = { level = 20, xp = { status = "unknown" } },
        -- Wailing Caverns: the Leaders of the Fang chain (two steps in Thunder Bluff)
        [1489] = { level = 16, minLevel = 12, xp = { value = 290, status = "reported" } }, -- Hamuul Runetotem
        [1490] = { level = 16, minLevel = 12, xp = { value = 120, status = "reported" } }, -- Nara Wildmane
        -- Leaders of the Fang (Crescent Staff)
        [914] = { level = 22, minLevel = 15, dungeon = "WC", xp = { value = 2200, status = "reported" } },
        [1486] = { level = 17, minLevel = 13, dungeon = "WC", -- Deviate Hides
            xp = { value = 3100, low = 1600, status = "conflicting" } },
        -- Smart Drinks
        [1491] = { level = 18, minLevel = 13, dungeon = "WC", xp = { value = 1350, status = "reported" } },
        -- Serpentbloom
        [962] = { level = 18, minLevel = 14, dungeon = "WC", xp = { value = 1350, status = "reported" } },
        -- Trouble at the Docks
        [959] = { level = 18, minLevel = 14, dungeon = "WC", xp = { value = 1350, status = "reported" } },
        -- Deviate Eradication
        [1487] = { level = 21, minLevel = 15, dungeon = "WC", xp = { value = 2050, status = "reported" } },
    },

    -- Warsong Gulch reputation items: the Warsong Outriders (batch2, section 2; vendor
    -- Kelm Hargunth in the northern Barrens). The research is for the Horde, so the
    -- rows are limited to it; the Alliance side is not in the research yet. A class
    -- pack adds its own sets, best, tier and enchant. The last three have no slot in
    -- the research files.
    items = {
        -- Honored
        { id = 20442, slot = "NECK", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "confirmed" }, -- Scout's Medallion
        { id = 20427, slot = "BACK", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Battle Healer's Cloak
        { id = 20429, slot = "FINGER", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Legionnaire's Band
        { id = 20426, slot = "FINGER", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Advisor's Ring
        -- Revered
        { id = 20437, slot = "RANGED", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Outrider's Bow
        { id = 20430, source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Legionnaire's Sword
        { id = 20441, source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Scout's Blade
        { id = 20425, source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Advisor's Gnarled Staff
    },

    -- Enchants by spell ID ([Mocha], REPORTED). Whether each applies to level 19 gear
    -- is still open (G21).
    enchants = {
        [15389] = { kind = "spell", id = 15389, status = "reported" }, -- head or legs: +100 health
        [15402] = { kind = "spell", id = 15402, status = "reported" }, -- head or legs: +8 Agility
        [1249059] = { kind = "spell", id = 1249059, status = "reported" }, -- neck: +5 Agility
        [1219587] = { kind = "spell", id = 1219587, status = "reported" }, -- back: +5 Agility
        [20014] = { kind = "spell", id = 20014, status = "reported" }, -- back: +5 resistances
        [20025] = { kind = "spell", id = 20025, status = "reported" }, -- chest: +4 stats
        [20011] = { kind = "spell", id = 20011, status = "reported" }, -- wrist: +9 Stamina
        [1248599] = { kind = "spell", id = 1248599, status = "reported" }, -- wrist: +9 Agility
        [25080] = { kind = "spell", id = 25080, status = "reported" }, -- gloves: +15 Agility
        [1328948] = { kind = "spell", id = 1328948, status = "reported" }, -- feet: speed
        [23804] = { kind = "spell", id = 23804, status = "reported" }, -- main hand: +22 Intellect
        [23800] = { kind = "spell", id = 23800, status = "reported" }, -- main hand: +15 Agility
        [1217206] = { kind = "spell", id = 1217206, status = "reported" }, -- ranged: Obsidian Scope
        [3976] = { kind = "spell", id = 3976, status = "reported" }, -- ranged: Accurate Scope (fallback)
    },

    -- Consumables and buffs ([Mocha], REPORTED). minLevel is the level to use the
    -- item; none where the research says none. A class pack picks its entries and
    -- sets its own count. No buff or camp buff spell ID is in the research yet.
    prep = {
        consumables = {
            { item = 929, minLevel = 12, status = "reported" }, -- Healing Potion
            { item = 3385, minLevel = 14, status = "reported" }, -- Lesser Mana Potion
            { item = 2459, minLevel = 5, status = "reported" }, -- Swiftness Potion
            { item = 21151, status = "reported" }, -- Rumsey Rum Black Label
            { item = 3390, minLevel = 18, status = "reported" }, -- Elixir of Lesser Agility
            { item = 3389, minLevel = 16, status = "reported" }, -- Elixir of Lesser Defense
            { item = 2454, status = "reported" }, -- Elixir of Minor Strength
            { item = 7676, minLevel = 5, status = "reported" }, -- Thistle Tea
        },
        buffs = {},
        campBuffs = {},
    },

    -- Profession caps (REPORTED [IV]): the highest rank of each training, the
    -- character level and skill it needs. A level 19 character stops at
    -- journeyman (150): expert needs level 20.
    professionCaps = {
        journeyman = { maxRank = 150, minLevel = 10, minSkill = 50, status = "reported" },
        expert = { maxRank = 225, minLevel = 20, status = "reported" },
    },
})
