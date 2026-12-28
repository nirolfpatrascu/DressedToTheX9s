-- Rogue 19, both factions: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: rogue-19-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several classes share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md,
-- part 4. XP that is not measured or confirmed is planned at the highest reported
-- value; where no file has a value xp is unknown, and the ledger shows every row after
-- it as unknown until it is turned in.
--
-- Sets, no roles: damage, utility and flag carrying are one way to play (Florin's rule
-- of 28 December 2026).
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md,
--                     part 4, lists them
-- No item has best: within a slot the must items come first, and the first item is the
-- pick. The order of the weapons is a proposal (kept by Florin, 28 December 2026), because
-- the source does not settle it: Shadowfang with Cruel Barb first, the file's "balanced"
-- pairing, and Assassin's Blade second, for daggers. The file's two simulations are of other
-- pairs: two Assassin's Blades 112.9, two Cruel Barbs 110.0 (section 4.2, [FT]).

local addonName, ns = ...

local ALLIANCE, HORDE = { faction = "Alliance" }, { faction = "Horde" }

local pack = {
    id = "rogue-19",
    schema = 1,
    title = "Rogue 19 (Horde and Alliance)",
    class = "ROGUE",
    faction = { "Horde", "Alliance" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 13.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "damage", title = "Max damage" },
        { id = "utility", title = "Utility and control" },
        { id = "flag", title = "Flag carrying" },
    },

    xpPerLevel = "common",

    -- Section 4. A common row brings its slot, source, faction and label.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        -- Neck
        { id = 20444, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1249059, common = true } }, -- Sentinel's Medallion (A); tier proposed
        { id = 20442, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1249059, common = true } }, -- Scout's Medallion (H); tier proposed
        { id = 279870, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249059, common = true } }, -- Tarnished Locket (A); tier proposed
        { id = 277204, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249059, common = true } }, -- Erudite's Amulet; tier proposed
        -- Shoulder
        -- Serpent's Shoulders; tier proposed
        { id = 5404, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Double-Stitched Woolen Shoulders; tier proposed
        { id = 4314, common = true, sets = { "flag" }, tier = "want",
            source = { type = "craft", profession = "Tailoring" } },
        -- Back
        { id = 2059, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1219587, common = true } }, -- Sentry Cloak; tier proposed
        { id = 6449, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 1219587, common = true } }, -- Glowing Lizardscale Cloak; tier proposed
        { id = 6629, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20014, common = true } }, -- Sporid Cape; tier proposed
        -- Chest. Brawler's Leather Armor: Leatherworking 75 or 80, CONFLICTING (X7)
        { id = 2041, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20025, common = true } }, -- Tunic of Westfall (A); tier proposed
        { id = 252490,
            slot = "CHEST", source = { type = "craft", profession = "Leatherworking" }, status = "conflicting",
            sets = { "damage", "utility" }, tier = "must", needs = HORDE,
            enchant = { id = 20025, common = true } }, -- Brawler's Leather Armor (H); tier proposed
        -- Brawler's Leather Armor (A): the file gives it a tier for the Horde only
        { id = 252490,
            slot = "CHEST", source = { type = "craft", profession = "Leatherworking" }, status = "conflicting",
            sets = { "damage", "utility" }, needs = ALLIANCE,
            enchant = { id = 20025, common = true } },
        { id = 10399, common = true, sets = { "flag", "utility" }, tier = "want",
            enchant = { id = 20026, common = true } }, -- Blackened Defias Armor; tier proposed
        -- Wrist. +9 Stamina, or +9 Agility 1248599: the file names both
        { id = 270032, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            needs = ALLIANCE, source = { type = "quest", quest = 1200 },
            enchant = { id = 20011, common = true } }, -- Cultist's Armguards (A); tier proposed
        { id = 270032, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            needs = HORDE, source = { type = "quest", quest = 6561 },
            enchant = { id = 20011, common = true } }, -- Cultist's Armguards (H); tier proposed
        { id = 3202, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 20011, common = true } }, -- Forest Leather Bracers; tier proposed
        -- Hands
        { id = 10413, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            enchant = { id = 25080, common = true } }, -- Gloves of the Fang; tier proposed
        { id = 7284, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 25080, common = true } }, -- Red Whelp Gloves; tier proposed
        { id = 6586, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 25080, common = true } }, -- Scouting Gloves of Stamina; tier proposed
        -- Brawler's Leather Gloves, the file's optional utility hands: ID from missing-data-
        -- batch1.md, section 2. Bind on pickup, Leatherworking 75; the pattern is sold (Redridge,
        -- the Barrens) and drops in dungeons. No step; tier proposed
        { id = 252494, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 25080, common = true } },
        -- Waist
        -- Deviate Scale Belt; tier proposed
        { id = 6468, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        { id = 10403, common = true, sets = { "damage" }, tier = "want" }, -- Blackened Defias Belt; tier proposed
        { id = 10412, common = true, sets = { "utility" }, tier = "optional" }, -- Belt of the Fang; tier proposed
        -- Legs
        { id = 10410, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Leggings of the Fang; tier proposed
        { id = 10400, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Blackened Defias Leggings; tier proposed
        { id = 270260, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Direhammer Leggings; tier proposed
        -- Feet. The enchant is CONFLICTING (X12)
        -- Footpads of the Fang; tier proposed
        { id = 10411, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1328948, common = true, status = "conflicting" } },
        -- Blackened Defias Boots; tier proposed
        { id = 10402,
            slot = "FEET", source = { type = "dungeon", dungeon = "DM" }, status = "reported",
            sets = { "damage" }, tier = "want",
            enchant = { id = 1328948, common = true, status = "conflicting" } },
        -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        { id = 19969, common = true, sets = { "flag", "utility" }, tier = "want",
            enchant = { id = 1328948, common = true, status = "conflicting" } },
        { id = 1121, slot = "FEET", source = { type = "world" }, status = "reported",
            sets = { "damage", "flag" }, tier = "optional",
            enchant = { id = 1328948, common = true, status = "conflicting" } }, -- Feet of the Lynx; tier proposed
        -- Finger (worn twice)
        -- Seal of Wrynn (A); tier proposed
        { id = 2933, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Malignant Root (A). Bind type CONFLICTING; tier proposed
        { id = 282283, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        -- Seal of Sylvanas (H); tier proposed
        { id = 6414, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        -- Legionnaire's Band (H); tier proposed
        { id = 20429, common = true, sets = { "damage", "utility" }, tier = "must" },
        -- Protector's Band (A); tier proposed
        { id = 20439, common = true, sets = { "damage", "utility" }, tier = "want" },
        { id = 284715, common = true, sets = { "flag" }, tier = "want" }, -- First Mate Band; tier proposed
        -- Signet of the Zhevra and Band of the Fist (H), damage picks of one guide: IDs from
        -- missing-data-batch1.md, section 2. No steps: the Signet drops from a level 21 rare in
        -- the open world (kill XP), Band of the Fist is from a quest without a known XP (6565).
        -- After the others, so no pick changes; tier proposed
        { id = 285330, common = true, sets = { "damage" }, tier = "optional" },
        { id = 17694, common = true, sets = { "damage" }, tier = "optional" },
        -- Trinket (worn twice)
        -- Greater Insignia of the Alliance; tier proposed
        { id = 274445, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        -- Greater Insignia of the Horde; tier proposed
        { id = 274444, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        -- Minor Recombobulator; tier proposed
        { id = 4381, common = true, sets = { "damage", "utility", "flag" }, tier = "want" },
        { id = 273298, common = true, sets = { "damage" }, tier = "optional" }, -- Lookie's Spyglass; tier proposed
        -- Main hand. Enchant CONFLICTING: Lifestealing or Fiery Weapon (X12)
        { id = 1482, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20032, common = true, status = "conflicting" } }, -- Shadowfang; tier proposed
        -- Assassin's Blade, for daggers; tier proposed, and second to Shadowfang by proposal
        { id = 1935, slot = "MAINHAND", source = { type = "world" }, status = "confirmed",
            sets = { "damage" }, tier = "must",
            enchant = { id = 20032, common = true, status = "conflicting" } },
        -- Whipfang's Skinsearer. No step: an open-world kill at 19 may give XP (U8); tier proposed
        { id = 284386, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 20032, common = true, status = "conflicting" } },
        { id = 271204, common = true, sets = { "flag" }, tier = "must",
            enchant = { id = 23800, common = true } }, -- Meathook Slicer; tier proposed
        { id = 6504, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 23800, common = true } }, -- Wingblade (H); tier proposed
        -- Off hand. Enchant CONFLICTING: +15 Agility or Fiery Weapon (X12)
        { id = 5191,
            slot = "OFFHAND", source = { type = "dungeon", dungeon = "DM" }, status = "confirmed",
            sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 23800, common = true, status = "conflicting" } }, -- Cruel Barb; tier proposed
        { id = 6633,
            slot = "OFFHAND", source = { type = "dungeon", dungeon = "SFK" }, status = "confirmed",
            sets = { "damage", "utility" }, tier = "want",
            enchant = { id = 23800, common = true, status = "conflicting" } }, -- Butcher's Slicer; tier proposed
        { id = 1937, common = true, sets = { "flag" }, tier = "optional", slot = "OFFHAND",
            enchant = { id = 23800, common = true, status = "conflicting" } }, -- Buzz Saw; tier proposed
        -- Ranged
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
        [95161] = "common", [92415] = "common",
        [373] = "common", [389] = "common", [391] = "common", [392] = "common", [393] = "common",
        [350] = "common", [2745] = "common", [2746] = "common", [434] = "common", [394] = "common",
        [395] = "common", [396] = "common",
        [1014] = "common", [6561] = "common",
        [914] = "common", [886] = "common", [870] = "common", [877] = "common", [880] = "common",
        [1489] = "common", [1490] = "common",
        [78150] = "common", [8221] = "common", [8225] = "common",
        [6565] = "common", -- Allegiance to the Old Gods (Band of the Fist): no step, XP unknown

        -- The level 10 class quests (section 2.3). Optional: their reward, Blade of Cunning, is in
        -- no set, so they have no steps. No file has an XP. Skyborne have no such quest.
        [2205] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Human: Seek out SI: 7
        [2206] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Human: Snatch and Grab
        [2218] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Dwarf, Gnome: Road to Salvation
        [2238] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Dwarf, Gnome: Simple Subterfugin'
        [2239] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Dwarf, Gnome: Onin's Report
        [2241] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Night Elf: The Apple Falls
        [2242] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Night Elf: Destiny Calls
        [1859] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Orc, Troll: Therzok
        [1963] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Orc, Troll: The Shattered Hand
        [1858] = { level = 13, minLevel = 10, xp = { status = "unknown" } }, -- Orc, Troll: The Shattered Hand
        [1885] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Undead: Mennet Carkad
        [1886] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Undead: The Deathstalkers
        [1898] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Undead: The Deathstalkers
        [1899] = { level = 10, minLevel = 10, xp = { status = "unknown" } }, -- Undead: The Deathstalkers
        [1978] = { level = 13, minLevel = 10, xp = { status = "unknown" } }, -- Undead: The Deathstalkers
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
        ["Hall of Thanes"] = "common",
        ["Ruins of Lordaeron"] = "common",
    },

    -- The research has no route, so a step's phase is its quest's minimum level or its
    -- item's required level. Without either, the level is a proposal, marked "level
    -- proposed": a quest before a gear quest takes that quest's level, the rest is said at
    -- the step or is 18.
    -- Everything done inside a dungeon, and the quests that lead only to one, need a carry.
    -- Quest names in notes show until the game gives the title.
    steps = {
        -- Training (section 2.1) is added below, once per faction.

        -- Professions (section 8). Horde: Leatherworking first, for the bind on pickup chest,
        -- then Engineering in its place, a proposal. An Alliance rogue takes Tunic of Westfall
        -- and needs no Leatherworking.
        -- level proposed:
        { id = "prof-learn-leatherworking-skinning", type = "train", phase = 10,
            doneWhen = { learned = { "Leatherworking", "Skinning" } },
            needs = { faction = "Horde" },
            note = "Learn Leatherworking and Skinning. Leatherworking is for Brawler's Leather "
                .. "Armor and is dropped later; Skinning feeds it." },
        -- level proposed:
        { id = "prof-learn-engineering-mining", type = "train", phase = 10,
            doneWhen = { learned = { "Engineering", "Mining" } },
            needs = { faction = "Alliance" },
            note = "Learn Engineering and Mining. Mining feeds the bombs and stones." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-leatherworking-90", type = "note", phase = 10,
            doneWhen = { profession = "Leatherworking", rank = 90 },
            needs = { faction = "Horde" },
            after = { "prof-learn-leatherworking-skinning" },
            note = "Leatherworking to 90: Brawler's Leather Armor needs 75 or 80 (sources "
                .. "disagree), Deviate Scale Belt 90. The armor's pattern: Bazzalan in Ragefire "
                .. "Chasm or the Deadmines, from comments only. The belt's pattern: a Wailing "
                .. "Caverns quest, from comments only." },
        { id = "craft-brawlers-leather-armor", type = "craft", item = 252490, phase = 15,
            needs = { faction = "Horde" },
            after = { "prof-leatherworking-90" },
            note = "Brawler's Leather Armor. Bind on pickup, so make it yourself." },
        -- level proposed:
        { id = "craft-deviate-scale-belt", type = "craft", item = 6468, phase = 15,
            needs = { faction = "Horde" },
            after = { "prof-leatherworking-90" },
            note = "Deviate Scale Belt: Leatherworking 90, to wear from 18. Bind on equip, so "
                .. "another character can make it, or the auction house." },
        -- level proposed:
        { id = "prof-check-crafted", type = "note", phase = 15, manual = true,
            needs = { faction = "Horde" },
            after = { "craft-brawlers-leather-armor", "craft-deviate-scale-belt" },
            note = "Read the tooltip of Brawler's Leather Armor. If it has a line 'Requires "
                .. "Leatherworking', keep Leatherworking and skip the next step." },
        -- level proposed:
        { id = "prof-drop-leatherworking", type = "note", phase = 15, doneWhen = { dropped = "Leatherworking" },
            needs = { faction = "Horde" },
            after = { "prof-check-crafted" },
            note = "WARNING: do not unlearn Leatherworking until test 226 (briefs, RUN-test-list) "
                .. "shows that the crafted armor stays wearable without it. One guide says it "
                .. "does; not checked. Unlearning cannot be undone: every Leatherworking recipe is "
                .. "lost." },
        -- level proposed:
        { id = "prof-learn-engineering", type = "train", phase = 15, doneWhen = { learned = { "Engineering" } },
            needs = { faction = "Horde" },
            after = { "prof-drop-leatherworking" },
            note = "Learn Engineering." },
        -- level proposed:
        { id = "prof-engineering-150", type = "note", phase = 15,
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            after = { "prof-learn-engineering", "prof-learn-engineering-mining" },
            note = "Engineering to 150, the cap at 19 (Expert needs level 20): Big Bronze Bomb and "
                .. "Minor Recombobulator need 140, Explosive Sheep 150." },

        -- Horde: Wingblade (section 5). The chain is only for it, so it has its conditions.
        { id = "barrens-886", type = "quest", quest = 886, phase = 10,
            needs = { faction = "Horde", carry = true, set = "flag" },
            note = "The Barrens Oases" },
        { id = "barrens-870", type = "quest", quest = 870, phase = 10,
            needs = { faction = "Horde", carry = true, set = "flag" },
            after = { "barrens-886" },
            note = "Leaders of the Fang, quest 2 of 7" },
        { id = "barrens-877", type = "quest", quest = 877, phase = 10,
            needs = { faction = "Horde", carry = true, set = "flag" },
            after = { "barrens-870" },
            note = "Leaders of the Fang, quest 3 of 7" },
        { id = "barrens-880", type = "quest", quest = 880, phase = 10,
            needs = { faction = "Horde", carry = true, set = "flag" },
            after = { "barrens-877" },
            note = "Leaders of the Fang, quest 4 of 7" },
        { id = "barrens-1489", type = "quest", quest = 1489, phase = 12,
            needs = { faction = "Horde", carry = true, set = "flag" },
            after = { "barrens-880" },
            note = "Hamuul Runetotem" },
        { id = "barrens-1490", type = "quest", quest = 1490, phase = 12,
            needs = { faction = "Horde", carry = true, set = "flag" },
            after = { "barrens-1489" },
            note = "Nara Wildmane",
            location = {
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },
        { id = "barrens-914", type = "quest", quest = 914, phase = 15,
            needs = { faction = "Horde", carry = true, set = "flag" },
            after = { "barrens-1490" },
            note = "Leaders of the Fang",
            location = {
                { point = "giver", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
                { point = "turnin", zone = "Thunder Bluff", status = "reported",
                    npc = "Nara Wildmane" },
            } },

        -- Alliance: Tunic of Westfall (section 5). Positions here, in the Seal of Wrynn chain
        -- and at Blackfathom Deeps: hunter-19-alliance, section 5.1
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

        -- Gear below 18, by required level (section 4)
        { id = "dungeon-direhammer-leggings", type = "dungeon", item = 270260, phase = 13, dungeon = "Hall of Thanes",
            needs = { carry = true, set = "flag" } },
        { id = "buy-gloves-of-the-fang", type = "buy", item = 10413, phase = 14,
            needs = { gold = "some" } },
        { id = "dungeon-blackened-defias-leggings", type = "dungeon", item = 10400, phase = 14, dungeon = "DM",
            needs = { carry = true, set = "damage" },
            note = "A trash drop, about 4% (a comment). Five resets per hour." },
        { id = "dungeon-blackened-defias-boots", type = "dungeon", item = 10402, phase = 15, dungeon = "DM",
            needs = { carry = true, set = "damage" },
            note = "A trash drop, 3.3%. Five resets per hour." },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-dull-sawblade", type = "dungeon", item = 285292, phase = 16, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-belt-of-the-fang", type = "dungeon", item = 10412, phase = 16, dungeon = "WC",
            needs = { carry = true, set = "utility" } },
        { id = "dungeon-leggings-of-the-fang", type = "dungeon", item = 10410, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-footpads-of-the-fang", type = "dungeon", item = 10411, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-blackened-defias-belt", type = "dungeon", item = 10403, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "flag" } },

        -- Before 18 (section 5, "XP consequences")
        -- level proposed:
        { id = "note-horde-arrive-at-18", type = "note", phase = 17, doneWhen = { level = 18 },
            needs = { faction = "Horde", carry = true },
            note = "Arrive at level 18 with as little XP in the bar as you can: Arugal Must Die "
                .. "(8,850) and Blackfathom Villainy (7,850) are planned at 16,700 XP, which "
                .. "leaves 2,700 of level 18 for the arrival." },

        -- Level 18
        { id = "dungeon-serpents-shoulders", type = "dungeon", item = 5404, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-glowing-lizardscale-cloak", type = "dungeon", item = 6449, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-butchers-slicer", type = "dungeon", item = 6633, phase = 18, dungeon = "SFK",
            needs = { carry = true } },
        { id = "dungeon-buzz-saw", type = "dungeon", item = 1937, phase = 18, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true, set = "damage" } },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 18,
            needs = { set = "flag" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so from another character, or "
                .. "the auction house." },
        { id = "buy-deviate-scale-belt", type = "buy", item = 6468, phase = 18,
            needs = { faction = "Alliance", gold = "some" } },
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
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 18,
            needs = { faction = "Horde" },
            location = {
                { point = "vendor", zone = "The Barrens", status = "reported",
                    npc = "Kelm Hargunth" },
            } },
        { id = "rep-protectors-band", type = "item", item = 20439, phase = 18,
            needs = { faction = "Alliance" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18,
            needs = { faction = "Horde" },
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
        { id = "dungeon-cruel-barb", type = "dungeon", item = 5191, phase = 19, atTarget = true, dungeon = "DM",
            needs = { carry = true },
            note = "A helper of level 34 or higher keeps kill XP at zero. Enter the Deadmines once "
                .. "before you reach 19: the discovery XP would come out of level 19." },
        { id = "buy-sentry-cloak", type = "buy", item = 2059, phase = 19, atTarget = true,
            needs = { gold = "some" } },
        { id = "buy-shadowfang", type = "buy", item = 1482, phase = 19, atTarget = true,
            needs = { gold = "some" } },
        { id = "buy-assassins-blade", type = "buy", item = 1935, phase = 19, atTarget = true,
            needs = { gold = "some", set = "damage" } },
        { id = "buy-red-whelp-gloves", type = "buy", item = 7284, phase = 19, atTarget = true,
            needs = { gold = "some", set = "damage" } },
        { id = "buy-feet-of-the-lynx", type = "buy", item = 1121, phase = 19, atTarget = true,
            needs = { gold = "some" } },
        { id = "buy-forest-leather-bracers", type = "buy", item = 3202, phase = 19, atTarget = true,
            needs = { gold = "some", set = "flag" } },
    },

    -- Section 9.2: common rows. The file gives no counts, so each is wanted once. No buff IDs
    -- are known. Poisons start at 20.
    prep = {
        professions = {},
        consumables = {
            { item = 7676, common = true },
            { item = 929, common = true },
            { item = 2459, common = true },
            { item = 3390, common = true },
            { item = 2454, common = true },
            { item = 3389, common = true },
            { item = 2871, common = true },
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
-- because a step has one place and the trainers differ. The place is a trainer in the
-- capital (section 2.2); any rogue trainer without the file's star does as well. Known, so
-- not here: Sinister Strike, Eviscerate. Ranks are listed, not checked. Dual Wield (10) and
-- Parry (12) have no spell ID in the file and one source: not here. Pick Lock is CONFLICTING,
-- level 16 or 1: the higher.
local TRAINING = {
    { level = 1, spells = { "Stealth" } },
    { level = 4, spells = { "Backstab", "Pick Pocket" } },
    { level = 6, spells = { "Gouge" }, ranks = { "Sinister Strike rank 2" } },
    { level = 8, spells = { "Evasion" }, ranks = { "Eviscerate rank 2" } },
    { level = 10, spells = { "Slice and Dice", "Sprint", "Sap" } },
    { level = 12, spells = { "Kick" }, ranks = { "Backstab rank 2" } },
    { level = 14, spells = { "Expose Armor", "Garrote" }, ranks = { "Sinister Strike rank 3" } },
    { level = 16, spells = { "Feint", "Pick Lock" }, ranks = { "Eviscerate rank 3" } },
    { level = 18, spells = { "Ambush", "Poised" }, ranks = { "Gouge rank 2" } },
}
local TRAINERS = {
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 80.3, y = 68.6, status = "reported",
            place = "Old Town", npc = "Lord Tony Romano" },
    } },
    { id = "horde", needs = HORDE, location = {
        { point = "trainer", zone = "Orgrimmar", x = 42.8, y = 51.6, status = "reported",
            place = "Cleft of Shadow", npc = "Gest" },
    } },
}
local place = 0 -- before the other steps, so training comes first at its level
for _, trainer in ipairs(TRAINERS) do
    for _, training in ipairs(TRAINING) do
        place = place + 1
        table.insert(pack.steps, place, {
            id = ("train-%s-%d"):format(trainer.id, training.level), type = "train", phase = training.level,
            needs = trainer.needs, spells = training.spells, ranks = training.ranks,
            location = trainer.location,
        })
    end
end

ns.RegisterPack(pack)
