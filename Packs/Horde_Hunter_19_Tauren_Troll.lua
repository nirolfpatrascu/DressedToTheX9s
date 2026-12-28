-- Hunter 19, Tauren and Troll: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: hunter-19-alliance-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several packs share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md.
-- XP that is not measured or confirmed is planned at the highest reported value; where
-- no file has a value xp is unknown.
--
-- The Orc pack (Packs\Horde_Hunter_19.lua) names no races, so it serves every Horde hunter;
-- its Durotar quests and its pet quests are for Orcs only. This pack gives Tauren and Troll
-- their own pet quests and trainers, the same gear, and the same Barrens route for 12 to 17
-- (hunter-19-barrens-route-12-to-17.md: every Horde race does it). It is loaded before the
-- Orc pack, so it is what a Tauren or Troll is offered first; the Orc pack stays a choice in
-- Setup. A Horde Skyborne keeps the Orc pack: the game's race word for them is not known.
-- No research has a Tauren or Troll route for levels 1 to 12.
--
-- Sets only, no roles: every hunter shoots (Florin's rule of 28 December 2026).
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md
--                     lists them

local addonName, ns = ...

local TAUREN, TROLL = { race = "Tauren" }, { race = "Troll" }

local pack = {
    id = "horde-hunter-19-tauren-troll",
    schema = 1,
    title = "Hunter 19 (Tauren and Troll)",
    class = "HUNTER",
    faction = "Horde",
    races = { "Tauren", "Troll" },
    targetLevel = 19,
    -- Set by hand (Florin, 28 December 2026: 10 for every class). Computed, it would be
    -- 10.
    strictFrom = 10,
    specs = {},
    dataBuild = 71619,
    dataDate = "2026-12-25",

    sets = {
        { id = "damage", title = "Max damage" },
        { id = "utility", title = "Utility and sustain" },
        { id = "flag", title = "Flag carrying" },
    },

    xpPerLevel = "common",

    -- The Orc pack's gear, in its order and with its picks (best); every tier is proposed. Added from
    -- section 4: Forest Leather Bracers, Segmented Spider Leg, Twisted Chanter's Staff.
    items = {
        -- Head
        { id = 4373, common = true, sets = { "damage" }, best = { "damage" } },
        { id = 19972, common = true, sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "must" },

        -- Neck
        { id = 20442, common = true, sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", enchant = { id = 1249059, common = true } },
        { id = 277204, common = true, sets = { "flag" }, best = { "flag" },
            tier = "optional",
            enchant = { id = 1249059, common = true } },

        -- Shoulder
        { id = 5404, common = true, sets = { "damage" }, best = { "damage" },
            tier = "must" },
        { id = 10657, common = true, sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "quest", quest = 3369 } },
        { id = 4314, common = true, sets = { "flag" }, best = { "flag" }, tier = "want",
            source = { type = "craft", profession = "Tailoring" } },

        -- Back
        { id = 6449, common = true, sets = { "damage" }, best = { "damage" } },
        { id = 2059, common = true, sets = { "damage", "utility" }, best = { "utility" },
            tier = "must" },
        { id = 6629, common = true, sets = { "flag" }, best = { "flag" },
            tier = "want" },
        { id = 20427, common = true, tier = "optional" },
        { id = 5193, common = true, tier = "optional" },

        -- Chest
        { id = 252491, common = true, sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must",
            enchant = { id = 20025, common = true } },
        { id = 10399, common = true, sets = { "flag" }, best = { "flag" },
            tier = "want",
            enchant = { id = 20025, common = true } },

        -- Wrist
        -- The quest is the Horde's: the common row names none
        { id = 270032, common = true, sets = { "damage", "utility", "flag" }, best = { "damage", "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 6561 } },
        { id = 3202, common = true, sets = { "damage" }, tier = "want", enchant = { id = 1248599, common = true } },

        -- Hands
        { id = 10413, common = true, sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must",
            enchant = { id = 25080, common = true } },
        { id = 6586, common = true, sets = { "flag" }, best = { "flag" },
            enchant = { id = 25080, common = true } },

        -- Waist
        { id = 10403, common = true, sets = { "damage" }, best = { "damage" } },
        { id = 10412, common = true, sets = { "utility" }, best = { "utility" },
            tier = "want" },
        { id = 6468, common = true, sets = { "flag" }, best = { "flag" },
            tier = "want" },
        { id = 16987, common = true },

        -- Legs
        { id = 10410, common = true, sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must" },
        { id = 270260, common = true, sets = { "flag" }, best = { "flag" },
            tier = "want" },

        -- Feet
        { id = 10411, common = true, sets = { "damage", "utility" }, best = { "damage" },
            tier = "must",
            enchant = { id = 1328948, common = true } },
        { id = 19969, common = true, sets = { "utility", "flag" }, best = { "flag" },
            tier = "want",
            enchant = { id = 1328948, common = true } },

        -- Finger (worn twice: both rings can be best in one set)
        { id = 6414, common = true, sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "must" },
        { id = 284715, common = true, sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "want" },
        { id = 20429, common = true, tier = "optional" },
        { id = 20426, common = true, tier = "optional" },

        -- Trinket (worn twice)
        -- Reported in the hunter's research, confirmed in the common row: the lower label stays
        { id = 274444, common = true, sets = { "damage", "utility", "flag" }, best = { "damage", "utility", "flag" },
            tier = "must", status = "reported" },
        { id = 273298, common = true, sets = { "damage" }, best = { "damage" },
            tier = "optional" },
        { id = 4381, common = true, sets = { "utility", "flag" }, best = { "utility", "flag" },
            tier = "want" },

        -- Main hand
        { id = 6505, common = true, sets = { "damage" }, best = { "damage" } },
        { id = 1937, common = true, sets = { "utility" }, best = { "utility" },
            tier = "want" },
        { id = 271204, common = true, sets = { "flag" }, best = { "flag" },
            tier = "want" },
        { id = 271203, common = true, sets = { "damage" }, tier = "want", enchant = { id = 23800, common = true } },
        { id = 890, common = true, sets = { "utility" }, tier = "optional", enchant = { id = 23800, common = true } },

        -- Ranged
        { id = 13136, common = true, sets = { "damage" }, best = { "damage" },
            enchant = { id = 1217206, common = true } },
        { id = 6469, common = true, sets = { "utility" }, best = { "utility" },
            tier = "must", enchant = { id = 1217206, common = true } },
        { id = 20437, common = true, sets = { "flag" }, best = { "flag" },
            tier = "optional", enchant = { id = 1217206, common = true } },

        -- Quiver and ammunition
        { id = 5439, common = true, sets = { "damage", "utility", "flag" },
            tier = "must" },
        { id = 3464, common = true, sets = { "utility", "flag" },
            tier = "want" },
    },

    quests = {
        -- The gear quests and Wailing Caverns: common rows
        [1014] = "common", [6561] = "common", [6981] = "common", [3369] = "common", [8221] = "common",
        [8225] = "common", [78150] = "common",
        [1489] = "common", [1490] = "common", [914] = "common", [1486] = "common", [1491] = "common",
        [962] = "common", [959] = "common", [1487] = "common",
        -- The Barrens, 12 to 17: common rows
        [6361] = "common", [6363] = "common", [6385] = "common", [6364] = "common", [6386] = "common",
        [860] = "common", [886] = "common", [6365] = "common", [6384] = "common", [6362] = "common",
        [1492] = "common", [844] = "common", [871] = "common", [869] = "common", [98024] = "common",
        [845] = "common", [870] = "common", [890] = "common", [892] = "common", [894] = "common",
        [900] = "common", [901] = "common", [5041] = "common", [855] = "common", [887] = "common",
        [3921] = "common", [819] = "common", [821] = "common", [3301] = "common", [903] = "common",
        [853] = "common", [848] = "common", [872] = "common", [97253] = "common", [3922] = "common",
        [867] = "common", [902] = "common", [880] = "common", [881] = "common", [877] = "common",
        [850] = "common", [888] = "common", [895] = "common", [875] = "common", [905] = "common",
        [95508] = "common", [3261] = "common", [95494] = "common", [95621] = "common", [95507] = "common",
        [858] = "common", [851] = "common", [896] = "common", [3281] = "common", [907] = "common",
        [865] = "common", [863] = "common", [95495] = "common", [3923] = "common", [3924] = "common",
        [882] = "common", [852] = "common", [6541] = "common", [6543] = "common", [1060] = "common",
        [891] = "common", [4921] = "common", [95774] = "common", [4021] = "common", [876] = "common",
        [899] = "common", [1069] = "common", [898] = "common", [92706] = "common", [913] = "common",

        -- The pet quests at 10 (section 2.3): 850 XP each, 420 for the last
        [6061] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Tauren)
        [6087] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Tauren)
        [6088] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Tauren)
        -- Training the Beast (Tauren)
        [6089] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        [6062] = "common", -- Taming the Beast (Troll)
        [6083] = "common", -- Taming the Beast (Troll)
        [6082] = "common", -- Taming the Beast (Troll)
        [6081] = "common", -- Training the Beast (Troll)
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

    -- The Orc pack's steps for every Horde race, with its levels. New: the pet quests, training by race,
    -- the profession levels (from 10) and the steps marked "level proposed".
    steps = {
        -- Training (section 2.1) is added below, once per race.
        -- The pet quests, by race (section 2.3). The Hunter's Path before them is optional. The race
        -- words are what UnitRace should give (UNVERIFIED ID02)
        { id = "tauren-6061", type = "quest", quest = 6061, phase = 10,
            needs = { race = "Tauren" },
            note = "Taming the Beast: use the Taming Rod on an Adult Plainstrider (47.8, 51.4), "
                .. "then return.",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.9, y = 59.7, status = "reported",
                    place = "Bloodhoof Village", npc = "Yaw Sharpmane" },
            } },
        { id = "tauren-6087", type = "quest", quest = 6087, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-6061" },
            note = "Taming the Beast: use the Taming Rod on a Prairie Stalker (49.5, 50.8), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.9, y = 59.7, status = "reported",
                    place = "Bloodhoof Village", npc = "Yaw Sharpmane" },
            } },
        { id = "tauren-6088", type = "quest", quest = 6088, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-6087" },
            note = "Taming the Beast: use the Taming Rod on a Swoop (47.9, 53.2), then return.",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.9, y = 59.7, status = "reported",
                    place = "Bloodhoof Village", npc = "Yaw Sharpmane" },
            } },
        { id = "tauren-6089", type = "quest", quest = 6089, phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-6088" },
            note = "Training the Beast: walk to the pet trainer.",
            location = {
                { point = "turnin", zone = "Thunder Bluff", x = 57.4, y = 89.3, status = "reported",
                    place = "Hunter Rise", npc = "Holt Thunderhorn" },
            } },
        { id = "tauren-tame", type = "tame", phase = 10,
            needs = { race = "Tauren" },
            after = { "tauren-6089" },
            note = "Tame Beast and the pet abilities come from the four pet quests. Tame a pet; "
                .. "done once you have a pet out." },
        { id = "troll-6062", type = "quest", quest = 6062, phase = 10,
            needs = { race = "Troll" },
            note = "Taming the Beast: use the Taming Rod on a Dire Mottled Boar (52.0, 50.0), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Durotar", x = 51.9, y = 43.5, status = "reported",
                    place = "Razor Hill", npc = "Thotar" },
            } },
        { id = "troll-6083", type = "quest", quest = 6083, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-6062" },
            note = "Taming the Beast: use the Taming Rod on a Surf Crawler (60.0, 25.3), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Durotar", x = 51.9, y = 43.5, status = "reported",
                    place = "Razor Hill", npc = "Thotar" },
            } },
        { id = "troll-6082", type = "quest", quest = 6082, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-6083" },
            note = "Taming the Beast: use the Taming Rod on an Armored Scorpid (43.7, 45.5), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Durotar", x = 51.9, y = 43.5, status = "reported",
                    place = "Razor Hill", npc = "Thotar" },
            } },
        { id = "troll-6081", type = "quest", quest = 6081, phase = 10,
            needs = { race = "Troll" },
            after = { "troll-6082" },
            note = "Training the Beast: walk to the pet trainer.",
            location = {
                { point = "turnin", zone = "Orgrimmar", x = 66.1, y = 18.7, status = "reported",
                    place = "Valley of Honor", npc = "Ormak Grimshot" },
            } },
        { id = "troll-tame", type = "tame", phase = 10,
            needs = { race = "Troll" },
            after = { "troll-6081" },
            note = "Tame Beast and the pet abilities come from the four pet quests. Tame a pet; "
                .. "done once you have a pet out." },

        -- Professions, order A of hunter-19-bis-and-profession-order.md, from 10 on
        -- level proposed:
        { id = "prof-learn-lw-skinning", type = "train", phase = 10,
            doneWhen = { learned = { "Leatherworking", "Skinning" } },
            note = "Learn Leatherworking and Skinning. Leatherworking is only for the Trapper's "
                .. "chest and is dropped later; Skinning stays." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        { id = "prof-lw-50", type = "note", phase = 10, after = { "prof-learn-lw-skinning" },
            doneWhen = { profession = "Leatherworking", rank = 50, maxRank = "journeyman" },
            note = "Leatherworking to 50, then train Journeyman Leatherworking (needs character level 10)." },
        { id = "prof-trapper-pattern", type = "item", item = 252772, after = { "prof-lw-50" },
            note = "Pattern: Trapper's Leather Armor. Sources disagree: Sneed in the Deadmines (Wowhead "
                .. "Forever) or Gilnid (earlier notes), or the auction house if it can be traded." },
        { id = "prof-lw-80", type = "note", phase = 10, after = { "prof-trapper-pattern" },
            doneWhen = { profession = "Leatherworking", rank = 80 },
            note = "Leatherworking to 80, the skill Trapper's Leather Armor needs (sources say 75 or 80: "
                .. "plan the higher)." },
        { id = "craft-trapper-chest", type = "craft", item = 252491, phase = 15, after = { "prof-lw-80" },
            note = "Craft Trapper's Leather Armor, and any other bind-on-pickup Trapper's piece you want "
                .. "before Leatherworking is dropped." },
        { id = "prof-check-chest", type = "note", phase = 15, after = { "craft-trapper-chest" },
            doneWhen = { tooltip = 252491 },
            note = "Read the chest's tooltip. If it has a line 'Requires Leatherworking', keep "
                .. "Leatherworking, skip the next step, and skip Skinning instead." },
        { id = "prof-drop-lw", type = "note", phase = 15, doneWhen = { dropped = "Leatherworking" },
            after = { "prof-check-chest", "craft-deviate-scale-belt" },
            note = "WARNING: do not unlearn Leatherworking until test 299 (briefs, RUN-test-list) "
                .. "shows that Trapper's Leather Armor stays wearable without it. A proposal, not "
                .. "checked. Unlearning cannot be undone: every Leatherworking recipe is lost." },
        { id = "prof-learn-engineering", type = "train", phase = 15, after = { "prof-drop-lw" },
            doneWhen = { learned = { "Engineering" } },
            note = "Learn Engineering, and keep it: the Engineering items need the skill to be used." },
        { id = "prof-engineering-150", type = "note", phase = 15, after = { "prof-learn-engineering" },
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            note = "Engineering to 150. Journeyman needs level 10; Expert needs level 20, so 150 is the "
                .. "cap at 19." },

        -- Levels 12 to 17: the Barrens, then the gear, in the Orc pack's order
        { id = "buy-small-quiver", type = "buy", item = 5439, phase = 10 },
        { id = "bar-6361", type = "quest", quest = 6361, phase = 12, note = "A Bundle of Hides" },
        { id = "bar-6363", type = "quest", quest = 6363, phase = 12, note = "Tal the Wind Rider Master" },
        { id = "bar-6385", type = "quest", quest = 6385, phase = 12, note = "Doras the Wind Rider Master" },
        { id = "bar-6364", type = "quest", quest = 6364, phase = 12, note = "Return to Jahan" },
        { id = "bar-6386", type = "quest", quest = 6386, phase = 12, note = "Return to the Crossroads" },
        { id = "bar-860", type = "quest", quest = 860, phase = 12, note = "Sergra Darkthorn" },
        { id = "bar-886", type = "quest", quest = 886, phase = 12, note = "The Barrens Oases" },
        { id = "bar-6365", type = "quest", quest = 6365, phase = 12, note = "Meats to Orgrimmar" },
        { id = "bar-6384", type = "quest", quest = 6384, phase = 12, note = "Ride to Orgrimmar" },
        { id = "bar-6362", type = "quest", quest = 6362, phase = 12, note = "Ride to Thunder Bluff" },
        { id = "bar-1492", type = "quest", quest = 1492, phase = 12, note = "Wharfmaster Dizzywig" },
        { id = "bar-844", type = "quest", quest = 844, phase = 12, note = "Plainstrider Menace" },
        { id = "bar-871", type = "quest", quest = 871, phase = 12, note = "Disrupt the Attacks" },
        { id = "bar-869", type = "quest", quest = 869, phase = 12, note = "Raptor Thieves" },
        { id = "bar-98024", type = "quest", quest = 98024, phase = 12, note = "Journey to the Crossroads" },
        { id = "bar-845", type = "quest", quest = 845, phase = 12, note = "The Zhevra" },
        { id = "bar-870", type = "quest", quest = 870, phase = 12, after = { "bar-886" },
            note = "The Forgotten Pools" },
        { id = "bar-890", type = "quest", quest = 890, phase = 13, note = "The Missing Shipment" },
        { id = "bar-892", type = "quest", quest = 892, phase = 13, note = "The Missing Shipment" },
        { id = "bar-894", type = "quest", quest = 894, phase = 13, note = "Samophlange" },
        { id = "bar-900", type = "quest", quest = 900, phase = 13, note = "Samophlange" },
        { id = "bar-901", type = "quest", quest = 901, phase = 13, note = "Samophlange" },
        { id = "bar-5041", type = "quest", quest = 5041, phase = 13, note = "Supplies for the Crossroads" },
        { id = "bar-855", type = "quest", quest = 855, phase = 13, note = "Centaur Bracers" },
        { id = "bar-887", type = "quest", quest = 887, phase = 13, note = "Southsea Freebooters" },
        { id = "bar-3921", type = "quest", quest = 3921, phase = 13, note = "Wenikee Boltbucket" },
        { id = "bar-819", type = "quest", quest = 819, phase = 13, note = "Chen's Empty Keg" },
        { id = "bar-821", type = "quest", quest = 821, phase = 13, note = "Chen's Empty Keg" },
        { id = "bar-3301", type = "quest", quest = 3301, phase = 13, note = "Mura Runetotem" },
        { id = "bar-903", type = "quest", quest = 903, phase = 13, note = "Prowlers of the Barrens" },
        { id = "bar-853", type = "quest", quest = 853, phase = 13, note = "Apothecary Zamah" },
        { id = "bar-848", type = "quest", quest = 848, phase = 13, note = "Fungal Spores" },
        { id = "bar-872", type = "quest", quest = 872, phase = 13, note = "The Disruption Ends" },
        { id = "bar-97253", type = "quest", quest = 97253, phase = 13, note = "Parts and Pieces" },
        { id = "bar-3922", type = "quest", quest = 3922, phase = 13, note = "Nugget Slugs" },
        { id = "bar-867", type = "quest", quest = 867, phase = 13, note = "Harpy Raiders" },
        { id = "dungeon-direhammer-leggings", type = "dungeon", item = 270260, phase = 13,
            dungeon = "Hall of Thanes", needs = { carry = true } },
        { id = "bar-902", type = "quest", quest = 902, phase = 14, note = "Samophlange" },
        { id = "bar-880", type = "quest", quest = 880, phase = 14, after = { "bar-877" },
            note = "Altered Beings" },
        { id = "bar-881", type = "quest", quest = 881, phase = 14, note = "Echeyakee" },
        { id = "bar-877", type = "quest", quest = 877, phase = 14, after = { "bar-870" },
            note = "The Stagnant Oasis" },
        { id = "bar-850", type = "quest", quest = 850, phase = 14, note = "Kolkar Leaders" },
        { id = "bar-888", type = "quest", quest = 888, phase = 14, note = "Stolen Booty" },
        { id = "bar-895", type = "quest", quest = 895, phase = 14, note = "WANTED: Baron Longshore" },
        { id = "bar-875", type = "quest", quest = 875, phase = 14, note = "Harpy Lieutenants" },
        { id = "bar-905", type = "quest", quest = 905, phase = 14, note = "The Angry Scytheclaws" },
        { id = "wc-1489", type = "quest", quest = 1489, phase = 14, after = { "bar-880" },
            needs = { carry = true }, note = "Hamuul Runetotem" },
        { id = "wc-1490", type = "quest", quest = 1490, phase = 14, after = { "wc-1489" },
            needs = { carry = true }, note = "Nara Wildmane" },
        { id = "buy-gloves-of-the-fang", type = "buy", item = 10413, phase = 14, needs = { gold = "some" } },
        { id = "wc-914", type = "quest", quest = 914, phase = 15, after = { "wc-1490" },
            needs = { carry = true }, note = "Leaders of the Fang" },
        { id = "wc-1486", type = "quest", quest = 1486, phase = 15, needs = { carry = true },
            note = "Deviate Hides" },
        { id = "wc-1491", type = "quest", quest = 1491, phase = 15, needs = { carry = true },
            note = "Smart Drinks" },
        { id = "wc-962", type = "quest", quest = 962, phase = 15, needs = { carry = true },
            note = "Serpentbloom" },
        { id = "wc-959", type = "quest", quest = 959, phase = 15, needs = { carry = true },
            note = "Trouble at the Docks" },
        { id = "wc-1487", type = "quest", quest = 1487, phase = 15, needs = { carry = true },
            note = "Deviate Eradication" },
        { id = "craft-deviate-scale-belt", type = "craft", item = 6468, phase = 15, after = { "wc-1487" },
            needs = { set = "flag" } },
        { id = "quest-glowing-shard", type = "quest", quest = 6981, phase = 15, needs = { carry = true } },
        { id = "quest-in-nightmares", type = "quest", quest = 3369, phase = 15, after = { "quest-glowing-shard" } },
        { id = "dungeon-segmented-spider-leg", type = "dungeon", item = 271203, phase = 15,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "damage" },
            note = "Segmented Spider Leg, from Witherfang: 2.29% in one source, so expect many "
                .. "runs." },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15,
            dungeon = "Ruins of Lordaeron", needs = { carry = true } },
        { id = "bar-95508", type = "quest", quest = 95508, phase = 16, note = "Unwelcome Guests" },
        { id = "bar-3261", type = "quest", quest = 3261, phase = 16, note = "Jorn Skyseer" },
        { id = "bar-95494", type = "quest", quest = 95494, phase = 16,
            note = "Bruised Pride and Lion Hides" },
        { id = "bar-95621", type = "quest", quest = 95621, phase = 16, note = "Trouble in the Valley" },
        { id = "bar-95507", type = "quest", quest = 95507, phase = 16, note = "Vrang's Game" },
        { id = "bar-858", type = "quest", quest = 858, phase = 16, note = "Ignition" },
        { id = "bar-851", type = "quest", quest = 851, phase = 16, note = "Verog the Dervish" },
        { id = "bar-896", type = "quest", quest = 896, phase = 16, note = "Miner's Fortune" },
        { id = "bar-3281", type = "quest", quest = 3281, phase = 16, note = "Stolen Silver" },
        { id = "bar-907", type = "quest", quest = 907, phase = 16, note = "Enraged Thunder Lizards" },
        { id = "bar-865", type = "quest", quest = 865, phase = 16, note = "Raptor Horns" },
        { id = "bar-863", type = "quest", quest = 863, phase = 16, note = "The Escape" },
        { id = "bar-95495", type = "quest", quest = 95495, phase = 16, note = "The Hermit Tanner" },
        { id = "bar-3923", type = "quest", quest = 3923, phase = 16, note = "Rilli Greasygob" },
        { id = "dungeon-belt-of-the-fang", type = "dungeon", item = 10412, phase = 16, dungeon = "WC",
            needs = { carry = true } },
        -- level proposed:
        { id = "note-skill-guns", type = "note", phase = 16, manual = true,
            needs = { set = "damage" },
            note = "Lil Timmy's Peashooter needs the Guns skill. Which weapon your race starts "
                .. "with is not known; if it is not guns, learn them for 10 silver. A first visit "
                .. "to a city gives XP: go before 19.",
            location = {
                { point = "trainer", zone = "Thunder Bluff", x = 40.9, y = 62.7, status = "reported",
                    place = "Lower Rise", npc = "Ansekhwa" },
            } },
        -- level proposed:
        { id = "note-skill-bows", type = "note", phase = 17, manual = true,
            note = "Venomstrike needs the Bows skill. If you do not have it, learn it for 10 "
                .. "silver. A first visit to a city gives XP: go before 19.",
            location = {
                { point = "trainer", zone = "Orgrimmar", x = 81.5, y = 19.6, status = "reported",
                    place = "Valley of Honor", npc = "Hanashi" },
            } },
        { id = "buy-lil-timmys-peashooter", type = "buy", item = 13136, phase = 16, needs = { gold = "some" } },
        { id = "note-arrive-at-18", type = "note", phase = 17, doneWhen = { level = 18 },
            note = "Arrive at level 18 with at most 2,699 XP in the bar: the two level 18 quests (8,850 and "
                .. "7,850 XP planned) then leave you just below level 19. Stop turning in as soon as your "
                .. "total is within one small quest of level 18, then cross into 18 with the smallest step "
                .. "on hand. Small quests to keep for that: Sergra Darkthorn (85), The Missing Shipment "
                .. "(100 each), Jorn Skyseer (140), The Hermit Tanner (140), Report to Kadrak (150). "
                .. "The seven quests marked Complete at this level: finish the objectives "
                .. "and keep them in your log. Turn them in at 18 only if the two dungeon quests gave "
                .. "about 3,300 XP each." },
        { id = "bar-3924", type = "quest", quest = 3924, phase = 17, note = "Samophlange Manual" },
        { id = "bar-882", type = "quest", quest = 882, phase = 17, note = "Ishamuhale" },
        { id = "bar-852", type = "quest", quest = 852, phase = 17, note = "Hezrul Bloodmark" },
        { id = "bar-1060", type = "quest", quest = 1060, phase = 17, note = "Letter to Jin'Zil" },
        { id = "bar-891", type = "quest", quest = 891, phase = 17, note = "The Guns of Northwatch" },
        { id = "bar-4921", type = "quest", quest = 4921, phase = 17, note = "Lost in Battle" },
        { id = "bar-hold-4021", type = "quest", quest = 4021, action = "complete", phase = 17,
            note = "Counterattack! (elite)" },
        { id = "bar-hold-876", type = "quest", quest = 876, action = "complete", phase = 17,
            note = "Serena Bloodfeather" },
        { id = "bar-hold-899", type = "quest", quest = 899, action = "complete", phase = 17,
            note = "Consumed by Hatred" },
        { id = "bar-hold-898", type = "quest", quest = 898, action = "complete", phase = 17,
            note = "Free From the Hold" },
        { id = "bar-hold-913", type = "quest", quest = 913, action = "complete", phase = 17,
            note = "Cry of the Thunderhawk" },
        { id = "bar-hold-1069", type = "quest", quest = 1069, action = "complete", phase = 17,
            note = "Deepmoss Spider Eggs" },
        { id = "bar-hold-92706", type = "quest", quest = 92706, action = "complete", phase = 17,
            note = "WANTED: Bruuz" },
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
        -- level proposed:
        { id = "note-final-pet", type = "note", phase = 17, manual = true,
            note = "Tame and bond the pet you want to keep before 19. Two sources say a pet only "
                .. "grows by kills that give you XP, so one tamed at 19 may stay as it is. Not "
                .. "checked in game." },

        -- Level 18: the quests from the fishing contest first, reported at 0 XP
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
        { id = "dungeon-serpents-shoulders", type = "dungeon", item = 5404, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-glowing-lizardscale-cloak", type = "dungeon", item = 6449, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-buzz-saw", type = "dungeon", item = 1937, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 18,
            needs = { set = "flag" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so from another character, or "
                .. "the auction house." },
        { id = "buy-scouting-gloves", type = "buy", item = 6586, phase = 18,
            needs = { gold = "some", set = "flag" } },
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18, after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18,
            after = { "prof-engineering-150" } },
        { id = "rep-outriders-bow", type = "item", item = 20437, phase = 18 },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18 },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18 },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18 },
        { id = "buy-feathered-arrow", type = "buy", item = 3464, phase = 18, needs = { gold = "some" } },
        { id = "quest-arugal-must-die", type = "quest", quest = 1014, phase = 18, needs = { carry = true } },
        { id = "quest-blackfathom-villainy", type = "quest", quest = 6561, phase = 18, needs = { carry = true } },
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "quest-arugal-must-die", "quest-blackfathom-villainy" } },

        -- Left for the target level: what needs 19 to equip, and what gives no XP
        { id = "dungeon-venomstrike", type = "dungeon", item = 6469, phase = 19, atTarget = true, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-cape-of-the-brotherhood", type = "dungeon", item = 5193, phase = 19, atTarget = true,
            dungeon = "DM", needs = { carry = true } },
        { id = "buy-sentry-cloak", type = "buy", item = 2059, phase = 19, atTarget = true, needs = { gold = "some" } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 19, atTarget = true },
        { id = "pvp-greater-insignia", type = "item", item = 274444, phase = 19, atTarget = true },
        { id = "buy-forest-leather-bracers", type = "buy", item = 3202, phase = 19, atTarget = true,
            needs = { gold = "some", set = "damage" } },
    },

    -- Section 9.2: common rows unless they say otherwise. The file gives no counts, so each
    -- is wanted once. No buff IDs are used.
    prep = {
        professions = {},
        consumables = {
            { item = 929, common = true },
            { item = 3385, common = true },
            { item = 2459, common = true },
            { item = 21151, common = true },
            { item = 3390, common = true },
            { item = 3389, common = true },
            { item = 2454, common = true },
            { item = 7676, common = true },
        },
        ammo = { { item = 3464, count = 1000 } },
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
}

