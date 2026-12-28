-- Warrior 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: warrior-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are
-- that file's. Rows several classes share are in Packs\Common.lua and are
-- referred to by ID. What stayed out, and why: briefs\P-missing.md, part 2.
-- XP that is not measured or confirmed is planned at the highest reported value
-- (low keeps the lowest). Shared quests take their XP from the other research files
-- where this one has none; Packs\Common.lua names the file. A quest no file has a
-- value for has xp unknown, and the ledger shows every row after it as unknown until
-- it is turned in.
--
-- Sets, not roles (decided by Florin on 28 December 2026: max damage, flag
-- carrying and utility are sets): damage (max damage), utility (one-hander and
-- shield), flag (flag carrying). Healer does not apply.
-- PROPOSALS, not facts (kept by Florin on 28 December 2026, to be checked in game):
--   "tier proposed"   every tier: the research's own reading (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md,
--                     part 2, W4 lists them
-- The research names no best picks, so no item has best: within a slot the must items come first, and
-- the first item is the pick.
-- Within the damage set the two-hander comes before Shadowfang: the simulation
-- the file quotes gives the two-hander build more (section 4, notes).

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "warrior-19",
    schema = 1,
    title = "Warrior 19 (Horde and Alliance)",
    class = "WARRIOR",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Not from a table: the lowest minimum level of a quest this pack needs, the
    -- class quest (Defensive Stance, Taunt, Sunder Armor) and the first quests before
    -- Hammerbone. Computed, it would be 13 (the first dungeon drop) and those quests
    -- would be left out of the route by default. Set by hand (Florin, 28 December 2026).
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "damage", title = "Max damage" },
        { id = "flag", title = "Flag carrying" },
        { id = "utility", title = "Utility (one-hander and shield)" },
    },

    xpPerLevel = "common",

    -- Section 4. Every row is a common item: slot, source, faction and label are there.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        -- Neck
        { id = 20444, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Sentinel's Medallion (A); tier proposed
        { id = 20442, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1249019, common = true } }, -- Scout's Medallion (H); tier proposed
        { id = 279870, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249059, common = true } }, -- Tarnished Locket (A); tier proposed
        { id = 277204, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249059, common = true } }, -- Erudite's Amulet; tier proposed
        -- Shoulder
        -- tier proposed:
        { id = 3480, common = true, sets = { "damage", "utility" }, tier = "must" }, -- Rough Bronze Shoulders
        { id = 6189, common = true, sets = { "flag" }, tier = "want" }, -- Durable Chain Shoulders (A); tier proposed
        { id = 270024, common = true, sets = { "flag" }, tier = "want" }, -- Bronzed Shoulderguards (H); tier proposed
        -- Back
        { id = 5444, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Miner's Cape; tier proposed
        { id = 6629, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20014, common = true } }, -- Sporid Cape; tier proposed
        { id = 20428, common = true, tier = "optional",
            enchant = { id = 20014, common = true } }, -- Caretaker's Cape (A); tier proposed
        { id = 20427, common = true, tier = "optional",
            enchant = { id = 20014, common = true } }, -- Battle Healer's Cloak (H); tier proposed
        -- Chest
        { id = 6627, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20025, common = true } }, -- Mutant Scale Breastplate; tier proposed
        { id = 10399, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20026, common = true } }, -- Blackened Defias Armor; tier proposed
        -- Wrist: the file marks one must per faction; the other has no tier there
        { id = 273293, common = true, sets = { "damage", "utility", "flag" }, tier = "must", needs = ALLIANCE,
            enchant = { id = 20011, common = true } }, -- Bandsaw Wristbands (A); tier proposed
        { id = 270032, common = true, sets = { "damage", "utility", "flag" },
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 20011, common = true } }, -- Cultist's Armguards (A)
        { id = 270032, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 20011, common = true } }, -- Cultist's Armguards (H); tier proposed
        { id = 273293, common = true, sets = { "damage", "utility", "flag" }, needs = HORDE,
            enchant = { id = 20011, common = true } }, -- Bandsaw Wristbands (H)
        -- Hands. Flag: a Heavy Armor Kit (item 4265) "if confirmed", else this enchant
        { id = 12994, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1248640, common = true } }, -- Thorbia's Gauntlets; tier proposed
        { id = 6586, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 25080, common = true } }, -- Scouting Gloves of Stamina; tier proposed
        -- Waist
        { id = 6460, common = true, sets = { "damage", "utility" }, tier = "must" }, -- Cobrahn's Grasp; tier proposed
        { id = 271201, common = true, sets = { "flag" }, tier = "must" }, -- Atrophic Girdle; tier proposed
        -- Legs
        { id = 6087, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Chausses of Westfall (A); tier proposed
        { id = 10410, common = true, sets = { "damage", "utility" }, needs = ALLIANCE,
            enchant = { id = 15389, common = true } }, -- Leggings of the Fang (A)
        { id = 10410, common = true, sets = { "damage", "utility" }, tier = "must", needs = HORDE,
            enchant = { id = 15389, common = true } }, -- Leggings of the Fang (H); tier proposed
        { id = 270260, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Direhammer Leggings; tier proposed
        -- Feet. The spell of the speed enchant is CONFLICTING: 1328948 or 13890 (X8)
        -- tier proposed:
        { id = 19969, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            enchant = { id = 1328948, common = true, status = "conflicting" } }, -- Nat Pagle's Extreme Anglin' Boots
        -- Finger (worn twice)
        { id = 282283, common = true, sets = { "damage", "utility", "flag" },
            tier = "must" }, -- Malignant Root (A). Bind type CONFLICTING (X5); tier proposed
        -- tier proposed:
        { id = 6414, common = true, sets = { "damage", "utility", "flag" }, tier = "must" }, -- Seal of Sylvanas (H)
        -- tier proposed:
        { id = 284715, common = true, sets = { "damage", "utility", "flag" }, tier = "must" }, -- First Mate Band
        -- tier proposed:
        { id = 20439, common = true, sets = { "damage", "utility" }, tier = "want" }, -- Protector's Band (A)
        -- tier proposed:
        { id = 20429, common = true, sets = { "damage", "utility" }, tier = "want" }, -- Legionnaire's Band (H)
        -- Trinket (worn twice)
        { id = 274445, common = true, sets = { "damage", "utility", "flag" },
            tier = "must" }, -- Greater Insignia of the Alliance; tier proposed
        { id = 274444, common = true, sets = { "damage", "utility", "flag" },
            tier = "must" }, -- Greater Insignia of the Horde; tier proposed
        -- tier proposed:
        { id = 4381, common = true, sets = { "damage", "utility", "flag" }, tier = "want" }, -- Minor Recombobulator
        -- Main hand and two-hand. Two-hand enchant CONFLICTING: Crusader, or one without an ID (X9)
        { id = 5815, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 20034, common = true } }, -- Glacial Stone (A), two-hand; tier proposed
        { id = 270018, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 20034, common = true } }, -- Hammerbone (H), two-hand; tier proposed
        { id = 1482, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20032, common = true } }, -- Shadowfang; tier proposed
        { id = 271204, common = true, sets = { "flag" }, tier = "must" }, -- Meathook Slicer; tier proposed
        { id = 3822, common = true, sets = { "damage" }, tier = "optional",
            enchant = { id = 20034, common = true } }, -- Runic Darkblade (H), two-hand; tier proposed
        { id = 20440, common = true, sets = { "utility" }, tier = "optional" }, -- Protector's Sword (A); tier proposed
        { id = 20430, common = true, sets = { "utility" },
            tier = "optional", slot = "MAINHAND" }, -- Legionnaire's Sword (H); tier proposed
        -- Off hand. Arctic Buckler or Cultist's Armguards, Deadskull Shield or Runic Darkblade: one of each pair
        { id = 12997, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1219581, common = true } }, -- Redbeard Crest; tier proposed
        { id = 5443, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 1219581, common = true } }, -- Gold-plated Buckler; tier proposed
        { id = 7002, common = true, sets = { "utility", "flag" }, tier = "want",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 1219581, common = true } }, -- Arctic Buckler (A); tier proposed
        { id = 7002, common = true, sets = { "utility", "flag" }, tier = "want",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 1219581, common = true } }, -- Arctic Buckler (H); tier proposed
        { id = 3761, common = true, sets = { "utility", "flag" }, tier = "optional",
            enchant = { id = 1219581, common = true } }, -- Deadskull Shield (H); tier proposed
        -- Ranged. No enchant for thrown; the scope on the bow "if confirmed"
        { id = 285292, common = true, sets = { "damage", "utility" }, tier = "must" }, -- Dull Sawblade; tier proposed
        { id = 20438, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 1217206, common = true } }, -- Outrunner's Bow (A); tier proposed
        { id = 20437, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 1217206, common = true } }, -- Outrider's Bow (H); tier proposed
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
        [1014] = "common", [6561] = "common", [1098] = "common",
        [914] = "common", [886] = "common", [870] = "common", [877] = "common", [880] = "common",
        [1489] = "common", [1490] = "common",
        [550] = "common", [78150] = "common", [8221] = "common", [8225] = "common",

        -- The level 10 class quests (section 2.3). No Forever XP is known for any of them;
        -- old comments give 100 (Dwarf, Gnome) and 850 (Night Elf).
        [1638] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- A Warrior's Training
        [1639] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Bartleby the Drunk
        [1640] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Beat Bartleby
        [1665] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Bartleby's Mug
        [1679] = { minLevel = 10, xp = { status = "unknown" } }, -- Muren Stormpike
        [1678] = { minLevel = 10, xp = { status = "unknown" } }, -- Vejrek
        [1684] = { minLevel = 10, xp = { status = "unknown" } }, -- Elanaria
        [1683] = { minLevel = 10, xp = { status = "unknown" } }, -- Vorlus Vilehoof
        [1505] = { minLevel = 10, xp = { status = "unknown" } }, -- Veteran Uzzek
        [1498] = { minLevel = 10, xp = { status = "unknown" } }, -- Path of Defense
        [1818] = { minLevel = 10, xp = { status = "unknown" } }, -- Speak with Dillinger
        [1819] = { minLevel = 10, xp = { status = "unknown" } }, -- Ulag the Cleaver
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
        ["Hall of Thanes"] = "common",
        ["Ruins of Lordaeron"] = "common",
    },

    -- The research has no route, so a step's phase is its quest's minimum level or its
    -- item's required level. Without either, the level is a proposal, marked "level
    -- proposed": a quest before a gear quest takes that quest's level, a profession 10,
    -- anything else 18.
    -- Everything done inside a dungeon, and the quests that lead only to one, need a
    -- carry; a step for one set only needs that set. Quest names in notes show until the
    -- game gives the title.
    steps = {
        -- Training (section 2.1) is added below, once per faction.

        -- The level 10 class quest, by race (section 2.3): Defensive Stance, Taunt and
        -- Sunder Armor. The race words are what UnitRace should give (UNVERIFIED ID02).
        -- Skyborne have their own quest (94003), but no known race word: not here.
        { id = "human-1638", type = "quest", quest = 1638, phase = 10, needs = { race = "Human" },
            note = "A Warrior's Training",
            location = {
                { point = "giver", zone = "Stormwind City", status = "reported",
                    place = "Old Town", npc = "Harry Burlguard" },
            } },
        { id = "human-1639", type = "quest", quest = 1639, phase = 10, needs = { race = "Human" },
            after = { "human-1638" },
            note = "Bartleby the Drunk" },
        { id = "human-1640", type = "quest", quest = 1640, phase = 10, needs = { race = "Human" },
            after = { "human-1639" },
            note = "Beat Bartleby" },
        { id = "human-1665", type = "quest", quest = 1665, phase = 10, needs = { race = "Human" },
            after = { "human-1640" },
            note = "Bartleby's Mug" },
        { id = "dwarf-1679", type = "quest", quest = 1679, phase = 10, needs = { race = "Dwarf" },
            note = "Muren Stormpike",
            location = {
                { point = "giver", zone = "Ironforge", status = "reported",
                    npc = "Muren Stormpike" },
            } },
        { id = "dwarf-1678", type = "quest", quest = 1678, phase = 10, needs = { race = "Dwarf" },
            after = { "dwarf-1679" },
            note = "Vejrek",
            location = {
                { point = "objective", zone = "Dun Morogh", x = 27, y = 57, status = "baseline",
                    npc = "Vejrek's hut" },
                { point = "turnin", zone = "Ironforge", status = "reported",
                    npc = "Muren Stormpike" },
            } },
        { id = "gnome-1679", type = "quest", quest = 1679, phase = 10, needs = { race = "Gnome" },
            note = "Muren Stormpike",
            location = {
                { point = "giver", zone = "Ironforge", status = "reported",
                    npc = "Muren Stormpike" },
            } },
        { id = "gnome-1678", type = "quest", quest = 1678, phase = 10, needs = { race = "Gnome" },
            after = { "gnome-1679" },
            note = "Vejrek",
            location = {
                { point = "objective", zone = "Dun Morogh", x = 27, y = 57, status = "baseline",
                    npc = "Vejrek's hut" },
                { point = "turnin", zone = "Ironforge", status = "reported",
                    npc = "Muren Stormpike" },
            } },
        { id = "nightelf-1684", type = "quest", quest = 1684, phase = 10, needs = { race = "NightElf" },
            note = "Elanaria",
            location = {
                { point = "giver", zone = "Darnassus", status = "reported",
                    npc = "Elanaria" },
            } },
        { id = "nightelf-1683", type = "quest", quest = 1683, phase = 10, needs = { race = "NightElf" },
            after = { "nightelf-1684" },
            note = "Vorlus Vilehoof",
            location = {
                { point = "objective", zone = "Teldrassil", x = 47, y = 63, status = "baseline",
                    npc = "Vorlus Vilehoof" },
                { point = "turnin", zone = "Darnassus", status = "reported",
                    npc = "Elanaria" },
            } },
        { id = "orc-1505", type = "quest", quest = 1505, phase = 10, needs = { race = "Orc" },
            note = "Veteran Uzzek",
            location = {
                { point = "turnin", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
            } },
        { id = "orc-1498", type = "quest", quest = 1498, phase = 10, needs = { race = "Orc" },
            after = { "orc-1505" },
            note = "Path of Defense",
            location = {
                { point = "giver", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
                { point = "objective", zone = "Durotar", status = "reported",
                    place = "Thunder Ridge" },
                { point = "turnin", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
            } },
        { id = "troll-1505", type = "quest", quest = 1505, phase = 10, needs = { race = "Troll" },
            note = "Veteran Uzzek",
            location = {
                { point = "turnin", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
            } },
        { id = "troll-1498", type = "quest", quest = 1498, phase = 10, needs = { race = "Troll" },
            after = { "troll-1505" },
            note = "Path of Defense",
            location = {
                { point = "giver", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
                { point = "objective", zone = "Durotar", status = "reported",
                    place = "Thunder Ridge" },
                { point = "turnin", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
            } },
        { id = "tauren-1505", type = "quest", quest = 1505, phase = 10, needs = { race = "Tauren" },
            note = "Veteran Uzzek",
            location = {
                { point = "turnin", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
            } },
        { id = "tauren-1498", type = "quest", quest = 1498, phase = 10, needs = { race = "Tauren" },
            after = { "tauren-1505" },
            note = "Path of Defense",
            location = {
                { point = "giver", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
                { point = "objective", zone = "Durotar", status = "reported",
                    place = "Thunder Ridge" },
                { point = "turnin", zone = "The Barrens", x = 61, y = 21, status = "baseline",
                    place = "Far Watch Post", npc = "Uzzek" },
            } },
        { id = "scourge-1818", type = "quest", quest = 1818, phase = 10, needs = { race = "Scourge" },
            note = "Speak with Dillinger",
            location = {
                { point = "turnin", zone = "Tirisfal Glades", status = "reported",
                    place = "Brill", npc = "Deathguard Dillinger" },
            } },
        { id = "scourge-1819", type = "quest", quest = 1819, phase = 10, needs = { race = "Scourge" },
            after = { "scourge-1818" },
            note = "Ulag the Cleaver",
            location = {
                { point = "giver", zone = "Tirisfal Glades", status = "reported",
                    place = "Brill", npc = "Deathguard Dillinger" },
                { point = "objective", zone = "Tirisfal Glades", x = 59, y = 48, status = "baseline",
                    npc = "Skull stone" },
            } },

        -- Professions (section 8): Engineering and Mining from the start (a reading: nothing
        -- crafted and bind on pickup is on any list, so no other profession comes first).
        { id = "prof-learn-engineering-mining", type = "train", phase = 10, -- level proposed
            doneWhen = { learned = { "Engineering", "Mining" } },
            note = "Learn Engineering and Mining. Mining feeds the bombs and stones." },
        -- level proposed:
        { id = "prof-engineering-150", type = "note", phase = 10, after = { "prof-learn-engineering-mining" },
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            note = "Engineering to 150, the cap at 19 (Expert needs level 20): Big Bronze Bomb and Minor "
                .. "Recombobulator need 140, Explosive Sheep 150." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },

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
        -- Alliance: Chausses of Westfall (section 5)
        { id = "westfall-65", type = "quest", quest = 65, phase = 14,
            needs = { faction = "Alliance", carry = true },
            note = "The Defias Brotherhood, quest 1 of 7" },
        { id = "westfall-132", type = "quest", quest = 132, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-65" },
            note = "The Defias Brotherhood, quest 2 of 7" },
        { id = "westfall-135", type = "quest", quest = 135, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-132" },
            note = "The Defias Brotherhood, quest 3 of 7" },
        { id = "westfall-141", type = "quest", quest = 141, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-135" },
            note = "The Defias Brotherhood, quest 4 of 7" },
        { id = "westfall-142", type = "quest", quest = 142, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-141" },
            note = "The Defias Brotherhood, quest 5 of 7" },
        { id = "westfall-155", type = "quest", quest = 155, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-142" },
            note = "The Defias Brotherhood, quest 6 of 7" },
        { id = "westfall-166", type = "quest", quest = 166, phase = 14,
            needs = { faction = "Alliance", carry = true },
            after = { "westfall-155" },
            note = "The Defias Brotherhood, quest 7 of 7",
            location = {
                { point = "giver", zone = "Westfall", status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        -- Alliance: Tarnished Locket (section 5)
        { id = "lordaeron-92415", type = "quest", quest = 92415, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "flag" },
            note = "Remember That I Love You, quest 1 of 2" },
        { id = "lordaeron-95161", type = "quest", quest = 95161, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "flag" },
            after = { "lordaeron-92415" },
            note = "Remember That I Love You, quest 2 of 2",
            location = {
                { point = "turnin", zone = "Duskwood", status = "reported",
                    place = "Darkshire", npc = "Avette Fellwood" },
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

        -- Gear below 18, by required level (section 4)
        { id = "dungeon-direhammer-leggings", type = "dungeon", item = 270260, phase = 13, dungeon = "Hall of Thanes",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-atrophic-girdle", type = "dungeon", item = 271201, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-bandsaw-wristbands", type = "dungeon", item = 273293, phase = 16, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-dull-sawblade", type = "dungeon", item = 285292, phase = 16, dungeon = "DM",
            needs = { carry = true } },
        { id = "craft-rough-bronze-shoulders", type = "craft", item = 3480, phase = 17,
            note = "Rough Bronze Shoulders: Blacksmithing 85. Bind on equip, so another character "
                .. "can make them, or the auction house." },
        { id = "dungeon-miners-cape", type = "dungeon", item = 5444, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-gold-plated-buckler", type = "dungeon", item = 5443, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-cobrahns-grasp", type = "dungeon", item = 6460, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-leggings-of-the-fang", type = "dungeon", item = 10410, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "flag" } },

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
            needs = { carry = true } },
        { id = "buy-thorbias-gauntlets", type = "buy", item = 12994, phase = 18, needs = { gold = "some" } },
        { id = "buy-scouting-gloves", type = "buy", item = 6586, phase = 18,
            needs = { gold = "some", set = "flag" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
        { id = "rep-sentinels-medallion", type = "item", item = 20444, phase = 18,
            needs = { faction = "Alliance" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 18, needs = { faction = "Horde" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-protectors-band", type = "item", item = 20439, phase = 18, needs = { faction = "Alliance" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18, needs = { faction = "Horde" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-caretakers-cape", type = "item", item = 20428, phase = 18, needs = { faction = "Alliance" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18, needs = { faction = "Horde" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-outrunners-bow", type = "item", item = 20438, phase = 18,
            needs = { faction = "Alliance", set = "flag" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-outriders-bow", type = "item", item = 20437, phase = 18,
            needs = { faction = "Horde", set = "flag" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-protectors-sword", type = "item", item = 20440, phase = 18,
            needs = { faction = "Alliance", set = "utility" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-legionnaires-sword", type = "item", item = 20430, phase = 18,
            needs = { faction = "Horde", set = "utility" },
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
        { id = "silverpine-1098", type = "quest", quest = 1098, phase = 18,
            needs = { faction = "Horde", carry = true, set = "flag" },
            note = "Deathstalkers in Shadowfang",
            location = {
                { point = "giver", zone = "Silverpine Forest", status = "reported",
                    place = "The Sepulcher", npc = "High Executor Hadrec" },
            } },
        { id = "bfd-1198", type = "quest", quest = 1198, phase = 18,
            needs = { faction = "Alliance", carry = true },
            note = "In Search of Thaelrid" },
        { id = "bfd-1200", type = "quest", quest = 1200, phase = 18,
            needs = { faction = "Alliance", carry = true },
            after = { "bfd-1198" },
            note = "Blackfathom Villainy",
            location = {
                { point = "turnin", zone = "Darnassus", x = 56, y = 24, status = "baseline",
                    npc = "Dawnwatcher Selgorm" },
            } },
        { id = "ashenvale-991", type = "quest", quest = 991, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            note = "Raene's Cleansing, quest 1 of 11",
            location = {
                { point = "giver", zone = "Ashenvale", status = "reported",
                    place = "Astranaar", npc = "Raene Wolfrunner" },
            } },
        { id = "ashenvale-1023", type = "quest", quest = 1023, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-991" },
            note = "Raene's Cleansing, quest 2 of 11" },
        { id = "ashenvale-1024", type = "quest", quest = 1024, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1023" },
            note = "Raene's Cleansing, quest 3 of 11" },
        { id = "ashenvale-1026", type = "quest", quest = 1026, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1024" },
            note = "Raene's Cleansing, quest 4 of 11" },
        { id = "ashenvale-1027", type = "quest", quest = 1027, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1026" },
            note = "Raene's Cleansing, quest 5 of 11" },
        { id = "ashenvale-1028", type = "quest", quest = 1028, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1027" },
            note = "Raene's Cleansing, quest 6 of 11" },
        { id = "ashenvale-1055", type = "quest", quest = 1055, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1028" },
            note = "Raene's Cleansing, quest 7 of 11" },
        { id = "ashenvale-1029", type = "quest", quest = 1029, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1055" },
            note = "Raene's Cleansing, quest 8 of 11" },
        { id = "ashenvale-1030", type = "quest", quest = 1030, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1029" },
            note = "Raene's Cleansing, quest 9 of 11" },
        { id = "ashenvale-1045", type = "quest", quest = 1045, phase = 18, -- level proposed
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1030" },
            note = "Raene's Cleansing, quest 10 of 11" },
        { id = "ashenvale-1046", type = "quest", quest = 1046, phase = 18,
            needs = { faction = "Alliance", set = "damage" },
            after = { "ashenvale-1045" },
            note = "Raene's Cleansing, quest 11 of 11",
            location = {
                { point = "giver", zone = "Ashenvale", status = "reported",
                    place = "Astranaar", npc = "Raene Wolfrunner" },
                { point = "turnin", zone = "Ashenvale", status = "reported",
                    place = "Astranaar", npc = "Raene Wolfrunner" },
            } },
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "silverpine-1014", "bfd-6561", "silverpine-1098", "bfd-1200", "ashenvale-1046" } },

        -- Left for the target level: the two that need 19 to equip. Battle of Hillsbrad (550,
        -- Deadskull Shield or Runic Darkblade) has no step: its seven turn-ins at 19 come out
        -- of the headroom, at an XP no file gives. Not for now (Florin, 28 December 2026);
        -- the two items stay on the Gear tab as optional.
        { id = "buy-shadowfang", type = "buy", item = 1482, phase = 19, atTarget = true,
            needs = { gold = "some" } },
        { id = "buy-redbeard-crest", type = "buy", item = 12997, phase = 19, atTarget = true,
            needs = { gold = "some" } },
    },

    -- Section 9.2: common rows. The file gives no counts, so each is wanted once. Thistle Tea
    -- is left out (the file: a rogue item, not useful for rage). No buff IDs are known.
    prep = {
        professions = {},
        consumables = {
            { item = 929, common = true },
            { item = 2459, common = true },
            { item = 2454, common = true },
            { item = 3390, common = true },
            { item = 3389, common = true },
            { item = 2871, common = true },
            { item = 3241, common = true },
            { item = 3665, common = true },
            { item = 21151, common = true },
            { item = 14530, common = true },
            { item = 6452, common = true },
            { item = 4380, common = true },
            { item = 4384, common = true },
        },
        ammo = {},
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
}

-- Training (section 2.1): one step per level with something to train, for each
-- faction, because a step has one place and the trainers differ. The place is a
-- trainer in the capital, who teaches every level (section 2.2); any warrior trainer
-- without the file's star does as well. Heroic Strike is known from the start; ranks
-- are listed, not checked. Parry (6) has no spell ID in the file and stays out.
-- Defensive Stance, Sunder Armor and Taunt come from the class quest.
local TRAINING = {
    { level = 1, spells = { "Battle Shout" } },
    { level = 4, spells = { "Charge", "Rend" } },
    { level = 6, spells = { "Thunder Clap" } },
    { level = 8, spells = { "Hamstring" }, ranks = { "Heroic Strike rank 2" } },
    { level = 10, spells = { "Bloodrage" }, ranks = { "Rend rank 2" } },
    { level = 12, spells = { "Overpower", "Shield Bash" }, ranks = { "Battle Shout rank 2" } },
    { level = 14, spells = { "Tactical Mastery", "Demoralizing Shout", "Revenge" } },
    { level = 16, spells = { "Mocking Blow", "Shield Block" }, ranks = { "Heroic Strike rank 3" } },
    { level = 18, spells = { "Disarm" }, ranks = { "Thunder Clap rank 2" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 80.2, y = 61.6, status = "reported",
            place = "Old Town", npc = "Ander Germaine" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Orgrimmar", x = 79.6, y = 31.6, status = "reported",
            place = "Valley of Honor", npc = "Grezz Ragefist" },
    } },
}
local place = 0 -- before the other steps, so training comes first at its level
for _, trainer in ipairs(TRAINERS) do
    for _, training in ipairs(TRAINING) do
        place = place + 1
        table.insert(pack.steps, place, {
            id = ("train-%s-%d"):format(trainer.id, training.level), type = "train", phase = training.level,
            needs = trainer.needs, spells = training.spells, ranks = training.ranks, location = trainer.location,
        })
    end
end

ns.RegisterPack(pack)
