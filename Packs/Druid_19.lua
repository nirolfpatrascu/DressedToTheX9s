-- Druid 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: druid-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md.
-- XP that is not measured or confirmed is planned at the highest reported value; where
-- no file has a value xp is unknown, and the ledger shows every row after it as unknown
-- until it is turned in.
--
-- Three roles, because healing, casting and the bear play differently (Florin's rule of 28
-- December 2026); healing comes first, as in the source's draft, and because only the healer
-- and the flag carrier have a published build for 10 talent points (section 3). Flag carrying
-- is a set of every role. That healing comes first is a proposal, kept by Florin on 28 December
-- 2026. A level 19 druid has Bear Form and Aquatic Form only.
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md
--                     lists them
-- No item has best: within a slot the must items come first, and the first item is the
-- pick. The two guides disagree on many slots, so the order is a proposal.
-- Druids are Night Elf or Skyborne; Tauren or Skyborne (section 1). The game's race word for
-- Skyborne is not known, so their Bear Form quests (94006, 94638) have no steps.

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "druid-19",
    schema = 1,
    title = "Druid 19 (Horde and Alliance)",
    class = "DRUID",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 13.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "restoration", title = "Restoration healing" },
        { id = "balance", title = "Balance damage" },
        { id = "bear", title = "Bear damage" },
        { id = "flag", title = "Flag carrying" },
    },
    roles = {
        { id = "restoration", title = "Healer (Restoration)", sets = { "restoration", "flag" } },
        { id = "balance", title = "Damage (Balance)", sets = { "balance", "flag" } },
        { id = "bear", title = "Damage (Bear)", sets = { "bear", "flag" } },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label. One enchant fits a
    -- row: an item several sets use has the one of its first set.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "restoration", "balance", "bear", "flag" },
            tier = "must", enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "balance", "restoration" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 20444, common = true, sets = { "bear" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Sentinel's Medallion (A); tier proposed
        { id = 20442, common = true, sets = { "bear" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Scout's Medallion (H); tier proposed
        { id = 279870, common = true, sets = { "restoration", "flag" }, tier = "want",
            enchant = { id = 1249058, common = true } }, -- Tarnished Locket (A); tier proposed
        -- Scholarly Pendant. No step: as in the other packs; tier proposed
        { id = 277203, common = true, sets = { "restoration", "flag" }, tier = "want",
            enchant = { id = 1249058, common = true } },
        { id = 273457, common = true, sets = { "balance", "restoration" }, tier = "want",
            enchant = { id = 1249057, common = true } }, -- Sorcerer Collar; tier proposed
        -- Shoulder. The Alliance's bear has none with an ID
        { id = 10657, common = true, sets = { "restoration", "balance" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 3370 } }, -- Talbar Mantle (A); tier proposed
        { id = 10657, common = true, sets = { "restoration", "balance" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 3369 } }, -- Talbar Mantle (H); tier proposed
        -- Double-Stitched Woolen Shoulders; tier proposed
        { id = 4314, common = true, sets = { "flag" }, tier = "want",
            source = { type = "craft", profession = "Tailoring" } },
        -- With the two other level 18 quests 700 XP would be left: the source calls it too tight.
        -- Optional, no steps (Florin, 28 December 2026); note-tanned-shoulderpads shows the XP
        -- Tanned Shoulderpads (H). No step; tier proposed
        { id = 270023,
            slot = "SHOULDER", source = { type = "quest", quest = 1098 }, status = "reported",
            sets = { "bear", "flag", "restoration" }, tier = "optional", needs = HORDE },
        -- Ghostly Mantle (H), the same quest. No step; tier proposed
        { id = 3324, common = true, sets = { "restoration" }, tier = "optional" },
        -- Reinforced Woolen Shoulders; tier proposed
        { id = 4315, common = true, sets = { "balance", "restoration" }, tier = "optional" },
        -- Serpent's Shoulders: the researcher's candidate for the Alliance bear shoulders
        -- (missing-data-batch1.md, section 3; proposed there as want). Requires 18, Wailing
        -- Caverns, Lady Anacondra. Optional and in no set until Florin decides
        { id = 5404, common = true, tier = "optional" },
        -- Back. The bear has none with an ID
        { id = 20428, common = true, sets = { "restoration", "balance" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Caretaker's Cape (A); tier proposed
        { id = 20427, common = true, sets = { "restoration", "balance" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Battle Healer's Cloak (H); tier proposed
        { id = 6629, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Sporid Cape; tier proposed
        { id = 6632, common = true, sets = { "balance" }, tier = "want",
            enchant = { id = 20014, common = true } }, -- Feyscale Cloak; tier proposed
        -- Glowing Lizardscale Cloak: the researcher's candidate for the bear cloak (missing-data-
        -- batch1.md, section 3; proposed there as want). Requires 18, Wailing Caverns, Skum.
        -- Optional and in no set until Florin decides
        { id = 6449, common = true, tier = "optional" },
        -- Chest. Leatherworking 75 or 80 for the crafted leather: CONFLICTING
        -- Wisdom's Leather Armor; tier proposed
        { id = 252493, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        -- Stormrider's Leather Armor; tier proposed
        { id = 252492, common = true, sets = { "balance" }, tier = "want",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        { id = 10399, common = true, sets = { "flag", "bear" }, tier = "must",
            enchant = { id = 20026, common = true } }, -- Blackened Defias Armor; tier proposed
        { id = 252435, common = true, sets = { "bear" }, tier = "want",
            enchant = { id = 20025, common = true } }, -- Totemic Leather Armor; tier proposed
        -- Filigreed Pristine Gown. No step; tier proposed
        { id = 253901, common = true, sets = { "balance" }, tier = "optional",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        { id = 6226, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 20026, common = true } }, -- Bloody Apron. No step; tier proposed
        -- Wrist. The bear's enchant has no ID
        { id = 1974, common = true, sets = { "restoration", "balance" }, tier = "must",
            enchant = { id = 23802, common = true } }, -- Mindthrust Bracers; tier proposed
        { id = 15331, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20011, common = true } }, -- Wrangler's Wristbands of Stamina; tier proposed
        { id = 270032, common = true, sets = { "bear" }, tier = "want",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 } }, -- Cultist's Armguards (A); tier proposed
        { id = 270032, common = true, sets = { "bear" }, tier = "want",
            needs = HORDE, source = { type = "quest", quest = 6561 } }, -- Cultist's Armguards (H); tier proposed
        { id = 251486, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 20011, common = true } }, -- Tabitha's Cuffs (H). No step: XP unknown; tier proposed
        -- Hands
        { id = 253913, common = true, sets = { "restoration", "balance" }, tier = "must",
            enchant = { id = 25079, common = true } }, -- Pristine Gloves; tier proposed
        { id = 5970, common = true, sets = { "balance" }, tier = "want",
            enchant = { id = 1248645, common = true } }, -- Serpent Gloves; tier proposed
        { id = 6586, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 25079, common = true } }, -- Scouting Gloves of Stamina; tier proposed
        -- Totemic Leather Gloves; tier proposed
        { id = 252497,
            slot = "HANDS", source = { type = "craft", profession = "Leatherworking" }, status = "reported",
            sets = { "bear" }, tier = "want", enchant = { id = 25079, common = true } },
        -- Wisdom's Leather Gloves. No step; tier proposed
        { id = 252499,
            slot = "HANDS", source = { type = "craft", profession = "Leatherworking" }, status = "reported",
            sets = { "restoration" }, tier = "optional", enchant = { id = 25079, common = true } },
        -- Red Whelp Gloves. No step; tier proposed
        { id = 7284, common = true, sets = { "bear" }, tier = "optional" },
        { id = 270030, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 25079, common = true } }, -- Tattered Mittens (H). No step: XP unknown; tier proposed
        -- Waist
        -- Pristine Sash; tier proposed
        { id = 253925, common = true, sets = { "restoration", "balance", "flag" }, tier = "must" },
        { id = 6468, common = true, sets = { "flag", "bear" }, tier = "want" }, -- Deviate Scale Belt; tier proposed
        { id = 10403, common = true, sets = { "bear" }, tier = "want" }, -- Blackened Defias Belt; tier proposed
        { id = 252433,
            slot = "WAIST", source = { type = "craft", profession = "Leatherworking" }, status = "reported",
            sets = { "restoration" }, tier = "optional" }, -- Wisdom's Leather Belt. No step; tier proposed
        -- Tuskwrap Belt. No step: 1.7% drop; tier proposed
        { id = 271210, common = true, sets = { "balance" }, tier = "optional" },
        { id = 252431,
            slot = "WAIST", source = { type = "craft", profession = "Leatherworking" }, status = "reported",
            sets = { "bear" }, tier = "optional" }, -- Totemic Leather Belt. No step; tier proposed
        { id = 16608, slot = "WAIST", source = { type = "quest", quest = 5061 }, status = "reported",
            tier = "optional", needs = ALLIANCE }, -- Aquarius Belt (A), in no set: a levelling piece; tier proposed
        { id = 16608, slot = "WAIST", source = { type = "quest", quest = 31 }, status = "reported",
            tier = "optional", needs = HORDE }, -- Aquarius Belt (H), in no set: a levelling piece; tier proposed
        -- Legs. Dark Ritual Leggings and Cultist's Armguards are one choice
        { id = 270031, common = true, sets = { "restoration", "balance", "flag" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (A); tier proposed
        { id = 270031, common = true, sets = { "restoration", "balance", "flag" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (H); tier proposed
        { id = 273289, common = true, sets = { "restoration", "bear" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Ogre Loincloth; tier proposed
        { id = 10400, common = true, sets = { "bear" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Blackened Defias Leggings; tier proposed
        -- Feet
        { id = 252444, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Wisdom's Leather Boots; tier proposed
        { id = 252443, common = true, sets = { "balance" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Stormrider's Leather Boots; tier proposed
        { id = 19969, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        { id = 271214, common = true, sets = { "restoration" }, tier = "want",
            enchant = { id = 1328948, common = true } }, -- Rotmender's Treads; tier proposed
        { id = 252442, common = true, sets = { "bear" }, tier = "want",
            enchant = { id = 1328948, common = true } }, -- Totemic Leather Boots; tier proposed
        -- Disjointed Shoes (A). No step: optional. WANTED: Incinerator Gar'im (95999, level 28,
        -- elite, Alliance), 2,550 XP, shown on the Gear tab; tier proposed
        { id = 277226, slot = "FEET", source = { type = "quest", quest = 95999 }, status = "reported",
            needs = ALLIANCE,
            sets = { "bear" }, tier = "optional", enchant = { id = 1328948, common = true } },
        -- Finger (worn twice)
        -- Lorekeeper's Ring (A); tier proposed
        { id = 20431, common = true, sets = { "restoration", "balance" }, tier = "must" },
        -- Advisor's Ring (H); tier proposed
        { id = 20426, common = true, sets = { "restoration", "balance" }, tier = "must" },
        { id = 2933, common = true, sets = { "restoration", "balance", "flag", "bear" },
            tier = "must" }, -- Seal of Wrynn (A); tier proposed
        { id = 282283, common = true, sets = { "restoration", "flag", "bear", "balance" },
            tier = "must" }, -- Malignant Root (A); tier proposed
        { id = 6414, common = true, sets = { "flag", "bear" }, tier = "must" }, -- Seal of Sylvanas (H); tier proposed
        { id = 284715, common = true, sets = { "flag", "bear" }, tier = "must" }, -- First Mate Band; tier proposed
        { id = 6332, common = true, sets = { "restoration" }, tier = "want" }, -- Black Pearl Ring; tier proposed
        -- Minor Channeling Ring (A); tier proposed
        { id = 1449, common = true, sets = { "balance", "restoration" }, tier = "want" },
        { id = 20439, common = true, sets = { "bear" }, tier = "want" }, -- Protector's Band (A); tier proposed
        { id = 20429, common = true, sets = { "bear" }, tier = "want" }, -- Legionnaire's Band (H); tier proposed
        -- ID: warlock-19
        -- Band of the Fist (H). No step: no minimum level, no XP; tier proposed
        { id = 17694, slot = "FINGER", source = { type = "quest", quest = 6565 }, status = "reported",
            sets = { "bear" }, tier = "optional", needs = HORDE },
        -- Trinket (worn twice)
        { id = 274445, common = true, sets = { "restoration", "balance", "bear", "flag" },
            tier = "must" }, -- Greater Insignia of the Alliance; tier proposed
        { id = 274444, common = true, sets = { "restoration", "balance", "bear", "flag" },
            tier = "must" }, -- Greater Insignia of the Horde; tier proposed
        { id = 4381, common = true, sets = { "restoration", "balance", "bear", "flag" },
            tier = "want" }, -- Minor Recombobulator; tier proposed
        { id = 273298, common = true, sets = { "restoration", "balance", "bear", "flag" },
            tier = "optional" }, -- Lookie's Spyglass; tier proposed
        -- Relic
        -- Idol of Shifting Tides (A); tier proposed
        { id = 263411, slot = "RELIC", source = { type = "quest", quest = 5061 }, status = "confirmed",
            sets = { "restoration", "balance", "bear", "flag" }, tier = "must", needs = ALLIANCE },
        -- Idol of Shifting Tides (H); tier proposed
        { id = 263411, slot = "RELIC", source = { type = "quest", quest = 31 }, status = "confirmed",
            sets = { "restoration", "balance", "bear", "flag" }, tier = "must", needs = HORDE },
        -- Main hand and two-hand
        { id = 2042, common = true, sets = { "restoration" }, tier = "must",
            enchant = { id = 1248636, common = true } }, -- Staff of Westfall (A); tier proposed
        { id = 6631, common = true, sets = { "restoration" }, tier = "must", needs = HORDE,
            enchant = { id = 1248636, common = true } }, -- Living Root (H); tier proposed
        { id = 5201, common = true, sets = { "balance" }, tier = "must",
            enchant = { id = 1219580, common = true } }, -- Emberstone Staff; tier proposed
        { id = 6505, common = true, sets = { "balance" }, tier = "want", needs = HORDE,
            enchant = { id = 1219580, common = true } }, -- Crescent Staff (H); tier proposed
        { id = 271216, common = true, sets = { "balance" }, tier = "want",
            enchant = { id = 22749, common = true } }, -- Scepter of the Abandoned; tier proposed
        { id = 7230,
            slot = "MAINHAND", source = { type = "dungeon", dungeon = "DM" }, status = "reported",
            sets = { "bear" }, tier = "must" }, -- Smite's Mighty Hammer, two-hand; tier proposed
        -- Glacial Stone, two-hand (A). No steps: its eleven quests need level 18 and give 17,385
        -- XP, shown on the Gear tab. Optional since 28 December 2026
        { id = 5815, common = true, sets = { "bear" }, tier = "optional" },
        { id = 271204, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 22750, common = true } }, -- Meathook Slicer; tier proposed
        { id = 272996, common = true, sets = { "restoration", "flag" }, tier = "want", needs = HORDE,
            enchant = { id = 22750, common = true } }, -- Trogg Scepter (H); tier proposed
        -- It drops inside Orgrimmar: listed for the Alliance as in the paladin pack, in no set
        { id = 272996, common = true, tier = "optional", needs = ALLIANCE,
            enchant = { id = 22750, common = true } }, -- Trogg Scepter (A); tier proposed
        -- Kris of Orgrimmar (H). No step: optional, and which quest of Hidden Enemies gives it is
        -- not known. The chain gives 5,270 XP, shown on the Gear tab; tier proposed
        { id = 15443, slot = "MAINHAND", status = "reported",
            source = { type = "quest", quest = 5730, chain = { 5726, 5727, 5728, 5729 } },
            sets = { "restoration", "flag" }, tier = "optional", needs = HORDE,
            enchant = { id = 22750, common = true } },
        { id = 284386, common = true, sets = { "bear" }, tier = "optional",
            enchant = { id = 13898, common = true } }, -- Whipfang's Skinsearer. No step: kill XP risk; tier proposed
        -- Off hand, with a one-hander only
        { id = 273137,
            slot = "OFFHAND", source = { type = "dungeon", dungeon = "WC" }, status = "reported",
            sets = { "restoration", "balance" }, tier = "want",
            enchant = { id = 1219577, common = true } }, -- Skum's Bucket; tier proposed
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [6981] = "common", [3370] = "common", [3369] = "common",
        [1200] = "common", [1198] = "common", [6561] = "common", [1014] = "common", [1098] = "common",
        [95161] = "common", [92415] = "common",
        [65] = "common", [132] = "common", [135] = "common", [141] = "common", [142] = "common",
        [155] = "common", [166] = "common",
        [373] = "common", [389] = "common", [391] = "common", [392] = "common", [393] = "common",
        [350] = "common", [2745] = "common", [2746] = "common", [434] = "common", [394] = "common",
        [395] = "common", [396] = "common",
        [886] = "common", [870] = "common", [877] = "common", [880] = "common", [1489] = "common",
        [1490] = "common", [914] = "common",
        [256] = "common", [1046] = "common", [6565] = "common", [92401] = "common", [1013] = "common",
        [78150] = "common", [8221] = "common", [8225] = "common",
        -- Hidden Enemies (Kris of Orgrimmar), WANTED: Incinerator Gar'im (Disjointed Shoes) and
        -- the ten quests before 1046 (Glacial Stone): common rows, no steps, for the cost on
        -- the Gear tab
        [5726] = "common", [5727] = "common", [5728] = "common", [5729] = "common", [5730] = "common",
        [95999] = "common",
        [991] = "common", [1023] = "common", [1024] = "common", [1026] = "common", [1027] = "common",
        [1028] = "common", [1055] = "common", [1029] = "common", [1030] = "common", [1045] = "common",

        -- Bear Form (section 2.3). XP: missing-data-batch1.md, section 1.4 ([OOG], game data
        -- 1.60.1), REPORTED. Body and Heart: 850 there, 840 in the druid file: CONFLICTING.
        -- Heeding the Call before it (5923 to 5928) gives 85 and has no step. Quest level: the
        -- file calls them level 10 quests
        -- Moonglade (Night Elf)
        [5921] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Great Bear Spirit (Night Elf)
        [5929] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Back to Darnassus (Night Elf)
        [5931] = { level = 10, minLevel = 10, xp = { value = 85, status = "reported" } },
        -- Body and Heart (Night Elf)
        [6001] = { level = 10, minLevel = 10, xp = { value = 850, low = 840, status = "conflicting" } },
        -- Moonglade (Tauren)
        [5922] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Great Bear Spirit (Tauren)
        [5930] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Back to Thunder Bluff (Tauren)
        [5932] = { level = 10, minLevel = 10, xp = { value = 85, status = "reported" } },
        -- Body and Heart (Tauren)
        [6002] = { level = 10, minLevel = 10, xp = { value = 850, low = 840, status = "conflicting" } },
        -- Skyborne of both factions (the same file, section 5)
        -- The Great Ursera Spirit (Skyborne)
        [94006] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Strength and Mercy (Skyborne)
        [94638] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Moonglade (Skyborne, Horde)
        [94913] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Moonglade (Skyborne, Alliance)
        [94914] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Aquatic Form (section 2.3): XP from the same file. A Skyborne does his faction's chain
        -- A Lesson to Learn (Alliance)
        [26] = { level = 16, minLevel = 16, xp = { value = 120, status = "reported" } },
        -- Trial of the Lake (Alliance)
        [29] = { level = 16, minLevel = 16, xp = { value = 875, status = "reported" } },
        -- Trial of the Sea Lion (Alliance)
        [272] = { level = 16, minLevel = 16, xp = { value = 875, status = "reported" } },
        -- Aquatic Form (Alliance)
        [5061] = { level = 16, minLevel = 16, xp = { value = 1150, status = "reported" } },
        -- A Lesson to Learn (Horde)
        [27] = { level = 16, minLevel = 16, xp = { value = 120, status = "reported" } },
        -- Trial of the Lake (Horde)
        [28] = { level = 16, minLevel = 16, xp = { value = 875, status = "reported" } },
        -- Trial of the Sea Lion (Horde)
        [30] = { level = 16, minLevel = 16, xp = { value = 875, status = "reported" } },
        -- Aquatic Form (Horde)
        [31] = { level = 16, minLevel = 16, xp = { value = 1150, status = "reported" } },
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

        -- Bear Form, by race. Heeding the Call (5923 to 5925, 5926 to 5928) leads to it. The race
        -- words are what UnitRace should give (UNVERIFIED ID02)
        { id = "nightelf-5921", type = "quest", quest = 5921, phase = 10,
            needs = { race = "NightElf" },
            note = "Moonglade: it gives Teleport: Moonglade during this chain.",
            location = {
                { point = "giver", zone = "Darnassus", x = 35.2, y = 8.3, status = "reported",
                    place = "Cenarion Enclave", npc = "Mathrengyl Bearwalker" },
            } },
        { id = "nightelf-5929", type = "quest", quest = 5929, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-5921" },
            note = "Great Bear Spirit" },
        { id = "nightelf-5931", type = "quest", quest = 5931, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-5929" },
            note = "Back to Darnassus" },
        { id = "nightelf-6001", type = "quest", quest = 6001, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-5931" },
            note = "Body and Heart: use the Cenarion Moondust in the moonkin cave east of "
                .. "Auberdine in Darkshore (42, 45). It gives Bear Form.",
            location = {
                { point = "giver", zone = "Darnassus", x = 35.2, y = 8.3, status = "reported",
                    place = "Cenarion Enclave", npc = "Mathrengyl Bearwalker" },
            } },
        { id = "tauren-5922", type = "quest", quest = 5922, phase = 10,
            needs = { race = "Tauren" },
            note = "Moonglade: it gives Teleport: Moonglade during this chain.",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 76.4, y = 27.6, status = "reported",
                    place = "Elder Rise", npc = "Turak Runetotem" },
            } },
        { id = "tauren-5930", type = "quest", quest = 5930, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-5922" },
            note = "Great Bear Spirit" },
        { id = "tauren-5932", type = "quest", quest = 5932, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-5930" },
            note = "Back to Thunder Bluff" },
        { id = "tauren-6002", type = "quest", quest = 6002, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-5932" },
            note = "Body and Heart: use the Cenarion Moondust in the cave west of Camp Taurajo in "
                .. "the Barrens (42, 60). It gives Bear Form.",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 76.4, y = 27.6, status = "reported",
                    place = "Elder Rise", npc = "Turak Runetotem" },
            } },
        -- Skyborne of both factions (missing-data-batch1.md, section 5). Their race word is not
        -- known, so the steps are for every race but the two above. How the Moonglade quest
        -- and the two Bear Form quests follow each other is not stated: no order between them
        { id = "skyborne-94006", type = "quest", quest = 94006, phase = 10,
            needs = { notRace = { "NightElf", "Tauren" } },
            note = "The Great Ursera Spirit",
            location = {
                { point = "giver", zone = "Zephras Isle", x = 64.0, y = 75.1, status = "reported",
                    npc = "Lotheluum Starbreeze" },
            } },
        { id = "skyborne-94638", type = "quest", quest = 94638, phase = 10,
            needs = { notRace = { "NightElf", "Tauren" } },
            after = { "skyborne-94006" },
            note = "Strength and Mercy" },
        { id = "skyborne-94914", type = "quest", quest = 94914, phase = 10,
            needs = { faction = "Alliance", notRace = { "NightElf", "Tauren" } },
            note = "Moonglade",
            location = {
                { point = "giver", zone = "Stormwind City", x = 35.8, y = 67.4, status = "reported",
                    npc = "Sheldras Moontree" },
                { point = "turnin", zone = "Moonglade", x = 56.2, y = 30.6, status = "reported",
                    npc = "Dendrite Starblaze" },
            } },
        { id = "skyborne-94913", type = "quest", quest = 94913, phase = 10,
            needs = { faction = "Horde", notRace = { "NightElf", "Tauren" } },
            note = "Moonglade",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 76.4, y = 27.6, status = "reported",
                    place = "Elder Rise", npc = "Turak Runetotem" },
                { point = "turnin", zone = "Moonglade", x = 56.2, y = 30.6, status = "reported",
                    npc = "Dendrite Starblaze" },
            } },

        -- Professions (section 8): the bind on pickup leather and cloth first, then Engineering in
        -- the place of Leatherworking. A proposal: whether the pieces stay wearable is REPORTED.
        -- level proposed:
        { id = "prof-learn-leatherworking", type = "train", phase = 10, doneWhen = { learned = { "Leatherworking" } },
            note = "Learn Leatherworking. It is for the leather pieces and is dropped later. No "
                .. "slot is left for Skinning: the leather comes from another character or the "
                .. "auction house." },
        -- level proposed:
        { id = "prof-learn-tailoring", type = "train", phase = 10, doneWhen = { learned = { "Tailoring" } },
            note = "Learn Tailoring: the Pristine gloves and sash are bind on pickup." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-leatherworking-85", type = "note", phase = 10,
            doneWhen = { profession = "Leatherworking", rank = 85 },
            after = { "prof-learn-leatherworking" },
            note = "Leatherworking to 85: the gloves need 75, the chest 75 or 80 (sources "
                .. "disagree), the boots 85. A vendor sells the boots' patterns; where the others "
                .. "come from is not known." },
        -- level proposed:
        { id = "prof-tailoring-85", type = "note", phase = 10, doneWhen = { profession = "Tailoring", rank = 85 },
            after = { "prof-learn-tailoring" },
            note = "Tailoring to 85: the gloves need 75, the sash 85. A vendor sells both "
                .. "patterns; which one is not known." },
        { id = "craft-wisdoms-armor", type = "craft", item = 252493, phase = 15,
            needs = { set = "restoration" },
            after = { "prof-leatherworking-85" },
            note = "Wisdom's Leather Armor: Leatherworking 75 or 80. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-armor", type = "craft", item = 252492, phase = 15,
            needs = { set = "balance" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Armor: Leatherworking 75 or 80. Bind on pickup, so make "
                .. "it yourself. The materials are not known." },
        { id = "craft-totemic-armor", type = "craft", item = 252435, phase = 15,
            needs = { set = "bear" },
            after = { "prof-leatherworking-85" },
            note = "Totemic Leather Armor: Leatherworking 75 or 80. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-totemic-gloves", type = "craft", item = 252497, phase = 15,
            needs = { set = "bear" },
            after = { "prof-leatherworking-85" },
            note = "Totemic Leather Gloves: Leatherworking 75. Bind on pickup, so make it "
                .. "yourself. Materials: 12 Light Leather, 3 Cured Light Hide, 2 Pristine Leather, "
                .. "1 Fine Thread, 1 Sulfuric Acid." },
        { id = "craft-wisdoms-boots", type = "craft", item = 252444, phase = 17,
            needs = { set = "restoration" },
            after = { "prof-leatherworking-85" },
            note = "Wisdom's Leather Boots: Leatherworking 85. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-stormriders-boots", type = "craft", item = 252443, phase = 17,
            needs = { set = "balance" },
            after = { "prof-leatherworking-85" },
            note = "Stormrider's Leather Boots: Leatherworking 85. Bind on pickup, so make it "
                .. "yourself. The materials are not known." },
        { id = "craft-totemic-boots", type = "craft", item = 252442, phase = 17,
            needs = { set = "bear" },
            after = { "prof-leatherworking-85" },
            note = "Totemic Leather Boots: Leatherworking 85. Bind on pickup, so make it yourself. "
                .. "Materials: 14 Light Leather, 4 Cured Light Hide, 3 Pristine Leather, 1 Fine "
                .. "Thread, 2 Sulfuric Acid." },
        { id = "craft-pristine-gloves", type = "craft", item = 253913, phase = 15,
            needs = { set = "restoration" },
            after = { "prof-tailoring-85" },
            note = "Pristine Gloves: Tailoring 75. Bind on pickup, so make them yourself. "
                .. "Materials: 6 Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Pristine "
                .. "Leather." },
        { id = "craft-pristine-gloves-balance", type = "craft", item = 253913, phase = 15,
            needs = { set = "balance" },
            after = { "prof-tailoring-85" },
            note = "Pristine Gloves: Tailoring 75. Bind on pickup, so make them yourself. "
                .. "Materials: 6 Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Pristine "
                .. "Leather." },
        { id = "craft-pristine-sash", type = "craft", item = 253925, phase = 17,
            after = { "prof-tailoring-85" },
            note = "Pristine Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 2 Cerulean Dye, 3 Pristine Leather." },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 17, manual = true,
            after = { "craft-wisdoms-armor", "craft-stormriders-armor", "craft-totemic-armor",
                "craft-totemic-gloves", "craft-wisdoms-boots", "craft-stormriders-boots",
                "craft-totemic-boots" },
            note = "Read the tooltips of the crafted leather pieces. If one has a line 'Requires "
                .. "Leatherworking', keep Leatherworking and skip the next step." },
        -- level proposed:
        { id = "prof-drop-leatherworking", type = "note", phase = 17, doneWhen = { dropped = "Leatherworking" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Leatherworking until test 287 (briefs, RUN-test-list) "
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
        -- Horde: Crescent Staff, for Balance (section 5)
        { id = "barrens-886", type = "quest", quest = 886, phase = 10,
            needs = { faction = "Horde", carry = true, set = "balance" },
            note = "The Barrens Oases" },
        { id = "barrens-870", type = "quest", quest = 870, phase = 10,
            needs = { faction = "Horde", carry = true, set = "balance" },
            after = { "barrens-886" },
            note = "Leaders of the Fang, quest 2 of 7" },
        { id = "barrens-877", type = "quest", quest = 877, phase = 10,
            needs = { faction = "Horde", carry = true, set = "balance" },
            after = { "barrens-870" },
            note = "Leaders of the Fang, quest 3 of 7" },
        { id = "barrens-880", type = "quest", quest = 880, phase = 10,
            needs = { faction = "Horde", carry = true, set = "balance" },
            after = { "barrens-877" },
            note = "Leaders of the Fang, quest 4 of 7" },
        { id = "barrens-1489", type = "quest", quest = 1489, phase = 12,
            needs = { faction = "Horde", carry = true, set = "balance" },
            after = { "barrens-880" },
            note = "Hamuul Runetotem" },
        { id = "barrens-1490", type = "quest", quest = 1490, phase = 12,
            needs = { faction = "Horde", carry = true, set = "balance" },
            after = { "barrens-1489" },
            note = "Nara Wildmane",
            location = {
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        { id = "barrens-914", type = "quest", quest = 914, phase = 15,
            needs = { faction = "Horde", carry = true, set = "balance" },
            after = { "barrens-1490" },
            note = "Leaders of the Fang",
            location = {
                { point = "giver", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        -- Both: Talbar Mantle, for the healer and Balance (section 5)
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
        -- Both: Aquatic Form and the relic. A Skyborne does his faction's chain (missing-data-
        -- batch1.md, section 5)
        { id = "aquatic-26", type = "quest", quest = 26, phase = 16,
            needs = { faction = "Alliance" },
            note = "A Lesson to Learn: a druid trainer in the capital starts it." },
        { id = "aquatic-29", type = "quest", quest = 29, phase = 16,
            needs = { faction = "Alliance" },
            after = { "aquatic-26" },
            note = "Trial of the Lake: the Shrine Bauble is at the bottom of the lake in "
                .. "Moonglade." },
        { id = "aquatic-272", type = "quest", quest = 272, phase = 16,
            needs = { faction = "Alliance" },
            after = { "aquatic-29" },
            note = "Trial of the Sea Lion: the pendant halves are in northern Darkshore (49, 11) "
                .. "and off western Westfall (18, 33)." },
        { id = "aquatic-5061", type = "quest", quest = 5061, phase = 16,
            needs = { faction = "Alliance" },
            after = { "aquatic-272" },
            note = "Aquatic Form: it gives Aquatic Form and the Idol of Shifting Tides.",
            location = {
                { point = "turnin", zone = "Darnassus", x = 35.2, y = 8.3, status = "reported",
                    place = "Cenarion Enclave", npc = "Mathrengyl Bearwalker" },
            } },
        { id = "aquatic-27", type = "quest", quest = 27, phase = 16,
            needs = { faction = "Horde" },
            note = "A Lesson to Learn: a druid trainer in the capital starts it." },
        { id = "aquatic-28", type = "quest", quest = 28, phase = 16,
            needs = { faction = "Horde" },
            after = { "aquatic-27" },
            note = "Trial of the Lake: the Shrine Bauble is at the bottom of the lake in "
                .. "Moonglade." },
        { id = "aquatic-30", type = "quest", quest = 30, phase = 16,
            needs = { faction = "Horde" },
            after = { "aquatic-28" },
            note = "Trial of the Sea Lion: the pendant halves are in the Sludge Fen in the Barrens "
                .. "(57, 8) and off western Silverpine Forest (30, 29)." },
        { id = "aquatic-31", type = "quest", quest = 31, phase = 16,
            needs = { faction = "Horde" },
            after = { "aquatic-30" },
            note = "Aquatic Form: it gives Aquatic Form and the Idol of Shifting Tides.",
            location = {
                { point = "turnin", zone = "Thunder Bluff", x = 76.4, y = 27.6, status = "reported",
                    place = "Elder Rise", npc = "Turak Runetotem" },
            } },
        -- Alliance: Minor Channeling Ring (1,750 XP, REPORTED)
        { id = "modan-256", type = "quest", quest = 256, phase = 17,
            needs = { faction = "Alliance", set = "balance" },
            note = "WANTED: Chok'sul (elite)",
            location = {
                { point = "giver", zone = "Loch Modan", status = "reported",
                    place = "Thelsamar", npc = "Wanted poster" },
                { point = "objective", zone = "Loch Modan", x = 79, y = 15, status = "baseline",
                    npc = "Chok'sul" },
                { point = "turnin", zone = "Loch Modan", status = "reported",
                    place = "Thelsamar", npc = "Magistrate Bluntnose" },
            } },
        { id = "modan-256-restoration", type = "quest", quest = 256, phase = 17,
            needs = { faction = "Alliance", set = "restoration" },
            note = "WANTED: Chok'sul (elite)",
            location = {
                { point = "giver", zone = "Loch Modan", status = "reported",
                    place = "Thelsamar", npc = "Wanted poster" },
                { point = "objective", zone = "Loch Modan", x = 79, y = 15, status = "baseline",
                    npc = "Chok'sul" },
                { point = "turnin", zone = "Loch Modan", status = "reported",
                    place = "Thelsamar", npc = "Magistrate Bluntnose" },
            } },

        -- Gear below 18, by required level (section 4)
        { id = "dungeon-trogg-scepter", type = "dungeon", item = 272996, phase = 13, dungeon = "RFC",
            needs = { faction = "Horde", carry = true } },
        { id = "dungeon-blackened-defias-leggings", type = "dungeon", item = 10400, phase = 14, dungeon = "DM",
            needs = { carry = true, set = "bear" } },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true } },
        { id = "dungeon-feyscale-cloak", type = "dungeon", item = 6632, phase = 16, dungeon = "WC",
            needs = { carry = true, set = "balance" },
            note = "Feyscale Cloak drops from the Deviate Faerie Dragon, which is rare: expect "
                .. "several runs." },
        { id = "dungeon-sorcerer-collar", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true, set = "balance" } },
        { id = "dungeon-sorcerer-collar-restoration", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true, set = "restoration" } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "buy-mindthrust-bracers", type = "buy", item = 1974, phase = 17,
            needs = { gold = "some", set = "restoration" } },
        { id = "buy-mindthrust-bracers-balance", type = "buy", item = 1974, phase = 17,
            needs = { gold = "some", set = "balance" } },
        { id = "dungeon-blackened-defias-belt", type = "dungeon", item = 10403, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "bear" } },
        { id = "dungeon-ogre-loincloth", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "restoration" } },
        { id = "dungeon-ogre-loincloth-bear", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "bear" } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-emberstone-staff", type = "dungeon", item = 5201, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "balance" } },
        { id = "dungeon-scepter-of-the-abandoned", type = "dungeon", item = 271216, phase = 17,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "balance" } },
        { id = "dungeon-skums-bucket", type = "dungeon", item = 273137, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "restoration" } },
        { id = "dungeon-skums-bucket-balance", type = "dungeon", item = 273137, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "balance" } },
        -- level proposed:
        { id = "note-horde-arrive-at-18", type = "note", phase = 17, needs = { faction = "Horde", carry = true },
            doneWhen = { level = 18 },
            note = "Arrive at level 18 with as little XP in the bar as you can: Arugal Must Die (8,850) and "
                .. "Blackfathom Villainy (7,850) are planned at 16,700 XP, which leaves 2,700 of level 18 for the "
                .. "arrival." },

        -- Level 18
        { id = "dungeon-living-root", type = "dungeon", item = 6631, phase = 18, dungeon = "WC",
            needs = { faction = "Horde", carry = true, set = "restoration" } },
        { id = "dungeon-smites-mighty-hammer", type = "dungeon", item = 7230, phase = 18, dungeon = "DM",
            needs = { carry = true, set = "bear" },
            note = "Smite's Mighty Hammer, from Mr. Smite. A druid learns maces in Ironforge or "
                .. "Thunder Bluff." },
        { id = "dungeon-serpent-gloves", type = "dungeon", item = 5970, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "balance" } },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 18,
            needs = { set = "flag" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so from another character, or "
                .. "the auction house." },
        { id = "buy-wranglers-wristbands", type = "buy", item = 15331, phase = 18,
            needs = { gold = "some" },
            note = "Wrangler's Wristbands have a random suffix: of Stamina for flag carrying." },
        { id = "buy-scouting-gloves", type = "buy", item = 6586, phase = 18,
            needs = { gold = "some" } },
        { id = "buy-deviate-scale-belt", type = "buy", item = 6468, phase = 18,
            needs = { gold = "some" } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            needs = { set = "balance" },
            after = { "prof-engineering-150" } },
        -- level proposed:
        { id = "craft-shadow-goggles-restoration", type = "craft", item = 4373, phase = 18,
            needs = { set = "restoration" },
            after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
        { id = "rep-sentinels-medallion", type = "item", item = 20444, phase = 18,
            needs = { faction = "Alliance", set = "bear" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 18,
            needs = { faction = "Horde", set = "bear" },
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
        { id = "rep-caretakers-cape-balance", type = "item", item = 20428, phase = 18,
            needs = { faction = "Alliance", set = "balance" },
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
        { id = "rep-battle-healers-cloak-balance", type = "item", item = 20427, phase = 18,
            needs = { faction = "Horde", set = "balance" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-lorekeepers-ring", type = "item", item = 20431, phase = 18,
            needs = { faction = "Alliance", set = "restoration" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-lorekeepers-ring-balance", type = "item", item = 20431, phase = 18,
            needs = { faction = "Alliance", set = "balance" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18,
            needs = { faction = "Horde", set = "restoration" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-advisors-ring-balance", type = "item", item = 20426, phase = 18,
            needs = { faction = "Horde", set = "balance" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-protectors-band", type = "item", item = 20439, phase = 18,
            needs = { faction = "Alliance", set = "bear" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18,
            needs = { faction = "Horde", set = "bear" },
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
        { id = "note-tanned-shoulderpads", type = "note", phase = 18, manual = true,
            needs = { faction = "Horde", carry = true, set = "bear" },
            note = "Tanned Shoulderpads are optional and have no steps. Their quest, An Unholy Alliance, is "
                .. "planned at 2,000 XP (reported). With Arugal Must Die and Blackfathom Villainy that is "
                .. "18,700 of the 19,400 XP of level 18, so only 700 would be left for the arrival." },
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
        { id = "buy-black-pearl-ring", type = "buy", item = 6332, phase = 19, atTarget = true,
            needs = { gold = "some", set = "restoration" } },
        { id = "buy-reinforced-woolen-shoulders", type = "buy", item = 4315, phase = 19, atTarget = true,
            needs = { gold = "some", set = "balance" } },
        { id = "buy-reinforced-woolen-shoulders-restoration", type = "buy", item = 4315, phase = 19, atTarget = true,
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
            { item = 929, common = true },
            { item = 3385, common = true },
            { item = 250933, common = true },
            { item = 2459, common = true },
            { item = 3389, common = true },
            { item = 2454, common = true },
            { item = 3390, common = true },
            { item = 21151, common = true },
            { item = 20744, common = true },
            { item = 3241, common = true },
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
-- Known, so not here: Wrath, Healing Touch. Bear Form, Aquatic Form and Cure Poison come from
-- class quests. From level 10 Teleport: Moonglade leads to Loganaar (Nighthaven 52.5, 40.6).
local TRAINING = {
    { level = 1, spells = { "Mark of the Wild" } },
    { level = 4, spells = { "Moonfire", "Rejuvenation" } },
    { level = 6, spells = { "Thorns" }, ranks = { "Wrath rank 2" } },
    { level = 8, spells = { "Entangling Roots" }, ranks = { "Healing Touch rank 2" } },
    { level = 10, spells = { "Demoralizing Roar", "Nature's Grasp" },
        ranks = { "Mark of the Wild rank 2", "Moonfire rank 2", "Rejuvenation rank 2" } },
    { level = 12, spells = { "Enrage", "Regrowth", "Revive" } },
    { level = 14, spells = { "Bash" }, ranks = { "Healing Touch rank 3", "Thorns rank 2", "Wrath rank 3" } },
    { level = 16, spells = { "Swipe" }, ranks = { "Moonfire rank 3", "Rejuvenation rank 3" } },
    { level = 18, spells = { "Faerie Fire", "Hibernate" },
        ranks = { "Entangling Roots rank 2", "Maul rank 2", "Nature's Grasp rank 2", "Regrowth rank 2" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Darnassus", x = 35.2, y = 8.3, status = "reported",
            place = "Cenarion Enclave", npc = "Mathrengyl Bearwalker" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Thunder Bluff", x = 76.4, y = 27.6, status = "reported",
            place = "Elder Rise", npc = "Turak Runetotem" },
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
