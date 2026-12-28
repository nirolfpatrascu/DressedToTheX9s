-- Shaman 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: shaman-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md.
-- XP that is not measured or confirmed is planned at the highest reported value; where
-- no file has a value xp is unknown, and the ledger shows every row after it as unknown
-- until it is turned in.
--
-- Three roles, because casting, melee and healing play differently (Florin's rule of 28
-- December 2026). The source names no talents for a flag carrier (section 3), so flag
-- carrying is a set of every role, as in the paladin pack.
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md
--                     lists them
-- No item has best: within a slot the must items come first, and the first item is the
-- pick. The two guides disagree on many slots, so the order is a proposal.
-- Shamans are Dwarf; Orc, Tauren, Troll or Skyborne (section 1). The game's race word for
-- Skyborne is not known, so their class quest (97243 or 97245, ending with 97257) has no
-- step.

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "shaman-19",
    schema = 1,
    title = "Shaman 19 (Horde and Alliance)",
    class = "SHAMAN",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 10.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "elemental", title = "Elemental damage" },
        { id = "enhancement", title = "Enhancement damage" },
        { id = "restoration", title = "Restoration healing" },
        { id = "flag", title = "Flag carrying" },
    },
    roles = {
        { id = "elemental", title = "Damage (Elemental)", sets = { "elemental", "flag" } },
        { id = "enhancement", title = "Damage (Enhancement)", sets = { "enhancement", "flag" } },
        { id = "restoration", title = "Healer (Restoration)", sets = { "restoration", "flag" } },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label. One enchant fits a
    -- row: an item several sets use has the one of its first set.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "elemental", "enhancement", "restoration", "flag" },
            tier = "must", enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "elemental", "restoration" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 20444, common = true, sets = { "enhancement" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Sentinel's Medallion (A); tier proposed
        { id = 20442, common = true, sets = { "enhancement" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Scout's Medallion (H); tier proposed
        { id = 273457, common = true, sets = { "elemental", "restoration" }, tier = "want",
            enchant = { id = 1249057, common = true } }, -- Sorcerer Collar; tier proposed
        { id = 279870, common = true, sets = { "elemental", "restoration", "flag" }, tier = "want",
            enchant = { id = 1249057, common = true } }, -- Tarnished Locket (A); tier proposed
        { id = 277203, common = true, sets = { "elemental", "restoration" }, tier = "want",
            enchant = { id = 1249057, common = true } }, -- Scholarly Pendant; tier proposed
        { id = 277204, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249058, common = true } }, -- Erudite's Amulet; tier proposed
        -- Shoulder
        { id = 10657, common = true, sets = { "restoration", "enhancement" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 3370 } }, -- Talbar Mantle (A); tier proposed
        { id = 10657, common = true, sets = { "restoration", "enhancement" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 3369 } }, -- Talbar Mantle (H); tier proposed
        -- Double-Stitched Woolen Shoulders; tier proposed
        { id = 4314, common = true, sets = { "elemental", "flag" }, tier = "want",
            source = { type = "craft", profession = "Tailoring" } },
        -- Serpent's Shoulders; tier proposed
        { id = 5404, common = true, sets = { "enhancement" }, tier = "optional" },
        -- Reinforced Woolen Shoulders; tier proposed
        { id = 4315, common = true, sets = { "elemental", "restoration" }, tier = "optional" },
        -- Back
        { id = 6632, common = true, sets = { "elemental" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Feyscale Cloak; tier proposed
        { id = 20428, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Caretaker's Cape (A); tier proposed
        { id = 20427, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Battle Healer's Cloak (H); tier proposed
        -- Engineer's Cloak; tier proposed
        { id = 6667, slot = "BACK", source = { type = "quest", quest = 1096 }, status = "reported",
            sets = { "enhancement" }, tier = "want", enchant = { id = 20014, common = true } },
        { id = 6629, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20014, common = true } }, -- Sporid Cape; tier proposed
        -- Chest. Leatherworking 75 or 80 for the crafted ones: CONFLICTING
        -- Stormrider's Leather Armor; tier proposed
        { id = 252492, common = true, sets = { "elemental" }, tier = "must",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        { id = 252435, common = true, sets = { "enhancement" }, tier = "must",
            enchant = { id = 20025, common = true } }, -- Totemic Leather Armor; tier proposed
        -- Wisdom's Leather Armor; tier proposed
        { id = 252493, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        { id = 10399, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20026, common = true } }, -- Blackened Defias Armor; tier proposed
        -- Wrist
        { id = 1974, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 23802, common = true } }, -- Mindthrust Bracers; tier proposed
        -- Wrangler's Wristbands, of the Eagle or of Stamina; tier proposed
        { id = 15331, common = true, sets = { "elemental", "flag" }, tier = "want",
            enchant = { id = 1220624, common = true } },
        { id = 270032, common = true, sets = { "enhancement", "flag" }, tier = "want",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 20011, common = true } }, -- Cultist's Armguards (A); tier proposed
        { id = 270032, common = true, sets = { "enhancement", "flag" }, tier = "want",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 20011, common = true } }, -- Cultist's Armguards (H); tier proposed
        -- Witherbite Bracers. No step: 0.98% drop; tier proposed
        { id = 271202,
            slot = "WRIST", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" }, status = "reported",
            sets = { "enhancement" }, tier = "optional", enchant = { id = 20011, common = true } },
        -- Hands
        { id = 252498,
            slot = "HANDS", source = { type = "craft", profession = "Leatherworking" }, status = "confirmed",
            sets = { "elemental", "enhancement" }, tier = "must",
            enchant = { id = 1248645, common = true } }, -- Stormrider's Leather Gloves; tier proposed
        { id = 253913, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 25079, common = true } }, -- Pristine Gloves; tier proposed
        { id = 6586, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 25079, common = true } }, -- Scouting Gloves of Stamina; tier proposed
        { id = 5970, common = true, sets = { "elemental" }, tier = "optional",
            enchant = { id = 1248645, common = true } }, -- Serpent Gloves; tier proposed
        -- Jutebraid Gloves (H). No step: optional. Horde Presence (3514, level 30, elite) after
        -- The Runed Scroll (3513): 5,500 XP together, shown on the Gear tab; tier proposed
        { id = 10654, common = true, sets = { "elemental" }, tier = "optional",
            enchant = { id = 1248645, common = true } },
        -- Waist
        { id = 252432,
            slot = "WAIST", source = { type = "craft", profession = "Leatherworking" }, status = "confirmed",
            sets = { "elemental", "enhancement" }, tier = "must" }, -- Stormrider's Leather Belt; tier proposed
        { id = 253925, common = true, sets = { "restoration" }, tier = "must" }, -- Pristine Sash; tier proposed
        { id = 6468, common = true, sets = { "flag" }, tier = "want" }, -- Deviate Scale Belt; tier proposed
        -- Tuskwrap Belt. No step: 1.7% drop; tier proposed
        { id = 271210, common = true, sets = { "elemental" }, tier = "optional" },
        -- Legs. Dark Ritual Leggings, Cultist's Armguards and Arctic Buckler are one choice
        { id = 270031, common = true, sets = { "elemental", "restoration", "flag" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (A); tier proposed
        { id = 270031, common = true, sets = { "elemental", "restoration", "flag" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (H); tier proposed
        { id = 10410, common = true, sets = { "enhancement" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Leggings of the Fang; tier proposed
        { id = 270260, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Direhammer Leggings; tier proposed
        { id = 273289, common = true, sets = { "restoration" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Ogre Loincloth; tier proposed
        -- Feet
        { id = 252443, common = true, sets = { "elemental", "enhancement" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Stormrider's Leather Boots; tier proposed
        { id = 252444, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Wisdom's Leather Boots; tier proposed
        { id = 19969, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        { id = 252442, common = true, sets = { "enhancement" }, tier = "optional",
            enchant = { id = 1328948, common = true } }, -- Totemic Leather Boots; tier proposed
        { id = 271214, common = true, sets = { "restoration" }, tier = "optional",
            enchant = { id = 1328948, common = true } }, -- Rotmender's Treads; tier proposed
        -- Finger (worn twice)
        -- Lorekeeper's Ring (A); tier proposed
        { id = 20431, common = true, sets = { "elemental", "restoration" }, tier = "must" },
        -- Advisor's Ring (H); tier proposed
        { id = 20426, common = true, sets = { "elemental", "restoration" }, tier = "must" },
        { id = 2933, common = true, sets = { "elemental", "enhancement", "restoration" },
            tier = "must" }, -- Seal of Wrynn (A); tier proposed
        -- Seal of Sylvanas (H); tier proposed
        { id = 6414, common = true, sets = { "elemental", "enhancement", "flag" }, tier = "must" },
        -- Malignant Root (A); tier proposed
        { id = 282283, common = true, sets = { "elemental", "enhancement", "flag" }, tier = "must" },
        -- First Mate Band; tier proposed
        { id = 284715, common = true, sets = { "enhancement", "flag" }, tier = "must" },
        { id = 6332, common = true, sets = { "restoration" }, tier = "want" }, -- Black Pearl Ring; tier proposed
        { id = 20439, common = true, sets = { "enhancement" }, tier = "want" }, -- Protector's Band (A); tier proposed
        -- Legionnaire's Band (H); tier proposed
        { id = 20429, common = true, sets = { "enhancement" }, tier = "want" },
        -- Trinket (worn twice)
        { id = 274445, common = true, sets = { "elemental", "enhancement", "restoration", "flag" },
            tier = "must" }, -- Greater Insignia of the Alliance; tier proposed
        { id = 274444, common = true, sets = { "elemental", "enhancement", "restoration", "flag" },
            tier = "must" }, -- Greater Insignia of the Horde; tier proposed
        { id = 4381, common = true, sets = { "elemental", "enhancement", "restoration", "flag" },
            tier = "want" }, -- Minor Recombobulator; tier proposed
        { id = 273298, common = true, sets = { "elemental", "enhancement", "restoration" },
            tier = "optional" }, -- Lookie's Spyglass; tier proposed
        -- Relic. The Horde row names the quest of Orcs, Trolls and Tauren; the Skyborne's is 97257
        { id = 263412,
            slot = "RELIC", source = { type = "quest", quest = 94468 }, status = "confirmed",
            sets = { "elemental", "enhancement", "restoration", "flag" }, tier = "must",
            needs = ALLIANCE }, -- Totem of Charged Flames (A); tier proposed
        { id = 263412, slot = "RELIC", source = { type = "quest", quest = 1527 }, status = "confirmed",
            sets = { "elemental", "enhancement", "restoration", "flag" }, tier = "must",
            needs = HORDE }, -- Totem of Charged Flames (H); tier proposed
        -- Main hand and two-hand
        { id = 271216, common = true, sets = { "elemental" }, tier = "must",
            enchant = { id = 22749, common = true } }, -- Scepter of the Abandoned; tier proposed
        { id = 272996, common = true, sets = { "restoration" }, tier = "must", needs = HORDE,
            enchant = { id = 22750, common = true } }, -- Trogg Scepter (H); tier proposed
        -- It drops inside Orgrimmar: listed for the Alliance as in the paladin pack, in no set
        { id = 272996, common = true, tier = "optional", needs = ALLIANCE,
            enchant = { id = 22750, common = true } }, -- Trogg Scepter (A); tier proposed
        { id = 2042, common = true, sets = { "restoration" }, tier = "want",
            enchant = { id = 1248636, common = true } }, -- Staff of Westfall (A); tier proposed
        { id = 271204, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 22750, common = true } }, -- Meathook Slicer; tier proposed
        -- Enhancement: the source does not settle two-hander or one-hander and shield. The
        -- axe comes first because it can be bought; a kill for the dagger at 19 may give XP.
        -- The order is a proposal, kept by Florin on 28 December 2026
        { id = 1318, slot = "MAINHAND", source = { type = "world" }, status = "reported",
            sets = { "enhancement" }, tier = "want" }, -- Night Reaver, two-hand; tier proposed
        { id = 284386, common = true, sets = { "enhancement" }, tier = "want",
            enchant = { id = 13898, common = true } }, -- Whipfang's Skinsearer. No step: kill XP risk; tier proposed
        -- Glacial Stone, two-hand (A). No steps: its eleven quests need level 18 and give 17,385
        -- XP, shown on the Gear tab. Optional since 28 December 2026
        { id = 5815, common = true, sets = { "enhancement" }, tier = "optional" },
        -- Hammerbone, two-hand (H); tier proposed
        { id = 270018, common = true, sets = { "enhancement" }, tier = "optional" },
        { id = 6505, common = true, sets = { "elemental" }, tier = "optional",
            enchant = { id = 1219580, common = true } }, -- Crescent Staff (H); tier proposed
        -- Off hand
        { id = 6630,
            slot = "OFFHAND", source = { type = "dungeon", dungeon = "WC" }, status = "confirmed",
            sets = { "elemental", "restoration" }, tier = "must",
            enchant = { id = 1219581, common = true } }, -- Seedcloud Buckler; tier proposed
        { id = 5443, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 1219581, common = true } }, -- Gold-plated Buckler; tier proposed
        { id = 12997, common = true, sets = { "enhancement" }, tier = "want",
            enchant = { id = 1219581, common = true } }, -- Redbeard Crest, with a one-hander; tier proposed
        { id = 7002, common = true, sets = { "flag", "restoration" }, tier = "want",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 1219581, common = true } }, -- Arctic Buckler (A); tier proposed
        { id = 7002, common = true, sets = { "flag", "restoration" }, tier = "want",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 1219581, common = true } }, -- Arctic Buckler (H); tier proposed
        -- Deadskull Shield (H). No step: turned in at 19; tier proposed
        { id = 3761, common = true, sets = { "enhancement" }, tier = "optional",
            enchant = { id = 1219581, common = true } },
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [6981] = "common", [3370] = "common", [3369] = "common",
        [1200] = "common", [1198] = "common", [6561] = "common", [1014] = "common",
        [95161] = "common", [92415] = "common",
        [65] = "common", [132] = "common", [135] = "common", [141] = "common", [142] = "common",
        [155] = "common", [166] = "common",
        [373] = "common", [389] = "common", [391] = "common", [392] = "common", [393] = "common",
        [350] = "common", [2745] = "common", [2746] = "common", [434] = "common", [394] = "common",
        [395] = "common", [396] = "common",
        [886] = "common", [870] = "common", [877] = "common", [880] = "common", [1489] = "common",
        [1490] = "common", [914] = "common",
        [1046] = "common", [550] = "common",
        -- The ten quests before 1046 (Raene's Cleansing), for the cost of Glacial Stone
        [991] = "common", [1023] = "common", [1024] = "common", [1026] = "common", [1027] = "common",
        [1028] = "common", [1055] = "common", [1029] = "common", [1030] = "common", [1045] = "common",
        [78150] = "common", [8221] = "common", [8225] = "common",
        -- Horde Presence and the quest before it (common rows), for the cost of Jutebraid Gloves
        [3514] = "common", [3513] = "common",

        -- Call of Fire (section 2.3), which gives the relic. XP: missing-data-batch1.md, section
        -- 1.4 and 5 ([OOG], game data 1.60.1), REPORTED. Quest level: the last quests have the
        -- class file's; the others are read as 10, the level the file calls them
        -- Call of Fire, quest 1 of 5 (Dwarf)
        [94449] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Call of Fire, quest 2 of 5 (Dwarf)
        [94465] = { level = 10, minLevel = 10, xp = { value = 650, status = "reported" } },
        -- Call of Fire, quest 3 of 5 (Dwarf)
        [94466] = { level = 10, minLevel = 10, xp = { value = 975, status = "reported" } },
        -- Call of Fire, quest 4 of 5 (Dwarf)
        [94467] = { level = 10, minLevel = 10, xp = { value = 1250, status = "reported" } },
        -- Call of Fire, the last quest (Dwarf)
        [94468] = { level = 14, minLevel = 10, xp = { value = 1250, status = "reported" } },
        -- The first Horde quest depends on the trainer, not the race: 1522 (Orgrimmar), 1523
        -- (Thunder Bluff), 2983 (Razor Hill) or 2984 (Bloodhoof Village), 420 XP each. A step
        -- waits for one ID, so after another start it needs Done by hand
        [1522] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } }, -- Call of Fire (Orgrimmar)
        -- Call of Fire (Thunder Bluff)
        [1523] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        [1524] = { level = 10, minLevel = 10, xp = { value = 650, status = "reported" } }, -- Call of Fire, quest 2 of 5
        [1525] = { level = 10, minLevel = 10, xp = { value = 900, status = "reported" } }, -- Call of Fire, quest 3 of 5
        -- Call of Fire, quest 4 of 5
        [1526] = { level = 10, minLevel = 10, xp = { value = 1150, status = "reported" } },
        -- Call of Fire, the last quest
        [1527] = { level = 13, minLevel = 10, xp = { value = 1150, status = "reported" } },
        -- Skyborne (Windshaper, Horde): the file settles the order, 97243 and 97245 are quests 2 and 4
        -- Call of Fire, quest 1 of 5 (Skyborne)
        [98517] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Call of Fire, quest 2 of 5 (Skyborne)
        [97243] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Call of Fire, quest 3 of 5 (Skyborne)
        [97244] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Call of Fire, quest 4 of 5 (Skyborne)
        [97245] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Call of Fire, the last quest (Skyborne)
        [97257] = { level = 10, minLevel = 10, xp = { value = 1050, status = "reported" } },
        -- Call of Earth (section 2.3), which gives the Earth Totem. XP from the same file,
        -- REPORTED. Quest level: a PROPOSAL. shaman-19-pack-data.md, section 5, gives 4 for one
        -- quest of each chain, and no file gives it for the others: 4 for all of them. The steps
        -- stand at 10, where a level 4 quest would give 80 percent. With levelProposed the
        -- ledger plans the full reported XP instead, so nothing is planned too low if the real
        -- level is higher (check M7: the level in the quest log)
        -- Call of Earth, quest 1 of 4 (Dwarf)
        [96243] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 180, status = "reported" } },
        -- Call of Earth, quest 2 of 4 (Dwarf)
        [94373] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 270, status = "reported" } },
        -- Call of Earth, quest 3 of 4 (Dwarf)
        [94374] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 270, status = "reported" } },
        -- Call of Earth, the last quest (Dwarf)
        [94375] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 450, status = "reported" } },
        -- Call of Earth, quest 1 of 3 (Orc, Troll)
        [1516] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 270, status = "reported" } },
        -- Call of Earth, quest 2 of 3 (Orc, Troll)
        [1517] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 270, status = "reported" } },
        -- Call of Earth, the last quest (Orc, Troll)
        [1518] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 450, status = "reported" } },
        -- Call of Earth, quest 1 of 3 (Tauren)
        [1519] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 270, status = "reported" } },
        -- Call of Earth, quest 2 of 3 (Tauren)
        [1520] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 180, status = "reported" } },
        -- Call of Earth, the last quest (Tauren)
        [1521] = { level = 4, levelProposed = true, minLevel = 4, xp = { value = 450, status = "reported" } },
        -- Call of Earth, quest 1 of 3 (Skyborne)
        [92466] = { level = 4, levelProposed = true, minLevel = 3, xp = { value = 270, status = "reported" } },
        -- Call of Earth, quest 2 of 3 (Skyborne)
        [92467] = { level = 4, levelProposed = true, minLevel = 3, xp = { value = 180, status = "reported" } },
        -- Call of Earth, the last quest (Skyborne)
        [92468] = { level = 4, levelProposed = true, minLevel = 3, xp = { value = 360, status = "reported" } },
        -- Gerenzo Wrenchwhistle and the chain before it: no file has an XP
        [1483] = { minLevel = 16, xp = { status = "unknown" } }, -- chain, quest 1 of 5
        [1093] = { minLevel = 16, xp = { status = "unknown" } }, -- chain, quest 2 of 5
        [1094] = { minLevel = 16, xp = { status = "unknown" } }, -- chain, quest 3 of 5
        [1095] = { minLevel = 16, xp = { status = "unknown" } }, -- chain, quest 4 of 5
        [1096] = { level = 27, minLevel = 16, xp = { status = "unknown" } }, -- Gerenzo Wrenchwhistle (Engineer's Cloak)
    },

    -- The quests that give a Warsong Gulch Mark of Honor: 8567 and 8569 for the Alliance,
    -- 8568 and 8570 for the Horde. UNVERIFIED: their XP at level 19 is not measured; they
    -- stay on the list until it is (Florin, 28 December 2026). After them, the Warsong
    -- hand-ins a level 10 to 19 can take (missing-data-batch1.md, section 1.3, REPORTED):
    -- the marks hand-ins 8289, 8290 and 8372 (Alliance, 1,450 XP), 8295, 8296 and 8368
    -- (Horde, 725 XP), and Battle of Warsong Gulch, 8268 (Alliance) and 8266 (Horde).
    neverTurnIn = { 8567, 8569, 8568, 8570, 8289, 8290, 8372, 8295, 8296, 8368, 8268, 8266 },

    dungeons = {
        RFC = "common",
        WC = "common",
        DM = "common",
        SFK = "common",
        BFD = "common",
        Stockade = "common",
        ["Hall of Thanes"] = "common",
        ["Ruins of Lordaeron"] = "common",
    },

    -- The research has no route, so a step's phase is its quest's minimum level or its
    -- item's required level. Without either, the level is a proposal, marked "level
    -- proposed": a quest before a gear quest takes that quest's level, the rest is said at
    -- the step or is 18.
    -- Everything done inside a dungeon, and the quests that lead only to one, need a carry.
    -- A step can ask for one set only. Gear for some of the sets has one step per set, the
    -- later ones named after theirs; a quest has one step, without a set.
    -- Quest names in notes show until the game gives the title.
    steps = {
        -- Training (section 2.1) is added below, once per faction.

        -- Call of Earth, by race: it gives the Earth Totem, which the earth totems need (the
        -- source calls it a must). It is offered at 4, but the free levels show no steps, so it
        -- stands at 10. Every chain is whole since 28 December 2026 (missing-data-batch1.md,
        -- section 1.4). Skyborne (Horde only): their race word is not known, so their steps
        -- are for every Horde race but the three named ones.
        -- level proposed:
        { id = "dwarf-96243", type = "quest", quest = 96243, phase = 10,
            needs = { race = "Dwarf" },
            note = "Call of Earth, quest 1 of 4" },
        -- level proposed:
        { id = "dwarf-94373", type = "quest", quest = 94373, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-96243" },
            note = "Call of Earth, quest 2 of 4" },
        -- level proposed:
        { id = "dwarf-94374", type = "quest", quest = 94374, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-94373" },
            note = "Call of Earth, quest 3 of 4" },
        -- level proposed:
        { id = "dwarf-94375", type = "quest", quest = 94375, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-94374" },
            note = "Call of Earth, the last quest" },
        -- level proposed:
        { id = "orc-1516", type = "quest", quest = 1516, phase = 10,
            needs = { race = "Orc" },
            note = "Call of Earth, quest 1 of 3" },
        -- level proposed:
        { id = "orc-1517", type = "quest", quest = 1517, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1516" },
            note = "Call of Earth, quest 2 of 3" },
        -- level proposed:
        { id = "orc-1518", type = "quest", quest = 1518, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1517" },
            note = "Call of Earth, the last quest" },
        -- level proposed:
        { id = "troll-1516", type = "quest", quest = 1516, phase = 10,
            needs = { race = "Troll" },
            note = "Call of Earth, quest 1 of 3" },
        -- level proposed:
        { id = "troll-1517", type = "quest", quest = 1517, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1516" },
            note = "Call of Earth, quest 2 of 3" },
        -- level proposed:
        { id = "troll-1518", type = "quest", quest = 1518, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1517" },
            note = "Call of Earth, the last quest" },
        -- level proposed:
        { id = "tauren-1519", type = "quest", quest = 1519, phase = 10,
            needs = { race = "Tauren" },
            note = "Call of Earth, quest 1 of 3" },
        -- level proposed:
        { id = "tauren-1520", type = "quest", quest = 1520, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-1519" },
            note = "Call of Earth, quest 2 of 3" },
        -- level proposed:
        { id = "tauren-1521", type = "quest", quest = 1521, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-1520" },
            note = "Call of Earth, the last quest" },
        -- level proposed:
        { id = "skyborne-92466", type = "quest", quest = 92466, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            note = "Call of Earth, quest 1 of 3",
            location = {
                { point = "giver", zone = "Zephras Isle", x = 42.8, y = 23.6, status = "reported",
                    npc = "Windshaper Boro" },
            } },
        -- level proposed:
        { id = "skyborne-92467", type = "quest", quest = 92467, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            after = { "skyborne-92466" },
            note = "Call of Earth, quest 2 of 3" },
        -- level proposed:
        { id = "skyborne-92468", type = "quest", quest = 92468, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            after = { "skyborne-92467" },
            note = "Call of Earth, the last quest" },
        -- Call of Fire, by race: the relic is in every set. The race words are what UnitRace
        -- should give (UNVERIFIED ID02)
        { id = "dwarf-94449", type = "quest", quest = 94449, phase = 10,
            needs = { race = "Dwarf" },
            note = "Call of Fire, quest 1 of 5",
            location = {
                { point = "giver", zone = "Ironforge", x = 47.3, y = 13.5, status = "reported",
                    place = "Forlorn Cavern", npc = "Eldrun Stormbreaker" },
            } },
        { id = "dwarf-94465", type = "quest", quest = 94465, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-94449" },
            note = "Call of Fire, quest 2 of 5" },
        { id = "dwarf-94466", type = "quest", quest = 94466, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-94465" },
            note = "Call of Fire, quest 3 of 5" },
        { id = "dwarf-94467", type = "quest", quest = 94467, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-94466" },
            note = "Call of Fire, quest 4 of 5" },
        { id = "dwarf-94468", type = "quest", quest = 94468, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-94467" },
            note = "Call of Fire, the last quest",
            location = {
                { point = "turnin", zone = "Dun Morogh", status = "reported",
                    npc = "Bruegs Kindleborn" },
            } },
        { id = "orc-1522", type = "quest", quest = 1522, phase = 10,
            needs = { race = "Orc" },
            note = "Call of Fire. From another trainer it is another quest: then press Done.",
            location = {
                { point = "giver", zone = "Orgrimmar", x = 38.0, y = 37.7, status = "reported",
                    npc = "Searn Firewarder" },
            } },
        { id = "orc-1524", type = "quest", quest = 1524, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1522" },
            note = "Call of Fire, quest 2 of 5" },
        { id = "orc-1525", type = "quest", quest = 1525, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1524" },
            note = "Call of Fire, quest 3 of 5" },
        { id = "orc-1526", type = "quest", quest = 1526, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1525" },
            note = "Call of Fire, quest 4 of 5" },
        { id = "orc-1527", type = "quest", quest = 1527, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1526" },
            note = "Call of Fire, the last quest",
            location = {
                { point = "turnin", zone = "The Barrens", status = "reported",
                    npc = "Kranal Fiss" },
            } },
        { id = "troll-1522", type = "quest", quest = 1522, phase = 10,
            needs = { race = "Troll" },
            note = "Call of Fire. From another trainer it is another quest: then press Done.",
            location = {
                { point = "giver", zone = "Orgrimmar", x = 38.0, y = 37.7, status = "reported",
                    npc = "Searn Firewarder" },
            } },
        { id = "troll-1524", type = "quest", quest = 1524, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1522" },
            note = "Call of Fire, quest 2 of 5" },
        { id = "troll-1525", type = "quest", quest = 1525, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1524" },
            note = "Call of Fire, quest 3 of 5" },
        { id = "troll-1526", type = "quest", quest = 1526, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1525" },
            note = "Call of Fire, quest 4 of 5" },
        { id = "troll-1527", type = "quest", quest = 1527, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1526" },
            note = "Call of Fire, the last quest",
            location = {
                { point = "turnin", zone = "The Barrens", status = "reported",
                    npc = "Kranal Fiss" },
            } },
        { id = "tauren-1523", type = "quest", quest = 1523, phase = 10,
            needs = { race = "Tauren" },
            note = "Call of Fire. From another trainer it is another quest: then press Done.",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 25.2, y = 20.5, status = "reported",
                    npc = "Xanis Flameweaver" },
            } },
        { id = "tauren-1524", type = "quest", quest = 1524, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-1523" },
            note = "Call of Fire, quest 2 of 5" },
        { id = "tauren-1525", type = "quest", quest = 1525, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-1524" },
            note = "Call of Fire, quest 3 of 5" },
        { id = "tauren-1526", type = "quest", quest = 1526, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-1525" },
            note = "Call of Fire, quest 4 of 5" },
        { id = "tauren-1527", type = "quest", quest = 1527, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-1526" },
            note = "Call of Fire, the last quest",
            location = {
                { point = "turnin", zone = "The Barrens", status = "reported",
                    npc = "Kranal Fiss" },
            } },
        -- Skyborne (Windshaper): missing-data-batch1.md, section 5
        { id = "skyborne-98517", type = "quest", quest = 98517, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            note = "Call of Fire, quest 1 of 5",
            location = {
                { point = "turnin", zone = "Zephras Isle", x = 58.3, y = 78.5, status = "reported",
                    npc = "Sessaria Skystride" },
            } },
        { id = "skyborne-97243", type = "quest", quest = 97243, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            after = { "skyborne-98517" },
            note = "Call of Fire, quest 2 of 5" },
        { id = "skyborne-97244", type = "quest", quest = 97244, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            after = { "skyborne-97243" },
            note = "Call of Fire, quest 3 of 5" },
        { id = "skyborne-97245", type = "quest", quest = 97245, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            after = { "skyborne-97244" },
            note = "Call of Fire, quest 4 of 5" },
        { id = "skyborne-97257", type = "quest", quest = 97257, phase = 10,
            needs = { faction = "Horde", notRace = { "Orc", "Troll", "Tauren" } },
            after = { "skyborne-97245" },
            note = "Call of Fire, the last quest",
            location = {
                { point = "turnin", zone = "Zephras Isle", x = 58.3, y = 78.5, status = "reported",
                    npc = "Sessaria Skystride" },
            } },

        -- Professions (section 8): the bind on pickup leather first, then Engineering in the
        -- place of Leatherworking. A proposal: whether the pieces stay wearable is REPORTED.
        -- level proposed:
        { id = "prof-learn-leatherworking", type = "train", phase = 10, doneWhen = { learned = { "Leatherworking" } },
            note = "Learn Leatherworking. It is for the leather pieces and is dropped later. "
                .. "Skinning in the other slot feeds it; a healer needs Tailoring there." },
        -- level proposed:
        { id = "prof-learn-tailoring", type = "train", phase = 10, doneWhen = { learned = { "Tailoring" } },
            needs = { set = "restoration" },
            note = "Learn Tailoring: the Pristine gloves and sash are bind on pickup." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-leatherworking-85", type = "note", phase = 10,
            doneWhen = { profession = "Leatherworking", rank = 85 },
            after = { "prof-learn-leatherworking" },
            note = "Leatherworking to 85: the belt needs 60, the gloves 75, the chest 75 or 80 "
                .. "(sources disagree), the boots 85. Patterns: a vendor sells the belt's and the "
                .. "boots', the gloves' is a drop, the chest's source is not known." },
        -- level proposed:
        { id = "prof-tailoring-85", type = "note", phase = 10, doneWhen = { profession = "Tailoring", rank = 85 },
            needs = { set = "restoration" },
            after = { "prof-learn-tailoring" },
            note = "Tailoring to 85: the gloves need 75, the sash 85. A vendor sells both "
                .. "patterns; which one is not known." },
        { id = "craft-stormriders-belt", type = "craft", item = 252432, phase = 12,
            needs = { set = "elemental" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Belt: Leatherworking 60. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-belt-enhancement", type = "craft", item = 252432, phase = 12,
            needs = { set = "enhancement" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Belt: Leatherworking 60. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-gloves", type = "craft", item = 252498, phase = 15,
            needs = { set = "elemental" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Gloves: Leatherworking 75. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-gloves-enhancement", type = "craft", item = 252498, phase = 15,
            needs = { set = "enhancement" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Gloves: Leatherworking 75. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-armor", type = "craft", item = 252492, phase = 15,
            needs = { set = "elemental" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Armor: Leatherworking 75 or 80. Bind on pickup, so make "
                .. "it yourself. The materials are not known." },
        { id = "craft-totemic-armor", type = "craft", item = 252435, phase = 15,
            needs = { set = "enhancement" },
            after = { "prof-leatherworking-85" },
            note = "Totemic Leather Armor: Leatherworking 75 or 80. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-wisdoms-armor", type = "craft", item = 252493, phase = 15,
            needs = { set = "restoration" },
            after = { "prof-leatherworking-85" },
            note = "Wisdom's Leather Armor: Leatherworking 75 or 80. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-boots", type = "craft", item = 252443, phase = 17,
            needs = { set = "elemental" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Boots: Leatherworking 85. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-boots-enhancement", type = "craft", item = 252443, phase = 17,
            needs = { set = "enhancement" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Boots: Leatherworking 85. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-wisdoms-boots", type = "craft", item = 252444, phase = 17,
            needs = { set = "restoration" },
            after = { "prof-leatherworking-85" },
            note = "Wisdom's Leather Boots: Leatherworking 85. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-pristine-gloves", type = "craft", item = 253913, phase = 15,
            after = { "prof-tailoring-85" },
            note = "Pristine Gloves: Tailoring 75. Bind on pickup, so make them yourself. "
                .. "Materials: 6 Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Pristine "
                .. "Leather.",
            needs = { set = "restoration" } },
        { id = "craft-pristine-sash", type = "craft", item = 253925, phase = 17,
            after = { "prof-tailoring-85" },
            note = "Pristine Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 2 Cerulean Dye, 3 Pristine Leather.",
            needs = { set = "restoration" } },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 17, manual = true,
            after = { "craft-stormriders-belt", "craft-stormriders-belt-enhancement",
                "craft-stormriders-gloves", "craft-stormriders-gloves-enhancement",
                "craft-stormriders-armor", "craft-totemic-armor", "craft-wisdoms-armor",
                "craft-stormriders-boots", "craft-stormriders-boots-enhancement",
                "craft-wisdoms-boots", "craft-pristine-gloves", "craft-pristine-sash" },
            note = "Read the tooltips of the crafted leather pieces. If one has a line 'Requires "
                .. "Leatherworking', keep Leatherworking and skip the next step." },
        -- level proposed:
        { id = "prof-drop-leatherworking", type = "note", phase = 17, doneWhen = { dropped = "Leatherworking" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Leatherworking until test too (briefs, RUN-test-list) "
                .. "shows that the crafted pieces stay wearable without it. A proposal, not "
                .. "checked. Unlearning cannot be undone: every Leatherworking recipe is lost." },
        -- level proposed:
        { id = "prof-learn-engineering", type = "train", phase = 17, doneWhen = { learned = { "Engineering" } },
            after = { "prof-drop-leatherworking" },
            note = "Learn Engineering." },
        -- level proposed:
        { id = "prof-engineering-150", type = "note", phase = 17,
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            after = { "prof-learn-engineering" },
            note = "Engineering to 150, the cap at 19 (Expert needs level 20): Shadow Goggles need "
                .. "120, Big Bronze Bomb and Minor Recombobulator 140, Explosive Sheep 150." },

        -- Alliance: Staff of Westfall, for the healer (section 5)
        { id = "westfall-65", type = "quest", quest = 65, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            note = "The Defias Brotherhood, quest 1 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
            } },
        { id = "westfall-132", type = "quest", quest = 132, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            after = { "westfall-65" },
            note = "The Defias Brotherhood, quest 2 of 7",
            location = {
                { point = "giver", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-135", type = "quest", quest = 135, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            after = { "westfall-132" },
            note = "The Defias Brotherhood, quest 3 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "westfall-141", type = "quest", quest = 141, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            after = { "westfall-135" },
            note = "The Defias Brotherhood, quest 4 of 7",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-142", type = "quest", quest = 142, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            after = { "westfall-141" },
            note = "The Defias Brotherhood, quest 5 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-155", type = "quest", quest = 155, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            after = { "westfall-142" },
            note = "The Defias Brotherhood, quest 6 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 55.7, y = 47.5, status = "reported",
                    npc = "The Defias Traitor" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-166", type = "quest", quest = 166, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "restoration" },
            after = { "westfall-155" },
            note = "The Defias Brotherhood, quest 7 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        -- Horde: Crescent Staff, optional, for the Elemental set (section 5)
        { id = "barrens-886", type = "quest", quest = 886, phase = 10,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            note = "The Barrens Oases" },
        { id = "barrens-870", type = "quest", quest = 870, phase = 10,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            after = { "barrens-886" },
            note = "Leaders of the Fang, quest 2 of 7" },
        { id = "barrens-877", type = "quest", quest = 877, phase = 10,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            after = { "barrens-870" },
            note = "Leaders of the Fang, quest 3 of 7" },
        { id = "barrens-880", type = "quest", quest = 880, phase = 10,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            after = { "barrens-877" },
            note = "Leaders of the Fang, quest 4 of 7" },
        { id = "barrens-1489", type = "quest", quest = 1489, phase = 12,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            after = { "barrens-880" },
            note = "Hamuul Runetotem" },
        { id = "barrens-1490", type = "quest", quest = 1490, phase = 12,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            after = { "barrens-1489" },
            note = "Nara Wildmane",
            location = {
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        { id = "barrens-914", type = "quest", quest = 914, phase = 15,
            needs = { faction = "Horde", carry = true, set = "elemental" },
            after = { "barrens-1490" },
            note = "Leaders of the Fang",
            location = {
                { point = "giver", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        -- Both: Talbar Mantle, for the Enhancement and Restoration sets (section 5)
        { id = "wc-6981", type = "quest", quest = 6981, phase = 15,
            needs = { carry = true },
            note = "The Glowing Shard (the item drops from Mutanus, Wailing Caverns)",
            location = {
                { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
                    place = "Ratchet", npc = "Sputtervalve" },
            } },
        { id = "wc-3370", type = "quest", quest = 3370, phase = 15,
            needs = { faction = "Alliance", carry = true },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Darnassus", x = 35.4, y = 8.4, status = "reported",
                    npc = "Mathrengyl Bearwalker" },
            } },
        { id = "wc-3369", type = "quest", quest = 3369, phase = 15,
            needs = { faction = "Horde", carry = true },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Thunder Bluff", x = 78, y = 28, status = "baseline",
                    place = "Elder Rise", npc = "Hamuul Runetotem" },
            } },
        -- Alliance: Tarnished Locket, then Seal of Wrynn (section 5)
        { id = "lordaeron-92415", type = "quest", quest = 92415, phase = 15,
            needs = { faction = "Alliance", carry = true },
            note = "Remember That I Love You, quest 1 of 2",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
            } },
        { id = "lordaeron-95161", type = "quest", quest = 95161, phase = 15,
            needs = { faction = "Alliance", carry = true },
            after = { "lordaeron-92415" },
            note = "Remember That I Love You, quest 2 of 2",
            location = {
                { point = "giver", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
                { point = "turnin", zone = "Duskwood", x = 73.0, y = 44.4, status = "reported",
                    place = "Darkshire", npc = "Avette Fellwood" },
            } },
        { id = "wrynn-373", type = "quest", quest = 373, phase = 16,
            needs = { faction = "Alliance", carry = true },
            note = "Seal of Wrynn, quest 1 of 12",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-389", type = "quest", quest = 389, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-373" },
            note = "Seal of Wrynn, quest 2 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
            } },
        { id = "wrynn-391", type = "quest", quest = 391, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-389" },
            note = "Seal of Wrynn, quest 3 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
                { point = "turnin", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
            } },
        { id = "wrynn-392", type = "quest", quest = 392, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-391" },
            note = "Seal of Wrynn, quest 4 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-393", type = "quest", quest = 393, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-392" },
            note = "Seal of Wrynn, quest 5 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "wrynn-350", type = "quest", quest = 350, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-393" },
            note = "Seal of Wrynn, quest 6 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
            } },
        { id = "wrynn-2745", type = "quest", quest = 2745, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-350" },
            note = "Seal of Wrynn, quest 7 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
                { point = "turnin", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
            } },
        { id = "wrynn-2746", type = "quest", quest = 2746, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-2745" },
            note = "Seal of Wrynn, quest 8 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
                { point = "turnin", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
            } },
        { id = "wrynn-434", type = "quest", quest = 434, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-2746" },
            note = "Seal of Wrynn, quest 9 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
                { point = "turnin", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
            } },
        { id = "wrynn-394", type = "quest", quest = 394, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-434" },
            note = "Seal of Wrynn, quest 10 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "wrynn-395", type = "quest", quest = 395, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-394" },
            note = "Seal of Wrynn, quest 11 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-396", type = "quest", quest = 396, phase = 16,
            needs = { faction = "Alliance", carry = true },
            after = { "wrynn-395" },
            note = "Seal of Wrynn, quest 12 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 80.1, y = 38.2, status = "reported",
                    npc = "Lady Katrana Prestor" },
            } },
        -- Both: Engineer's Cloak (section 5). Last at 16, because no XP of the chain is known
        { id = "stonetalon-1483", type = "quest", quest = 1483, phase = 16,
            needs = { set = "enhancement" },
            note = "Gerenzo Wrenchwhistle chain, quest 1 of 5" },
        { id = "stonetalon-1093", type = "quest", quest = 1093, phase = 16,
            needs = { set = "enhancement" },
            after = { "stonetalon-1483" },
            note = "Gerenzo Wrenchwhistle chain, quest 2 of 5" },
        { id = "stonetalon-1094", type = "quest", quest = 1094, phase = 16,
            needs = { set = "enhancement" },
            after = { "stonetalon-1093" },
            note = "Gerenzo Wrenchwhistle chain, quest 3 of 5" },
        { id = "stonetalon-1095", type = "quest", quest = 1095, phase = 16,
            needs = { set = "enhancement" },
            after = { "stonetalon-1094" },
            note = "Gerenzo Wrenchwhistle chain, quest 4 of 5" },
        { id = "stonetalon-1096", type = "quest", quest = 1096, phase = 16,
            needs = { set = "enhancement" },
            after = { "stonetalon-1095" },
            note = "Gerenzo Wrenchwhistle (Engineer's Cloak)",
            location = {
                { point = "turnin", zone = "Stonetalon Mountains", status = "reported",
                    npc = "Ziz Fizziks" },
            } },

        -- Gear below 18, by required level (section 4)
        { id = "dungeon-trogg-scepter", type = "dungeon", item = 272996, phase = 13, dungeon = "RFC",
            needs = { faction = "Horde", carry = true, set = "restoration" } },
        { id = "dungeon-direhammer-leggings", type = "dungeon", item = 270260, phase = 13, dungeon = "Hall of Thanes",
            needs = { carry = true } },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true } },
        { id = "dungeon-feyscale-cloak", type = "dungeon", item = 6632, phase = 16, dungeon = "WC",
            needs = { carry = true, set = "elemental" },
            note = "Feyscale Cloak drops from the Deviate Faerie Dragon, which is rare: expect "
                .. "several runs." },
        { id = "dungeon-sorcerer-collar", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true, set = "elemental" } },
        { id = "dungeon-sorcerer-collar-restoration", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true, set = "restoration" } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "buy-mindthrust-bracers", type = "buy", item = 1974, phase = 17,
            needs = { gold = "some", set = "restoration" } },
        { id = "dungeon-leggings-of-the-fang", type = "dungeon", item = 10410, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "enhancement" } },
        { id = "dungeon-ogre-loincloth", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "restoration" } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-gold-plated-buckler", type = "dungeon", item = 5443, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-scepter-of-the-abandoned", type = "dungeon", item = 271216, phase = 17,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "elemental" } },
        -- level proposed:
        { id = "note-horde-arrive-at-18", type = "note", phase = 17, needs = { faction = "Horde", carry = true },
            doneWhen = { level = 18 },
            note = "Arrive at level 18 with as little XP in the bar as you can: Arugal Must Die (8,850) and "
                .. "Blackfathom Villainy (7,850) are planned at 16,700 XP, which leaves 2,700 of level 18 for the "
                .. "arrival." },

        -- Level 18
        { id = "dungeon-serpents-shoulders", type = "dungeon", item = 5404, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "enhancement" } },
        { id = "dungeon-serpent-gloves", type = "dungeon", item = 5970, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "elemental" } },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 18,
            needs = { set = "flag" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so from another character, or "
                .. "the auction house." },
        { id = "buy-wranglers-wristbands", type = "buy", item = 15331, phase = 18,
            needs = { gold = "some" },
            note = "Wrangler's Wristbands have a random suffix: of the Eagle for Elemental, of "
                .. "Stamina for flag carrying." },
        { id = "buy-scouting-gloves", type = "buy", item = 6586, phase = 18,
            needs = { gold = "some" } },
        { id = "buy-deviate-scale-belt", type = "buy", item = 6468, phase = 18,
            needs = { gold = "some" } },
        { id = "buy-night-reaver", type = "buy", item = 1318, phase = 18,
            needs = { gold = "some", set = "enhancement" } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            needs = { set = "elemental" },
            after = { "prof-engineering-150" } },
        -- level proposed:
        { id = "craft-shadow-goggles-restoration", type = "craft", item = 4373, phase = 18,
            needs = { set = "restoration" },
            after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
        { id = "rep-sentinels-medallion", type = "item", item = 20444, phase = 18,
            needs = { faction = "Alliance", set = "enhancement" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 18,
            needs = { faction = "Horde", set = "enhancement" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-caretakers-cape", type = "item", item = 20428, phase = 18,
            needs = { faction = "Alliance", set = "restoration" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18,
            needs = { faction = "Horde", set = "restoration" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-lorekeepers-ring", type = "item", item = 20431, phase = 18,
            needs = { faction = "Alliance", set = "elemental" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-lorekeepers-ring-restoration", type = "item", item = 20431, phase = 18,
            needs = { faction = "Alliance", set = "restoration" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18,
            needs = { faction = "Horde", set = "elemental" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-advisors-ring-restoration", type = "item", item = 20426, phase = 18,
            needs = { faction = "Horde", set = "restoration" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-protectors-band", type = "item", item = 20439, phase = 18,
            needs = { faction = "Alliance", set = "enhancement" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18,
            needs = { faction = "Horde", set = "enhancement" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "pvp-greater-insignia-alliance", type = "item", item = 274445, phase = 18, -- level proposed
            needs = { faction = "Alliance" } },
        { id = "pvp-greater-insignia-horde", type = "item", item = 274444, phase = 18, -- level proposed
            needs = { faction = "Horde" } },
        { id = "quest-fishing-hat", type = "item", item = 19972, phase = 18, -- level proposed
            note = "Lucky Fishing Hat, from the fishing contest on Sundays, 14:00 to 16:00 server "
                .. "time. Reported 0 XP: check the reward window before you hand in. Explore the "
                .. "Stranglethorn coast before 19.",
            location = {
                { point = "vendor", zone = "Stranglethorn Vale", status = "reported",
                    place = "Booty Bay" },
            } },
        { id = "quest-fishing-boots", type = "item", item = 19969, phase = 18, -- level proposed
            note = "Nat Pagle's Extreme Anglin' Boots, from the same contest. Reported 0 XP: check "
                .. "the reward window before you hand in.",
            location = {
                { point = "vendor", zone = "Stranglethorn Vale", status = "reported",
                    place = "Booty Bay" },
            },
            needs = { set = "flag" } },

        -- The level 18 quests, then the trade whose XP is not known
        { id = "silverpine-1014", type = "quest", quest = 1014, phase = 18,
            needs = { faction = "Horde", carry = true },
            note = "Arugal Must Die",
            location = {
                { point = "giver", zone = "Silverpine Forest", status = "reported",
                    place = "The Sepulcher", npc = "Dalar Dawnweaver" },
                { point = "turnin", zone = "Silverpine Forest", status = "reported",
                    place = "The Sepulcher", npc = "Dalar Dawnweaver" },
            } },
        { id = "bfd-6561", type = "quest", quest = 6561, phase = 18, needs = { faction = "Horde", carry = true },
            note = "Blackfathom Villainy",
            location = {
                { point = "turnin", zone = "Thunder Bluff", x = 71, y = 34, status = "baseline",
                    place = "Elder Rise", npc = "Bashana Runetotem" },
            } },
        { id = "bfd-1198", type = "quest", quest = 1198, phase = 18,
            needs = { faction = "Alliance", carry = true },
            note = "In Search of Thaelrid",
            location = {
                { point = "giver", zone = "Darnassus", x = 55.4, y = 25.0, status = "reported",
                    npc = "Dawnwatcher Shaedlass" },
            } },
        { id = "bfd-1200", type = "quest", quest = 1200, phase = 18,
            needs = { faction = "Alliance", carry = true },
            after = { "bfd-1198" },
            note = "Blackfathom Villainy",
            location = {
                { point = "turnin", zone = "Darnassus", x = 56.2, y = 24.4, status = "reported",
                    npc = "Dawnwatcher Selgorm" },
            } },
        -- level proposed:
        { id = "trade-malignant-root", type = "item", item = 282283, phase = 18, xp = { status = "unknown" },
            needs = { faction = "Alliance" },
            note = "Malignant Root: trade Rotheap Innards to Rethiel the Greenwarden. The Innards "
                .. "can be bought. One per character; whether the trade gives XP is not known.",
            location = {
                { point = "vendor", zone = "Wetlands", x = 56.4, y = 40.5, status = "reported",
                    npc = "Rethiel the Greenwarden" },
            } },
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "silverpine-1014", "bfd-6561", "bfd-1200", "trade-malignant-root" } },

        -- Left for the target level: what needs 19 to equip. Nothing here is a quest (section 5).
        { id = "dungeon-seedcloud-buckler", type = "dungeon", item = 6630, phase = 19, atTarget = true, dungeon = "WC",
            needs = { carry = true, set = "elemental" },
            note = "Seedcloud Buckler, from Verdan. Enter Wailing Caverns once before you reach "
                .. "19: the discovery XP would come out of level 19. It can also be won earlier "
                .. "and kept in the bag." },
        { id = "dungeon-seedcloud-buckler-restoration", type = "dungeon", item = 6630, phase = 19, atTarget = true,
            dungeon = "WC",
            needs = { carry = true, set = "restoration" },
            note = "Seedcloud Buckler, from Verdan. Enter Wailing Caverns once before you reach "
                .. "19: the discovery XP would come out of level 19. It can also be won earlier "
                .. "and kept in the bag." },
        { id = "buy-redbeard-crest", type = "buy", item = 12997, phase = 19, atTarget = true,
            needs = { gold = "some", set = "enhancement" } },
        { id = "buy-reinforced-woolen-shoulders", type = "buy", item = 4315, phase = 19, atTarget = true,
            needs = { gold = "some", set = "elemental" } },
        { id = "buy-reinforced-woolen-shoulders-restoration", type = "buy", item = 4315, phase = 19, atTarget = true,
            needs = { gold = "some", set = "restoration" } },
        { id = "buy-black-pearl-ring", type = "buy", item = 6332, phase = 19, atTarget = true,
            needs = { gold = "some", set = "restoration" } },
        { id = "dungeon-rotmenders-treads", type = "dungeon", item = 271214, phase = 19, atTarget = true,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "restoration" },
            note = "Enter the Ruins of Lordaeron once before you reach 19: the discovery XP would "
                .. "come out of level 19. The enemies' levels are not known: a level 60 helper is "
                .. "safe." },
    },

    -- Section 9.2: common rows unless they say otherwise. The file gives no counts, so each
    -- is wanted once. No buff IDs are used.
    prep = {
        professions = {},
        consumables = {
            { item = 3385, common = true },
            { item = 929, common = true },
            { item = 250933, common = true },
            { item = 2459, common = true },
            { item = 20744, common = true },
            { item = 3389, common = true },
            { item = 3390, common = true },
            { item = 2454, common = true },
            { item = 2871, common = true },
            { item = 3241, common = true },
            { item = 21151, common = true },
            { item = 14530, common = true },
            { item = 4380, common = true },
            { item = 4384, common = true },
        },
        ammo = {},
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
}

-- Training (section 2.1): one step per level with something to train, for each faction,
-- because a step has one place and the trainers differ. The place is a trainer in a capital
-- (section 2.2); any other trainer of the class does as well.
-- Ranks are listed, not checked; a level with ranks only has a note and needs Done.
-- Known, so not here: Lightning Bolt, Healing Wave. Rockbiter Weapon is known or trained at 1:
-- the file does not say. Stoneskin Totem and Searing Totem come from the class quests.
local TRAINING = {
    { level = 1, spells = { "Rockbiter Weapon" } },
    { level = 4, spells = { "Earth Shock" } },
    { level = 6, spells = { "Earthbind Totem" }, ranks = { "Healing Wave rank 2" } },
    { level = 8, spells = { "Lightning Shield", "Stoneclaw Totem" },
        ranks = { "Earth Shock rank 2", "Lightning Bolt rank 2", "Rockbiter Weapon rank 2" } },
    { level = 10, spells = { "Flame Shock", "Flametongue Weapon", "Strength of Earth Totem" } },
    { level = 12, spells = { "Fire Nova", "Purge", "Ancestral Spirit" }, ranks = { "Healing Wave rank 3" } },
    { level = 14, ranks = { "Earth Shock rank 3", "Lightning Bolt rank 3", "Stoneskin Totem rank 2" },
        note = "Train the new ranks of level 14. The spellbook check cannot see ranks: press Done." },
    { level = 16, spells = { "Cure Poison" },
        ranks = { "Lightning Shield rank 2", "Rockbiter Weapon rank 3" } },
    { level = 18, spells = { "Tremor Totem" },
        ranks = { "Flame Shock rank 2", "Flametongue Weapon rank 2", "Healing Wave rank 4",
            "Stoneclaw Totem rank 2" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Ironforge", x = 47.3, y = 13.5, status = "reported",
            place = "Forlorn Cavern", npc = "Eldrun Stormbreaker" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Orgrimmar", x = 39.0, y = 36.7, status = "reported",
            place = "Valley of Wisdom", npc = "Kardris Dreamseeker" },
    } },
}
local place = 0 -- before the other steps, so training comes first at its level
for _, trainer in ipairs(TRAINERS) do
    for _, training in ipairs(TRAINING) do
        place = place + 1
        table.insert(pack.steps, place, {
            id = ("train-%s-%d"):format(trainer.id, training.level), type = "train", phase = training.level,
            needs = trainer.needs, spells = training.spells, ranks = training.ranks, note = training.note,
            location = trainer.location,
        })
    end
end

ns.RegisterPack(pack)
