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
-- Levels 1 to 12: hunter-19-tauren-troll-route-1-to-12.md (28 December 2026). A Tauren
-- has the Mulgore route; a Troll has the Orc pack's Durotar route with his own class note.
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
        -- Found on 28 December 2026 (missing-data-batch1.md, section 2, REPORTED), optional and
        -- after the other rings, so no pick changes. Signet of the Zhevra: requires 18, +6
        -- Agility, +2 Spirit, bind on pickup, from Swiftmane, a rare in the Barrens. Lavishly
        -- Jeweled Ring: requires 17, the Deadmines; its stats are not in the file, so no set
        { id = 285330, common = true, sets = { "damage" }, tier = "optional" },
        { id = 1156, common = true, tier = "optional" },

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

        -- Mulgore, levels 1 to 12 (hunter-19-tauren-troll-route-1-to-12.md, section 5). "1" as
        -- the minimum means the database shows none (check T3)
        [747] = { level = 5, minLevel = 1, xp = { value = 170, status = "reported" } }, -- The Hunt Begins
        [3092] = { level = 1, minLevel = 1, xp = { value = 40, status = "reported" } }, -- Etched Note
        [752] = { level = 2, minLevel = 1, xp = { value = 85, status = "reported" } }, -- A Humble Task
        [753] = { level = 3, minLevel = 1, xp = { value = 250, status = "reported" } }, -- A Humble Task
        [750] = { level = 5, minLevel = 1, xp = { value = 250, status = "reported" } }, -- The Hunt Continues
        [755] = { level = 3, minLevel = 1, xp = { value = 250, status = "reported" } }, -- Rites of the Earthmother
        [757] = { level = 5, minLevel = 1, xp = { value = 450, status = "reported" } }, -- Rite of Strength
        [780] = { level = 5, minLevel = 1, xp = { value = 450, status = "reported" } }, -- The Battleboars
        [3376] = { level = 5, minLevel = 3, xp = { value = 675, status = "reported" } }, -- Break Sharptusk!
        [781] = { level = 5, minLevel = 1, xp = { value = 360, status = "reported" } }, -- Attack on Camp Narache
        [1656] = { level = 5, minLevel = 1, xp = { value = 110, status = "reported" } }, -- A Task Unfinished
        [763] = { level = 5, minLevel = 1, xp = { value = 340, status = "reported" } }, -- Rites of the Earthmother
        [748] = { level = 5, minLevel = 4, xp = { value = 450, status = "reported" } }, -- Poison Water
        [767] = { level = 6, minLevel = 3, xp = { value = 55, status = "reported" } }, -- Rite of Vision
        [771] = { level = 7, minLevel = 3, xp = { value = 625, status = "reported" } }, -- Rite of Vision
        [761] = { level = 6, minLevel = 4, xp = { value = 675, status = "reported" } }, -- Swoop Hunting
        [99108] = { level = 6, minLevel = 4, xp = { value = 270, status = "reported" } }, -- Sparring Match
        [754] = { level = 6, minLevel = 4, xp = { value = 550, status = "reported" } }, -- Winterhoof Cleansing
        [756] = { level = 7, minLevel = 4, xp = { value = 625, status = "reported" } }, -- Thunderhorn Totem
        [745] = { level = 7, minLevel = 1, xp = { value = 700, status = "reported" } }, -- Sharing the Land
        [99411] = { level = 7, minLevel = 5, xp = { value = 625, status = "reported" } }, -- Kyle's Gone Missing!
        [749] = { level = 8, minLevel = 5, xp = { value = 525, status = "reported" } }, -- The Ravaged Caravan
        [751] = { level = 8, minLevel = 5, xp = { value = 525, status = "reported" } }, -- The Ravaged Caravan
        [96130] = { level = 8, minLevel = 4, xp = { value = 340, status = "reported" } }, -- Chakuyak
        [772] = { level = 8, minLevel = 3, xp = { value = 480, status = "reported" } }, -- Rite of Vision
        [758] = { level = 8, minLevel = 4, xp = { value = 700, status = "reported" } }, -- Thunderhorn Cleansing
        [743] = { level = 8, minLevel = 5, xp = { value = 700, status = "reported" } }, -- Dangers of the Windfury
        [98430] = { level = 8, minLevel = 1, xp = { value = 700, status = "reported" } }, -- The Longwalkers
        [764] = { level = 10, minLevel = 5, xp = { value = 625, status = "reported" } }, -- The Venture Co.
        [98424] = { level = 10, minLevel = 5, xp = { value = 850, status = "reported" } }, -- Fizsprocket's Notes
        [99079] = { level = 9, minLevel = 4, xp = { value = 80, status = "reported" } }, -- Longwalker Malah
        [99081] = { level = 9, minLevel = 4, xp = { value = 80, status = "reported" } }, -- Grim Tidings
        [99101] = { level = 9, minLevel = 4, xp = { value = 80, status = "reported" } }, -- Our Ancient Enemy
        [759] = { level = 10, minLevel = 4, xp = { value = 850, status = "reported" } }, -- Wildmane Totem
        [766] = { level = 10, minLevel = 5, xp = { value = 700, status = "reported" } }, -- Mazzranache
        [746] = { level = 10, minLevel = 6, xp = { value = 700, status = "reported" } }, -- Dwarven Digging
        [765] = { level = 12, minLevel = 5, xp = { value = 900, status = "reported" } }, -- Supervisor Fizsprocket
        [98427] = { level = 12, minLevel = 5, xp = { value = 1150, status = "reported" } }, -- Ceasing Operations
        [773] = { level = 10, minLevel = 3, xp = { value = 850, status = "reported" } }, -- Rite of Wisdom
        [775] = { level = 10, minLevel = 3, xp = { value = 420, status = "reported" } }, -- Journey into Thunder Bluff
        [99080] = { level = 11, minLevel = 4, xp = { value = 875, status = "reported" } }, -- Drive Them Out
        [99082] = { level = 11, minLevel = 4, xp = { value = 90, status = "reported" } }, -- The High Chieftain
        [760] = { level = 10, minLevel = 4, xp = { value = 1050, status = "reported" } }, -- Wildmane Cleansing
        [98435] = { level = 10, minLevel = 4, xp = { value = 85, status = "reported" } }, -- Thunderhorn's Report
        [833] = { level = 10, minLevel = 7, xp = { value = 625, status = "reported" } }, -- A Sacred Burial
        [76156] = { level = 10, minLevel = 4, xp = { value = 625, status = "reported" } }, -- Stalk With The Earthmother
        [76160] = { level = 11, minLevel = 4, xp = { value = 650, status = "reported" } }, -- Stalk With The Earthmother
        [76240] = { level = 11, minLevel = 4, xp = { value = 875, status = "reported" } }, -- Stalk With The Earthmother
        [861] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- The Hunter's Way
        [744] = { level = 11, minLevel = 7, xp = { value = 875, status = "reported" } }, -- Preparation for Ceremony
        [770] = { level = 12, minLevel = 6, xp = { value = 900, status = "reported" } }, -- The Demon Scarred Cloak
        [776] = { level = 15, minLevel = 3, xp = { value = 1250, status = "reported" } }, -- Rites of the Earthmother
        [854] = { level = 12, minLevel = 9, xp = { value = 230, status = "reported" } }, -- Journey to the Crossroads

        -- Durotar, levels 1 to 12, for the Troll: common rows, and the Troll's class note
        [4641] = "common", [788] = "common", [97279] = "common", [790] = "common", [804] = "common",
        [789] = "common", [4402] = "common", [5441] = "common", [6394] = "common", [794] = "common",
        [805] = "common", [2161] = "common", [96821] = "common", [96825] = "common", [96822] = "common",
        [784] = "common", [791] = "common", [830] = "common", [831] = "common", [818] = "common",
        [823] = "common", [786] = "common", [99123] = "common", [815] = "common", [825] = "common",
        [817] = "common", [96873] = "common", [96876] = "common", [808] = "common", [97225] = "common",
        [97223] = "common", [834] = "common", [812] = "common", [99048] = "common", [99049] = "common",
        [826] = "common", [837] = "common", [96874] = "common", [96875] = "common", [97282] = "common",
        [835] = "common", [816] = "common", [97281] = "common", [99051] = "common", [99052] = "common",
        [806] = "common", [828] = "common", [827] = "common", [829] = "common", [832] = "common",
        [96877] = "common", [840] = "common", [842] = "common", [809] = "common", [924] = "common",
        [3082] = { level = 1, minLevel = 1, xp = { value = 40, status = "reported" } }, -- Etched Tablet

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

        -- Levels 1 to 12, Tauren: Mulgore (hunter-19-tauren-troll-route-1-to-12.md, sections 5
        -- and 6; [OOG], game data 1.60.1, REPORTED). The order is the researcher's, built from
        -- the prerequisites; no hands-on guide was read. Phases: the file's "1 to 4", "6 to 7"
        -- and "11 to 12" start at their first level, a quest with a higher minimum at that
        -- minimum, Journey to the Crossroads at 12. The Hunter's Path (6065, 85 XP, or 6066 or
        -- 6067) before the pet quests is optional and has no step.
        { id = "tauren-747", type = "quest", quest = 747, phase = 1, needs = TAUREN,
            note = "The Hunt Begins",
            location = {
                { point = "giver", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
            } },
        { id = "tauren-3092", type = "quest", quest = 3092, phase = 1, needs = TAUREN,
            note = "Etched Note",
            location = {
                { point = "giver", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 44.0, y = 76.4, status = "reported",
                    npc = "Lanka Farshot" },
            } },
        { id = "tauren-752", type = "quest", quest = 752, phase = 1, needs = TAUREN,
            note = "A Humble Task",
            location = {
                { point = "giver", zone = "Mulgore", x = 43.9, y = 76.7, status = "reported",
                    npc = "Chief Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 48.8, y = 80.9, status = "reported",
                    npc = "Greatmother Hawkwind" },
            } },
        { id = "tauren-753", type = "quest", quest = 753, phase = 1, needs = TAUREN,
            note = "A Humble Task",
            location = {
                { point = "giver", zone = "Mulgore", x = 48.8, y = 80.9, status = "reported",
                    npc = "Greatmother Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 43.9, y = 76.7, status = "reported",
                    npc = "Chief Hawkwind" },
            } },
        { id = "tauren-750", type = "quest", quest = 750, phase = 1, needs = TAUREN,
            note = "The Hunt Continues",
            location = {
                { point = "giver", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
            } },
        { id = "tauren-755", type = "quest", quest = 755, phase = 1, needs = TAUREN,
            note = "Rites of the Earthmother",
            location = {
                { point = "giver", zone = "Mulgore", x = 43.9, y = 76.7, status = "reported",
                    npc = "Chief Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 42.5, y = 90.1, status = "reported",
                    npc = "Seer Graytongue" },
            } },
        { id = "tauren-757", type = "quest", quest = 757, phase = 1, needs = TAUREN,
            note = "Rite of Strength",
            location = {
                { point = "giver", zone = "Mulgore", x = 42.5, y = 90.1, status = "reported",
                    npc = "Seer Graytongue" },
                { point = "turnin", zone = "Mulgore", x = 43.9, y = 76.7, status = "reported",
                    npc = "Chief Hawkwind" },
            } },
        { id = "tauren-780", type = "quest", quest = 780, phase = 1, needs = TAUREN,
            note = "The Battleboars",
            location = {
                { point = "giver", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 44.5, y = 77.5, status = "reported",
                    npc = "Grull Hawkwind" },
            } },
        { id = "tauren-3376", type = "quest", quest = 3376, phase = 3, needs = TAUREN,
            note = "Break Sharptusk!",
            location = {
                { point = "giver", zone = "Mulgore", x = 44.2, y = 77.0, status = "reported",
                    npc = "Brave Windfeather" },
                { point = "turnin", zone = "Mulgore", x = 44.2, y = 77.0, status = "reported",
                    npc = "Brave Windfeather" },
            } },
        { id = "tauren-781", type = "quest", quest = 781, phase = 3, needs = TAUREN,
            note = "Attack on Camp Narache. It starts from the Dirt-stained Map, an item in Brambleblade Ravine.",
            location = {
                { point = "turnin", zone = "Mulgore", x = 43.9, y = 76.7, status = "reported",
                    npc = "Chief Hawkwind" },
            } },
        { id = "tauren-1656", type = "quest", quest = 1656, phase = 5, needs = TAUREN,
            note = "A Task Unfinished",
            location = {
                { point = "giver", zone = "Mulgore", x = 39.2, y = 81.2, status = "reported",
                    npc = "Antur Fallow" },
                { point = "turnin", zone = "Mulgore", x = 45.9, y = 64.2, status = "reported",
                    place = "Bloodhoof Village", npc = "Innkeeper Kauth" },
            } },
        { id = "tauren-763", type = "quest", quest = 763, phase = 5, needs = TAUREN,
            note = "Rites of the Earthmother",
            location = {
                { point = "giver", zone = "Mulgore", x = 43.9, y = 76.7, status = "reported",
                    npc = "Chief Hawkwind" },
                { point = "turnin", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
            } },
        { id = "tauren-748", type = "quest", quest = 748, phase = 5, needs = TAUREN,
            note = "Poison Water",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
            } },
        { id = "tauren-767", type = "quest", quest = 767, phase = 5, needs = TAUREN,
            note = "Rite of Vision",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
                { point = "turnin", zone = "Mulgore", x = 46.9, y = 61.2, status = "reported",
                    npc = "Zarlman Two-Moons" },
            } },
        { id = "tauren-771", type = "quest", quest = 771, phase = 5, needs = TAUREN,
            note = "Rite of Vision",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.9, y = 61.2, status = "reported",
                    npc = "Zarlman Two-Moons" },
                { point = "turnin", zone = "Mulgore", x = 46.9, y = 61.2, status = "reported",
                    npc = "Zarlman Two-Moons" },
            } },
        { id = "tauren-761", type = "quest", quest = 761, phase = 5, needs = TAUREN,
            note = "Swoop Hunting",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.7, y = 62.7, status = "reported",
                    npc = "Harken Windtotem" },
                { point = "turnin", zone = "Mulgore", x = 47.7, y = 62.7, status = "reported",
                    npc = "Harken Windtotem" },
            } },
        { id = "tauren-99108", type = "quest", quest = 99108, phase = 5, needs = TAUREN,
            note = "Sparring Match",
            location = {
                { point = "giver", zone = "Mulgore", x = 48.4, y = 63.7, status = "reported",
                    npc = "Krang Stonehoof" },
                { point = "turnin", zone = "Mulgore", x = 48.4, y = 63.7, status = "reported",
                    npc = "Krang Stonehoof" },
            } },
        { id = "tauren-754", type = "quest", quest = 754, phase = 6, needs = TAUREN,
            note = "Winterhoof Cleansing",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
            } },
        { id = "tauren-756", type = "quest", quest = 756, phase = 6, needs = TAUREN,
            note = "Thunderhorn Totem",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
            } },
        { id = "tauren-745", type = "quest", quest = 745, phase = 6, needs = TAUREN,
            note = "Sharing the Land",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
                { point = "turnin", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
            } },
        { id = "tauren-99411", type = "quest", quest = 99411, phase = 6, needs = TAUREN,
            note = "Kyle's Gone Missing!",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.3, y = 57.6, status = "reported",
                    npc = "Ahab Wheathoof" },
                { point = "turnin", zone = "Mulgore", x = 47.3, y = 57.6, status = "reported",
                    npc = "Ahab Wheathoof" },
            } },
        { id = "tauren-749", type = "quest", quest = 749, phase = 6, needs = TAUREN,
            note = "The Ravaged Caravan",
            location = {
                { point = "giver", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
                { point = "turnin", zone = "Mulgore", x = 51.9, y = 53.4, status = "reported",
                    npc = "Sealed Supply Crate" },
            } },
        { id = "tauren-751", type = "quest", quest = 751, phase = 6, needs = TAUREN,
            note = "The Ravaged Caravan",
            location = {
                { point = "giver", zone = "Mulgore", x = 51.9, y = 53.4, status = "reported",
                    npc = "Sealed Supply Crate" },
                { point = "turnin", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
            } },
        { id = "tauren-96130", type = "quest", quest = 96130, phase = 6, needs = TAUREN,
            note = "Chakuyak",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.9, y = 59.7, status = "reported",
                    npc = "Yaw Sharpmane" },
                { point = "turnin", zone = "Mulgore", x = 46.9, y = 59.7, status = "reported",
                    npc = "Yaw Sharpmane" },
            } },
        { id = "tauren-772", type = "quest", quest = 772, phase = 6, needs = TAUREN,
            note = "Rite of Vision",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.9, y = 61.2, status = "reported",
                    npc = "Zarlman Two-Moons" },
                { point = "turnin", zone = "Mulgore", x = 34.3, y = 43.3, status = "reported",
                    npc = "Seer Wiserunner" },
            } },
        { id = "tauren-758", type = "quest", quest = 758, phase = 8, needs = TAUREN,
            note = "Thunderhorn Cleansing",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
            } },
        { id = "tauren-743", type = "quest", quest = 743, phase = 8, needs = TAUREN,
            note = "Dangers of the Windfury",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.5, y = 64.9, status = "reported",
                    npc = "Ruul Eagletalon" },
                { point = "turnin", zone = "Mulgore", x = 46.5, y = 64.9, status = "reported",
                    npc = "Ruul Eagletalon" },
            } },
        { id = "tauren-98430", type = "quest", quest = 98430, phase = 8, needs = TAUREN,
            note = "The Longwalkers",
            location = {
                { point = "giver", zone = "Mulgore", x = 33.1, y = 65.9, status = "reported",
                    npc = "Perith Stormhoof" },
                { point = "turnin", zone = "Thunder Bluff", x = 60.3, y = 51.7, status = "reported",
                    npc = "Cairne Bloodhoof" },
            } },
        { id = "tauren-764", type = "quest", quest = 764, phase = 8, needs = TAUREN,
            note = "The Venture Co.",
            location = {
                { point = "giver", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
                { point = "turnin", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
            } },
        { id = "tauren-98424", type = "quest", quest = 98424, phase = 8, needs = TAUREN,
            note = "Fizsprocket's Notes. It starts from the Mulgore Expansion Plans, an item.",
            location = {
                { point = "turnin", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
            } },
        { id = "tauren-99079", type = "quest", quest = 99079, phase = 8, needs = TAUREN,
            note = "Longwalker Malah",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.8, status = "reported",
                    npc = "Brave Wildrunner" },
                { point = "turnin", zone = "Mulgore", x = 57.6, y = 63.2, status = "reported",
                    npc = "Malah Longwind" },
            } },
        { id = "tauren-99081", type = "quest", quest = 99081, phase = 8, needs = TAUREN,
            note = "Grim Tidings",
            location = {
                { point = "giver", zone = "Mulgore", x = 57.6, y = 63.2, status = "reported",
                    npc = "Malah Longwind" },
                { point = "turnin", zone = "Mulgore", x = 46.7, y = 63.8, status = "reported",
                    npc = "Brave Wildrunner" },
            } },
        { id = "tauren-99101", type = "quest", quest = 99101, phase = 8, needs = TAUREN,
            note = "Our Ancient Enemy",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.8, status = "reported",
                    npc = "Brave Wildrunner" },
                { point = "turnin", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
            } },
        { id = "tauren-759", type = "quest", quest = 759, phase = 9, needs = TAUREN,
            note = "Wildmane Totem",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
            } },
        { id = "tauren-766", type = "quest", quest = 766, phase = 9, needs = TAUREN,
            note = "Mazzranache",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.2, y = 60.8, status = "reported",
                    npc = "Maur Raincaller" },
                { point = "turnin", zone = "Mulgore", x = 46.2, y = 60.8, status = "reported",
                    npc = "Maur Raincaller" },
            } },
        { id = "tauren-746", type = "quest", quest = 746, phase = 9, needs = TAUREN,
            note = "Dwarven Digging",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
                { point = "turnin", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
            } },
        { id = "tauren-765", type = "quest", quest = 765, phase = 9, needs = TAUREN,
            note = "Supervisor Fizsprocket",
            location = {
                { point = "giver", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
                { point = "turnin", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
            } },
        { id = "tauren-98427", type = "quest", quest = 98427, phase = 9, needs = TAUREN,
            note = "Ceasing Operations. Marked elite: easy with a helper.",
            location = {
                { point = "giver", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
                { point = "turnin", zone = "Mulgore", x = 54.8, y = 64.3, status = "reported",
                    npc = "Morin Cloudstalker" },
            } },
        { id = "tauren-773", type = "quest", quest = 773, phase = 9, needs = TAUREN,
            note = "Rite of Wisdom",
            location = {
                { point = "giver", zone = "Mulgore", x = 34.3, y = 43.3, status = "reported",
                    npc = "Seer Wiserunner" },
                { point = "turnin", zone = "Mulgore", x = 58.3, y = 30.7, status = "reported",
                    place = "Red Rocks", npc = "Ancestral Spirit" },
            } },
        { id = "tauren-775", type = "quest", quest = 775, phase = 9, needs = TAUREN,
            note = "Journey into Thunder Bluff",
            location = {
                { point = "giver", zone = "Mulgore", x = 58.3, y = 30.7, status = "reported",
                    place = "Red Rocks", npc = "Ancestral Spirit" },
                { point = "turnin", zone = "Thunder Bluff", x = 60.3, y = 51.7, status = "reported",
                    npc = "Cairne Bloodhoof" },
            } },
        { id = "tauren-thunder-bluff", type = "note", phase = 9, needs = TAUREN,
            doneWhen = { zone = "Thunder Bluff", flightMap = true },
            note = "First visit to Thunder Bluff: take the flight path." },
        { id = "tauren-99080", type = "quest", quest = 99080, phase = 9, needs = TAUREN,
            note = "Drive Them Out",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
                { point = "turnin", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
            } },
        { id = "tauren-99082", type = "quest", quest = 99082, phase = 9, needs = TAUREN,
            note = "The High Chieftain",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.7, y = 63.4, status = "reported",
                    place = "Bloodhoof Village", npc = "Baine Bloodhoof" },
                { point = "turnin", zone = "Thunder Bluff", x = 60.3, y = 51.7, status = "reported",
                    npc = "Cairne Bloodhoof" },
            } },
        { id = "tauren-760", type = "quest", quest = 760, phase = 10, needs = TAUREN,
            note = "Wildmane Cleansing",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
            } },
        { id = "tauren-98435", type = "quest", quest = 98435, phase = 10, needs = TAUREN,
            note = "Thunderhorn's Report",
            location = {
                { point = "giver", zone = "Mulgore", x = 47.5, y = 63.6, status = "reported",
                    npc = "Mull Thunderhorn" },
                { point = "turnin", zone = "Thunder Bluff", x = 78.6, y = 28.6, status = "reported",
                    npc = "Arch Druid Hamuul Runetotem" },
            } },
        { id = "tauren-833", type = "quest", quest = 833, phase = 10, needs = TAUREN,
            note = "A Sacred Burial",
            location = {
                { point = "giver", zone = "Mulgore", x = 57.0, y = 34.6, status = "reported",
                    npc = "Lorekeeper Raintotem" },
                { point = "turnin", zone = "Mulgore", x = 57.0, y = 34.6, status = "reported",
                    npc = "Lorekeeper Raintotem" },
            } },
        { id = "tauren-76156", type = "quest", quest = 76156, phase = 10, needs = TAUREN,
            note = "Stalk With The Earthmother",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 39.4, y = 65.8, status = "reported",
                    npc = "Boarton Shadetotem" },
                { point = "turnin", zone = "Thunder Bluff", x = 39.4, y = 65.8, status = "reported",
                    npc = "Boarton Shadetotem" },
            } },
        { id = "tauren-76160", type = "quest", quest = 76160, phase = 10, needs = TAUREN,
            note = "Stalk With The Earthmother",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 39.4, y = 65.8, status = "reported",
                    npc = "Boarton Shadetotem" },
                { point = "turnin", zone = "Thunder Bluff", x = 39.4, y = 65.8, status = "reported",
                    npc = "Boarton Shadetotem" },
            } },
        { id = "tauren-76240", type = "quest", quest = 76240, phase = 10, needs = TAUREN,
            note = "Stalk With The Earthmother",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 39.4, y = 65.8, status = "reported",
                    npc = "Boarton Shadetotem" },
                { point = "turnin", zone = "Thunder Bluff", x = 39.4, y = 65.8, status = "reported",
                    npc = "Boarton Shadetotem" },
            } },
        { id = "tauren-861", type = "quest", quest = 861, phase = 10, needs = TAUREN,
            after = { "tauren-tame" },
            note = "The Hunter's Way",
            location = {
                { point = "giver", zone = "Mulgore", x = 46.0, y = 63.4, status = "reported",
                    npc = "Skorn Whitecloud" },
                { point = "turnin", zone = "Thunder Bluff", x = 61.5, y = 80.9, status = "reported",
                    npc = "Melor Stonehoof" },
            } },
        { id = "tauren-744", type = "quest", quest = 744, phase = 11, needs = TAUREN,
            note = "Preparation for Ceremony",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 37.8, y = 59.6, status = "reported",
                    npc = "Eyahn Eagletalon" },
                { point = "turnin", zone = "Thunder Bluff", x = 37.8, y = 59.6, status = "reported",
                    npc = "Eyahn Eagletalon" },
            } },
        { id = "tauren-770", type = "quest", quest = 770, phase = 11, needs = TAUREN,
            note = "The Demon Scarred Cloak. It starts from the Demon Scarred Cloak, an item from Ghost Howl.",
            location = {
                { point = "turnin", zone = "Mulgore", x = 46.0, y = 63.4, status = "reported",
                    npc = "Skorn Whitecloud" },
            } },
        { id = "tauren-776", type = "quest", quest = 776, phase = 11, needs = TAUREN,
            note = "Rites of the Earthmother",
            location = {
                { point = "giver", zone = "Thunder Bluff", x = 60.3, y = 51.7, status = "reported",
                    npc = "Cairne Bloodhoof" },
                { point = "turnin", zone = "Thunder Bluff", x = 60.3, y = 51.7, status = "reported",
                    npc = "Cairne Bloodhoof" },
            } },
        { id = "tauren-854", type = "quest", quest = 854, phase = 12, needs = TAUREN,
            note = "Journey to the Crossroads",
            location = {
                { point = "giver", zone = "The Barrens", x = 44.9, y = 58.6, status = "reported",
                    place = "Camp Taurajo", npc = "Kirge Sternhorn" },
                { point = "turnin", zone = "The Barrens", x = 51.5, y = 30.9, status = "reported",
                    place = "Crossroads", npc = "Thork" },
            } },
        -- level proposed: the route file names the walk "if wanted" at 10, and a Tauren is in
        -- Mulgore then; Orgrimmar comes with the Barrens quest Ride to Orgrimmar
        { id = "tauren-warsong-gulch", type = "note", phase = 12, needs = TAUREN,
            doneWhen = { zone = "Warsong Gulch" },
            note = "First walk through Warsong Gulch. It may give discovery XP, which is free at this "
                .. "level." },

        -- Levels 1 to 12, Troll: the Orc pack's Durotar steps (hunter-19-orc-route-1-to-12.md),
        -- which the same file says apply as they are, with the Troll's class note. Copied on
        -- 28 December 2026: a change to the Orc pack's steps for 1 to 12 belongs here too.
        { id = "troll-4641", type = "quest", quest = 4641, phase = 1, needs = TROLL,
            note = "Your Place in the World" },
        { id = "troll-788", type = "quest", quest = 788, phase = 1, needs = TROLL,
            note = "Cutting Teeth" },
        -- The Troll hunter's class note, in the place of the Orc's Etched Parchment (3087, which
        -- the Orc pack does not have)
        { id = "troll-3082", type = "quest", quest = 3082, phase = 1, needs = TROLL,
            note = "Etched Tablet" },
        { id = "troll-97279", type = "quest", quest = 97279, phase = 1, needs = TROLL,
            note = "Wayward Weapons" },
        { id = "troll-790", type = "quest", quest = 790, phase = 1, needs = TROLL,
            note = "Sarkoth" },
        { id = "troll-804", type = "quest", quest = 804, phase = 1, needs = TROLL,
            note = "Sarkoth (report)" },
        { id = "troll-789", type = "quest", quest = 789, phase = 1, needs = TROLL,
            note = "Sting of the Scorpid" },
        { id = "troll-4402", type = "quest", quest = 4402, phase = 1, needs = TROLL,
            note = "Galgar's Cactus Apple Surprise" },
        { id = "troll-5441", type = "quest", quest = 5441, phase = 1, needs = TROLL,
            note = "Lazy Peons" },
        { id = "troll-6394", type = "quest", quest = 6394, phase = 1, needs = TROLL,
            note = "Thazz'ril's Pick" },
        { id = "troll-794", type = "quest", quest = 794, phase = 5, needs = TROLL,
            note = "Burning Blade Medallion" },
        { id = "troll-805", type = "quest", quest = 805, phase = 5, needs = TROLL,
            note = "Report to Sen'jin Village" },
        { id = "troll-2161", type = "quest", quest = 2161, phase = 5, needs = TROLL,
            note = "A Peon's Burden" },
        { id = "troll-96821", type = "quest", quest = 96821, phase = 6, needs = TROLL,
            note = "Legging It" },
        { id = "troll-96825", type = "quest", quest = 96825, phase = 6, needs = TROLL,
            note = "This Fruit Could Bite Back" },
        { id = "troll-96822", type = "quest", quest = 96822, phase = 6, needs = TROLL,
            note = "For Honor" },
        { id = "troll-784", type = "quest", quest = 784, phase = 6, needs = TROLL,
            note = "Vanquish the Betrayers" },
        { id = "troll-791", type = "quest", quest = 791, phase = 6, needs = TROLL,
            note = "Carry Your Weight" },
        { id = "troll-830", type = "quest", quest = 830, phase = 6, needs = TROLL,
            note = "The Admiral's Orders" },
        { id = "troll-831", type = "quest", quest = 831, phase = 6, needs = TROLL,
            note = "The Admiral's Orders" },
        { id = "troll-818", type = "quest", quest = 818, phase = 6, needs = TROLL,
            note = "A Solvent Spirit" },
        { id = "troll-823", type = "quest", quest = 823, phase = 6, needs = TROLL,
            note = "Report to Orgnil" },
        { id = "troll-786", type = "quest", quest = 786, phase = 8, needs = TROLL,
            note = "Thwarting Kolkar Aggression" },
        { id = "troll-99123", type = "quest", quest = 99123, phase = 8, needs = TROLL,
            note = "Lost in the Shadows" },
        { id = "troll-815", type = "quest", quest = 815, phase = 8, needs = TROLL,
            note = "Break a Few Eggs" },
        { id = "troll-825", type = "quest", quest = 825, phase = 8, needs = TROLL,
            note = "From The Wreckage...." },
        { id = "troll-817", type = "quest", quest = 817, phase = 8, needs = TROLL,
            note = "Practical Prey" },
        { id = "troll-96873", type = "quest", quest = 96873, phase = 8, needs = TROLL,
            note = "A Pain in the Neck" },
        { id = "troll-96876", type = "quest", quest = 96876, phase = 8, needs = TROLL,
            note = "Ukor's Lost Pack" },
        { id = "troll-808", type = "quest", quest = 808, phase = 9, needs = TROLL,
            note = "Minshina's Skull" },
        { id = "troll-97225", type = "quest", quest = 97225, phase = 9, needs = TROLL,
            note = "Forgotten Loa Idols" },
        { id = "troll-97223", type = "quest", quest = 97223, phase = 9, needs = TROLL,
            note = "Bloodtalon Matriarch" },
        { id = "troll-834", type = "quest", quest = 834, phase = 9, needs = TROLL,
            note = "Winds in the Desert" },
        { id = "troll-812", type = "quest", quest = 812, phase = 9, needs = TROLL,
            note = "Need for a Cure" },
        { id = "troll-99048", type = "quest", quest = 99048, phase = 9, needs = TROLL,
            note = "A Missing Hand" },
        { id = "troll-99049", type = "quest", quest = 99049, phase = 9, needs = TROLL,
            note = "Threat from Below" },
        { id = "troll-826", type = "quest", quest = 826, phase = 10, needs = TROLL,
            note = "Zalazane" },
        { id = "troll-837", type = "quest", quest = 837, phase = 10, needs = TROLL,
            note = "Encroachment" },
        { id = "troll-96874", type = "quest", quest = 96874, phase = 10, needs = TROLL,
            note = "This Is Spinal Axe" },
        { id = "troll-96875", type = "quest", quest = 96875, phase = 10, needs = TROLL,
            note = "Beasts of Thunder Ridge" },
        { id = "troll-97282", type = "quest", quest = 97282, phase = 10, needs = TROLL,
            note = "Stormy Potential" },
        { id = "troll-orgrimmar", type = "note", phase = 10, needs = TROLL, after = { "troll-tame" },
            doneWhen = { zone = "Orgrimmar", flightMap = true },
            note = "First visit to Orgrimmar: take the flight path." },
        { id = "troll-warsong-gulch", type = "note", phase = 10, needs = TROLL, after = { "troll-tame" },
            doneWhen = { zone = "Warsong Gulch" },
            note = "First walk through Warsong Gulch. It may give discovery XP, which is free at this "
                .. "level." },
        { id = "troll-835", type = "quest", quest = 835, phase = 11, needs = TROLL,
            note = "Securing the Lines" },
        { id = "troll-816", type = "quest", quest = 816, phase = 11, needs = TROLL,
            note = "Lost But Not Forgotten" },
        { id = "troll-97281", type = "quest", quest = 97281, phase = 11, needs = TROLL,
            note = "A Simmering Storm" },
        { id = "troll-99051", type = "quest", quest = 99051, phase = 11, needs = TROLL,
            note = "Threat from Below" },
        { id = "troll-99052", type = "quest", quest = 99052, phase = 11, needs = TROLL,
            note = "Threat from Below" },
        { id = "troll-806", type = "quest", quest = 806, phase = 12, needs = TROLL,
            note = "Dark Storms" },
        { id = "troll-828", type = "quest", quest = 828, phase = 12, needs = TROLL,
            note = "Margoz" },
        { id = "troll-827", type = "quest", quest = 827, phase = 12, needs = TROLL,
            note = "Skull Rock" },
        { id = "troll-829", type = "quest", quest = 829, phase = 12, needs = TROLL,
            note = "Neeru Fireblade" },
        { id = "troll-832", type = "quest", quest = 832, phase = 12, needs = TROLL,
            note = "Burning Shadows" },
        { id = "troll-96877", type = "quest", quest = 96877, phase = 12, needs = TROLL,
            note = "Halikor's Hoof" },
        { id = "troll-840", type = "quest", quest = 840, phase = 12, needs = TROLL,
            note = "Conscript of the Horde" },
        { id = "troll-842", type = "quest", quest = 842, phase = 12, needs = TROLL,
            note = "Crossroads Conscription" },
        { id = "troll-809", type = "quest", quest = 809, phase = 12, needs = TROLL,
            note = "Ak'Zeloth" },
        { id = "troll-924", type = "quest", quest = 924, phase = 12, needs = TROLL,
            note = "The Demon Seed" },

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
    -- The Troll's Durotar steps: the Orc pack's pins, copied with the steps
    ["troll-4641"] = {
        { point = "giver", zone = "Durotar", x = 43.3, y = 68.5, status = "reported",
            place = "Valley of Trials", npc = "Kaltunk", },
        { point = "turnin", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
    },
    ["troll-788"] = {
        { point = "giver", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
        { point = "objective", zone = "Durotar", x = 42.0, y = 62.9, status = "reported",
            place = "Valley of Trials", npc = "Mottled Boar", },
        { point = "turnin", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
    },
    ["troll-97279"] = {
        { point = "giver", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
        { point = "objective", zone = "Durotar", x = 44.1, y = 68.2, status = "reported",
            place = "Valley of Trials", npc = "Abandoned Training Weapon", },
        { point = "turnin", zone = "Durotar", x = 40.5, y = 68.0, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Kzan Thornslash", },
    },
    ["troll-790"] = {
        { point = "giver", zone = "Durotar", x = 40.6, y = 62.6, status = "reported",
            place = "Valley of Trials", npc = "Hana'zua", },
        { point = "objective", zone = "Durotar", x = 40.6, y = 66.8, status = "reported",
            place = "Valley of Trials", npc = "Sarkoth", },
        { point = "turnin", zone = "Durotar", x = 40.6, y = 62.6, status = "reported",
            place = "Valley of Trials", npc = "Hana'zua", },
    },
    ["troll-804"] = {
        { point = "giver", zone = "Durotar", x = 40.6, y = 62.6, status = "reported",
            place = "Valley of Trials", npc = "Hana'zua", },
        { point = "turnin", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
    },
    ["troll-789"] = {
        { point = "giver", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
        { point = "objective", zone = "Durotar", x = 41.9, y = 66.0, status = "reported",
            place = "Valley of Trials", npc = "Scorpid Worker", },
        { point = "turnin", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
    },
    ["troll-4402"] = {
        { point = "giver", zone = "Durotar", x = 42.7, y = 67.2, status = "reported",
            place = "Valley of Trials", npc = "Galgar", },
        { point = "objective", zone = "Durotar", x = 44.7, y = 64.9, status = "reported",
            place = "Valley of Trials", npc = "Cactus Apple", },
        { point = "turnin", zone = "Durotar", x = 42.7, y = 67.2, status = "reported",
            place = "Valley of Trials", npc = "Galgar", },
    },
    ["troll-5441"] = {
        { point = "giver", zone = "Durotar", x = 44.6, y = 68.7, status = "reported",
            place = "Valley of Trials", npc = "Foreman Thazz'ril", npcID = 11378, },
        { point = "objective", zone = "Durotar", x = 43.9, y = 57.8, status = "reported",
            place = "Valley of Trials", npc = "Lazy Peon", },
        { point = "turnin", zone = "Durotar", x = 44.6, y = 68.7, status = "reported",
            place = "Valley of Trials", npc = "Foreman Thazz'ril", npcID = 11378, },
    },
    ["troll-6394"] = {
        { point = "giver", zone = "Durotar", x = 44.6, y = 68.7, status = "reported",
            place = "Valley of Trials", npc = "Foreman Thazz'ril", npcID = 11378, },
        { point = "objective", zone = "Durotar", x = 43.7, y = 53.8, status = "reported",
            place = "Burning Blade Coven cave", npc = "Thazz'ril's Pick", },
        { point = "turnin", zone = "Durotar", x = 44.6, y = 68.7, status = "reported",
            place = "Valley of Trials", npc = "Foreman Thazz'ril", npcID = 11378, },
    },
    ["troll-794"] = {
        { point = "giver", zone = "Durotar", x = 42.9, y = 69.2, status = "reported",
            place = "Valley of Trials", npc = "Zureetha Fargaze", },
        { point = "objective", zone = "Durotar", x = 42.7, y = 53.0, status = "reported",
            place = "Burning Blade Coven cave", npc = "Yarrog Baneshadow", },
        { point = "turnin", zone = "Durotar", x = 42.9, y = 69.2, status = "reported",
            place = "Valley of Trials", npc = "Zureetha Fargaze", },
    },
    ["troll-805"] = {
        { point = "giver", zone = "Durotar", x = 42.9, y = 69.2, status = "reported",
            place = "Valley of Trials", npc = "Zureetha Fargaze", },
        { point = "turnin", zone = "Durotar", x = 56.0, y = 74.7, status = "reported",
            place = "Sen'jin Village", npc = "Master Gadrin", },
    },
    ["troll-2161"] = {
        { point = "giver", zone = "Durotar", x = 52.1, y = 68.3, status = "reported",
            place = "road east of the Valley of Trials", npc = "Ukor", },
        { point = "turnin", zone = "Durotar", x = 51.5, y = 41.6, status = "reported",
            place = "Razor Hill", npc = "Innkeeper Grosk", },
    },
    ["troll-96821"] = {
        { point = "giver", zone = "Durotar", x = 56.0, y = 73.9, status = "reported",
            place = "Sen'jin Village", npc = "Vel'rin Fang", },
        { point = "turnin", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
    },
    ["troll-96825"] = {
        { point = "giver", zone = "Durotar", x = 51.1, y = 42.5, status = "reported",
            place = "Razor Hill", npc = "Cook Torka", },
        { point = "objective", zone = "Durotar", x = 48.8, y = 49.0, status = "reported",
            place = "Razormane Grounds", npc = "Prickly Pear Fruit", },
        { point = "turnin", zone = "Durotar", x = 51.1, y = 42.5, status = "reported",
            place = "Razor Hill", npc = "Cook Torka", },
    },
    ["troll-96822"] = {
        { point = "turnin", zone = "Durotar", x = 54.0, y = 42.6, status = "reported",
            place = "Razor Hill", npc = "Turroc", },
    },
    ["troll-784"] = {
        { point = "giver", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
        { point = "objective", zone = "Durotar", x = 59.8, y = 58.3, status = "reported",
            place = "Tiragarde Keep, second floor", npc = "Lieutenant Benedict", },
        { point = "turnin", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
    },
    ["troll-791"] = {
        { point = "giver", zone = "Durotar", x = 49.9, y = 40.4, status = "reported",
            place = "Razor Hill watchtower", npc = "Furl Scornbrow", },
        { point = "objective", zone = "Durotar", x = 59.4, y = 56.4, status = "reported",
            place = "Tiragarde Keep", npc = "Raider's Bow and Battleaxe", },
        { point = "objective", zone = "Durotar", x = 56.5, y = 53.0, status = "reported",
            place = "watchtower north of Tiragarde Keep", npc = "Raider's Shield", },
        { point = "turnin", zone = "Durotar", x = 49.9, y = 40.4, status = "reported",
            place = "Razor Hill watchtower", npc = "Furl Scornbrow", },
    },
    ["troll-830"] = {
        { point = "objective", zone = "Durotar", x = 59.3, y = 57.6, status = "reported",
            place = "Tiragarde Keep, top floor", npc = "Benedict's Chest", },
        { point = "turnin", zone = "Durotar", status = "unknown", },
    },
    ["troll-831"] = {
        { point = "turnin", zone = "Orgrimmar", status = "unknown",
            npc = "Nazgrel", },
    },
    ["troll-818"] = {
        { point = "giver", zone = "Durotar", x = 55.9, y = 74.4, status = "reported",
            place = "Sen'jin Village", npc = "Master Vornal", },
        { point = "objective", zone = "Durotar", x = 67.1, y = 89.6, status = "reported",
            place = "Echo Isles", npc = "Makrura and Surf Crawler", },
        { point = "turnin", zone = "Durotar", x = 55.9, y = 74.4, status = "reported",
            place = "Sen'jin Village", npc = "Master Vornal", },
    },
    ["troll-823"] = {
        { point = "giver", zone = "Durotar", x = 56.0, y = 74.7, status = "reported",
            place = "Sen'jin Village", npc = "Master Gadrin", },
        { point = "turnin", zone = "Durotar", x = 52.2, y = 43.1, status = "reported",
            place = "Razor Hill", npc = "Orgnil Soulscar", },
    },
    ["troll-786"] = {
        { point = "giver", zone = "Durotar", x = 54.4, y = 74.3, status = "reported",
            place = "outside Sen'jin Village", npc = "Lar Prowltusk", },
        { point = "objective", zone = "Durotar", x = 49.8, y = 81.3, status = "reported",
            place = "Kolkar Crag tent", npc = "Attack Plan: Valley of Trials", },
        { point = "objective", zone = "Durotar", x = 47.7, y = 77.3, status = "reported",
            place = "Kolkar Crag", npc = "Attack Plans: Sen'jin Village and Orgrimmar", },
        { point = "turnin", zone = "Durotar", x = 54.4, y = 74.3, status = "reported",
            place = "outside Sen'jin Village", npc = "Lar Prowltusk", },
    },
    ["troll-99123"] = {
        { point = "giver", zone = "Durotar", x = 46.3, y = 78.6, status = "reported",
            place = "Kolkar Crag", npc = "Pal'juh", },
        { point = "objective", zone = "Durotar", x = 51.4, y = 79.3, status = "reported",
            place = "Kolkar Crag", npc = "Escort end point", },
        { point = "turnin", zone = "Durotar", x = 55.9, y = 74.4, status = "reported",
            place = "Sen'jin Village", npc = "Master Vornal", },
    },
    ["troll-815"] = {
        { point = "giver", zone = "Durotar", x = 51.1, y = 42.5, status = "reported",
            place = "Razor Hill", npc = "Cook Torka", },
        { point = "objective", zone = "Durotar", x = 68.0, y = 71.8, status = "reported",
            place = "Echo Isles", npc = "Taillasher Eggs", },
        { point = "turnin", zone = "Durotar", x = 51.1, y = 42.5, status = "reported",
            place = "Razor Hill", npc = "Cook Torka", },
    },
    ["troll-825"] = {
        { point = "giver", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
        { point = "objective", zone = "Durotar", x = 62.1, y = 44.1, status = "reported",
            place = "wrecked boats on the coast", npc = "Gnomish Toolbox", },
        { point = "turnin", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
    },
    ["troll-817"] = {
        { point = "giver", zone = "Durotar", x = 56.0, y = 73.9, status = "reported",
            place = "Sen'jin Village", npc = "Vel'rin Fang", },
        { point = "objective", zone = "Durotar", x = 64.7, y = 88.5, status = "reported",
            place = "Echo Isles", npc = "Durotar Tiger", },
        { point = "turnin", zone = "Durotar", x = 56.0, y = 73.9, status = "reported",
            place = "Sen'jin Village", npc = "Vel'rin Fang", },
    },
    ["troll-96873"] = {
        { point = "giver", zone = "Durotar", status = "unknown",
            npc = "Pa'zula", },
    },
    ["troll-96876"] = {
        { point = "giver", zone = "Durotar", status = "unknown", },
    },
    ["troll-808"] = {
        { point = "giver", zone = "Durotar", x = 56.0, y = 74.7, status = "reported",
            place = "Sen'jin Village", npc = "Master Gadrin", },
        { point = "objective", zone = "Durotar", x = 67.4, y = 87.8, status = "reported",
            place = "Echo Isles", npc = "Minshina's Skull", },
        { point = "turnin", zone = "Durotar", x = 56.0, y = 74.7, status = "reported",
            place = "Sen'jin Village", npc = "Master Gadrin", },
    },
    ["troll-97225"] = {
        { point = "giver", zone = "Durotar", x = 55.9, y = 74.4, status = "reported",
            place = "Sen'jin Village", npc = "Master Vornal", },
        { point = "objective", zone = "Durotar", x = 66.9, y = 83.2, status = "reported",
            place = "Echo Isles", npc = "Forgotten Loa Idol", },
    },
    ["troll-97223"] = {
        { point = "giver", zone = "Durotar", x = 55.3, y = 75.5, status = "reported",
            place = "Sen'jin Village", npc = "Xar'Ti", },
        { point = "objective", zone = "Durotar", x = 68.8, y = 71.6, status = "reported",
            place = "small isle north of the Echo Isles", npc = "Bloodtalon Matriarch", },
        { point = "turnin", zone = "Durotar", x = 55.3, y = 75.5, status = "reported",
            place = "Sen'jin Village", npc = "Xar'Ti", },
    },
    ["troll-834"] = {
        { point = "giver", zone = "Durotar", x = 46.4, y = 22.9, status = "reported",
            place = "Thunder Ridge", npc = "Rezlak", },
        { point = "objective", zone = "Durotar", x = 49.7, y = 24.3, status = "reported",
            place = "Thunder Ridge", npc = "Stolen Supply Sack", },
        { point = "turnin", zone = "Durotar", x = 46.4, y = 22.9, status = "reported",
            place = "Thunder Ridge", npc = "Rezlak", },
    },
    ["troll-812"] = {
        { point = "giver", zone = "Durotar", x = 41.5, y = 18.6, status = "reported",
            place = "north-west Durotar border", npc = "Rhinag", },
        { point = "objective", zone = "Durotar", x = 42.6, y = 20.4, status = "reported",
            place = "Thunder Ridge", npc = "Venomtail Scorpid", },
        { point = "turnin", zone = "Durotar", x = 41.5, y = 18.6, status = "reported",
            place = "north-west Durotar border", npc = "Rhinag", },
    },
    ["troll-99048"] = {
        { point = "giver", zone = "Durotar", x = 58.6, y = 45.6, status = "reported",
            place = "north of Tiragarde Keep", npc = "Heglan Shadeeye", },
        { point = "objective", zone = "Durotar", x = 58.8, y = 44.4, status = "reported",
            place = "coast north of Tiragarde Keep", npc = "Abandoned Dagger, Weapon Piece, Strange Debris", },
    },
    ["troll-99049"] = {
        { point = "giver", zone = "Durotar", x = 58.6, y = 45.6, status = "reported",
            place = "north of Tiragarde Keep", npc = "Heglan Shadeeye", },
    },
    ["troll-826"] = {
        { point = "giver", zone = "Durotar", x = 56.0, y = 74.7, status = "reported",
            place = "Sen'jin Village", npc = "Master Gadrin", },
        { point = "objective", zone = "Durotar", x = 67.4, y = 87.8, status = "reported",
            place = "Echo Isles", npc = "Zalazane", },
        { point = "turnin", zone = "Durotar", x = 56.0, y = 74.7, status = "reported",
            place = "Sen'jin Village", npc = "Master Gadrin", },
    },
    ["troll-837"] = {
        { point = "giver", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
        { point = "objective", zone = "Durotar", x = 49.2, y = 49.0, status = "reported",
            place = "Razormane Grounds", npc = "Razormane Quilboar and Scout", },
        { point = "objective", zone = "Durotar", x = 44.5, y = 39.7, status = "reported",
            place = "west of Razor Hill", npc = "Razormane Dustrunner and Battleguard", },
        { point = "turnin", zone = "Durotar", x = 52.0, y = 43.5, status = "reported",
            place = "Razor Hill bunker", npc = "Gar'Thok", },
    },
    ["troll-96874"] = {
        { point = "giver", zone = "Durotar", status = "unknown", },
    },
    ["troll-96875"] = {
        { point = "giver", zone = "Durotar", status = "unknown", },
    },
    ["troll-97282"] = {
        { point = "giver", zone = "Durotar", x = 46.4, y = 22.9, status = "reported",
            place = "Thunder Ridge", npc = "Rezlak", },
        { point = "turnin", zone = "Durotar", x = 46.4, y = 22.9, status = "reported",
            place = "Thunder Ridge", npc = "Rezlak", },
    },
    ["troll-orgrimmar"] = {
        { point = "flightmaster", zone = "Durotar", x = 44.5, y = 3.7, status = "reported",
            place = "Orgrimmar", npc = "Orgrimmar flight master", },
    },
    ["troll-warsong-gulch"] = {
        { point = "entrance", zone = "The Barrens", status = "unknown",
            npc = "Warsong Gulch (Horde)", },
    },
    ["troll-835"] = {
        { point = "giver", zone = "Durotar", x = 46.4, y = 22.9, status = "reported",
            place = "Thunder Ridge", npc = "Rezlak", },
        { point = "objective", zone = "Durotar", x = 54.0, y = 23.6, status = "reported",
            place = "Drygulch Ravine", npc = "Dustwind Savage and Storm Witch", },
        { point = "turnin", zone = "Durotar", x = 46.4, y = 22.9, status = "reported",
            place = "Thunder Ridge", npc = "Rezlak", },
    },
    ["troll-816"] = {
        { point = "giver", zone = "Durotar", x = 43.1, y = 30.2, status = "reported",
            place = "farm north-west of Razor Hill", npc = "Misha Tor'kren", },
        { point = "objective", zone = "Durotar", x = 36.0, y = 22.7, status = "reported",
            place = "Thunder Ridge", npc = "Dreadmaw Crocolisk", },
        { point = "turnin", zone = "Durotar", x = 43.1, y = 30.2, status = "reported",
            place = "farm north-west of Razor Hill", npc = "Misha Tor'kren", },
    },
    ["troll-97281"] = {
        { point = "giver", zone = "Durotar", status = "unknown", },
    },
    ["troll-99051"] = {
        { point = "giver", zone = "Durotar", x = 58.6, y = 45.6, status = "reported",
            place = "north of Tiragarde Keep", npc = "Heglan Shadeeye", },
        { point = "objective", zone = "Durotar", x = 59.2, y = 17.6, status = "reported",
            place = "Thunder Ridge shore", npc = "Aggor the Young", },
    },
    ["troll-99052"] = {
        { point = "turnin", zone = "Durotar", status = "unknown", },
    },
    ["troll-806"] = {
        { point = "giver", zone = "Durotar", x = 52.2, y = 43.1, status = "reported",
            place = "Razor Hill", npc = "Orgnil Soulscar", },
        { point = "objective", zone = "Durotar", x = 42.1, y = 26.7, status = "reported",
            place = "Thunder Ridge", npc = "Fizzle Darkstorm", },
        { point = "turnin", zone = "Durotar", x = 52.2, y = 43.1, status = "reported",
            place = "Razor Hill", npc = "Orgnil Soulscar", },
    },
    ["troll-828"] = {
        { point = "giver", zone = "Durotar", x = 52.2, y = 43.1, status = "reported",
            place = "Razor Hill", npc = "Orgnil Soulscar", },
        { point = "turnin", zone = "Durotar", x = 56.4, y = 20.0, status = "reported",
            place = "Drygulch Ravine", npc = "Margoz", },
    },
    ["troll-827"] = {
        { point = "giver", zone = "Durotar", x = 56.4, y = 20.0, status = "reported",
            place = "Drygulch Ravine", npc = "Margoz", },
        { point = "objective", zone = "Durotar", x = 52.7, y = 28.0, status = "reported",
            place = "Skull Rock", npc = "Burning Blade Thug and Neophyte", },
        { point = "turnin", zone = "Durotar", x = 56.4, y = 20.0, status = "reported",
            place = "Drygulch Ravine", npc = "Margoz", },
    },
    ["troll-829"] = {
        { point = "giver", zone = "Durotar", x = 56.4, y = 20.0, status = "reported",
            place = "Drygulch Ravine", npc = "Margoz", },
        { point = "turnin", zone = "Orgrimmar", status = "unknown",
            npc = "Neeru Fireblade", },
    },
    ["troll-832"] = {
        { point = "objective", zone = "Durotar", x = 52.6, y = 8.8, status = "reported",
            place = "Skull Rock cave", npc = "Gazz'uz", },
        { point = "objective", zone = "Durotar", x = 51.6, y = 9.8, status = "reported",
            place = "Skull Rock cave", npc = "Burning Blade Stash", },
    },
    ["troll-96877"] = {
        { point = "giver", zone = "Durotar", status = "unknown",
            npc = "Halikor", },
    },
    ["troll-840"] = {
        { point = "giver", zone = "Durotar", x = 50.8, y = 43.6, status = "reported",
            place = "Razor Hill", npc = "Takrin Pathseeker", },
        { point = "turnin", zone = "The Barrens", x = 62.3, y = 19.4, status = "reported",
            place = "Far Watch Post", npc = "Kargal Battlescar", },
    },
    ["troll-842"] = {
        { point = "turnin", zone = "The Barrens", x = 52.2, y = 31.0, status = "reported",
            npc = "Sergra Darkthorn", },
    },
    ["troll-809"] = {
        { point = "turnin", zone = "The Barrens", x = 62.3, y = 20.1, status = "reported",
            place = "Far Watch Post", npc = "Ak'Zeloth", },
    },
    ["troll-924"] = {
        { point = "objective", zone = "The Barrens", x = 48.0, y = 19.1, status = "reported",
            npc = "The Altar of Fire, Dreadmist Den", },
        { point = "giver", zone = "The Barrens", x = 62.3, y = 20.1, status = "reported",
            npc = "Ak'Zeloth", },
        { point = "turnin", zone = "The Barrens", x = 62.3, y = 20.1, status = "reported",
            npc = "Ak'Zeloth", },
    },
    ["troll-3082"] = {
        { point = "giver", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
            place = "Valley of Trials (the Den)", npc = "Gornek", },
        { point = "turnin", zone = "Durotar", x = 42.8, y = 69.3, status = "reported",
            npc = "Jen'shan", },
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
