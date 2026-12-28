-- Warlock 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: warlock-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md.
-- XP that is not measured or confirmed is planned at the highest reported value; where
-- no file has a value xp is unknown, and the ledger shows every row after it as unknown
-- until it is turned in.
--
-- Sets only, no roles: Affliction and Destruction wear the same gear (section 4). No source
-- publishes a flag carrier set for a warlock (section 3), so there is none.
-- XP RISK at 19: refilling Soul Shards (section 2.4). See note-soul-shards and
-- risk-soul-shards in the steps.
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md
--                     lists them
-- No item has best: within a slot the must items come first, and the first item is the
-- pick. The two guides disagree on many slots, so the order is a proposal.
-- Warlocks are Human or Gnome; Orc, Troll or Undead (section 1).

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "warlock-19",
    schema = 1,
    title = "Warlock 19 (Horde and Alliance)",
    class = "WARLOCK",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 12.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "damage", title = "Shadow damage" },
        { id = "utility", title = "Utility and sustain" },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label. One enchant fits a
    -- row: an item both sets use has the one of its first set.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 279870, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1249057, common = true } }, -- Tarnished Locket (A); tier proposed
        -- Scholarly Pendant (H). No step: as in the other packs; tier proposed
        { id = 277203, common = true, sets = { "damage", "utility" }, tier = "must", needs = HORDE,
            enchant = { id = 1249057, common = true } },
        -- Scholarly Pendant (A). No step; tier proposed
        { id = 277203, common = true, sets = { "damage", "utility" }, tier = "optional",
            needs = ALLIANCE, enchant = { id = 1249057, common = true } },
        { id = 273457, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 1249057, common = true } }, -- Sorcerer Collar; tier proposed
        -- Shoulder
        -- Double-Stitched Woolen Shoulders; tier proposed
        { id = 4314, common = true, sets = { "damage", "utility" }, tier = "must",
            source = { type = "craft", profession = "Tailoring" } },
        -- Reinforced Woolen Shoulders; tier proposed
        { id = 4315, common = true, sets = { "damage" }, tier = "want" },
        -- Chestnut Mantle (H). No step: no minimum level, no XP; tier proposed
        { id = 17695, common = true, sets = { "utility" }, tier = "optional" },
        -- Back
        { id = 6632, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20014, common = true } }, -- Feyscale Cloak; tier proposed
        { id = 14179, common = true, sets = { "damage" }, tier = "optional",
            enchant = { id = 20014, common = true } }, -- Watcher's Cape of Shadow Wrath. No step; tier proposed
        -- Chest
        { id = 253907,
            slot = "CHEST", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20025, common = true, status = "conflicting" } }, -- Filigreed Shadow Gown; tier proposed
        -- Ritual Shroud of Shadow Wrath. No step; tier proposed
        { id = 14127, slot = "CHEST", source = { type = "world" }, status = "reported",
            sets = { "damage" }, tier = "optional",
            enchant = { id = 20025, common = true, status = "conflicting" } },
        -- Wrist
        { id = 251486, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1220624, common = true } }, -- Tabitha's Cuffs (H); tier proposed
        -- Greenweave Bracers of Shadow Wrath, or of Stamina for Utility (A); tier proposed
        { id = 9768, common = true, sets = { "damage", "utility" }, tier = "must", needs = ALLIANCE,
            enchant = { id = 1220624, common = true } },
        { id = 9768, common = true, sets = { "damage" }, tier = "want", needs = HORDE,
            enchant = { id = 1220624, common = true } }, -- Greenweave Bracers of Shadow Wrath (H); tier proposed
        -- Hands
        { id = 253919,
            slot = "HANDS", source = { type = "craft", profession = "Tailoring" }, status = "confirmed",
            sets = { "damage", "utility" }, tier = "must",
            enchant = { kind = "spell", id = 25073, status = "baseline" } }, -- Shadow Gloves; tier proposed
        -- Jutebraid Gloves (H). No step: optional. Horde Presence (3514, level 30, elite) after
        -- The Runed Scroll (3513): 5,500 XP together, shown on the Gear tab; tier proposed
        { id = 10654, common = true, sets = { "damage" }, tier = "optional",
            enchant = { kind = "spell", id = 25073, status = "baseline" } },
        -- Waist
        { id = 253931,
            slot = "WAIST", source = { type = "craft", profession = "Tailoring" }, status = "confirmed",
            sets = { "damage", "utility" }, tier = "must" }, -- Shadow Sash; tier proposed
        -- Legs
        { id = 273289, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Ogre Loincloth; tier proposed
        -- Silk-threaded Trousers; tier proposed
        { id = 1929, slot = "LEGS", source = { type = "world" }, status = "reported",
            sets = { "damage" }, tier = "want", enchant = { id = 15389, common = true } },
        { id = 12987, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 15389, common = true } }, -- Darkweave Breeches. No step; tier proposed
        -- Feet
        { id = 271214, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1328948, common = true } }, -- Rotmender's Treads; tier proposed
        -- Shadow Boots, until the Treads drop; tier proposed
        { id = 253895,
            slot = "FEET", source = { type = "craft", profession = "Tailoring" }, status = "reported",
            sets = { "utility" }, tier = "want", enchant = { id = 1328948, common = true } },
        -- Greenweave Sandals of Shadow Wrath. No step; tier proposed
        { id = 9767, slot = "FEET", source = { type = "world" }, status = "reported",
            sets = { "damage" }, tier = "optional", enchant = { id = 1328948, common = true } },
        { id = 19969, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 1328948, common = true } }, -- Nat Pagle's Extreme Anglin' Boots. No step; tier proposed
        -- Finger (worn twice)
        -- Lorekeeper's Ring (A); tier proposed
        { id = 20431, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Advisor's Ring (H); tier proposed
        { id = 20426, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Malignant Root (A); tier proposed
        { id = 282283, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Seal of Sylvanas (H); tier proposed
        { id = 6414, common = true, sets = { "damage", "utility" }, tier = "want" },
        { id = 1449, common = true, sets = { "damage" }, tier = "want" }, -- Minor Channeling Ring (A); tier proposed
        -- Trinket (worn twice)
        -- Greater Insignia of the Alliance; tier proposed
        { id = 274445, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Greater Insignia of the Horde; tier proposed
        { id = 274444, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Minor Recombobulator; tier proposed
        { id = 4381, common = true, sets = { "damage", "utility" }, tier = "want" },
        -- Lookie's Spyglass; tier proposed
        { id = 273298, common = true, sets = { "damage", "utility" }, tier = "optional" },
        -- Two-hand
        { id = 6505, common = true, sets = { "damage", "utility" }, tier = "must", needs = HORDE,
            enchant = { id = 1219580, common = true } }, -- Crescent Staff (H); tier proposed
        { id = 1484, common = true, sets = { "damage", "utility" }, tier = "must", needs = ALLIANCE,
            enchant = { id = 1219580, common = true } }, -- Witching Stave (A); tier proposed
        { id = 1484, common = true, sets = { "damage", "utility" }, tier = "want", needs = HORDE,
            enchant = { id = 1219580, common = true } }, -- Witching Stave (H); tier proposed
        -- Ranged: wands
        { id = 7001, common = true, sets = { "damage", "utility" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 } }, -- Gravestone Scepter (A); tier proposed
        { id = 7001, common = true, sets = { "damage", "utility" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 } }, -- Gravestone Scepter (H); tier proposed
        -- Greater Magic Wand; tier proposed
        { id = 11288, common = true, sets = { "damage", "utility" }, tier = "want" },
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [1200] = "common", [1198] = "common", [6561] = "common", [1014] = "common",
        [95161] = "common", [92415] = "common",
        [886] = "common", [870] = "common", [877] = "common", [880] = "common", [1489] = "common",
        [1490] = "common", [914] = "common",
        [256] = "common", [92401] = "common", [6565] = "common",
        [78150] = "common", [8221] = "common", [8225] = "common",
        -- Horde Presence and the quest before it (common rows), for the cost of Jutebraid Gloves
        [3514] = "common", [3513] = "common",

        -- Summon Imp (section 2.3): no file has an XP
        [1598] = { minLevel = 1, xp = { status = "unknown" } }, -- The Stolen Tome (Human)
        [1599] = { minLevel = 1, xp = { status = "unknown" } }, -- Beginnings (Gnome)
        [1485] = { minLevel = 1, xp = { status = "unknown" } }, -- Vile Familiars (Orc, Troll)
        [1470] = { minLevel = 1, xp = { status = "unknown" } }, -- Piercing the Veil (Undead)
        -- Summon Voidwalker (section 2.3). XP per quest: missing-data-batch1.md, section 1.4
        -- ([OOG]); the totals equal the chain totals of the warlock file. REPORTED. The summons
        -- before them are optional and have no row: 1685 or 1715 (420), 1506 (210), 1478 (210).
        -- Quest level: the file calls them level 10 quests. [OOG] lists 1501 and 1504 for Orcs
        -- only: a Troll's may have other IDs (UNKNOWN), and then the Troll steps need Done by hand
        -- Surena Caledon (Human, Gnome)
        [1688] = { level = 10, minLevel = 10, xp = { value = 625, status = "reported" } },
        [1689] = { level = 10, minLevel = 10, xp = { value = 625, status = "reported" } }, -- The Binding (Human, Gnome)
        -- Creature of the Void (Orc, Troll)
        [1501] = { level = 10, minLevel = 10, xp = { value = 875, status = "reported" } },
        [1504] = { level = 10, minLevel = 10, xp = { value = 650, status = "reported" } }, -- The Binding (Orc, Troll)
        -- Creature of the Void (Undead)
        [1473] = { level = 10, minLevel = 10, xp = { value = 625, status = "reported" } },
        [1471] = { level = 10, minLevel = 10, xp = { value = 625, status = "reported" } }, -- The Binding (Undead)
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

        -- Summon Imp, by race: a level 1 quest, so only the levelling route shows it
        { id = "human-1598", type = "quest", quest = 1598, phase = 1,
            needs = { race = "Human" },
            note = "The Stolen Tome: it gives Summon Imp.",
            location = {
                { point = "giver", zone = "Elwynn Forest", x = 49.8, y = 42.7, status = "reported",
                    place = "Northshire", npc = "Drusilla La Salle" },
            } },
        { id = "gnome-1599", type = "quest", quest = 1599, phase = 1,
            needs = { race = "Gnome" },
            note = "Beginnings: it gives Summon Imp.",
            location = {
                { point = "giver", zone = "Dun Morogh", x = 28.6, y = 66.2, status = "reported",
                    place = "Coldridge Valley", npc = "Alamar Grimm" },
            } },
        { id = "orc-1485", type = "quest", quest = 1485, phase = 1,
            needs = { race = "Orc" },
            note = "Vile Familiars: it gives Summon Imp.",
            location = {
                { point = "giver", zone = "Durotar", x = 40.7, y = 68.4, status = "reported",
                    place = "Valley of Trials", npc = "Nartok" },
            } },
        { id = "troll-1485", type = "quest", quest = 1485, phase = 1,
            needs = { race = "Troll" },
            note = "Vile Familiars: it gives Summon Imp.",
            location = {
                { point = "giver", zone = "Durotar", x = 40.7, y = 68.4, status = "reported",
                    place = "Valley of Trials", npc = "Nartok" },
            } },
        { id = "scourge-1470", type = "quest", quest = 1470, phase = 1,
            needs = { race = "Scourge" },
            note = "Piercing the Veil: it gives Summon Imp.",
            location = {
                { point = "giver", zone = "Tirisfal Glades", x = 30.9, y = 66.3, status = "reported",
                    place = "Deathknell", npc = "Maximillion" },
            } },
        -- Summon Voidwalker, by race (section 2.3). The summons that lead to it (1685 or 1715,
        -- 1506, 1478) are optional. The race words are what UnitRace should give (UNVERIFIED ID02)
        { id = "human-1688", type = "quest", quest = 1688, phase = 10,
            needs = { race = "Human" },
            note = "Surena Caledon: take her choker at the Brackwell Pumpkin Patch in Elwynn "
                .. "Forest (70.8, 80.4).",
            location = {
                { point = "giver", zone = "Stormwind City", x = 39.3, y = 85.2, status = "reported",
                    place = "the Slaughtered Lamb", npc = "Gakin the Darkbinder" },
            } },
        { id = "human-1689", type = "quest", quest = 1689, phase = 10,
            needs = { race = "Human" },
            after = { "human-1688" },
            note = "The Binding: defeat the Voidwalker at the summoning circle under the "
                .. "Slaughtered Lamb. It gives Summon Voidwalker.",
            location = {
                { point = "giver", zone = "Stormwind City", x = 39.3, y = 85.2, status = "reported",
                    place = "the Slaughtered Lamb", npc = "Gakin the Darkbinder" },
            } },
        { id = "gnome-1688", type = "quest", quest = 1688, phase = 10,
            needs = { race = "Gnome" },
            note = "Surena Caledon: take her choker at the Brackwell Pumpkin Patch in Elwynn "
                .. "Forest (70.8, 80.4).",
            location = {
                { point = "giver", zone = "Stormwind City", x = 39.3, y = 85.2, status = "reported",
                    place = "the Slaughtered Lamb", npc = "Gakin the Darkbinder" },
            } },
        { id = "gnome-1689", type = "quest", quest = 1689, phase = 10,
            needs = { race = "Gnome" },
            after = { "gnome-1688" },
            note = "The Binding: defeat the Voidwalker at the summoning circle under the "
                .. "Slaughtered Lamb. It gives Summon Voidwalker.",
            location = {
                { point = "giver", zone = "Stormwind City", x = 39.3, y = 85.2, status = "reported",
                    place = "the Slaughtered Lamb", npc = "Gakin the Darkbinder" },
            } },
        { id = "orc-1501", type = "quest", quest = 1501, phase = 10,
            needs = { race = "Orc" },
            note = "Creature of the Void: the Tablet of Verga is at the back of Skull Rock in "
                .. "Durotar (51.6, 9.6).",
            location = {
                { point = "giver", zone = "Orgrimmar", x = 48.2, y = 45.6, status = "reported",
                    npc = "Gan'rul Bloodeye" },
            } },
        { id = "orc-1504", type = "quest", quest = 1504, phase = 10,
            needs = { race = "Orc" },
            after = { "orc-1501" },
            note = "The Binding: defeat the Voidwalker at the circle by Neeru Fireblade's tent. It "
                .. "gives Summon Voidwalker.",
            location = {
                { point = "giver", zone = "Orgrimmar", x = 48.2, y = 45.6, status = "reported",
                    npc = "Gan'rul Bloodeye" },
            } },
        { id = "troll-1501", type = "quest", quest = 1501, phase = 10,
            needs = { race = "Troll" },
            note = "Creature of the Void: the Tablet of Verga is at the back of Skull Rock in "
                .. "Durotar (51.6, 9.6).",
            location = {
                { point = "giver", zone = "Orgrimmar", x = 48.2, y = 45.6, status = "reported",
                    npc = "Gan'rul Bloodeye" },
            } },
        { id = "troll-1504", type = "quest", quest = 1504, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-1501" },
            note = "The Binding: defeat the Voidwalker at the circle by Neeru Fireblade's tent. It "
                .. "gives Summon Voidwalker.",
            location = {
                { point = "giver", zone = "Orgrimmar", x = 48.2, y = 45.6, status = "reported",
                    npc = "Gan'rul Bloodeye" },
            } },
        { id = "scourge-1473", type = "quest", quest = 1473, phase = 10,
            needs = { race = "Scourge" },
            note = "Creature of the Void: Egalin's Grimoire is in Perrine's Chest, in the Scarlet "
                .. "tower in Tirisfal Glades (51.2, 67.6).",
            location = {
                { point = "giver", zone = "Undercity", x = 84.8, y = 25.8, status = "reported",
                    npc = "Carendin Halgar" },
            } },
        { id = "scourge-1471", type = "quest", quest = 1471, phase = 10,
            needs = { race = "Scourge" },
            after = { "scourge-1473" },
            note = "The Binding: defeat the Voidwalker at the circle in the Undercity (86.7, "
                .. "27.0). It gives Summon Voidwalker.",
            location = {
                { point = "giver", zone = "Undercity", x = 84.8, y = 25.8, status = "reported",
                    npc = "Carendin Halgar" },
            } },

        -- Professions (section 8): Tailoring first, for the bind on pickup pieces, then
        -- Engineering in its place. A proposal: whether the pieces stay wearable is REPORTED.
        -- level proposed:
        { id = "prof-learn-tailoring", type = "train", phase = 10, doneWhen = { learned = { "Tailoring" } },
            note = "Learn Tailoring. It is for the Shadow gown, gloves and sash and is dropped "
                .. "later." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-tailoring-85", type = "note", phase = 10, doneWhen = { profession = "Tailoring", rank = 85 },
            after = { "prof-learn-tailoring" },
            note = "Tailoring to 85: the gown and the gloves need 75, the sash 85. A vendor sells "
                .. "the gloves' and the sash's patterns, the gown's is a drop; which vendor and "
                .. "where is not known." },
        { id = "craft-shadow-boots", type = "craft", item = 253895, phase = 12,
            needs = { set = "utility" },
            after = { "prof-tailoring-85" },
            note = "Shadow Boots: Tailoring 60. Bind on pickup, so make it yourself. Materials: 8 "
                .. "Bolt of Woolen Cloth, 2 Fine Thread, 2 Cerulean Dye, 1 Shadowgem." },
        { id = "craft-shadow-gown", type = "craft", item = 253907, phase = 15,
            after = { "prof-tailoring-85" },
            note = "Filigreed Shadow Gown: Tailoring 75. Bind on pickup, so make it yourself. Its "
                .. "materials are not known." },
        { id = "craft-shadow-gloves", type = "craft", item = 253919, phase = 15,
            after = { "prof-tailoring-85" },
            note = "Shadow Gloves: Tailoring 75. Bind on pickup, so make it yourself. Their "
                .. "materials are not known." },
        { id = "craft-shadow-sash", type = "craft", item = 253931, phase = 17,
            after = { "prof-tailoring-85" },
            note = "Shadow Sash: Tailoring 85. Bind on pickup, so make it yourself. Its materials "
                .. "are not known." },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 17,
            after = { "prof-tailoring-85" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so before Tailoring is "
                .. "dropped, or from the auction house. The level to wear them is not known." },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 17, manual = true,
            after = { "craft-shadow-boots", "craft-shadow-gown", "craft-shadow-gloves", "craft-shadow-sash",
                "craft-double-stitched-shoulders" },
            note = "Read the tooltips of the crafted Shadow pieces. If one has a line 'Requires "
                .. "Tailoring', keep Tailoring and skip the next step." },
        -- level proposed:
        { id = "prof-drop-tailoring", type = "note", phase = 17, doneWhen = { dropped = "Tailoring" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Tailoring until test 275 (briefs, RUN-test-list) shows "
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
        -- Horde: Tabitha's Cuffs. Last at 15: no XP is known
        { id = "silverpine-92401", type = "quest", quest = 92401, phase = 15,
            needs = { faction = "Horde" },
            note = "A Frightened Request",
            location = {
                { point = "giver", zone = "Silverpine Forest", status = "reported",
                    place = "the Sepulcher", npc = "Tabitha Heartweaver" },
            } },
        -- Alliance: Minor Channeling Ring. Last at 17: no XP is known
        { id = "modan-256", type = "quest", quest = 256, phase = 17,
            needs = { faction = "Alliance", set = "damage" },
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
        { id = "buy-silk-threaded-trousers", type = "buy", item = 1929, phase = 13,
            needs = { gold = "some", set = "damage" },
            note = "Silk-threaded Trousers: from the auction house, or from Defias Evokers and "
                .. "Wizards in the Deadmines." },
        { id = "dungeon-feyscale-cloak", type = "dungeon", item = 6632, phase = 16, dungeon = "WC",
            needs = { carry = true },
            note = "Feyscale Cloak drops from the Deviate Faerie Dragon, which is rare: expect "
                .. "several runs." },
        { id = "dungeon-sorcerer-collar", type = "dungeon", item = 273457, phase = 17, dungeon = "SFK",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-ogre-loincloth", type = "dungeon", item = 273289, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "buy-witching-stave", type = "buy", item = 1484, phase = 17,
            needs = { gold = "some" },
            note = "Witching Stave: from the auction house, or from Shadowfang Keep; no drop rate "
                .. "is known." },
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
            note = "Greenweave Bracers have a random suffix: of Shadow Wrath, or of Stamina for "
                .. "Utility. The level to wear them is not known." },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            needs = { set = "damage" },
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
        { id = "note-grimoires-alliance", type = "note", phase = 18, manual = true,
            needs = { faction = "Alliance" },
            note = "Buy the grimoires of your demons: for the Imp Phase Shift (12) and Fire Shield "
                .. "(14), for the Voidwalker Sacrifice (16) and Consume Shadows (18). Their prices "
                .. "and higher ranks are not known.",
            location = {
                { point = "trainer", zone = "Stormwind City", x = 39.8, y = 84.6, status = "reported",
                    place = "Mage Quarter", npc = "Spackle Thornberry" },
            } },
        { id = "note-grimoires-horde", type = "note", phase = 18, manual = true,
            needs = { faction = "Horde" },
            note = "Buy the grimoires of your demons: for the Imp Phase Shift (12) and Fire Shield "
                .. "(14), for the Voidwalker Sacrifice (16) and Consume Shadows (18). Their prices "
                .. "and higher ranks are not known.",
            location = {
                { point = "trainer", zone = "Orgrimmar", x = 47.8, y = 47.3, status = "reported",
                    place = "Cleft of Shadow", npc = "Kurgul" },
            } },
        -- level proposed:
        { id = "note-soul-shards", type = "note", phase = 18, manual = true,
            note = "Fill your bags with Soul Shards before you reach 19: the Voidwalker, "
                .. "Healthstones and Soulstones need them, and at 19 a refill is an XP risk." },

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
            after = { "note-soul-shards", "silverpine-1014", "bfd-6561", "bfd-1200", "trade-malignant-root" } },

        -- Left for the target level: what needs 19 to equip. Nothing here is a quest (section 5).
        -- The XP risk comes first (section 2.4). That a shard kill gives XP is the source's
        -- reading; shards from players and from drain ticks: not measured.
        { id = "risk-soul-shards", type = "note", phase = 19, atTarget = true, manual = true,
            note = "XP RISK: at 19 do not finish an enemy with Drain Soul to refill Soul Shards, "
                .. "because the kill gives XP. The source's safe ways are enemy players in Warsong "
                .. "Gulch and Drain Soul ticks that do not kill. Neither is checked: test 280 "
                .. "(briefs, RUN-test-list)." },
        { id = "dungeon-rotmenders-treads", type = "dungeon", item = 271214, phase = 19, atTarget = true,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true },
            note = "Enter the Ruins of Lordaeron once before you reach 19: the discovery XP would "
                .. "come out of level 19. The enemies' levels are not known: a level 60 helper is "
                .. "safe." },
        { id = "buy-reinforced-woolen-shoulders", type = "buy", item = 4315, phase = 19, atTarget = true,
            needs = { gold = "some", set = "damage" } },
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
-- Known, so not here: Demon Skin and, by one of two sources, Shadow Bolt. Summon Imp and Summon
-- Voidwalker come from the class quests.
local TRAINING = {
    { level = 1, spells = { "Immolate" } },
    { level = 4, spells = { "Corruption", "Curse of Weakness" } },
    { level = 6, spells = { "Life Tap" }, ranks = { "Shadow Bolt rank 2" } },
    { level = 8, spells = { "Bane of Agony", "Fear" } },
    { level = 10, spells = { "Drain Soul", "Create Healthstone" },
        ranks = { "Demon Skin rank 2", "Immolate rank 2" } },
    { level = 12, spells = { "Health Funnel" }, ranks = { "Shadow Bolt rank 3", "Curse of Weakness rank 2" } },
    { level = 14, spells = { "Curse of Recklessness", "Drain Life" }, ranks = { "Corruption rank 2" } },
    { level = 16, spells = { "Unending Breath" }, ranks = { "Life Tap rank 2" } },
    { level = 18, spells = { "Create Soulstone", "Searing Pain" }, ranks = { "Bane of Agony rank 2" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 39.9, y = 84.3, status = "reported",
            place = "Mage Quarter", npc = "Ursula Deline" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Orgrimmar", x = 48.3, y = 46.4, status = "reported",
            place = "Cleft of Shadow", npc = "Grol'dar" },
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
