-- Paladin 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: paladin-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md,
-- part 3. XP that is not measured or confirmed is planned at the highest reported
-- value; a quest no file has a value for has xp unknown, and the ledger shows every
-- row after it as unknown until it is turned in.
--
-- Two roles, because Holy and Retribution play differently (Florin's rule of 28
-- December 2026: roles for healer or damage). Flag carrying is a set, in both.
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md,
--                     part 3, lists them
-- The research names no best picks, so no item has best: within a slot the must items
-- come first, and the first item is the pick. The damage set plans a two-hander; its
-- off hand (Redbeard Crest) goes with the one-hander, Shadowfang, only.
-- The Horde's paladins are Undead only, the Alliance's Human or Dwarf (section 1).

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "paladin-19",
    schema = 1,
    title = "Paladin 19 (Horde and Alliance)",
    class = "PALADIN",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be 12,
    -- the first crafted belt, and the first quests before Hammerbone would drop out.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "damage", title = "Max damage (Retribution)" },
        { id = "healer", title = "Healer (Holy)" },
        { id = "flag", title = "Flag carrying" },
    },
    roles = {
        { id = "damage", title = "Damage (Retribution)", sets = { "damage", "flag" } },
        { id = "healer", title = "Healer (Holy)", sets = { "healer", "flag" } },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "damage", "healer", "flag" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "healer" }, tier = "optional",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 20444, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Sentinel's Medallion (A); tier proposed
        { id = 20442, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Scout's Medallion (H); tier proposed
        { id = 279870, common = true, sets = { "healer", "flag" }, tier = "want",
            enchant = { id = 1249058, common = true } }, -- Tarnished Locket (A); tier proposed
        { id = 277203, common = true, sets = { "healer", "flag" }, tier = "want", needs = HORDE,
            enchant = { id = 1249058, common = true } }, -- Scholarly Pendant (H); tier proposed
        -- Scholarly Pendant (A): the file gives it a tier for the Horde only
        { id = 277203, common = true, sets = { "healer", "flag" }, needs = ALLIANCE,
            enchant = { id = 1249058, common = true } },
        { id = 277204, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249059, common = true } }, -- Erudite's Amulet; tier proposed
        -- Shoulder
        { id = 3480, common = true, sets = { "damage" }, tier = "must" }, -- Rough Bronze Shoulders; tier proposed
        { id = 10657, common = true, sets = { "healer" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 3370 } }, -- Talbar Mantle (A); tier proposed
        { id = 10657, common = true, sets = { "healer" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 3369 } }, -- Talbar Mantle (H); tier proposed
        { id = 6189, common = true, sets = { "flag" }, tier = "want" }, -- Durable Chain Shoulders (A); tier proposed
        -- Bronzed Shoulderguards (H): optional since 28 December 2026, no step (see the route)
        { id = 270024, common = true, sets = { "flag" }, tier = "optional" },
        -- Back
        { id = 5444, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Miner's Cape; tier proposed
        { id = 20428, common = true, sets = { "healer" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Caretaker's Cape (A); tier proposed
        { id = 20427, common = true, sets = { "healer" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Battle Healer's Cloak (H); tier proposed
        { id = 6629, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20014, common = true } }, -- Sporid Cape; tier proposed
        -- Chest. The two crafted shirts: Blacksmithing 80 or 85, CONFLICTING (X4)
        -- Veteran's Chain Shirt; tier proposed
        { id = 250488,
            slot = "CHEST", source = { type = "craft", profession = "Blacksmithing" }, status = "conflicting",
            sets = { "damage" }, tier = "must", enchant = { id = 20025, common = true } },
        { id = 6627, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 20025, common = true } }, -- Mutant Scale Breastplate; tier proposed
        -- Acolyte's Chain Shirt; tier proposed
        { id = 250491,
            slot = "CHEST", source = { type = "craft", profession = "Blacksmithing" }, status = "conflicting",
            sets = { "healer" }, tier = "must", enchant = { id = 20025, common = true } },
        { id = 10399, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20026, common = true } }, -- Blackened Defias Armor; tier proposed
        -- Wrist. +9 Stamina or Superior Strength (no ID) for Retribution: CONFLICTING
        -- Cultist's Armguards (A); tier proposed
        { id = 270032, common = true, sets = { "damage" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 20011, common = true, status = "conflicting" } },
        -- Cultist's Armguards (H); tier proposed
        { id = 270032, common = true, sets = { "damage" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 20011, common = true, status = "conflicting" } },
        { id = 273293, common = true, sets = { "damage", "flag" }, tier = "must",
            enchant = { id = 20011, common = true, status = "conflicting" } }, -- Bandsaw Wristbands; tier proposed
        { id = 1974, common = true, sets = { "healer" }, tier = "must",
            enchant = { id = 23802, common = true } }, -- Mindthrust Bracers; tier proposed
        -- Hands. Flag: a Heavy Armor Kit (item 4265) "if confirmed", else this enchant
        -- Veteran's Gloves; tier proposed
        { id = 250508,
            slot = "HANDS", source = { type = "craft", profession = "Blacksmithing" }, status = "reported",
            sets = { "damage" }, tier = "must", enchant = { id = 1248640, common = true } },
        { id = 12994, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 1248640, common = true } }, -- Thorbia's Gauntlets; tier proposed
        -- Acolyte's Gloves; tier proposed
        { id = 250511,
            slot = "HANDS", source = { type = "craft", profession = "Blacksmithing" }, status = "confirmed",
            sets = { "healer" }, tier = "must", enchant = { id = 25079, common = true } },
        { id = 6586, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 25080, common = true } }, -- Scouting Gloves of Stamina; tier proposed
        -- Waist
        { id = 250513,
            slot = "WAIST", source = { type = "craft", profession = "Blacksmithing" }, status = "confirmed",
            sets = { "damage" }, tier = "must" }, -- Veteran's Chain Belt; tier proposed
        { id = 6460, common = true, sets = { "damage" }, tier = "want" }, -- Cobrahn's Grasp; tier proposed
        { id = 250516,
            slot = "WAIST", source = { type = "craft", profession = "Blacksmithing" }, status = "confirmed",
            sets = { "healer" }, tier = "must" }, -- Acolyte's Chain Belt; tier proposed
        { id = 271201, common = true, sets = { "flag" }, tier = "must" }, -- Atrophic Girdle; tier proposed
        -- Legs
        { id = 6087, common = true, sets = { "damage", "flag" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Chausses of Westfall (A); tier proposed
        { id = 273289, common = true, sets = { "healer" }, tier = "must", needs = ALLIANCE,
            enchant = { id = 15389, common = true } }, -- Ogre Loincloth (A); tier proposed
        { id = 273289, common = true, sets = { "damage", "healer" }, tier = "must", needs = HORDE,
            enchant = { id = 15389, common = true } }, -- Ogre Loincloth (H); tier proposed
        { id = 270260, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Direhammer Leggings; tier proposed
        { id = 270031, common = true, sets = { "flag" }, tier = "optional",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (A); tier proposed
        { id = 270031, common = true, sets = { "flag" }, tier = "optional",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (H); tier proposed
        { id = 10410, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 15389, common = true } }, -- Leggings of the Fang; tier proposed
        -- Feet. The spell of the speed enchant is CONFLICTING (warrior file, X8)
        { id = 250503,
            slot = "FEET", source = { type = "craft", profession = "Blacksmithing" }, status = "confirmed",
            sets = { "damage" }, tier = "must",
            enchant = { id = 1328948, common = true, status = "conflicting" } }, -- Veteran's Boots; tier proposed
        { id = 271211,
            slot = "FEET", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" }, status = "confirmed",
            sets = { "damage" }, tier = "want",
            enchant = { id = 1328948, common = true, status = "conflicting" } }, -- Vilewalkers; tier proposed
        { id = 250506,
            slot = "FEET", source = { type = "craft", profession = "Blacksmithing" }, status = "confirmed",
            sets = { "healer" }, tier = "must",
            enchant = { id = 1328948, common = true, status = "conflicting" } }, -- Acolyte's Boots; tier proposed
        -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        { id = 19969, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 1328948, common = true, status = "conflicting" } },
        -- Finger (worn twice)
        -- Seal of Wrynn (A); tier proposed
        { id = 2933, common = true, sets = { "damage", "healer", "flag" }, tier = "must" },
        -- Malignant Root (A). Bind type CONFLICTING; tier proposed
        { id = 282283, common = true, sets = { "damage", "flag" }, tier = "must" },
        -- Seal of Sylvanas (H); tier proposed
        { id = 6414, common = true, sets = { "damage", "flag" }, tier = "must" },
        -- First Mate Band (H); tier proposed
        { id = 284715, common = true, sets = { "damage", "flag" }, tier = "must", needs = HORDE },
        -- First Mate Band (A); tier proposed
        { id = 284715, common = true, sets = { "damage", "flag" }, tier = "want", needs = ALLIANCE },
        { id = 20431, common = true, sets = { "healer" }, tier = "must" }, -- Lorekeeper's Ring (A); tier proposed
        { id = 20426, common = true, sets = { "healer" }, tier = "must" }, -- Advisor's Ring (H); tier proposed
        -- Black Pearl Ring (H); tier proposed
        { id = 6332, common = true, sets = { "healer" }, tier = "want", needs = HORDE },
        -- Black Pearl Ring (A): the file gives it a tier for the Horde only
        { id = 6332, common = true, sets = { "healer" }, needs = ALLIANCE },
        { id = 20439, common = true, sets = { "damage" }, tier = "optional" }, -- Protector's Band (A); tier proposed
        -- Legionnaire's Band (H); tier proposed
        { id = 20429, common = true, sets = { "damage" }, tier = "optional" },
        -- Trinket (worn twice)
        -- Greater Insignia of the Alliance; tier proposed
        { id = 274445, common = true, sets = { "damage", "healer", "flag" }, tier = "must" },
        -- Greater Insignia of the Horde; tier proposed
        { id = 274444, common = true, sets = { "damage", "healer", "flag" }, tier = "must" },
        -- Minor Recombobulator; tier proposed
        { id = 4381, common = true, sets = { "damage", "healer", "flag" }, tier = "want" },
        -- Lookie's Spyglass; tier proposed
        { id = 273298, common = true, sets = { "damage", "healer", "flag" }, tier = "optional" },
        -- Main hand and two-hand. Two-hand enchant CONFLICTING: Crusader, Fiery Weapon or one without an ID (X8)
        -- Glacial Stone (A), two-hand: optional since 28 December 2026, no steps (17,385 XP at 18)
        { id = 5815, common = true, sets = { "damage" }, tier = "optional",
            enchant = { id = 20034, common = true } },
        { id = 270018, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 20034, common = true } }, -- Hammerbone (H), two-hand; tier proposed
        { id = 3822, common = true, sets = { "damage" }, tier = "optional",
            enchant = { id = 20034, common = true } }, -- Runic Darkblade (H), two-hand; tier proposed
        { id = 272996, common = true, sets = { "healer" }, tier = "must", needs = HORDE,
            enchant = { id = 22750, common = true } }, -- Trogg Scepter (H); tier proposed
        -- Trogg Scepter (A): optional and in no set, so the Gear tab lists it but no set has it as
        -- its pick (Florin, 28 December 2026). It drops inside Orgrimmar. The Alliance healer's
        -- main hand needs research: briefs\P-missing.md, part 3.
        { id = 272996, common = true, tier = "optional", needs = ALLIANCE,
            enchant = { id = 22750, common = true } },
        -- Stout Battlehammer (A): the researcher's candidate for the Alliance healer main hand
        -- (missing-data-batch1.md, section 3; proposed there as want). Requires 17, bind on
        -- equip, world drop or auction house. Optional and in no set until Florin decides
        { id = 789, slot = "MAINHAND", source = { type = "world" }, status = "reported",
            tier = "optional", needs = ALLIANCE },
        -- Decapitating Sword of Stamina; tier proposed
        { id = 3740, slot = "MAINHAND", source = { type = "world" }, status = "reported",
            sets = { "flag" }, tier = "want", enchant = { id = 23800, common = true } },
        { id = 1482, common = true, sets = { "damage" }, tier = "optional" }, -- Shadowfang, one-hand; tier proposed
        -- Off hand
        { id = 7002, common = true, sets = { "healer", "flag" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 1219581, common = true } }, -- Arctic Buckler (A); tier proposed
        { id = 7002, common = true, sets = { "healer", "flag" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 1219581, common = true } }, -- Arctic Buckler (H); tier proposed
        { id = 12997, common = true, sets = { "damage" }, tier = "optional",
            enchant = { id = 1219581, common = true } }, -- Redbeard Crest, with a one-hander; tier proposed
        { id = 5443, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1219581, common = true } }, -- Gold-plated Buckler; tier proposed
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [166] = "common", [65] = "common", [132] = "common", [135] = "common", [141] = "common",
        [142] = "common", [155] = "common",
        [1200] = "common", [1198] = "common",
        [1046] = "common", [991] = "common", [1023] = "common", [1024] = "common", [1026] = "common",
        [1027] = "common", [1028] = "common", [1055] = "common", [1029] = "common", [1030] = "common",
        [1045] = "common",
        [256] = "common", [95161] = "common", [92415] = "common",
        [373] = "common", [389] = "common", [391] = "common", [392] = "common", [393] = "common",
        [350] = "common", [2745] = "common", [2746] = "common", [434] = "common", [394] = "common",
        [395] = "common", [396] = "common",
        [6981] = "common", [3370] = "common", [3369] = "common",
        [1014] = "common", [6561] = "common", [1098] = "common",
        [914] = "common", [886] = "common", [870] = "common", [877] = "common", [880] = "common",
        [1489] = "common", [1490] = "common",
        [550] = "common", [78150] = "common", [8221] = "common", [8225] = "common",

        -- The class quests (section 2.3). IDs and XP of the whole Redemption chains:
        -- missing-data-batch1.md, section 1.4 ([OOG], game data 1.60.1), REPORTED. Quest
        -- level: no file gives one; read as the minimum level, 12
        [90902] = { level = 2, xp = { value = 85, status = "reported" } }, -- Rediscovering the Light
        -- Redemption (Human), quest 1 of 9
        [1641] = { level = 12, minLevel = 12, xp = { value = 0, status = "reported" } },
        -- Redemption (Human), quest 2 of 9
        [1642] = { level = 12, minLevel = 12, xp = { value = 90, status = "reported" } },
        -- Redemption (Human), quest 3 of 9
        [1643] = { level = 12, minLevel = 12, xp = { value = 460, status = "reported" } },
        -- Redemption (Human), quest 4 of 9
        [1644] = { level = 12, minLevel = 12, xp = { value = 900, status = "reported" } },
        -- Redemption (Human), quest 5 of 9
        [1780] = { level = 12, minLevel = 12, xp = { value = 230, status = "reported" } },
        -- Redemption (Human), quest 6 of 9
        [1781] = { level = 12, minLevel = 12, xp = { value = 0, status = "reported" } },
        -- Redemption (Human), quest 7 of 9
        [1786] = { level = 12, minLevel = 12, xp = { value = 675, status = "reported" } },
        -- Redemption (Human), quest 8 of 9
        [1787] = { level = 12, minLevel = 12, xp = { value = 675, status = "reported" } },
        -- Redemption (Human), quest 9 of 9
        [1788] = { level = 12, minLevel = 12, xp = { value = 1150, status = "reported" } },
        -- Redemption (Dwarf), quest 1 of 9
        [1645] = { level = 12, minLevel = 12, xp = { value = 0, status = "reported" } },
        -- Redemption (Dwarf), quest 2 of 9
        [1646] = { level = 12, minLevel = 12, xp = { value = 90, status = "reported" } },
        -- Redemption (Dwarf), quest 3 of 9
        [1647] = { level = 12, minLevel = 12, xp = { value = 460, status = "reported" } },
        -- Redemption (Dwarf), quest 4 of 9
        [1648] = { level = 12, minLevel = 12, xp = { value = 900, status = "reported" } },
        -- Redemption (Dwarf), quest 5 of 9
        [1778] = { level = 12, minLevel = 12, xp = { value = 230, status = "reported" } },
        -- Redemption (Dwarf), quest 6 of 9
        [1779] = { level = 12, minLevel = 12, xp = { value = 0, status = "reported" } },
        -- Redemption (Dwarf), quest 7 of 9
        [1783] = { level = 12, minLevel = 12, xp = { value = 675, status = "reported" } },
        -- Redemption (Dwarf), quest 8 of 9
        [1784] = { level = 12, minLevel = 12, xp = { value = 675, status = "reported" } },
        -- Redemption (Dwarf), quest 9 of 9
        [1785] = { level = 12, minLevel = 12, xp = { value = 1150, status = "reported" } },
        -- Redemption (Undead), quest 1 of 7
        [94427] = { level = 12, minLevel = 12, xp = { value = 230, status = "reported" } },
        -- Redemption (Undead), quest 2 of 7
        [94434] = { level = 12, minLevel = 12, xp = { value = 900, status = "reported" } },
        -- Redemption (Undead), quest 3 of 7
        [94435] = { level = 12, minLevel = 12, xp = { value = 230, status = "reported" } },
        -- Redemption (Undead), quest 4 of 7
        [94436] = { level = 12, minLevel = 12, xp = { value = 90, status = "reported" } },
        -- Redemption (Undead), quest 5 of 7
        [94438] = { level = 12, minLevel = 12, xp = { value = 900, status = "reported" } },
        -- Redemption (Undead), quest 6 of 7
        [94440] = { level = 12, minLevel = 12, xp = { value = 675, status = "reported" } },
        -- Redemption (Undead), quest 7 of 7
        [94441] = { level = 12, minLevel = 12, xp = { value = 230, status = "reported" } },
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
    -- A step can ask for one set only: gear for the healer and flag sets asks for flag, which
    -- both roles bring. Quest names in notes show until the game gives the title.
    steps = {
        -- Training (section 2.1) is added below, once per faction.

        -- The class quests, by race (section 2.3). The race words are what UnitRace should give
        -- (UNVERIFIED ID02). Redemption: the whole chain of each race, in order
        -- (missing-data-batch1.md, section 1.4). The place of the last turn-in is the first
        -- quest's giver, as before.
        -- level proposed:
        { id = "undead-90902", type = "quest", quest = 90902, phase = 2,
            needs = { race = "Scourge" },
            note = "Rediscovering the Light (teaches Holy Light)",
            location = {
                { point = "giver", zone = "Tirisfal Glades", status = "reported",
                    place = "Deathknell" },
            } },
        { id = "human-1641", type = "quest", quest = 1641, phase = 12,
            needs = { race = "Human" },
            note = "The Tome of Divinity, first quest",
            location = {
                { point = "giver", zone = "Stormwind City", x = 50.5, y = 47.5, status = "reported",
                    place = "Cathedral of Light", npc = "Duthorian Rall" },
            } },
        { id = "human-1642", type = "quest", quest = 1642, phase = 12,
            needs = { race = "Human" },
            after = { "human-1641" },
            note = "Redemption chain, quest 2 of 9" },
        { id = "human-1643", type = "quest", quest = 1643, phase = 12,
            needs = { race = "Human" },
            after = { "human-1642" },
            note = "Redemption chain, quest 3 of 9" },
        { id = "human-1644", type = "quest", quest = 1644, phase = 12,
            needs = { race = "Human" },
            after = { "human-1643" },
            note = "Redemption chain, quest 4 of 9" },
        { id = "human-1780", type = "quest", quest = 1780, phase = 12,
            needs = { race = "Human" },
            after = { "human-1644" },
            note = "Redemption chain, quest 5 of 9" },
        { id = "human-1781", type = "quest", quest = 1781, phase = 12,
            needs = { race = "Human" },
            after = { "human-1780" },
            note = "Redemption chain, quest 6 of 9" },
        { id = "human-1786", type = "quest", quest = 1786, phase = 12,
            needs = { race = "Human" },
            after = { "human-1781" },
            note = "Redemption chain, quest 7 of 9" },
        { id = "human-1787", type = "quest", quest = 1787, phase = 12,
            needs = { race = "Human" },
            after = { "human-1786" },
            note = "Redemption chain, quest 8 of 9" },
        { id = "human-1788", type = "quest", quest = 1788, phase = 12,
            needs = { race = "Human" },
            after = { "human-1787" },
            note = "Redemption chain, quest 9 of 9 (teaches Redemption). Do not abandon any "
                .. "quest of this chain: it cannot be picked up again (reported).",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 50.5, y = 47.5, status = "reported",
                    place = "Cathedral of Light", npc = "Duthorian Rall" },
            } },
        { id = "dwarf-1645", type = "quest", quest = 1645, phase = 12,
            needs = { race = "Dwarf" },
            note = "The Tome of Divinity, first quest",
            location = {
                { point = "giver", zone = "Ironforge", x = 27.6, y = 12.2, status = "reported",
                    place = "Mystic Ward", npc = "Tiza Battleforge" },
            } },
        { id = "dwarf-1646", type = "quest", quest = 1646, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1645" },
            note = "Redemption chain, quest 2 of 9" },
        { id = "dwarf-1647", type = "quest", quest = 1647, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1646" },
            note = "Redemption chain, quest 3 of 9" },
        { id = "dwarf-1648", type = "quest", quest = 1648, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1647" },
            note = "Redemption chain, quest 4 of 9" },
        { id = "dwarf-1778", type = "quest", quest = 1778, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1648" },
            note = "Redemption chain, quest 5 of 9" },
        { id = "dwarf-1779", type = "quest", quest = 1779, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1778" },
            note = "Redemption chain, quest 6 of 9" },
        { id = "dwarf-1783", type = "quest", quest = 1783, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1779" },
            note = "Redemption chain, quest 7 of 9" },
        { id = "dwarf-1784", type = "quest", quest = 1784, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1783" },
            note = "Redemption chain, quest 8 of 9" },
        { id = "dwarf-1785", type = "quest", quest = 1785, phase = 12,
            needs = { race = "Dwarf" },
            after = { "dwarf-1784" },
            note = "Redemption chain, quest 9 of 9 (teaches Redemption). Do not abandon any "
                .. "quest of this chain: it cannot be picked up again (reported).",
            location = {
                { point = "turnin", zone = "Ironforge", x = 27.6, y = 12.2, status = "reported",
                    place = "Mystic Ward", npc = "Tiza Battleforge" },
            } },
        { id = "undead-94427", type = "quest", quest = 94427, phase = 12,
            needs = { race = "Scourge" },
            note = "A Lesson in Divinity, first quest",
            location = {
                { point = "giver", zone = "Tirisfal Glades", x = 22.1, y = 44.7, status = "reported",
                    place = "Bandarion Keep, upstairs", npc = "Danitha Morr" },
            } },
        { id = "undead-94434", type = "quest", quest = 94434, phase = 12,
            needs = { race = "Scourge" },
            after = { "undead-94427" },
            note = "Redemption chain, quest 2 of 7" },
        { id = "undead-94435", type = "quest", quest = 94435, phase = 12,
            needs = { race = "Scourge" },
            after = { "undead-94434" },
            note = "Redemption chain, quest 3 of 7" },
        { id = "undead-94436", type = "quest", quest = 94436, phase = 12,
            needs = { race = "Scourge" },
            after = { "undead-94435" },
            note = "Redemption chain, quest 4 of 7" },
        { id = "undead-94438", type = "quest", quest = 94438, phase = 12,
            needs = { race = "Scourge" },
            after = { "undead-94436" },
            note = "Redemption chain, quest 5 of 7" },
        { id = "undead-94440", type = "quest", quest = 94440, phase = 12,
            needs = { race = "Scourge" },
            after = { "undead-94438" },
            note = "Redemption chain, quest 6 of 7" },
        { id = "undead-94441", type = "quest", quest = 94441, phase = 12,
            needs = { race = "Scourge" },
            after = { "undead-94440" },
            note = "Redemption chain, quest 7 of 7 (teaches Redemption). Do not abandon any "
                .. "quest of this chain: it cannot be picked up again (reported).",
            location = {
                { point = "turnin", zone = "Tirisfal Glades", x = 22.1, y = 44.7, status = "reported",
                    place = "Bandarion Keep, upstairs", npc = "Danitha Morr" },
            } },

        -- Professions (section 8): Blacksmithing first, for the bind on pickup pieces, then
        -- Engineering in its place. Fishing for the contest's hat and boots. The plan is a proposal
        -- (kept by Florin, 28 December 2026): whether the pieces stay wearable is not known.
        -- level proposed:
        { id = "prof-learn-blacksmithing-mining", type = "train", phase = 10,
            doneWhen = { learned = { "Blacksmithing", "Mining" } },
            note = "Learn Blacksmithing and Mining. Blacksmithing is for the crafted mail and is "
                .. "dropped later; Mining feeds it and Engineering." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-blacksmithing-85", type = "note", phase = 12,
            doneWhen = { profession = "Blacksmithing", rank = 85 },
            after = { "prof-learn-blacksmithing-mining" },
            note = "Blacksmithing to 85: the belts need 45, the gloves 80, the shirts 80 or 85 "
                .. "(sources disagree), the boots 85. Plans: a vendor sells the belts' and boots', "
                .. "the gloves' are a drop, the shirts' source is not known." },
        { id = "craft-veterans-belt", type = "craft", item = 250513, phase = 12,
            needs = { set = "damage" },
            after = { "prof-learn-blacksmithing-mining" },
            note = "Veteran's Chain Belt: Blacksmithing 45. Bind on pickup, so make it yourself." },
        { id = "craft-veterans-shirt", type = "craft", item = 250488, phase = 15,
            needs = { set = "damage" },
            after = { "prof-blacksmithing-85" },
            note = "Veteran's Chain Shirt: Blacksmithing 80 or 85. Bind on pickup, so make it "
                .. "yourself." },
        { id = "craft-veterans-gloves", type = "craft", item = 250508, phase = 15,
            needs = { set = "damage" },
            after = { "prof-blacksmithing-85" },
            note = "Veteran's Gloves: Blacksmithing 80. Bind on pickup, so make it yourself." },
        { id = "craft-veterans-boots", type = "craft", item = 250503, phase = 17,
            needs = { set = "damage" },
            after = { "prof-blacksmithing-85" },
            note = "Veteran's Boots: Blacksmithing 85. Bind on pickup, so make it yourself." },
        { id = "craft-acolytes-belt", type = "craft", item = 250516, phase = 12,
            needs = { set = "healer" },
            after = { "prof-learn-blacksmithing-mining" },
            note = "Acolyte's Chain Belt: Blacksmithing 45. Bind on pickup, so make it yourself." },
        { id = "craft-acolytes-shirt", type = "craft", item = 250491, phase = 15,
            needs = { set = "healer" },
            after = { "prof-blacksmithing-85" },
            note = "Acolyte's Chain Shirt: Blacksmithing 80 or 85. Bind on pickup, so make it "
                .. "yourself." },
        { id = "craft-acolytes-gloves", type = "craft", item = 250511, phase = 15,
            needs = { set = "healer" },
            after = { "prof-blacksmithing-85" },
            note = "Acolyte's Gloves: Blacksmithing 80. Bind on pickup, so make it yourself." },
        { id = "craft-acolytes-boots", type = "craft", item = 250506, phase = 17,
            needs = { set = "healer" },
            after = { "prof-blacksmithing-85" },
            note = "Acolyte's Boots: Blacksmithing 85. Bind on pickup, so make it yourself." },
        { id = "craft-rough-bronze-shoulders", type = "craft", item = 3480, phase = 17,
            needs = { set = "damage" },
            note = "Rough Bronze Shoulders: Blacksmithing 85. Bind on equip, so another character "
                .. "can make them, or the auction house." },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 17, manual = true,
            after = { "craft-veterans-belt", "craft-veterans-shirt", "craft-veterans-gloves",
                "craft-veterans-boots", "craft-acolytes-belt", "craft-acolytes-shirt",
                "craft-acolytes-gloves", "craft-acolytes-boots", "craft-rough-bronze-shoulders" },
            note = "Make every crafted piece you want, for both roles if you want both. Then read "
                .. "their tooltips. If one has a line 'Requires Blacksmithing', keep Blacksmithing "
                .. "and skip the next step." },
        -- level proposed:
        { id = "prof-drop-blacksmithing", type = "note", phase = 17, doneWhen = { dropped = "Blacksmithing" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Blacksmithing until test 214 (briefs, RUN-test-list) shows "
                .. "that the crafted pieces stay wearable without it. A proposal, not checked. Unlearning "
                .. "cannot be undone: every Blacksmithing recipe is lost." },
        -- level proposed:
        { id = "prof-learn-engineering", type = "train", phase = 17, doneWhen = { learned = { "Engineering" } },
            after = { "prof-drop-blacksmithing" },
            note = "Learn Engineering." },
        -- level proposed:
        { id = "prof-engineering-150", type = "note", phase = 17,
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            after = { "prof-learn-engineering" },
            note = "Engineering to 150, the cap at 19 (Expert needs level 20): Shadow Goggles need "
                .. "120, Big Bronze Bomb and Minor Recombobulator 140, Explosive Sheep 150." },

        -- Horde: Hammerbone (section 5). The chain is only for it, so it has its conditions.
        { id = "barrens-886", type = "quest", quest = 886, phase = 10,
            needs = { faction = "Horde", carry = true, set = "damage" },
            note = "The Barrens Oases" },
        { id = "barrens-870", type = "quest", quest = 870, phase = 10,
            needs = { faction = "Horde", carry = true, set = "damage" },
            after = { "barrens-886" },
            note = "Leaders of the Fang, quest 2 of 7" },
        { id = "barrens-877", type = "quest", quest = 877, phase = 10,
            needs = { faction = "Horde", carry = true, set = "damage" },
            after = { "barrens-870" },
            note = "Leaders of the Fang, quest 3 of 7" },
        { id = "barrens-880", type = "quest", quest = 880, phase = 10,
            needs = { faction = "Horde", carry = true, set = "damage" },
            after = { "barrens-877" },
            note = "Leaders of the Fang, quest 4 of 7" },
        { id = "barrens-1489", type = "quest", quest = 1489, phase = 12,
            needs = { faction = "Horde", carry = true, set = "damage" },
            after = { "barrens-880" },
            note = "Hamuul Runetotem" },
        { id = "barrens-1490", type = "quest", quest = 1490, phase = 12,
            needs = { faction = "Horde", carry = true, set = "damage" },
            after = { "barrens-1489" },
            note = "Nara Wildmane",
            location = {
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        { id = "barrens-914", type = "quest", quest = 914, phase = 15,
            needs = { faction = "Horde", carry = true, set = "damage" },
            after = { "barrens-1490" },
            note = "Leaders of the Fang",
            location = {
                { point = "giver", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        -- Both: Talbar Mantle, for the healer (section 5). Falla Sagewind is found after The
        -- Glowing Shard; the hunter-19-alliance file hands that quest in to her, this one and the
        -- hunter's locations to Sputtervalve in Ratchet.
        { id = "wc-6981", type = "quest", quest = 6981, phase = 15,
            needs = { carry = true, set = "healer" },
            note = "The Glowing Shard (the item drops from Mutanus, Wailing Caverns)",
            location = {
                { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
                    place = "Ratchet", npc = "Sputtervalve" },
            } },
        { id = "wc-3370", type = "quest", quest = 3370, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "healer" },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Darnassus", x = 35.4, y = 8.4, status = "reported",
                    npc = "Mathrengyl Bearwalker" },
            } },
        { id = "wc-3369", type = "quest", quest = 3369, phase = 15,
            needs = { faction = "Horde", carry = true, set = "healer" },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Thunder Bluff", x = 78, y = 28, status = "baseline",
                    place = "Elder Rise", npc = "Hamuul Runetotem" },
            } },
        -- Alliance: Chausses of Westfall (section 5). Positions here, in the Seal of Wrynn
        -- chain and at Blackfathom Deeps: hunter-19-alliance, section 5.1
        { id = "westfall-65", type = "quest", quest = 65, phase = 14,
            needs = { faction = "Alliance", carry = true },
            note = "The Defias Brotherhood, quest 1 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
            } },
        { id = "westfall-132", type = "quest", quest = 132, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-65" },
            note = "The Defias Brotherhood, quest 2 of 7",
            location = {
                { point = "giver", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-135", type = "quest", quest = 135, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-132" },
            note = "The Defias Brotherhood, quest 3 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "westfall-141", type = "quest", quest = 141, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-135" },
            note = "The Defias Brotherhood, quest 4 of 7",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-142", type = "quest", quest = 142, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-141" },
            note = "The Defias Brotherhood, quest 5 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-155", type = "quest", quest = 155, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-142" },
            note = "The Defias Brotherhood, quest 6 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 55.7, y = 47.5, status = "reported",
                    npc = "The Defias Traitor" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-166", type = "quest", quest = 166, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-155" },
            note = "The Defias Brotherhood, quest 7 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        -- Alliance: Tarnished Locket (section 5)
        { id = "lordaeron-92415", type = "quest", quest = 92415, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "flag" },
            note = "Remember That I Love You, quest 1 of 2",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
            } },
        { id = "lordaeron-95161", type = "quest", quest = 95161, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "flag" },
            after = { "lordaeron-92415" },
            note = "Remember That I Love You, quest 2 of 2",
            location = {
                { point = "giver", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
                { point = "turnin", zone = "Duskwood", x = 73.0, y = 44.4, status = "reported",
                    place = "Darkshire", npc = "Avette Fellwood" },
            } },
        -- Alliance: Seal of Wrynn (section 5). The first item drops from Edwin VanCleef, and
        -- quest 3 is inside the Stockade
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
        -- Alliance: Durable Chain Shoulders (section 5)
        { id = "modan-256", type = "quest", quest = 256, phase = 17,
            needs = { faction = "Alliance", set = "flag" },
            note = "WANTED: Chok'sul (elite)",
            location = {
                { point = "giver", zone = "Loch Modan", status = "reported",
                    place = "Thelsamar", npc = "Wanted poster" },
                { point = "objective", zone = "Loch Modan", x = 79, y = 15, status = "baseline",
                    npc = "Chok'sul" },
                { point = "turnin", zone = "Loch Modan", status = "reported",
                    place = "Thelsamar", npc = "Magistrate Bluntnose" },
            } },

        -- Gear below 18, by required level (section 4). Ragefire Chasm is inside Orgrimmar:
        -- whether the Alliance can reach it is not known (U12)
        { id = "dungeon-trogg-scepter", type = "dungeon", item = 272996, phase = 13, dungeon = "RFC",
            needs = { faction = "Horde", carry = true, set = "healer" } },
        { id = "dungeon-trogg-scepter-alliance", type = "dungeon", item = 272996, phase = 13, dungeon = "RFC",
            needs = { faction = "Alliance", carry = true, set = "healer" },
            note = "Optional: Trogg Scepter drops in Ragefire Chasm, which is inside Orgrimmar. Whether an "
                .. "Alliance character can get there is not known. Skip this step if you cannot." },
        { id = "dungeon-direhammer-leggings", type = "dungeon", item = 270260, phase = 13, dungeon = "Hall of Thanes",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-atrophic-girdle", type = "dungeon", item = 271201, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-bandsaw-wristbands", type = "dungeon", item = 273293, phase = 16, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-miners-cape", type = "dungeon", item = 5444, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-cobrahns-grasp", type = "dungeon", item = 6460, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-ogre-loincloth-alliance", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { faction = "Alliance", carry = true, set = "healer" } },
        { id = "dungeon-ogre-loincloth-horde", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { faction = "Horde", carry = true } },
        { id = "dungeon-vilewalkers", type = "dungeon", item = 271211, phase = 17, dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-gold-plated-buckler", type = "dungeon", item = 5443, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-leggings-of-the-fang", type = "dungeon", item = 10410, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "flag" } },
        { id = "buy-mindthrust-bracers", type = "buy", item = 1974, phase = 17,
            needs = { gold = "some", set = "healer" } },

        -- Before 18 (section 5, "XP consequences")
        -- level proposed:
        { id = "note-raene-early", type = "note", phase = 17, needs = { faction = "Alliance", set = "damage" },
            note = "Glacial Stone: ask Raene Wolfrunner in Astranaar (Ashenvale) for the first of her eleven "
                .. "quests now. Their minimum levels and XP are not known. If she offers it before 18, do the "
                .. "chain now: at 18, In Search of Thaelrid and Blackfathom Villainy are planned at 13,550 XP, "
                .. "which leaves 5,850 of the level for this chain and for the arrival." },
        -- level proposed:
        { id = "note-horde-arrive-at-18", type = "note", phase = 17, needs = { faction = "Horde", carry = true },
            doneWhen = { level = 18 },
            note = "Arrive at level 18 with as little XP in the bar as you can: Arugal Must Die (8,850) and "
                .. "Blackfathom Villainy (7,850) are planned at 16,700 XP, which leaves 2,700 of level 18 for the "
                .. "arrival. Deathstalkers in Shadowfang (flag carrying) takes 2,000 of that." },

        -- Level 18
        { id = "dungeon-mutant-scale-breastplate", type = "dungeon", item = 6627, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        { id = "buy-thorbias-gauntlets", type = "buy", item = 12994, phase = 18,
            needs = { gold = "some", set = "damage" } },
        { id = "buy-scouting-gloves", type = "buy", item = 6586, phase = 18,
            needs = { gold = "some", set = "flag" } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            needs = { set = "healer" },
            after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
        { id = "rep-sentinels-medallion", type = "item", item = 20444, phase = 18,
            needs = { faction = "Alliance", set = "damage" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 18,
            needs = { faction = "Horde", set = "damage" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-protectors-band", type = "item", item = 20439, phase = 18,
            needs = { faction = "Alliance", set = "damage" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18,
            needs = { faction = "Horde", set = "damage" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-caretakers-cape", type = "item", item = 20428, phase = 18,
            needs = { faction = "Alliance", set = "healer" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18,
            needs = { faction = "Horde", set = "healer" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-lorekeepers-ring", type = "item", item = 20431, phase = 18,
            needs = { faction = "Alliance", set = "healer" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18,
            needs = { faction = "Horde", set = "healer" },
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
        -- level proposed:
        { id = "trade-malignant-root", type = "item", item = 282283, phase = 18, xp = { status = "unknown" },
            needs = { faction = "Alliance" },
            note = "Malignant Root: trade Rotheap Innards to Rethiel the Greenwarden. The Innards "
                .. "can be bought. One per character; whether the trade gives XP is not known.",
            location = {
                { point = "vendor", zone = "Wetlands", x = 56.4, y = 40.5, status = "reported",
                    npc = "Rethiel the Greenwarden" },
            } },

        -- The level 18 quests: the ones with a known value first, then the unknown ones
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
        -- Deathstalkers in Shadowfang (1098, Bronzed Shoulderguards) has no step: at 5,350 XP
        -- (CONFLICTING with 2,000) it does not fit in level 18 with Arugal Must Die and
        -- Blackfathom Villainy: 8,850 + 7,850 + 5,350 = 22,050 of 19,400. The Gear tab shows
        -- the cost. If it is measured at 2,000, the three fit again (18,700).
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
        -- Raene's Cleansing (Glacial Stone) has no steps: its eleven quests need level 18 and
        -- give 17,385 XP (missing-data-batch1.md, section 1.2), so they cannot share level 18
        -- with Blackfathom Villainy (7,850). The Gear tab shows the cost.
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "silverpine-1014", "bfd-6561", "bfd-1200" } },

        -- Left for the target level: the ones that need 19 to equip. Battle of Hillsbrad (550,
        -- Runic Darkblade) must be turned in at 19, so it has no steps (Florin, 28 December
        -- 2026); its reward stays on the Gear tab as optional, its XP cost unknown.
        { id = "buy-decapitating-sword", type = "buy", item = 3740, phase = 19, atTarget = true,
            needs = { gold = "some", set = "flag" } },
        { id = "buy-black-pearl-ring", type = "buy", item = 6332, phase = 19, atTarget = true,
            needs = { gold = "some", set = "healer" } },
        { id = "buy-shadowfang", type = "buy", item = 1482, phase = 19, atTarget = true,
            needs = { gold = "some", set = "damage" } },
        { id = "buy-redbeard-crest", type = "buy", item = 12997, phase = 19, atTarget = true,
            needs = { gold = "some", set = "damage" } },
    },

    -- Section 9.2: common rows. The file gives no counts, so each is wanted once. No buff IDs
    -- are known.
    prep = {
        professions = {},
        consumables = {
            { item = 929, common = true },
            { item = 3385, common = true },
            { item = 2459, common = true },
            { item = 250933, common = true },
            { item = 2454, common = true },
            { item = 3390, common = true },
            { item = 3389, common = true },
            { item = 3241, common = true },
            { item = 2871, common = true },
            { item = 20744, common = true },
            { item = 3665, common = true },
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
-- because a step has one place and the trainers differ. The place is a trainer in the
-- capital (section 2.2); any paladin trainer without the file's star does as well. Known or
-- from a quest, so not here: Seal of Righteousness, Holy Light, Redemption. Ranks are
-- listed, not checked. Parry (8) has no spell ID in the file and one source: not here.
local TRAINING = {
    { level = 1, spells = { "Devotion Aura" } },
    { level = 4, spells = { "Blessing of Might", "Judgement" } },
    { level = 6, spells = { "Divine Protection", "Holy Strike", "Seal of the Crusader" },
        ranks = { "Holy Light rank 2" } },
    { level = 8, spells = { "Hammer of Justice", "Purify" } },
    { level = 10, spells = { "Lay on Hands", "Blessing of Protection", "Righteous Fury", "Seal of Fury" },
        ranks = { "Seal of Righteousness rank 2", "Devotion Aura rank 2" } },
    -- Only ranks, which the spellbook check cannot tell apart: the Done button
    { level = 12, ranks = { "Blessing of Might rank 2", "Holy Strike rank 2", "Seal of the Crusader rank 2" },
        note = "Train Blessing of Might rank 2, Holy Strike rank 2 and Seal of the Crusader rank 2" },
    { level = 14, spells = { "Blessing of Wisdom" }, ranks = { "Holy Light rank 3" } },
    { level = 16, spells = { "Retribution Aura" } },
    { level = 18, spells = { "Blessing of Freedom" },
        ranks = { "Divine Protection rank 2", "Seal of Fury rank 2", "Seal of Righteousness rank 3" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 49.5, y = 49.5, status = "reported",
            place = "Cathedral of Light", npc = "Arthur the Faithful" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Undercity", x = 47.7, y = 14.8, status = "reported",
            place = "War Quarter", npc = "Garen Largo" },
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