-- Training (section 2.1), at the levels with something to train.
-- One step per level for each race, because a step has one place and the trainers differ.
-- The place is a trainer in a capital
-- (section 2.2); any other trainer of the class does as well.
-- Ranks are listed, not checked; a level with ranks only has a note and needs Done.
-- Auto Shot and Raptor Strike are known from the start (MEASURED by Florin). Parry at 8 is
-- REPORTED by two lists and has no ID: not listed.
local TRAINING = {
    { level = 2, spells = { "Track Beasts" } },
    { level = 4, spells = { "Aspect of the Monkey", "Serpent Sting" } },
    { level = 6, spells = { "Arcane Shot", "Hunter's Mark" } },
    { level = 8, spells = { "Concussive Shot" }, ranks = { "Raptor Strike rank 2" } },
    { level = 10, spells = { "Aspect of the Hawk", "Track Humanoids" }, ranks = { "Serpent Sting rank 2" } },
    { level = 12, spells = { "Mend Pet", "Distracting Shot", "Wing Clip" }, ranks = { "Arcane Shot rank 2" } },
    { level = 14, spells = { "Eagle Eye", "Eyes of the Beast", "Scare Beast" } },
    { level = 16, spells = { "Immolation Trap", "Mongoose Bite" }, ranks = { "Raptor Strike rank 3" } },
    { level = 18, spells = { "Multi-Shot", "Track Undead" },
        ranks = { "Aspect of the Hawk rank 2", "Serpent Sting rank 3" } },
}
local TRAINERS = {
    { id = "tauren", needs = TAUREN, location = {
        { point = "trainer", zone = "Thunder Bluff", x = 58.2, y = 87.8, status = "reported",
            place = "Hunter Rise", npc = "Kary" },
    } },
    { id = "troll", needs = TROLL, location = {
        { point = "trainer", zone = "Orgrimmar", x = 66.2, y = 18.5, status = "reported",
            place = "Valley of Honor", npc = "Ormak Grimshot" },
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

-- The Orc pack's pins for the steps both have (hunter-19-step-locations.csv).
local LOCATIONS = {
    ["bar-6386"] = {
        { point = "turnin", zone = "The Barrens", x = 52.6, y = 29.8, status = "reported",
            npc = "Zargh", },
    },
    ["bar-860"] = {
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            place = "Crossroads", npc = "Sergra Darkthorn", },
    },
    ["bar-6365"] = {
        { point = "giver", zone = "The Barrens", x = 52.6, y = 29.8, status = "reported",
            npc = "Zargh", },
        { point = "turnin", zone = "The Barrens", x = 51.5, y = 30.3, status = "reported",
            npc = "Devrak", },
    },
    ["bar-6384"] = {
        { point = "giver", zone = "The Barrens", x = 51.5, y = 30.3, status = "reported",
            npc = "Devrak", },
    },
    ["bar-1492"] = {
        { point = "giver", zone = "The Barrens", x = 51.4, y = 30.1, status = "reported",
            npc = "Apothecary Helbrim", },
        { point = "turnin", zone = "The Barrens", x = 63.4, y = 38.5, status = "reported",
            npc = "Wharfmaster Dizzywig", },
    },
    ["bar-844"] = {
        { point = "giver", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
        { point = "objective", zone = "The Barrens", x = 53.4, y = 26.3, status = "reported",
            npc = "Plainstrider", },
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
    },
    ["bar-871"] = {
        { point = "giver", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
            npc = "Thork", },
        { point = "objective", zone = "The Barrens", x = 55.4, y = 27.4, status = "reported",
            npc = "Razormane", },
        { point = "turnin", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
            npc = "Thork", },
    },
    ["bar-869"] = {
        { point = "giver", zone = "The Barrens", x = 51.9, y = 30.3, status = "reported",
            npc = "Gazrog", },
        { point = "objective", zone = "The Barrens", x = 54.6, y = 16.7, status = "reported",
            npc = "Raptors", },
        { point = "turnin", zone = "The Barrens", x = 51.9, y = 30.3, status = "reported",
            npc = "Gazrog", },
    },
    ["bar-845"] = {
        { point = "giver", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
        { point = "objective", zone = "The Barrens", x = 52.2, y = 14.9, status = "reported",
            npc = "Zhevra", },
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
    },
    ["bar-870"] = {
        { point = "giver", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
        { point = "objective", zone = "The Barrens", x = 45.1, y = 22.5, status = "reported",
            npc = "Bubbling Fissure", },
        { point = "turnin", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
    },
    ["bar-890"] = {
        { point = "giver", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
        { point = "turnin", zone = "The Barrens", x = 63.4, y = 38.5, status = "reported",
            npc = "Wharfmaster Dizzywig", },
    },
    ["bar-892"] = {
        { point = "giver", zone = "The Barrens", x = 63.4, y = 38.5, status = "reported",
            npc = "Wharfmaster Dizzywig", },
        { point = "turnin", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
    },
    ["bar-894"] = {
        { point = "giver", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
            npc = "Sputtervalve", },
        { point = "turnin", zone = "The Barrens", x = 52.4, y = 11.7, status = "reported",
            npc = "Control Console", },
    },
    ["bar-900"] = {
        { point = "giver", zone = "The Barrens", x = 52.4, y = 11.7, status = "reported",
            npc = "Control Console", },
        { point = "objective", zone = "The Barrens", x = 52.4, y = 11.5, status = "reported",
            npc = "Control valves", },
        { point = "turnin", zone = "The Barrens", x = 52.4, y = 11.7, status = "reported",
            npc = "Control Console", },
    },
    ["bar-901"] = {
        { point = "giver", zone = "The Barrens", x = 52.4, y = 11.7, status = "reported",
            npc = "Control Console", },
        { point = "objective", zone = "The Barrens", x = 52.8, y = 10.4, status = "reported",
            npc = "Console Key (Tinkerer Sniggles)", },
        { point = "turnin", zone = "The Barrens", x = 52.4, y = 11.7, status = "reported",
            npc = "Control Console", },
    },
    ["bar-5041"] = {
        { point = "giver", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
            npc = "Thork", },
        { point = "objective", zone = "The Barrens", x = 59.4, y = 24.8, status = "reported",
            npc = "Crossroads' Supply Crates", },
        { point = "turnin", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
            npc = "Thork", },
    },
    ["bar-855"] = {
        { point = "giver", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
        { point = "objective", zone = "The Barrens", x = 53.4, y = 40.3, status = "reported",
            npc = "Kolkar centaurs", },
        { point = "turnin", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
    },
    ["bar-887"] = {
        { point = "giver", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
        { point = "objective", zone = "The Barrens", x = 64.4, y = 44.1, status = "reported",
            npc = "Southsea Brigand and Cannoneer", },
        { point = "turnin", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
    },
    ["bar-3921"] = {
        { point = "giver", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
            npc = "Sputtervalve", },
        { point = "turnin", zone = "The Barrens", x = 49.0, y = 11.2, status = "reported",
            npc = "Wenikee Boltbucket", },
    },
    ["bar-819"] = {
        { point = "objective", zone = "The Barrens", x = 55.7, y = 27.3, status = "reported",
            npc = "Chen's Empty Keg", },
        { point = "turnin", zone = "The Barrens", x = 62.3, y = 38.4, status = "reported",
            npc = "Brewmaster Drohn", },
    },
    ["bar-821"] = {
        { point = "giver", zone = "The Barrens", x = 62.3, y = 38.4, status = "reported",
            npc = "Brewmaster Drohn", },
        { point = "objective", zone = "The Barrens", x = 44.1, y = 16.7, status = "reported",
            npc = "Savannah Lion", },
        { point = "objective", zone = "The Barrens", x = 50.9, y = 53.0, status = "reported",
            npc = "Thunder Lizard and plainstrider", },
        { point = "turnin", zone = "The Barrens", x = 62.3, y = 38.4, status = "reported",
            npc = "Brewmaster Drohn", },
    },
    ["bar-3301"] = {
        { point = "giver", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
    },
    ["bar-903"] = {
        { point = "giver", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
        { point = "objective", zone = "The Barrens", x = 41.6, y = 23.4, status = "reported",
            npc = "Savannah Prowler", },
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
    },
    ["bar-853"] = {
        { point = "giver", zone = "The Barrens", x = 51.4, y = 30.1, status = "reported",
            npc = "Apothecary Helbrim", },
    },
    ["bar-848"] = {
        { point = "giver", zone = "The Barrens", x = 51.4, y = 30.1, status = "reported",
            npc = "Apothecary Helbrim", },
        { point = "objective", zone = "The Barrens", x = 55.7, y = 42.1, status = "reported",
            npc = "Fungal Spores", },
        { point = "turnin", zone = "The Barrens", x = 51.4, y = 30.1, status = "reported",
            npc = "Apothecary Helbrim", },
    },
    ["bar-872"] = {
        { point = "giver", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
            npc = "Thork", },
        { point = "objective", zone = "The Barrens", x = 58.6, y = 27.1, status = "reported",
            npc = "Kreenig Snarlsnout", },
        { point = "objective", zone = "The Barrens", x = 59.1, y = 25.0, status = "reported",
            npc = "Razormane", },
        { point = "turnin", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
            npc = "Thork", },
    },
    ["bar-97253"] = {
        { point = "giver", zone = "The Barrens", x = 63.1, y = 36.3, status = "reported",
            npc = "Wrenix the Wretched", },
        { point = "objective", zone = "The Barrens", x = 62.0, y = 45.8, status = "reported",
            npc = "Handful of Complicated Parts", },
        { point = "turnin", zone = "The Barrens", x = 63.1, y = 36.3, status = "reported",
            npc = "Wrenix the Wretched", },
    },
    ["bar-3922"] = {
        { point = "giver", zone = "The Barrens", x = 49.0, y = 11.2, status = "reported",
            npc = "Wenikee Boltbucket", },
        { point = "objective", zone = "The Barrens", x = 56.2, y = 6.8, status = "reported",
            npc = "Nugget Slug", },
        { point = "turnin", zone = "The Barrens", x = 49.0, y = 11.2, status = "reported",
            npc = "Wenikee Boltbucket", },
    },
    ["bar-867"] = {
        { point = "giver", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
        { point = "objective", zone = "The Barrens", x = 41.5, y = 19.1, status = "reported",
            npc = "Witchwing harpies", },
        { point = "turnin", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
    },
    ["bar-902"] = {
        { point = "giver", zone = "The Barrens", x = 52.4, y = 11.7, status = "reported",
            npc = "Control Console", },
        { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
            npc = "Sputtervalve", },
    },
    ["bar-880"] = {
        { point = "giver", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
        { point = "objective", zone = "The Barrens", x = 55.5, y = 42.6, status = "reported",
            npc = "Oasis Snapjaw", },
        { point = "turnin", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
    },
    ["bar-881"] = {
        { point = "giver", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
        { point = "objective", zone = "The Barrens", x = 55.8, y = 17.0, status = "reported",
            npc = "Echeyakee", },
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
    },
    ["bar-877"] = {
        { point = "giver", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
        { point = "objective", zone = "The Barrens", x = 55.6, y = 42.8, status = "reported",
            npc = "Bubbling Fissure", },
        { point = "turnin", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
    },
    ["bar-850"] = {
        { point = "giver", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
        { point = "objective", zone = "The Barrens", x = 42.8, y = 23.5, status = "reported",
            npc = "Barak Kodobane", },
        { point = "turnin", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
    },
    ["bar-888"] = {
        { point = "giver", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
        { point = "objective", zone = "The Barrens", x = 63.6, y = 49.2, status = "reported",
            npc = "Telescopic Lens and Shipment of Boots", },
        { point = "turnin", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
    },
    ["bar-895"] = {
        { point = "giver", zone = "The Barrens", x = 62.6, y = 37.5, status = "reported",
            npc = "Wanted poster", },
        { point = "objective", zone = "The Barrens", x = 63.6, y = 49.1, status = "reported",
            npc = "Baron Longshore", },
        { point = "turnin", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
    },
    ["bar-875"] = {
        { point = "giver", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
        { point = "objective", zone = "The Barrens", x = 40.3, y = 15.5, status = "reported",
            npc = "Witchwing lieutenants", },
        { point = "turnin", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
    },
    ["bar-905"] = {
        { point = "giver", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
        { point = "objective", zone = "The Barrens", x = 52.6, y = 46.1, status = "reported",
            npc = "Raptor nests", },
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
    },
    ["wc-1489"] = {
        { point = "giver", zone = "The Barrens", x = 52.3, y = 31.9, status = "reported",
            npc = "Tonga Runetotem", },
    },
    ["wc-914"] = {
        { point = "giver", zone = "Thunder Bluff", status = "unknown",
            npc = "Nara Wildmane", },
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["wc-1486"] = {
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["wc-1491"] = {
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
        { point = "giver", zone = "The Barrens", x = 62.4, y = 37.6, status = "reported",
            npc = "Mebok Mizzyrix", },
        { point = "turnin", zone = "The Barrens", x = 62.4, y = 37.6, status = "reported",
            npc = "Mebok Mizzyrix", },
    },
    ["wc-962"] = {
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["wc-959"] = {
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
        { point = "giver", zone = "The Barrens", x = 63.1, y = 37.6, status = "reported",
            npc = "Crane Operator Bigglefuzz", },
        { point = "turnin", zone = "The Barrens", x = 63.1, y = 37.6, status = "reported",
            npc = "Crane Operator Bigglefuzz", },
    },
    ["wc-1487"] = {
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["quest-glowing-shard"] = {
        { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
            place = "Ratchet", npc = "Sputtervalve", },
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["quest-in-nightmares"] = {
        { point = "giver", zone = "The Barrens", x = 48, y = 32, status = "baseline",
            place = "hill above Wailing Caverns", npc = "Falla Sagewind", },
        { point = "turnin", zone = "Thunder Bluff", x = 78, y = 28, status = "baseline",
            place = "Elder Rise", npc = "Hamuul Runetotem", },
        { point = "objective", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["bar-95508"] = {
        { point = "giver", zone = "The Barrens", x = 42.0, y = 11.4, status = "reported",
            npc = "Walton", },
        { point = "objective", zone = "The Barrens", x = 42.0, y = 11.5, status = "reported",
            npc = "Terry Longdrink", },
        { point = "turnin", zone = "The Barrens", x = 42.0, y = 11.4, status = "reported",
            npc = "Walton", },
    },
    ["bar-3261"] = {
        { point = "giver", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
        { point = "turnin", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
    },
    ["bar-95494"] = {
        { point = "giver", zone = "The Barrens", x = 43.8, y = 12.2, status = "reported",
            npc = "Vrang Wildgore", },
        { point = "objective", zone = "The Barrens", x = 61.7, y = 32.8, status = "reported",
            npc = "Savannah lions", },
        { point = "turnin", zone = "The Barrens", x = 43.8, y = 12.2, status = "reported",
            npc = "Vrang Wildgore", },
    },
    ["bar-95621"] = {
        { point = "giver", zone = "The Barrens", x = 42.0, y = 11.4, status = "reported",
            npc = "Walton", },
        { point = "objective", zone = "The Barrens", x = 41.8, y = 15.7, status = "reported",
            npc = "Corporal Adamore", },
        { point = "turnin", zone = "The Barrens", x = 42.0, y = 11.4, status = "reported",
            npc = "Walton", },
    },
    ["bar-95507"] = {
        { point = "giver", zone = "The Barrens", x = 43.8, y = 12.2, status = "reported",
            npc = "Vrang Wildgore", },
        { point = "objective", zone = "The Barrens", x = 43.0, y = 15.1, status = "reported",
            npc = "Sprung Trap", },
        { point = "turnin", zone = "The Barrens", x = 43.8, y = 12.2, status = "reported",
            npc = "Vrang Wildgore", },
    },
    ["bar-858"] = {
        { point = "giver", zone = "The Barrens", x = 56.5, y = 7.5, status = "reported",
            npc = "Wizzlecrank's Shredder", },
        { point = "objective", zone = "The Barrens", x = 56.3, y = 8.6, status = "reported",
            npc = "Ignition Key (Supervisor Lugwizzle)", },
        { point = "turnin", zone = "The Barrens", x = 56.5, y = 7.5, status = "reported",
            npc = "Wizzlecrank's Shredder", },
    },
    ["bar-851"] = {
        { point = "giver", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
        { point = "objective", zone = "The Barrens", x = 53.0, y = 41.8, status = "reported",
            npc = "Verog the Dervish", },
        { point = "turnin", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
    },
    ["bar-896"] = {
        { point = "giver", zone = "The Barrens", x = 63.4, y = 38.5, status = "reported",
            npc = "Wharfmaster Dizzywig", },
        { point = "objective", zone = "The Barrens", x = 62.1, y = 3.5, status = "reported",
            npc = "Cats Eye Emerald, Boulder Lode Mine", },
        { point = "turnin", zone = "The Barrens", x = 63.4, y = 38.5, status = "reported",
            npc = "Wharfmaster Dizzywig", },
    },
    ["bar-3281"] = {
        { point = "giver", zone = "The Barrens", x = 51.9, y = 30.3, status = "reported",
            npc = "Gazrog", },
        { point = "objective", zone = "The Barrens", x = 58.0, y = 53.9, status = "reported",
            npc = "Stolen Silver", },
        { point = "turnin", zone = "The Barrens", x = 51.9, y = 30.3, status = "reported",
            npc = "Gazrog", },
    },
    ["bar-907"] = {
        { point = "giver", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
        { point = "objective", zone = "The Barrens", x = 44.2, y = 61.8, status = "reported",
            npc = "Thunderhead and Stormsnout", },
        { point = "turnin", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
    },
    ["bar-865"] = {
        { point = "giver", zone = "The Barrens", x = 62.4, y = 37.6, status = "reported",
            npc = "Mebok Mizzyrix", },
        { point = "objective", zone = "The Barrens", x = 57.3, y = 53.7, status = "reported",
            npc = "Sunscale Scytheclaw", },
        { point = "turnin", zone = "The Barrens", x = 62.4, y = 37.6, status = "reported",
            npc = "Mebok Mizzyrix", },
    },
    ["bar-863"] = {
        { point = "giver", zone = "The Barrens", x = 56.5, y = 7.5, status = "reported",
            npc = "Wizzlecrank's Shredder", },
        { point = "objective", zone = "The Barrens", x = 55.5, y = 7.1, status = "reported",
            npc = "Escort through the Sludge Fen", },
        { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
            npc = "Sputtervalve", },
    },
    ["bar-95495"] = {
        { point = "giver", zone = "The Barrens", x = 43.8, y = 12.2, status = "reported",
            npc = "Vrang Wildgore", },
        { point = "turnin", zone = "The Barrens", x = 42.0, y = 11.4, status = "reported",
            npc = "Walton", },
    },
    ["bar-3923"] = {
        { point = "giver", zone = "The Barrens", x = 49.0, y = 11.2, status = "reported",
            npc = "Wenikee Boltbucket", },
    },
    ["dungeon-belt-of-the-fang"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["bar-882"] = {
        { point = "giver", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
        { point = "objective", zone = "The Barrens", x = 59.9, y = 30.4, status = "reported",
            npc = "Ishamuhale", },
        { point = "turnin", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
    },
    ["bar-852"] = {
        { point = "giver", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
        { point = "objective", zone = "The Barrens", x = 46.0, y = 41.1, status = "reported",
            npc = "Hezrul Bloodmark", },
        { point = "turnin", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
    },
    ["bar-1060"] = {
        { point = "giver", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
    },
    ["bar-4921"] = {
        { point = "giver", zone = "The Barrens", x = 52.0, y = 31.6, status = "reported",
            npc = "Mankrik", },
        { point = "objective", zone = "The Barrens", x = 49.3, y = 50.3, status = "reported",
            npc = "Beaten Corpse", },
        { point = "turnin", zone = "The Barrens", x = 52.0, y = 31.6, status = "reported",
            npc = "Mankrik", },
    },
    ["bar-hold-4021"] = {
        { point = "giver", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
        { point = "objective", zone = "The Barrens", x = 44.5, y = 28.1, status = "reported",
            npc = "Krom'zar's Banner", },
        { point = "turnin", zone = "The Barrens", x = 45.3, y = 28.4, status = "reported",
            npc = "Regthar Deathgate", },
    },
    ["bar-hold-876"] = {
        { point = "giver", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
        { point = "objective", zone = "The Barrens", x = 39.2, y = 12.2, status = "reported",
            npc = "Serena Bloodfeather", },
        { point = "turnin", zone = "The Barrens", x = 51.6, y = 30.9, status = "reported",
            npc = "Darsok Swiftdagger", },
    },
    ["bar-hold-899"] = {
        { point = "giver", zone = "The Barrens", x = 52.0, y = 31.6, status = "reported",
            npc = "Mankrik", },
        { point = "objective", zone = "The Barrens", x = 51.4, y = 54.2, status = "reported",
            npc = "Bristleback quilboar", },
        { point = "turnin", zone = "The Barrens", x = 52.0, y = 31.6, status = "reported",
            npc = "Mankrik", },
    },
    ["bar-hold-913"] = {
        { point = "giver", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
        { point = "objective", zone = "The Barrens", x = 44.8, y = 63.1, status = "reported",
            npc = "Thunderhawk", },
        { point = "turnin", zone = "The Barrens", x = 44.9, y = 59.1, status = "reported",
            npc = "Jorn Skyseer", },
    },
    ["bar-hold-1069"] = {
        { point = "giver", zone = "The Barrens", x = 62.4, y = 37.6, status = "reported",
            npc = "Mebok Mizzyrix", },
        { point = "turnin", zone = "The Barrens", x = 62.4, y = 37.6, status = "reported",
            npc = "Mebok Mizzyrix", },
    },
    ["bar-hold-92706"] = {
        { point = "giver", zone = "The Barrens", x = 62.6, y = 37.5, status = "reported",
            npc = "Wanted poster", },
        { point = "objective", zone = "The Barrens", x = 65.1, y = 39.1, status = "reported",
            npc = "Bruuz", },
        { point = "turnin", zone = "The Barrens", x = 62.7, y = 36.2, status = "reported",
            npc = "Gazlowe", },
    },
    ["dungeon-leggings-of-the-fang"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["dungeon-footpads-of-the-fang"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["dungeon-first-mate-band"] = {
        { point = "entrance", zone = "Westfall", x = 38.4, y = 77.7, status = "reported",
            place = "Moonbrook", npc = "The Deadmines", },
    },
    ["dungeon-sporid-cape"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["dungeon-blackened-defias-armor"] = {
        { point = "entrance", zone = "Westfall", x = 38.4, y = 77.7, status = "reported",
            place = "Moonbrook", npc = "The Deadmines", },
    },
    ["dungeon-blackened-defias-belt"] = {
        { point = "entrance", zone = "Westfall", x = 38.4, y = 77.7, status = "reported",
            place = "Moonbrook", npc = "The Deadmines", },
    },
    ["dungeon-serpents-shoulders"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["dungeon-glowing-lizardscale-cloak"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["dungeon-lookies-spyglass"] = {
        { point = "entrance", zone = "Westfall", x = 38.4, y = 77.7, status = "reported",
            place = "Moonbrook", npc = "The Deadmines", },
    },
    ["dungeon-buzz-saw"] = {
        { point = "entrance", zone = "Westfall", x = 38.4, y = 77.7, status = "reported",
            place = "Moonbrook", npc = "The Deadmines", },
    },
    ["rep-outriders-bow"] = {
        { point = "vendor", zone = "The Barrens", x = 46.6, y = 8.4, status = "reported",
            place = "north Barrens, near Mor'shan", npc = "Kelm Hargunth", },
    },
    ["quest-arugal-must-die"] = {
        { point = "giver", zone = "Silverpine Forest", x = 44.2, y = 39.8, status = "reported",
            place = "The Sepulcher", npc = "Dalar Dawnweaver", },
        { point = "turnin", zone = "Silverpine Forest", x = 44.2, y = 39.8, status = "reported",
            place = "The Sepulcher", npc = "Dalar Dawnweaver", },
        { point = "objective", zone = "Silverpine Forest", x = 44.7, y = 67.8, status = "reported",
            npc = "Shadowfang Keep", },
    },
    ["quest-blackfathom-villainy"] = {
        { point = "turnin", zone = "Thunder Bluff", x = 71, y = 34, status = "baseline",
            place = "Elder Rise", npc = "Bashana Runetotem", },
        { point = "objective", zone = "Ashenvale", x = 16.5, y = 11.0, status = "reported",
            place = "The Zoram Strand", npc = "Blackfathom Deeps", },
    },
    ["dungeon-venomstrike"] = {
        { point = "entrance", zone = "The Barrens", x = 47.7, y = 35.0, status = "reported",
            npc = "Wailing Caverns", },
    },
    ["dungeon-cape-of-the-brotherhood"] = {
        { point = "entrance", zone = "Westfall", x = 38.4, y = 77.7, status = "reported",
            place = "Moonbrook", npc = "The Deadmines", },
    },
    ["rep-scouts-medallion"] = {
        { point = "vendor", zone = "The Barrens", x = 46.6, y = 8.4, status = "reported",
            place = "north Barrens, near Mor'shan", npc = "Kelm Hargunth", },
    },
    ["pvp-greater-insignia"] = {
        { point = "vendor", zone = "Orgrimmar", status = "unknown",
            npc = "Brave Stonehide", },
    },
}
for _, step in ipairs(pack.steps) do
    step.location = step.location or LOCATIONS[step.id]
end

ns.RegisterPack(pack)
