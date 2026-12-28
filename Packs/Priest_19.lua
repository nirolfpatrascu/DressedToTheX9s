-- Priest 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: priest-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md,
-- part 5. XP that is not measured or confirmed is planned at the highest reported
-- value; where no file has a value xp is unknown, and the ledger shows every row after
-- it as unknown until it is turned in.
--
-- Two roles, because healing and Shadow play differently (Florin's rule of 28 December
-- 2026). Utility is "utility and survival healing" in the source, so it is the healer's.
-- The source has no Shadow build for 10 talent points, only for 15 (section 3).
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md,
--                     part 5, lists them
-- No item has best: within a slot the must items come first, and the first item is the
-- pick. The two guides disagree on most slots (X6), so the order is a proposal.
-- Priests are Human, Dwarf, Night Elf or Gnome; Troll or Undead (section 1).

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "priest-19",
    schema = 1,
    title = "Priest 19 (Horde and Alliance)",
    class = "PRIEST",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 13.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "healing", title = "Max healing" },
        { id = "utility", title = "Utility and survival" },
        { id = "shadow", title = "Shadow damage" },
    },
    roles = {
        { id = "healer", title = "Healer (Holy or Discipline)", sets = { "healing", "utility" } },
        { id = "damage", title = "Damage (Shadow)", sets = { "shadow" } },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label. An item both
    -- roles use has the healer's enchant, and for the Shadow set another (enchantFor):
    -- 1249057 (neck), 1220624 (wrist) and 25073 (gloves). The warlock file's IDs, and
    -- missing-data-batch1.md, section 2, agrees: the first two REPORTED for Forever, 25073
    -- the Classic ID (CLASSIC BASELINE; no Forever page has it).
    items = {
        -- Head
        { id = 19972, common = true, sets = { "utility", "shadow" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "healing" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 273457, common = true, sets = { "healing", "shadow" }, tier = "must",
            enchant = { id = 1249058, common = true },
            enchantFor = { shadow = { id = 1249057, common = true } } }, -- Sorcerer Collar; tier proposed
        { id = 279870, common = true, sets = { "utility" }, tier = "want",
            enchant = { id = 1249058, common = true } }, -- Tarnished Locket (A); tier proposed
        { id = 277203, common = true, sets = { "utility", "shadow" }, tier = "want",
            enchant = { id = 1249058, common = true },
            enchantFor = { shadow = { id = 1249057, common = true } } }, -- Scholarly Pendant; tier proposed
        -- Shoulder
        { id = 10657, common = true, sets = { "healing", "utility" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 3370 } }, -- Talbar Mantle (A); tier proposed
        { id = 10657, common = true, sets = { "healing", "utility" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 3369 } }, -- Talbar Mantle (H); tier proposed
        -- Ghostly Mantle (H); tier proposed
        { id = 3324, common = true, sets = { "healing", "utility" }, tier = "want" },
        -- Reinforced Woolen Shoulders; tier proposed
        { id = 4315, common = true, sets = { "healing", "shadow" }, tier = "want" },
        -- Double-Stitched Woolen Shoulders; tier proposed
        { id = 4314, common = true, sets = { "shadow" }, tier = "optional",
            source = { type = "craft", profession = "Tailoring" } },
        -- Back
        { id = 20428, common = true, sets = { "healing", "utility" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Caretaker's Cape (A); tier proposed
        { id = 20427, common = true, sets = { "healing", "utility" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Battle Healer's Cloak (H); tier proposed
        -- Heavy Woolen Cloak: the researcher's candidate for the Shadow back (missing-data-
        -- batch1.md, section 3; proposed there as want). Requires 16, bind on equip, Tailoring
        -- or auction house. Optional and in no set until Florin decides
        { id = 4311, slot = "BACK", source = { type = "craft", profession = "Tailoring" },
            status = "reported", tier = "optional" },
        -- Chest. Greater Stats, Major Intellect or Major Stamina: CONFLICTING
        -- Filigreed Pristine Gown; tier proposed
        { id = 253901, common = true, sets = { "healing", "utility", "shadow" }, tier = "must",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        { id = 286978, common = true, sets = { "healing" }, tier = "want",
            enchant = { id = 20025, common = true, status = "conflicting" } }, -- Rotmender's Garb; tier proposed
        -- Wrist
        { id = 1974, common = true, sets = { "healing", "utility", "shadow" }, tier = "must",
            enchant = { id = 23802, common = true },
            enchantFor = { shadow = { id = 1220624, common = true } } }, -- Mindthrust Bracers; tier proposed
        -- Tabitha's Cuffs (H). No step: optional; the Gear tab shows the cost (4,600); tier proposed
        { id = 251486, common = true, sets = { "shadow", "utility" }, tier = "optional",
            enchant = { id = 23802, common = true },
            enchantFor = { shadow = { id = 1220624, common = true } } },
        -- Hands
        { id = 253913, common = true, sets = { "healing", "utility", "shadow" }, tier = "must",
            enchant = { id = 25079, common = true },
            enchantFor = { shadow = { kind = "spell", id = 25073, status = "baseline" } } }, -- Pristine Gloves; tier proposed
        -- Tattered Mittens (H). No step: optional; the Gear tab shows the cost (5,600); tier proposed
        { id = 270030, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 25079, common = true } },
        -- Waist
        -- Pristine Sash; tier proposed
        { id = 253925, common = true, sets = { "healing", "utility", "shadow" }, tier = "must" },
        { id = 286980, common = true, sets = { "utility" }, tier = "optional" }, -- Rotmender's Sash; tier proposed
        -- Legs
        { id = 273289, common = true, sets = { "healing", "utility", "shadow" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Ogre Loincloth; tier proposed
        -- Pious Legwraps (A). No step: the chain from 965 to 981 is not listed; tier proposed
        { id = 10043, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 15389, common = true } },
        { id = 271207, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 15389, common = true } }, -- Rotmender's Leggings; tier proposed
        -- Feet
        { id = 271214, common = true, sets = { "healing", "shadow" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Rotmender's Treads; tier proposed
        { id = 19969, common = true, sets = { "utility" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        -- Finger (worn twice)
        -- Lorekeeper's Ring (A); tier proposed
        { id = 20431, common = true, sets = { "healing", "utility", "shadow" }, tier = "must" },
        -- Advisor's Ring (H); tier proposed
        { id = 20426, common = true, sets = { "healing", "utility", "shadow" }, tier = "must" },
        -- Black Pearl Ring; tier proposed
        { id = 6332, common = true, sets = { "healing", "utility" }, tier = "want" },
        -- Minor Channeling Ring (A); tier proposed
        { id = 1449, common = true, sets = { "healing", "shadow" }, tier = "want" },
        { id = 2933, common = true, sets = { "utility" }, tier = "want" }, -- Seal of Wrynn (A); tier proposed
        { id = 282283, common = true, sets = { "utility" }, tier = "want" }, -- Malignant Root (A); tier proposed
        -- Seal of Sylvanas (H). No step: with 1098 it leaves 700 XP at 18; tier proposed
        { id = 6414, common = true, sets = { "utility" }, tier = "optional" },
        -- Trinket (worn twice)
        -- Greater Insignia of the Alliance; tier proposed
        { id = 274445, common = true, sets = { "healing", "utility", "shadow" }, tier = "must" },
        -- Greater Insignia of the Horde; tier proposed
        { id = 274444, common = true, sets = { "healing", "utility", "shadow" }, tier = "must" },
        -- Minor Recombobulator; tier proposed
        { id = 4381, common = true, sets = { "healing", "utility", "shadow" }, tier = "want" },
        { id = 273298, common = true, sets = { "healing" }, tier = "optional" }, -- Lookie's Spyglass; tier proposed
        -- Main hand and two-hand
        { id = 2042, common = true, sets = { "healing", "utility" }, tier = "must",
            enchant = { id = 1248636, common = true } }, -- Staff of Westfall (A); tier proposed
        { id = 6631, common = true, sets = { "healing", "utility" }, tier = "must", needs = HORDE,
            enchant = { id = 1248636, common = true } }, -- Living Root (H); tier proposed
        -- Living Root (A): the file gives it a tier for the Horde only
        { id = 6631, common = true, sets = { "healing", "utility" }, needs = ALLIANCE,
            enchant = { id = 1248636, common = true } },
        { id = 1484, common = true, sets = { "shadow" }, tier = "want",
            enchant = { id = 1219580, common = true } }, -- Witching Stave; tier proposed
        { id = 6505, common = true, sets = { "shadow" }, tier = "optional", needs = HORDE,
            enchant = { id = 1219580, common = true } }, -- Crescent Staff (H); tier proposed
        -- Scepter of the Abandoned, one-hand; tier proposed
        { id = 271216, common = true, sets = { "shadow", "utility" }, tier = "optional" },
        -- Wand
        { id = 7001, common = true, sets = { "healing", "utility", "shadow" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 } }, -- Gravestone Scepter (A); tier proposed
        { id = 7001, common = true, sets = { "healing", "utility", "shadow" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 } }, -- Gravestone Scepter (H); tier proposed
        -- Greater Magic Wand, until the Scepter; tier proposed
        { id = 11288, common = true, sets = { "healing", "utility", "shadow" }, tier = "want" },
        -- Spellcrafter Wand (A): Retrieval for Mauren (1078), level 17; tier proposed
        { id = 6677, common = true, sets = { "healing" }, tier = "want" },
        -- Charred Wand (H). No step: its quest, Dangerous! (567), needs level 19; tier proposed
        { id = 5250, common = true, sets = { "healing" }, tier = "optional" },
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [166] = "common", [65] = "common", [132] = "common", [135] = "common", [141] = "common",
        [142] = "common", [155] = "common",
        [6981] = "common", [3370] = "common", [3369] = "common",
        [1200] = "common", [1198] = "common", [6561] = "common",
        [95161] = "common", [92415] = "common",
        [373] = "common", [389] = "common", [391] = "common", [392] = "common", [393] = "common",
        [350] = "common", [2745] = "common", [2746] = "common", [434] = "common", [394] = "common",
        [395] = "common", [396] = "common",
        [256] = "common", [1098] = "common", [1014] = "common",
        [914] = "common", [886] = "common", [870] = "common", [877] = "common", [880] = "common",
        [1489] = "common", [1490] = "common",
        [92401] = "common", [1013] = "common", [981] = "common",
        [78150] = "common", [8221] = "common", [8225] = "common",

        -- The level 10 class quests (section 2.3): the only way to the racial spell. XP:
        -- missing-data-batch1.md, section 1.4 ([OOG], game data 1.60.1), REPORTED: none, but 210
        -- for the Night Elf's first quest. Quest level: the file calls them level 10 quests.
        -- Each has alternates, the same quest started at another trainer (94774 to 94779,
        -- 5635 to 5640, 94821 to 94826, 5628 and 5630 to 5633, 5654 to 5657, 5660 to 5663): a
        -- step waits for one ID, so after an alternate it needs Done by hand.
        -- The level 4 quests give a robe that is in no set: not here.
        [94773] = { level = 10, minLevel = 10, xp = { value = 0, status = "reported" } }, -- Human: Divine Grace
        [5634] = { level = 10, minLevel = 10, xp = { value = 0, status = "reported" } }, -- Dwarf: Desperate Prayer
        [94817] = { level = 10, minLevel = 10, xp = { value = 0, status = "reported" } }, -- Gnome: Confounding Flash
        [5629] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } }, -- Night Elf: Returning Home
        -- Night Elf: Stars of Elune (teaches Starshards)
        [5627] = { level = 10, minLevel = 10, xp = { value = 0, status = "reported" } },
        [5652] = { level = 10, minLevel = 10, xp = { value = 0, status = "reported" } }, -- Troll: Hex of Weakness
        [5658] = { level = 10, minLevel = 10, xp = { value = 0, status = "reported" } }, -- Undead: Touch of Weakness

        -- The two wands' quests (common rows; missing-data-batch1.md, section 1.1). Dangerous!
        -- (567) needs level 19: no step, the Gear tab shows the cost
        [1078] = "common", [567] = "common",
    },

    -- The quests that give a Warsong Gulch Mark of Honor: 8567 and 8569 for the Alliance,
    -- 8568 and 8570 for the Horde. UNVERIFIED: their XP at level 19 is not measured; they
    -- stay on the list until it is (Florin, 28 December 2026). After them, the Warsong
    -- hand-ins a level 10 to 19 can take (missing-data-batch1.md, section 1.3, REPORTED):
    -- the marks hand-ins 8289, 8290 and 8372 (Alliance, 1,450 XP), 8295, 8296 and 8368
    -- (Horde, 725 XP), and Battle of Warsong Gulch, 8268 (Alliance) and 8266 (Horde).
    neverTurnIn = { 8567, 8569, 8568, 8570, 8289, 8290, 8372, 8295, 8296, 8368, 8268, 8266 },

    dungeons = {
        WC = "common",
        DM = "common",
        SFK = "common",
        BFD = "common",
        Stockade = "common",
        ["Ruins of Lordaeron"] = "common",
    },

    -- The research has no route, so a step's phase is its quest's minimum level or its
    -- item's required level. Without either, the level is a proposal, marked "level
    -- proposed": a quest before a gear quest takes that quest's level, the rest is said at
    -- the step or is 18.
    -- Everything done inside a dungeon, and the quests that lead only to one, need a carry.
    -- A step can ask for one set only: gear for both healer sets asks for "healing".
    -- Quest names in notes show until the game gives the title.
    steps = {
        -- Training (section 2.1) is added below, once per faction.

        -- The racial spell, by race. The race words are what UnitRace should give (UNVERIFIED
        -- ID02). Whether the quest is more than a talk is not known (U3).
        { id = "human-94773", type = "quest", quest = 94773, phase = 10,
            needs = { race = "Human" },
            note = "Divine Grace",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 49.6, y = 44.7, status = "reported",
                    place = "Cathedral of Light", npc = "High Priestess Laurena" },
            } },
        { id = "dwarf-5634", type = "quest", quest = 5634, phase = 10,
            needs = { race = "Dwarf" },
            note = "Desperate Prayer",
            location = {
                { point = "turnin", zone = "Ironforge", x = 25.6, y = 9.0, status = "reported",
                    place = "Mystic Ward", npc = "High Priest Rohan" },
            } },
        { id = "gnome-94817", type = "quest", quest = 94817, phase = 10,
            needs = { race = "Gnome" },
            note = "Confounding Flash",
            location = {
                { point = "turnin", zone = "Ironforge", status = "reported",
                    place = "Mystic Ward", npc = "High Priestess Mims" },
            } },
        { id = "nightelf-5629", type = "quest", quest = 5629, phase = 10,
            needs = { race = "NightElf" },
            note = "Returning Home",
            location = {
                { point = "giver", zone = "Teldrassil", x = 55.6, y = 56.8, status = "reported",
                    npc = "Laurna Morninglight" },
                { point = "turnin", zone = "Darnassus", x = 39.5, y = 81.2, status = "reported",
                    place = "Temple of the Moon", npc = "Priestess Alathea" },
            } },
        { id = "nightelf-5627", type = "quest", quest = 5627, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-5629" },
            note = "Stars of Elune (teaches Starshards)",
            location = {
                { point = "turnin", zone = "Darnassus", x = 38.9, y = 81.0, status = "reported",
                    place = "Temple of the Moon", npc = "Priestess Alathea" },
            } },
        { id = "troll-5652", type = "quest", quest = 5652, phase = 10,
            needs = { race = "Troll" },
            note = "Hex of Weakness",
            location = {
                { point = "turnin", zone = "Orgrimmar", x = 35.7, y = 87.5, status = "reported",
                    place = "Valley of Spirits", npc = "Ur'kyo" },
            } },
        { id = "undead-5658", type = "quest", quest = 5658, phase = 10,
            needs = { race = "Scourge" },
            note = "Touch of Weakness",
            location = {
                { point = "turnin", zone = "Undercity", x = 49.6, y = 17.2, status = "reported",
                    place = "War Quarter", npc = "Aelthalyste" },
            } },

        -- Professions (section 8): Tailoring first, for the bind on pickup pieces, then
        -- Engineering in its place. A proposal: whether the pieces stay wearable is not checked.
        -- level proposed:
        { id = "prof-learn-tailoring", type = "train", phase = 10, doneWhen = { learned = { "Tailoring" } },
            note = "Learn Tailoring. It is for the three Pristine pieces and is dropped later." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-tailoring-85", type = "note", phase = 10, doneWhen = { profession = "Tailoring", rank = 85 },
            after = { "prof-learn-tailoring" },
            note = "Tailoring to 85: the gown and the gloves need 75, the sash 85. Patterns: a "
                .. "vendor sells the gloves' and the sash's, the gown's is a drop; which vendor "
                .. "and where is not known." },
        { id = "craft-pristine-gown", type = "craft", item = 253901, phase = 15,
            after = { "prof-tailoring-85" },
            note = "Filigreed Pristine Gown: Tailoring 75. Bind on pickup, so make it yourself. "
                .. "Materials: 8 Bolt of Woolen Cloth, 4 Fine Thread, 1 Cerulean Dye, 2 Pristine "
                .. "Leather." },
        { id = "craft-pristine-gloves", type = "craft", item = 253913, phase = 15,
            after = { "prof-tailoring-85" },
            note = "Pristine Gloves: Tailoring 75. Bind on pickup, so make them yourself. "
                .. "Materials: 6 Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Pristine "
                .. "Leather." },
        { id = "craft-pristine-sash", type = "craft", item = 253925, phase = 17,
            after = { "prof-tailoring-85" },
            note = "Pristine Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 2 Cerulean Dye, 3 Pristine Leather." },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 17,
            needs = { set = "shadow" },
            after = { "prof-tailoring-85" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so before Tailoring is "
                .. "dropped, or from the auction house. The level to wear them is not known." },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 17, manual = true,
            after = { "craft-pristine-gown", "craft-pristine-gloves", "craft-pristine-sash",
                "craft-double-stitched-shoulders" },
            note = "Read the tooltips of the three Pristine pieces. If one has a line 'Requires "
                .. "Tailoring', keep Tailoring and skip the next step." },
        -- level proposed:
        { id = "prof-drop-tailoring", type = "note", phase = 17, doneWhen = { dropped = "Tailoring" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Tailoring until test 239 (briefs, RUN-test-list) shows "
                .. "that the crafted pieces stay wearable without it. A proposal, not checked. "
                .. "Unlearning cannot be undone: every Tailoring recipe is lost." },
        -- level proposed:
        { id = "prof-learn-engineering", type = "train", phase = 17, doneWhen = { learned = { "Engineering" } },
            after = { "prof-drop-tailoring" },
            note = "Learn Engineering." },
        -- level proposed:
        { id = "prof-engineering-150", type = "note", phase = 17,
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            after = { "prof-learn-engineering" },
            note = "Engineering to 150, the cap at 19 (Expert needs level 20): Shadow Goggles need "
                .. "120, Big Bronze Bomb and Minor Recombobulator 140, Explosive Sheep 150." },

        -- Horde: Crescent Staff (section 5). The chain is only for it, so it has its conditions.
        { id = "barrens-886", type = "quest", quest = 886, phase = 10,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            note = "The Barrens Oases" },
        { id = "barrens-870", type = "quest", quest = 870, phase = 10,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            after = { "barrens-886" },
            note = "Leaders of the Fang, quest 2 of 7" },
        { id = "barrens-877", type = "quest", quest = 877, phase = 10,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            after = { "barrens-870" },
            note = "Leaders of the Fang, quest 3 of 7" },
        { id = "barrens-880", type = "quest", quest = 880, phase = 10,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            after = { "barrens-877" },
            note = "Leaders of the Fang, quest 4 of 7" },
        { id = "barrens-1489", type = "quest", quest = 1489, phase = 12,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            after = { "barrens-880" },
            note = "Hamuul Runetotem" },
        { id = "barrens-1490", type = "quest", quest = 1490, phase = 12,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            after = { "barrens-1489" },
            note = "Nara Wildmane",
            location = {
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        { id = "barrens-914", type = "quest", quest = 914, phase = 15,
            needs = { faction = "Horde", carry = true, set = "shadow" },
            after = { "barrens-1490" },
            note = "Leaders of the Fang",
            location = {
                { point = "giver", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        -- Both: Talbar Mantle (section 5). Falla Sagewind is found after The Glowing Shard
        { id = "wc-6981", type = "quest", quest = 6981, phase = 15,
            needs = { carry = true, set = "healing" },
            note = "The Glowing Shard (the item drops from Mutanus, Wailing Caverns)",
            location = {
                { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
                    place = "Ratchet", npc = "Sputtervalve" },
            } },
        { id = "wc-3370", type = "quest", quest = 3370, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Darnassus", x = 35.4, y = 8.4, status = "reported",
                    npc = "Mathrengyl Bearwalker" },
            } },
        { id = "wc-3369", type = "quest", quest = 3369, phase = 15,
            needs = { faction = "Horde", carry = true, set = "healing" },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Thunder Bluff", x = 78, y = 28, status = "baseline",
                    place = "Elder Rise", npc = "Hamuul Runetotem" },
            } },
        -- Alliance: Staff of Westfall (section 5). Positions here, in the Seal of Wrynn chain and
        -- at Blackfathom Deeps: hunter-19-alliance, section 5.1
        { id = "westfall-65", type = "quest", quest = 65, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            note = "The Defias Brotherhood, quest 1 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
            } },
        { id = "westfall-132", type = "quest", quest = 132, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            after = { "westfall-65" },
            note = "The Defias Brotherhood, quest 2 of 7",
            location = {
                { point = "giver", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-135", type = "quest", quest = 135, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            after = { "westfall-132" },
            note = "The Defias Brotherhood, quest 3 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "westfall-141", type = "quest", quest = 141, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            after = { "westfall-135" },
            note = "The Defias Brotherhood, quest 4 of 7",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-142", type = "quest", quest = 142, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            after = { "westfall-141" },
            note = "The Defias Brotherhood, quest 5 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-155", type = "quest", quest = 155, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
            after = { "westfall-142" },
            note = "The Defias Brotherhood, quest 6 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 55.7, y = 47.5, status = "reported",
                    npc = "The Defias Traitor" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-166", type = "quest", quest = 166, phase = 14,
            needs = { faction = "Alliance", carry = true, set = "healing" },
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
            needs = { faction = "Alliance", carry = true, set = "utility" },
            note = "Remember That I Love You, quest 1 of 2",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
            } },
        { id = "lordaeron-95161", type = "quest", quest = 95161, phase = 15,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "lordaeron-92415" },
            note = "Remember That I Love You, quest 2 of 2",
            location = {
                { point = "giver", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
                { point = "turnin", zone = "Duskwood", x = 73.0, y = 44.4, status = "reported",
                    place = "Darkshire", npc = "Avette Fellwood" },
            } },
        -- Alliance: Seal of Wrynn, only for the utility set (section 5, "XP consequences"). The
        -- first item drops from Edwin VanCleef, and quest 3 is inside the Stockade
        { id = "wrynn-373", type = "quest", quest = 373, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            note = "Seal of Wrynn, quest 1 of 12",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-389", type = "quest", quest = 389, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-373" },
            note = "Seal of Wrynn, quest 2 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
            } },
        { id = "wrynn-391", type = "quest", quest = 391, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-389" },
            note = "Seal of Wrynn, quest 3 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
                { point = "turnin", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
            } },
        { id = "wrynn-392", type = "quest", quest = 392, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-391" },
            note = "Seal of Wrynn, quest 4 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-393", type = "quest", quest = 393, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-392" },
            note = "Seal of Wrynn, quest 5 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "wrynn-350", type = "quest", quest = 350, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-393" },
            note = "Seal of Wrynn, quest 6 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
            } },
        { id = "wrynn-2745", type = "quest", quest = 2745, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-350" },
            note = "Seal of Wrynn, quest 7 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
                { point = "turnin", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
            } },
        { id = "wrynn-2746", type = "quest", quest = 2746, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-2745" },
            note = "Seal of Wrynn, quest 8 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
                { point = "turnin", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
            } },
        { id = "wrynn-434", type = "quest", quest = 434, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-2746" },
            note = "Seal of Wrynn, quest 9 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
                { point = "turnin", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
            } },
        { id = "wrynn-394", type = "quest", quest = 394, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-434" },
            note = "Seal of Wrynn, quest 10 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "wrynn-395", type = "quest", quest = 395, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-394" },
            note = "Seal of Wrynn, quest 11 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-396", type = "quest", quest = 396, phase = 16,
            needs = { faction = "Alliance", carry = true, set = "utility" },
            after = { "wrynn-395" },
            note = "Seal of Wrynn, quest 12 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 80.1, y = 38.2, status = "reported",
                    npc = "Lady Katrana Prestor" },
            } },
        -- Alliance: Spellcrafter Wand. The quest is level 26: its enemies may give kill XP,
        -- which is free before 19. Step proposed on 28 December 2026
        { id = "stormwind-1078", type = "quest", quest = 1078, phase = 17,
            needs = { faction = "Alliance", set = "healing" },
            note = "Retrieval for Mauren (Spellcrafter Wand)",
            location = {
                { point = "giver", zone = "Stormwind City", x = 53.0, y = 86.6, status = "reported",
                    npc = "Collin Mauren" },
                { point = "turnin", zone = "Stormwind City", x = 53.0, y = 86.6, status = "reported",
                    npc = "Collin Mauren" },
            } },
        -- Alliance: Minor Channeling Ring
        { id = "modan-256", type = "quest", quest = 256, phase = 17,
            needs = { faction = "Alliance" },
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
        { id = "buy-greater-magic-wand", type = "buy", item = 11288, phase = 13,
            needs = { gold = "some" },
            note = "Greater Magic Wand: from an enchanter or the auction house. For the levels "
                .. "before Gravestone Scepter." },
        { id = "dungeon-sorcerer-collar", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true } },
        { id = "buy-mindthrust-bracers", type = "buy", item = 1974, phase = 17,
            needs = { gold = "some" } },
        { id = "dungeon-ogre-loincloth", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "buy-witching-stave", type = "buy", item = 1484, phase = 17,
            needs = { gold = "some", set = "shadow" } },
        { id = "buy-rotmenders-sash", type = "buy", item = 286980, phase = 17,
            needs = { gold = "some", set = "utility" } },
        { id = "dungeon-rotmenders-leggings", type = "dungeon", item = 271207, phase = 17,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "utility" } },
        { id = "dungeon-scepter-of-the-abandoned", type = "dungeon", item = 271216, phase = 17,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true } },

        -- Level 18
        { id = "dungeon-living-root", type = "dungeon", item = 6631, phase = 18, dungeon = "WC",
            needs = { faction = "Horde", carry = true, set = "healing" } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true, set = "healing" } },
        { id = "buy-rotmenders-garb", type = "buy", item = 286978, phase = 18,
            needs = { gold = "some", set = "healing" } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            needs = { set = "healing" },
            after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
        { id = "rep-caretakers-cape", type = "item", item = 20428, phase = 18,
            needs = { faction = "Alliance", set = "healing" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18,
            needs = { faction = "Horde", set = "healing" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-lorekeepers-ring", type = "item", item = 20431, phase = 18,
            needs = { faction = "Alliance" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18,
            needs = { faction = "Horde" },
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
            needs = { set = "utility" } },

        -- The level 18 quests, then the trade whose XP is not known
        { id = "bfd-6561", type = "quest", quest = 6561, phase = 18, needs = { faction = "Horde", carry = true },
            note = "Blackfathom Villainy",
            location = {
                { point = "turnin", zone = "Thunder Bluff", x = 71, y = 34, status = "baseline",
                    place = "Elder Rise", npc = "Bashana Runetotem" },
            } },
        { id = "silverpine-1098", type = "quest", quest = 1098, phase = 18,
            needs = { faction = "Horde", carry = true, set = "healing" },
            note = "Deathstalkers in Shadowfang",
            location = {
                { point = "giver", zone = "Silverpine Forest", status = "reported",
                    place = "The Sepulcher", npc = "High Executor Hadrec" },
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
            needs = { faction = "Alliance", set = "utility" },
            note = "Malignant Root: trade Rotheap Innards to Rethiel the Greenwarden. The Innards "
                .. "can be bought. One per character; whether the trade gives XP is not known.",
            location = {
                { point = "vendor", zone = "Wetlands", x = 56.4, y = 40.5, status = "reported",
                    npc = "Rethiel the Greenwarden" },
            } },
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "bfd-6561", "silverpine-1098", "bfd-1200", "trade-malignant-root" } },

        -- Left for the target level: what needs 19 to equip. Nothing here is a quest (section 5).
        { id = "dungeon-rotmenders-treads", type = "dungeon", item = 271214, phase = 19, atTarget = true,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true },
            note = "Enter the Ruins of Lordaeron once before you reach 19: the discovery XP would "
                .. "come out of level 19. The enemies' levels are not known: a level 60 helper is "
                .. "safe." },
        { id = "buy-reinforced-woolen-shoulders", type = "buy", item = 4315, phase = 19, atTarget = true,
            needs = { gold = "some" } },
        { id = "buy-black-pearl-ring", type = "buy", item = 6332, phase = 19, atTarget = true,
            needs = { gold = "some", set = "healing" } },
    },

    -- Section 9.2: common rows. The file gives no counts, so each is wanted once. No buff IDs
    -- are known.
    prep = {
        professions = {},
        consumables = {
            { item = 3385, common = true },
            { item = 929, common = true },
            { item = 250933, common = true },
            { item = 2459, common = true },
            { item = 20744, common = true },
            { item = 3389, common = true },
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

-- Training (section 2.1): one step per level with something to train, for each faction,
-- because a step has one place and the trainers differ. The place is a trainer in a capital
-- (section 2.2); any priest trainer without the file's star does as well. Known, so not here:
-- Lesser Heal, Smite. Power Word: Fortitude is known or trained at 1: the file does not say.
-- Ranks are listed, not checked. The racial spell's rank 2 at 18 is the Alliance's only, and
-- not the Gnome's.
local TRAINING = {
    { level = 1, spells = { "Power Word: Fortitude" } },
    { level = 4, spells = { "Shadow Word: Pain" }, ranks = { "Lesser Heal rank 2" } },
    { level = 6, spells = { "Power Word: Shield" }, ranks = { "Smite rank 2" } },
    { level = 8, spells = { "Renew", "Fade" } },
    { level = 10, spells = { "Mind Blast", "Resurrection" },
        ranks = { "Lesser Heal rank 3", "Shadow Word: Pain rank 2" } },
    { level = 12, spells = { "Inner Fire" },
        ranks = { "Power Word: Fortitude rank 2", "Power Word: Shield rank 2" } },
    { level = 14, spells = { "Psychic Scream", "Cure Disease" }, ranks = { "Renew rank 2", "Smite rank 3" } },
    { level = 16, spells = { "Heal" }, ranks = { "Mind Blast rank 2" } },
    { level = 18, spells = { "Dispel Magic" }, ranks = { "Power Word: Shield rank 3", "Shadow Word: Pain rank 3" },
        allianceRanks = { "Power Word: Shield rank 3", "Shadow Word: Pain rank 3",
            "Divine Grace rank 2 (Human)", "Desperate Prayer rank 2 (Dwarf)", "Starshards rank 2 (Night Elf)" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 49.6, y = 45.2, status = "reported",
            place = "Cathedral of Light", npc = "Brother Joshua" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Orgrimmar", x = 35.7, y = 87.5, status = "reported",
            place = "Valley of Spirits", npc = "Ur'kyo" },
    } },
}
local place = 0 -- before the other steps, so training comes first at its level
for _, trainer in ipairs(TRAINERS) do
    for _, training in ipairs(TRAINING) do
        place = place + 1
        table.insert(pack.steps, place, {
            id = ("train-%s-%d"):format(trainer.id, training.level), type = "train", phase = training.level,
            needs = trainer.needs, spells = training.spells,
            ranks = trainer.id == "alliance" and training.allianceRanks or training.ranks,
            location = trainer.location,
        })
    end
end

ns.RegisterPack(pack)
