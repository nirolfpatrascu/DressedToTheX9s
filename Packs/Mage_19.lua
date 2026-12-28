-- Mage 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: mage-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md.
-- XP that is not measured or confirmed is planned at the highest reported value; where
-- no file has a value xp is unknown, and the ledger shows every row after it as unknown
-- until it is turned in.
--
-- Three roles, one per school (Florin, 28 December 2026): Setup asks once, and the route
-- asks for that school's crafted gown, gloves and sash only. Frost comes first: only its
-- build is published for 10 talent points (section 3). Flag carrying is in every role.
-- Utility is "the same school gear with more Stamina" (section 4), so each role has its
-- own Utility set. The file lists crafted pieces for Frost's only; that Fire and Arcane
-- wear their own school's is a proposal.
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md
--                     lists them
-- No item has best: within a slot the must items come first, and the first item is the
-- pick. The two guides disagree on many slots, so the order is a proposal.
-- Mages are Human, Gnome or High Order Skyborne; Orc, Troll or Undead (section 1). No class
-- quest up to 19 gives a spell or an item of a set (section 2.3), so none is here.

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "mage-19",
    schema = 1,
    title = "Mage 19 (Horde and Alliance)",
    class = "MAGE",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 13.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "frost", title = "Frost damage" },
        { id = "fire", title = "Fire damage" },
        { id = "arcane", title = "Arcane damage" },
        { id = "utility", title = "Utility (Frost)" },
        { id = "utility-fire", title = "Utility (Fire)" },
        { id = "utility-arcane", title = "Utility (Arcane)" },
        { id = "flag", title = "Flag carrying" },
    },
    roles = {
        { id = "frost", title = "Damage (Frost)", sets = { "frost", "utility", "flag" } },
        { id = "fire", title = "Damage (Fire)", sets = { "fire", "utility-fire", "flag" } },
        { id = "arcane", title = "Damage (Arcane)", sets = { "arcane", "utility-arcane", "flag" } },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label. One enchant fits a
    -- row: an item several sets use has the one of its first set.
    items = {
        -- Head
        { id = 19972, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "frost", "fire", "arcane" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 273457, common = true, sets = { "frost", "fire", "arcane" }, tier = "must",
            enchant = { id = 1249057, common = true } }, -- Sorcerer Collar; tier proposed
        { id = 279870, common = true, sets = { "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "want", enchant = { id = 1249057, common = true } }, -- Tarnished Locket (A); tier proposed
        -- Scholarly Pendant. No step: as in the other packs; tier proposed
        { id = 277203, common = true, sets = { "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "want", enchant = { id = 1249057, common = true } },
        -- Shoulder
        -- Double-Stitched Woolen Shoulders; tier proposed
        { id = 4314, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "must",
            source = { type = "craft", profession = "Tailoring" } },
        -- Reinforced Woolen Shoulders; tier proposed
        { id = 4315, common = true, sets = { "frost", "fire", "arcane" }, tier = "want" },
        { id = 17695, common = true, sets = { "utility", "utility-fire", "utility-arcane" },
            tier = "optional" }, -- Chestnut Mantle (H). No step: no minimum level, no XP; tier proposed
        -- Back
        { id = 6632, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane" },
            tier = "must", enchant = { id = 20014, common = true } }, -- Feyscale Cloak; tier proposed
        { id = 6629, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20014, common = true } }, -- Sporid Cape; tier proposed
        -- Watcher's Cape of Frozen or Fiery Wrath. No step; tier proposed
        { id = 14179, common = true, sets = { "frost", "fire" }, tier = "optional",
            enchant = { id = 20014, common = true } },
        -- Chest. The enchant: +10 Stamina in one guide, others in the other
        { id = 253903,
            slot = "CHEST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "frost", "utility" }, tier = "must",
            enchant = { id = 20026, common = true, status = "conflicting" } }, -- Filigreed Silky Gown; tier proposed
        { id = 253905,
            slot = "CHEST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "fire", "utility-fire" }, tier = "must",
            enchant = { id = 20026, common = true, status = "conflicting" } }, -- Filigreed Flame Gown; tier proposed
        { id = 253909,
            slot = "CHEST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "arcane", "utility-arcane" }, tier = "must",
            enchant = { id = 20026, common = true, status = "conflicting" } }, -- Filigreed Pearly Gown; tier proposed
        { id = 6226, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20026, common = true, status = "conflicting" } }, -- Bloody Apron; tier proposed
        -- Rotmender's Garb. No step; tier proposed
        { id = 286978, common = true, sets = { "arcane" }, tier = "optional",
            enchant = { id = 20026, common = true, status = "conflicting" } },
        -- Wrist
        -- Mindthrust Bracers; tier proposed
        { id = 1974, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane" },
            tier = "must", enchant = { id = 20011, common = true, status = "conflicting" } },
        -- Tabitha's Cuffs (H); tier proposed
        { id = 251486, common = true, sets = { "flag", "utility", "utility-fire", "utility-arcane" },
            tier = "want", enchant = { id = 20011, common = true, status = "conflicting" } },
        -- Greenweave Bracers of Stamina; tier proposed
        { id = 9768, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20011, common = true, status = "conflicting" } },
        -- Hands. The enchants for Fire and Arcane have no ID
        { id = 253915,
            slot = "HANDS", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "frost", "utility" }, tier = "must",
            enchant = { kind = "spell", id = 25074, status = "reported" } }, -- Silky Gloves; tier proposed
        { id = 253917,
            slot = "HANDS", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "fire", "utility-fire" }, tier = "must" }, -- Flame Gloves; tier proposed
        { id = 253921,
            slot = "HANDS", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "arcane", "utility-arcane" }, tier = "must" }, -- Pearly Gloves; tier proposed
        { id = 270030, common = true, sets = { "flag" }, tier = "want" }, -- Tattered Mittens (H); tier proposed
        { id = 4768, slot = "HANDS", source = { type = "world" }, status = "reported",
            sets = { "flag" }, tier = "optional" }, -- Adept's Gloves; tier proposed
        -- Rotmender's Gloves. No step; tier proposed
        { id = 286979, common = true, sets = { "arcane" }, tier = "optional" },
        -- Jutebraid Gloves (H). No step: optional. Horde Presence (3514, level 30, elite) after
        -- The Runed Scroll (3513): 5,500 XP together, shown on the Gear tab; tier proposed
        { id = 10654, common = true, sets = { "arcane" }, tier = "optional" },
        -- Waist
        { id = 253927,
            slot = "WAIST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "frost", "utility" }, tier = "must" }, -- Silky Sash; tier proposed
        { id = 253929,
            slot = "WAIST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "fire", "utility-fire" }, tier = "must" }, -- Flame Sash; tier proposed
        { id = 253933,
            slot = "WAIST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "arcane", "utility-arcane" }, tier = "must" }, -- Pearly Sash; tier proposed
        { id = 286980, common = true, sets = { "flag", "arcane" }, tier = "want" }, -- Rotmender's Sash; tier proposed
        -- Legs. Gravestone Scepter and Dark Ritual Leggings are one choice
        { id = 12987, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane" },
            tier = "must", enchant = { id = 15389, common = true } }, -- Darkweave Breeches; tier proposed
        -- Pious Legwraps (A). No step: its chain from 965 is not listed; tier proposed
        { id = 10043, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } },
        { id = 271207, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Rotmender's Leggings; tier proposed
        { id = 270031, common = true, sets = { "utility", "utility-fire", "utility-arcane" },
            tier = "optional", needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (A); tier proposed
        { id = 270031, common = true, sets = { "utility", "utility-fire", "utility-arcane" },
            tier = "optional", needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 15389, common = true } }, -- Dark Ritual Leggings (H); tier proposed
        -- Feet
        { id = 19969, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        { id = 271214, common = true,
            sets = { "arcane", "fire", "utility", "utility-fire", "utility-arcane" }, tier = "want",
            enchant = { id = 1328948, common = true } }, -- Rotmender's Treads; tier proposed
        -- Flame Boots. No step; tier proposed
        { id = 253893,
            slot = "FEET", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "fire" }, tier = "optional", enchant = { id = 1328948, common = true } },
        -- Silky Boots. No step; tier proposed
        { id = 253891,
            slot = "FEET", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "frost" }, tier = "optional", enchant = { id = 1328948, common = true } },
        -- Incinerator's Boots (A). No step: optional. WANTED: Incinerator Gar'im (95999, level 28,
        -- elite, Alliance), 2,550 XP, shown on the Gear tab; tier proposed
        { id = 277218, slot = "FEET", source = { type = "quest", quest = 95999 }, status = "reported",
            needs = ALLIANCE,
            sets = { "arcane" }, tier = "optional", enchant = { id = 1328948, common = true } },
        -- Finger (worn twice)
        { id = 20431, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "must" }, -- Lorekeeper's Ring (A); tier proposed
        { id = 20426, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "must" }, -- Advisor's Ring (H); tier proposed
        -- Seal of Sylvanas (H); tier proposed
        { id = 6414, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "want" },
        -- Malignant Root (A); tier proposed
        { id = 282283, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "want" },
        -- Minor Channeling Ring (A); tier proposed
        { id = 1449, common = true, sets = { "frost", "fire", "arcane" }, tier = "want" },
        { id = 284715, common = true, sets = { "flag" }, tier = "want" }, -- First Mate Band; tier proposed
        { id = 2933, common = true, sets = { "utility", "utility-fire", "utility-arcane" },
            tier = "optional" }, -- Seal of Wrynn (A). No steps: 12 quests; tier proposed
        -- Trinket (worn twice)
        { id = 274445, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "must" }, -- Greater Insignia of the Alliance; tier proposed
        { id = 274444, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "must" }, -- Greater Insignia of the Horde; tier proposed
        { id = 4381, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "want" }, -- Minor Recombobulator; tier proposed
        { id = 273298, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "optional" }, -- Lookie's Spyglass; tier proposed
        -- Main hand and two-hand. The staff enchant: +22 Intellect or Spellblasting, by guide
        { id = 6505, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane" },
            tier = "must", needs = HORDE,
            enchant = { id = 23804, common = true, status = "conflicting" } }, -- Crescent Staff (H); tier proposed
        { id = 5201, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane" },
            tier = "must", needs = ALLIANCE,
            enchant = { id = 23804, common = true, status = "conflicting" } }, -- Emberstone Staff (A); tier proposed
        -- Emberstone Staff (H). No step; tier proposed
        { id = 5201, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane" },
            tier = "optional", needs = HORDE,
            enchant = { id = 23804, common = true, status = "conflicting" } },
        { id = 271215,
            slot = "MAINHAND", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" }, status = "reported",
            sets = { "frost" }, tier = "want",
            enchant = { id = 23804, common = true, status = "conflicting" } }, -- Coldspire Staff; tier proposed
        -- Staff of Westfall (A). No steps: 9,750 XP; tier proposed
        { id = 2042, common = true, sets = { "arcane" }, tier = "optional",
            enchant = { id = 23804, common = true, status = "conflicting" } },
        { id = 271204, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 23804, common = true } }, -- Meathook Slicer; tier proposed
        -- Ranged: wands
        { id = 7001, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 } }, -- Gravestone Scepter (A); tier proposed
        { id = 7001, common = true,
            sets = { "frost", "utility", "utility-fire", "utility-arcane", "flag" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 } }, -- Gravestone Scepter (H); tier proposed
        { id = 12984, slot = "RANGED", source = { type = "world" }, status = "reported",
            sets = { "arcane" }, tier = "want" }, -- Skycaller; tier proposed
        -- Sizzle Stick; tier proposed
        { id = 8071, slot = "RANGED", source = { type = "quest", quest = 1487 }, status = "reported",
            sets = { "fire", "utility", "utility-fire", "utility-arcane" }, tier = "want" },
        { id = 11288, common = true,
            sets = { "frost", "fire", "arcane", "utility", "utility-fire", "utility-arcane", "flag" },
            tier = "want" }, -- Greater Magic Wand; tier proposed
        -- Branding Rod (H). No step: 12 quests; tier proposed
        { id = 5356, slot = "RANGED", source = { type = "quest", quest = 873 }, status = "reported",
            sets = { "fire" }, tier = "optional", needs = HORDE },
        -- Spellcrafter Wand (A). No step: optional. Retrieval for Mauren (1078), 2,100 XP; tier proposed
        { id = 6677, common = true, sets = { "frost" }, tier = "optional" },
        -- Charred Wand (H). No step: its quest, Dangerous! (567), needs level 19; tier proposed
        { id = 5250, common = true, sets = { "frost" }, tier = "optional" },
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [1200] = "common", [1198] = "common", [6561] = "common", [1014] = "common",
        [95161] = "common", [92415] = "common",
        [886] = "common", [870] = "common", [877] = "common", [880] = "common", [1489] = "common",
        [1490] = "common", [914] = "common",
        [1487] = "common", [256] = "common",
        [92401] = "common", [1013] = "common", [981] = "common",
        [6565] = "common", [166] = "common", [396] = "common",
        [78150] = "common", [8221] = "common", [8225] = "common",
        -- Dangerous! (567, Charred Wand; needs 19), WANTED: Incinerator Gar'im (95999,
        -- Incinerator's Boots) and Retrieval for Mauren (1078, Spellcrafter Wand): common
        -- rows, no steps, the Gear tab shows the cost
        [567] = "common", [95999] = "common", [1078] = "common",
        -- Horde Presence and the quest before it (common rows), for the cost of Jutebraid Gloves
        [3514] = "common", [3513] = "common",
        -- Isha Awak: 2,750 and 3,050 XP in old comments only
        [873] = { level = 27, xp = { status = "unknown" } }, -- Isha Awak (Branding Rod)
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

        -- Professions (section 8): Tailoring first, for the bind on pickup pieces, then
        -- Engineering in its place. A proposal: whether the pieces stay wearable is REPORTED.
        -- level proposed:
        { id = "prof-learn-tailoring", type = "train", phase = 10, doneWhen = { learned = { "Tailoring" } },
            note = "Learn Tailoring. It is for the crafted gown, gloves and sash of your school "
                .. "and is dropped later." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-tailoring-85", type = "note", phase = 10, doneWhen = { profession = "Tailoring", rank = 85 },
            after = { "prof-learn-tailoring" },
            note = "Tailoring to 85: the gown and the gloves need 75, the sash 85. A vendor sells "
                .. "the gloves' and the sash's patterns, the gown's is a drop; which vendor and "
                .. "where is not known. Silky is Frost, Flame is Fire, Pearly is Arcane." },
        -- Each school's pieces have a step for its damage set and one for its Utility set
        { id = "craft-silky-gown", type = "craft", item = 253903, phase = 15,
            needs = { set = "frost" },
            after = { "prof-tailoring-85" },
            note = "Filigreed Silky Gown: Tailoring 75. Bind on pickup, so make it yourself. Its "
                .. "materials are not known." },
        { id = "craft-silky-gown-utility", type = "craft", item = 253903, phase = 15,
            needs = { set = "utility" },
            after = { "prof-tailoring-85" },
            note = "Filigreed Silky Gown: Tailoring 75. Bind on pickup, so make it yourself. Its "
                .. "materials are not known." },
        { id = "craft-flame-gown", type = "craft", item = 253905, phase = 15,
            needs = { set = "fire" },
            after = { "prof-tailoring-85" },
            note = "Filigreed Flame Gown: Tailoring 75. Bind on pickup, so make it yourself. "
                .. "Materials: 8 Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Fire Oil." },
        { id = "craft-flame-gown-utility-fire", type = "craft", item = 253905, phase = 15,
            needs = { set = "utility-fire" },
            after = { "prof-tailoring-85" },
            note = "Filigreed Flame Gown: Tailoring 75. Bind on pickup, so make it yourself. "
                .. "Materials: 8 Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Fire Oil." },
        { id = "craft-pearly-gown", type = "craft", item = 253909, phase = 15,
            needs = { set = "arcane" },
            after = { "prof-tailoring-85" },
            note = "Filigreed Pearly Gown: Tailoring 75. Bind on pickup, so make it yourself. "
                .. "Materials: 8 Bolt of Woolen Cloth, 4 Fine Thread, 1 Cerulean Dye, 2 Small "
                .. "Lustrous Pearl." },
        { id = "craft-pearly-gown-utility-arcane", type = "craft", item = 253909, phase = 15,
            needs = { set = "utility-arcane" },
            after = { "prof-tailoring-85" },
            note = "Filigreed Pearly Gown: Tailoring 75. Bind on pickup, so make it yourself. "
                .. "Materials: 8 Bolt of Woolen Cloth, 4 Fine Thread, 1 Cerulean Dye, 2 Small "
                .. "Lustrous Pearl." },
        { id = "craft-silky-gloves", type = "craft", item = 253915, phase = 15,
            needs = { set = "frost" },
            after = { "prof-tailoring-85" },
            note = "Silky Gloves: Tailoring 75. Bind on pickup, so make it yourself. Materials: 6 "
                .. "Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Spider's Silk." },
        { id = "craft-silky-gloves-utility", type = "craft", item = 253915, phase = 15,
            needs = { set = "utility" },
            after = { "prof-tailoring-85" },
            note = "Silky Gloves: Tailoring 75. Bind on pickup, so make it yourself. Materials: 6 "
                .. "Bolt of Woolen Cloth, 4 Fine Thread, 2 Cerulean Dye, 2 Spider's Silk." },
        { id = "craft-flame-gloves", type = "craft", item = 253917, phase = 15,
            needs = { set = "fire" },
            after = { "prof-tailoring-85" },
            note = "Flame Gloves: Tailoring 75. Bind on pickup, so make it yourself. Materials: 6 "
                .. "Bolt of Woolen Cloth, 4 Fine Thread, 2 Fire Oil; the dye is not stated." },
        { id = "craft-flame-gloves-utility-fire", type = "craft", item = 253917, phase = 15,
            needs = { set = "utility-fire" },
            after = { "prof-tailoring-85" },
            note = "Flame Gloves: Tailoring 75. Bind on pickup, so make it yourself. Materials: 6 "
                .. "Bolt of Woolen Cloth, 4 Fine Thread, 2 Fire Oil; the dye is not stated." },
        { id = "craft-pearly-gloves", type = "craft", item = 253921, phase = 15,
            needs = { set = "arcane" },
            after = { "prof-tailoring-85" },
            note = "Pearly Gloves: Tailoring 75. Bind on pickup, so make it yourself. Materials: 6 "
                .. "Bolt of Woolen Cloth, 4 Fine Thread, 2 Small Lustrous Pearl; the dye is not "
                .. "stated." },
        { id = "craft-pearly-gloves-utility-arcane", type = "craft", item = 253921, phase = 15,
            needs = { set = "utility-arcane" },
            after = { "prof-tailoring-85" },
            note = "Pearly Gloves: Tailoring 75. Bind on pickup, so make it yourself. Materials: 6 "
                .. "Bolt of Woolen Cloth, 4 Fine Thread, 2 Small Lustrous Pearl; the dye is not "
                .. "stated." },
        { id = "craft-silky-sash", type = "craft", item = 253927, phase = 17,
            needs = { set = "frost" },
            after = { "prof-tailoring-85" },
            note = "Silky Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 2 Cerulean Dye, 3 Spider's Silk." },
        { id = "craft-silky-sash-utility", type = "craft", item = 253927, phase = 17,
            needs = { set = "utility" },
            after = { "prof-tailoring-85" },
            note = "Silky Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 2 Cerulean Dye, 3 Spider's Silk." },
        { id = "craft-flame-sash", type = "craft", item = 253929, phase = 17,
            needs = { set = "fire" },
            after = { "prof-tailoring-85" },
            note = "Flame Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 3 Fire Oil; the dye is not stated." },
        { id = "craft-flame-sash-utility-fire", type = "craft", item = 253929, phase = 17,
            needs = { set = "utility-fire" },
            after = { "prof-tailoring-85" },
            note = "Flame Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 3 Fire Oil; the dye is not stated." },
        { id = "craft-pearly-sash", type = "craft", item = 253933, phase = 17,
            needs = { set = "arcane" },
            after = { "prof-tailoring-85" },
            note = "Pearly Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 3 Small Lustrous Pearl; the dye is not "
                .. "stated." },
        { id = "craft-pearly-sash-utility-arcane", type = "craft", item = 253933, phase = 17,
            needs = { set = "utility-arcane" },
            after = { "prof-tailoring-85" },
            note = "Pearly Sash: Tailoring 85. Bind on pickup, so make it yourself. Materials: 4 "
                .. "Bolt of Silk Cloth, 4 Fine Thread, 3 Small Lustrous Pearl; the dye is not "
                .. "stated." },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 17,
            after = { "prof-tailoring-85" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so before Tailoring is "
                .. "dropped, or from the auction house. The level to wear them is not known." },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 17, manual = true,
            after = { "craft-silky-gown", "craft-silky-gown-utility", "craft-flame-gown",
                "craft-flame-gown-utility-fire", "craft-pearly-gown",
                "craft-pearly-gown-utility-arcane", "craft-silky-gloves",
                "craft-silky-gloves-utility", "craft-flame-gloves",
                "craft-flame-gloves-utility-fire", "craft-pearly-gloves",
                "craft-pearly-gloves-utility-arcane", "craft-silky-sash",
                "craft-silky-sash-utility", "craft-flame-sash", "craft-flame-sash-utility-fire",
                "craft-pearly-sash", "craft-pearly-sash-utility-arcane",
                "craft-double-stitched-shoulders" },
            note = "Read the tooltips of the crafted pieces. If one has a line 'Requires "
                .. "Tailoring', keep Tailoring and skip the next step." },
        -- level proposed:
        { id = "prof-drop-tailoring", type = "note", phase = 17, doneWhen = { dropped = "Tailoring" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Tailoring until test 264 (briefs, RUN-test-list) shows "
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

        -- Horde: Crescent Staff (section 5)
        { id = "barrens-886", type = "quest", quest = 886, phase = 10,
            needs = { faction = "Horde", carry = true },
            note = "The Barrens Oases" },
        { id = "barrens-870", type = "quest", quest = 870, phase = 10,
            needs = { faction = "Horde", carry = true },
            after = { "barrens-886" },
            note = "Leaders of the Fang, quest 2 of 7" },
        { id = "barrens-877", type = "quest", quest = 877, phase = 10,
            needs = { faction = "Horde", carry = true },
            after = { "barrens-870" },
            note = "Leaders of the Fang, quest 3 of 7" },
        { id = "barrens-880", type = "quest", quest = 880, phase = 10,
            needs = { faction = "Horde", carry = true },
            after = { "barrens-877" },
            note = "Leaders of the Fang, quest 4 of 7" },
        { id = "barrens-1489", type = "quest", quest = 1489, phase = 12,
            needs = { faction = "Horde", carry = true },
            after = { "barrens-880" },
            note = "Hamuul Runetotem" },
        { id = "barrens-1490", type = "quest", quest = 1490, phase = 12,
            needs = { faction = "Horde", carry = true },
            after = { "barrens-1489" },
            note = "Nara Wildmane",
            location = {
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        { id = "barrens-914", type = "quest", quest = 914, phase = 15,
            needs = { faction = "Horde", carry = true },
            after = { "barrens-1490" },
            note = "Leaders of the Fang",
            location = {
                { point = "giver", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        -- Both: Sizzle Stick
        { id = "wc-1487", type = "quest", quest = 1487, phase = 15,
            needs = { carry = true },
            note = "Deviate Eradication: kill 7 each of four Deviate types inside Wailing Caverns.",
            location = {
                { point = "giver", zone = "The Barrens", status = "reported",
                    place = "above the entrance of Wailing Caverns", npc = "Ebru" },
            } },
        -- Alliance: Tarnished Locket (section 5)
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
        -- Horde: Tabitha's Cuffs and Tattered Mittens (4,600 and 5,600 XP, REPORTED)
        { id = "silverpine-92401", type = "quest", quest = 92401, phase = 15,
            needs = { faction = "Horde" },
            note = "A Frightened Request. A dungeon quest: the Ruins of Lordaeron (reported).",
            location = {
                { point = "giver", zone = "Silverpine Forest", status = "reported",
                    place = "the Sepulcher", npc = "Tabitha Heartweaver" },
            } },
        { id = "sfk-1013", type = "quest", quest = 1013, phase = 16,
            needs = { faction = "Horde", carry = true, set = "flag" },
            note = "The Book of Ur, inside Shadowfang Keep",
            location = {
                { point = "giver", zone = "Undercity", status = "reported",
                    place = "the Apothecarium", npc = "Keeper Bel'dugur" },
            } },
        -- Alliance: Minor Channeling Ring (1,750 XP, REPORTED)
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
        { id = "item-adepts-gloves", type = "item", item = 4768, phase = 12,
            needs = { faction = "Alliance", set = "flag" },
            note = "Adept's Gloves drop from Elder Mystic Razorsnout, a rare (in the Barrens in "
                .. "Classic). Kill it before level 18: an open world kill gives XP." },
        { id = "buy-greater-magic-wand", type = "buy", item = 11288, phase = 13,
            needs = { gold = "some" },
            note = "Greater Magic Wand: from an enchanter or the auction house. For the levels "
                .. "before Gravestone Scepter." },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true } },
        { id = "dungeon-feyscale-cloak", type = "dungeon", item = 6632, phase = 16, dungeon = "WC",
            needs = { carry = true },
            note = "Feyscale Cloak drops from the Deviate Faerie Dragon, which is rare: expect "
                .. "several runs." },
        { id = "buy-skycaller", type = "buy", item = 12984, phase = 16,
            needs = { gold = "some", set = "arcane" } },
        { id = "dungeon-sorcerer-collar", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "buy-mindthrust-bracers", type = "buy", item = 1974, phase = 17,
            needs = { gold = "some" } },
        { id = "buy-darkweave-breeches", type = "buy", item = 12987, phase = 17,
            needs = { gold = "some" } },
        { id = "buy-rotmenders-sash", type = "buy", item = 286980, phase = 17,
            needs = { gold = "some" } },
        { id = "dungeon-rotmenders-leggings", type = "dungeon", item = 271207, phase = 17,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-emberstone-staff", type = "dungeon", item = 5201, phase = 17, dungeon = "DM",
            needs = { faction = "Alliance", carry = true } },
        -- level proposed:
        { id = "note-horde-arrive-at-18", type = "note", phase = 17, needs = { faction = "Horde", carry = true },
            doneWhen = { level = 18 },
            note = "Arrive at level 18 with as little XP in the bar as you can: Arugal Must Die (8,850) and "
                .. "Blackfathom Villainy (7,850) are planned at 16,700 XP, which leaves 2,700 of level 18 for the "
                .. "arrival." },

        -- Level 18
        -- level proposed:
        { id = "buy-greenweave-bracers", type = "buy", item = 9768, phase = 18,
            needs = { gold = "some" },
            note = "Greenweave Bracers have a random suffix: of Stamina for flag carrying. The "
                .. "level to wear them is not known." },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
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
        { id = "dungeon-coldspire-staff", type = "dungeon", item = 271215, phase = 19, atTarget = true,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "frost" },
            note = "Coldspire Staff, from Rath'mael in the Ruins of Lordaeron. Enter it once "
                .. "before you reach 19: the discovery XP would come out of level 19." },
        { id = "dungeon-bloody-apron", type = "dungeon", item = 6226, phase = 19, atTarget = true, dungeon = "SFK",
            needs = { carry = true },
            note = "Bloody Apron, from Razorclaw the Butcher in Shadowfang Keep. Enter it once "
                .. "before you reach 19: the discovery XP would come out of level 19." },
        { id = "buy-reinforced-woolen-shoulders", type = "buy", item = 4315, phase = 19, atTarget = true,
            needs = { gold = "some" } },
        { id = "dungeon-rotmenders-treads", type = "dungeon", item = 271214, phase = 19, atTarget = true,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true },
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
            { item = 250344, status = "reported" }, -- Elixir of Minor Spirit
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
-- Known, so not here: Fireball, Frost Armor. Study (97286) is left out: its level is CONFLICTING.
local TRAINING = {
    { level = 1, spells = { "Arcane Intellect" } },
    { level = 4, spells = { "Conjure Water", "Frostbolt" } },
    { level = 6, spells = { "Conjure Food", "Fire Blast", "Comprehend Scroll" },
        ranks = { "Fireball rank 2" } },
    { level = 8, spells = { "Arcane Missiles", "Polymorph" }, ranks = { "Frostbolt rank 2" } },
    { level = 10, spells = { "Frost Nova" }, ranks = { "Conjure Water rank 2", "Frost Armor rank 2" } },
    { level = 12, spells = { "Dampen Magic", "Slow Fall" },
        ranks = { "Conjure Food rank 2", "Fireball rank 3" } },
    { level = 14, spells = { "Arcane Explosion" },
        ranks = { "Arcane Intellect rank 2", "Frostbolt rank 3", "Fire Blast rank 2" } },
    { level = 16, spells = { "Flamestrike" }, ranks = { "Arcane Missiles rank 2" } },
    { level = 18, spells = { "Remove Lesser Curse", "Amplify Magic" }, ranks = { "Fireball rank 4" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 49.5, y = 86.0, status = "reported",
            place = "Mage Quarter", npc = "Jennea Cannon" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Orgrimmar", x = 39.0, y = 86.0, status = "reported",
            place = "Valley of Spirits", npc = "Uthel'nay" },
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
