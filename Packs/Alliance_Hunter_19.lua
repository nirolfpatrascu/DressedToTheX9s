-- Hunter 19, Alliance: the pack's data. Schema version 1, see
-- docs\PACK-SCHEMA.md; converted by briefs\PACK-CONVERSION.md.
--
-- Everything here is research, not measurement: hunter-19-alliance-pack-data.md
-- (25 December 2026, briefs\resources\pack-data\), section numbers below are that
-- file's. Rows several packs share are in Packs\Common.lua and are referred to by
-- ID; it names the file behind each value. What stayed out: briefs\P-missing.md.
-- XP that is not measured or confirmed is planned at the highest reported value; where
-- no file has a value xp is unknown.
--
-- The level 18 quests do not all fit into level 18 (section 5.2). Planned, as Florin asked
-- on 28 December 2026: Cultist's Armguards, 1198 and 1200, 13,550 XP of the 19,400. Optional
-- and without steps: the Night Watch quiver, 56, 57 and 58, 6,000 XP plus the XP of 64
-- kills in the open world, which is not known. Both together: 19,550 and the kills.
-- The pack names no races: the game's word for Skyborne is not known, and with a list they
-- would have no plan. For the same reason their pet quests (94978, 94979, 94013, 94050)
-- have no steps.
--
-- Sets only, no roles: every hunter shoots (Florin's rule of 28 December 2026).
-- PROPOSALS, not facts, to be checked in game:
--   "tier proposed"   every tier: the research's own proposal (section 4)
--   "level proposed"  a step whose level is in no research file: briefs\P-missing.md
--                     lists them

local addonName, ns = ...

local ALLIANCE = { faction = "Alliance" }

local pack = {
    id = "alliance-hunter-19",
    schema = 1,
    title = "Hunter 19 (Alliance)",
    class = "HUNTER",
    faction = "Alliance",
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

    -- Section 4. Within a slot the must items come first, and the first item is the pick.
    -- One enchant fits a row: an item several sets use has the one of its first set.
    items = {
        -- Head
        { id = 19972, common = true, sets = { "utility", "flag" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Lucky Fishing Hat; tier proposed
        { id = 4373, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Shadow Goggles; tier proposed
        -- Neck
        { id = 20444, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1249059, common = true } }, -- Sentinel's Medallion; tier proposed
        { id = 279870, common = true, sets = { "flag" }, tier = "optional",
            enchant = { id = 1249059, common = true } }, -- Tarnished Locket; tier proposed
        -- Shoulder
        { id = 5404, common = true, sets = { "damage" }, tier = "must" }, -- Serpent's Shoulders; tier proposed
        { id = 10657, common = true, sets = { "utility" }, tier = "want",
            source = { type = "quest", quest = 3370 } }, -- Talbar Mantle; tier proposed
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
        { id = 5193, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 1219587, common = true } }, -- Cape of the Brotherhood. No step; tier proposed
        -- Chest
        { id = 2041, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 20025, common = true } }, -- Tunic of Westfall; tier proposed
        { id = 10399, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 20026, common = true } }, -- Blackened Defias Armor; tier proposed
        -- Trapper's Leather Armor. No step: the Tunic is better; tier proposed
        { id = 252491, common = true, sets = { "damage", "utility" }, tier = "optional",
            enchant = { id = 20025, common = true } },
        -- Wrist
        -- Cultist's Armguards: 13,550 XP at 18; tier proposed
        { id = 270032, common = true, sets = { "damage", "utility", "flag" }, tier = "must",
            source = { type = "quest", quest = 1200 }, enchant = { id = 1248599, common = true } },
        { id = 3202, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 1248599, common = true } }, -- Forest Leather Bracers: no XP; tier proposed
        -- Hands
        { id = 10413, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 25080, common = true } }, -- Gloves of the Fang; tier proposed
        { id = 6586, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 25080, common = true } }, -- Scouting Gloves of Stamina; tier proposed
        -- Waist
        { id = 10412, common = true, sets = { "utility" }, tier = "want" }, -- Belt of the Fang; tier proposed
        { id = 10403, common = true, sets = { "damage" }, tier = "want" }, -- Blackened Defias Belt; tier proposed
        { id = 6468, common = true, sets = { "flag" }, tier = "want" }, -- Deviate Scale Belt; tier proposed
        -- Legs
        { id = 10410, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 15389, common = true } }, -- Leggings of the Fang; tier proposed
        { id = 270260, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 15389, common = true } }, -- Direhammer Leggings; tier proposed
        -- Feet
        -- Footpads of the Fang; tier proposed
        { id = 10411, common = true, sets = { "damage" }, tier = "must",
            enchant = { id = 1328948, common = true, status = "conflicting" } },
        -- Nat Pagle's Extreme Anglin' Boots; tier proposed
        { id = 19969, common = true, sets = { "utility", "flag" }, tier = "want",
            enchant = { id = 1328948, common = true, status = "conflicting" } },
        -- Finger (worn twice)
        -- Malignant Root; tier proposed
        { id = 282283, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        { id = 2933, common = true, sets = { "damage", "utility" }, tier = "want" }, -- Seal of Wrynn; tier proposed
        { id = 20439, common = true, sets = { "damage" }, tier = "want" }, -- Protector's Band; tier proposed
        { id = 284715, common = true, sets = { "flag" }, tier = "want" }, -- First Mate Band; tier proposed
        -- Found on 28 December 2026 (missing-data-batch1.md, section 2, REPORTED), optional and
        -- after the other rings, so no pick changes. Signet of the Zhevra: requires 18, +6
        -- Agility, +2 Spirit, bind on pickup, from Swiftmane, a rare in the Barrens. Lavishly
        -- Jeweled Ring: requires 17, the Deadmines; its stats are not in the file, so no set
        { id = 285330, common = true, sets = { "damage" }, tier = "optional" },
        { id = 1156, common = true, tier = "optional" },
        -- Trinket (worn twice)
        -- Greater Insignia of the Alliance; tier proposed
        { id = 274445, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        -- Minor Recombobulator; tier proposed
        { id = 4381, common = true, sets = { "utility", "flag" }, tier = "want" },
        { id = 273298, common = true, sets = { "damage" }, tier = "optional" }, -- Lookie's Spyglass; tier proposed
        -- Main hand and two-hand
        { id = 271203, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 23800, common = true } }, -- Segmented Spider Leg, two-hand; tier proposed
        { id = 1937, common = true, sets = { "utility" }, tier = "want",
            enchant = { id = 23804, common = true } }, -- Buzz Saw; tier proposed
        { id = 271204, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 23800, common = true } }, -- Meathook Slicer; tier proposed
        { id = 890, common = true, sets = { "utility" }, tier = "optional",
            enchant = { id = 23800, common = true } }, -- Twisted Chanter's Staff, two-hand. No step; tier proposed
        -- Ranged
        { id = 6469, common = true, sets = { "damage", "utility" }, tier = "must",
            enchant = { id = 1217206, common = true, status = "conflicting" } }, -- Venomstrike, a bow; tier proposed
        -- Lil Timmy's Peashooter, a gun; tier proposed
        { id = 13136, common = true, sets = { "damage" }, tier = "want",
            enchant = { id = 1217206, common = true, status = "conflicting" } },
        { id = 20438, common = true, sets = { "flag" }, tier = "want",
            enchant = { id = 1217206, common = true, status = "conflicting" } }, -- Outrunner's Bow; tier proposed
        -- Quiver and ammunition. The Night Watch pair: no steps, see the top of the file
        -- Small Quiver: 10% ranged attack speed; tier proposed
        { id = 5439, common = true, sets = { "damage", "utility", "flag" }, tier = "must" },
        -- Quiver of the Night Watch: 11%, 6,000 XP and kills; tier proposed
        { id = 3605, slot = "QUIVER", source = { type = "quest", quest = 58 }, status = "reported",
            sets = { "damage", "utility", "flag" }, tier = "optional" },
        { id = 3604, slot = "QUIVER", source = { type = "quest", quest = 58 }, status = "reported",
            sets = { "damage" }, tier = "optional" }, -- Bandolier of the Night Watch, for a gun; tier proposed
        -- Feathered Arrow; tier proposed
        { id = 3464, common = true, sets = { "damage", "utility", "flag" }, tier = "want" },
    },

    quests = {
        -- The gear quests and their chains (section 5): common rows
        [6981] = "common", [3370] = "common",
        [1198] = "common", [1200] = "common",
        [92415] = "common", [95161] = "common",
        [65] = "common", [132] = "common", [135] = "common", [141] = "common", [142] = "common",
        [155] = "common", [166] = "common",
        [373] = "common", [389] = "common", [391] = "common", [392] = "common", [393] = "common",
        [350] = "common", [2745] = "common", [2746] = "common", [434] = "common", [394] = "common",
        [395] = "common", [396] = "common",
        [8221] = "common", [8225] = "common",

        -- The Night Watch, in Duskwood: optional, no steps. 6,000 XP, and 64 kills
        [56] = { level = 24, minLevel = 18, xp = { value = 1450, status = "reported" } },
        [57] = { level = 26, minLevel = 18, xp = { value = 2100, status = "reported" } },
        [58] = { level = 30, minLevel = 18, xp = { value = 2450, status = "reported" } },

        -- The pet quests at 10 (section 2.3): 850 XP each, 420 for the last
        [94792] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Human)
        [94863] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Human)
        [94864] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Human)
        -- Training the Beast (Human)
        [94793] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        [6064] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Dwarf)
        [6084] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Dwarf)
        [6085] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast (Dwarf)
        [6086] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } }, -- Training the Beast (Dwarf)
        -- Taming the Beast (Night Elf)
        [6063] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Taming the Beast (Night Elf)
        [6101] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Taming the Beast (Night Elf)
        [6102] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } },
        -- Training the Beast (Night Elf)
        [6103] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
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
        -- Training (section 2.1) is added below.

        -- The pet quests, by race (section 2.3). The Hunter's Path before them is optional. The race
        -- words are what UnitRace should give (UNVERIFIED ID02)
        { id = "human-94792", type = "quest", quest = 94792, phase = 10,
            needs = { race = "Human" },
            note = "Taming the Beast: use the Taming Rod on a Rockhide Boar (45.8, 78.2), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Elwynn Forest", x = 41.2, y = 66.2, status = "reported",
                    place = "Goldshire", npc = "Josephine Carson" },
            } },
        { id = "human-94863", type = "quest", quest = 94863, phase = 10,
            needs = { race = "Human" },
            after = { "human-94792" },
            note = "Taming the Beast: use the Taming Rod on a Gray Forest Wolf (64.1, 65.3), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Elwynn Forest", x = 41.2, y = 66.2, status = "reported",
                    place = "Goldshire", npc = "Josephine Carson" },
            } },
        { id = "human-94864", type = "quest", quest = 94864, phase = 10,
            needs = { race = "Human" },
            after = { "human-94863" },
            note = "Taming the Beast: use the Taming Rod on a Young Forest Bear (46.9, 78.3), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Elwynn Forest", x = 41.2, y = 66.2, status = "reported",
                    place = "Goldshire", npc = "Josephine Carson" },
            } },
        { id = "human-94793", type = "quest", quest = 94793, phase = 10,
            needs = { race = "Human" },
            after = { "human-94864" },
            note = "Training the Beast: walk to the pet trainer.",
            location = {
                { point = "turnin", zone = "Elwynn Forest", x = 41.8, y = 66.4, status = "reported",
                    place = "Goldshire", npc = "Isaac Chan" },
            } },
        { id = "human-tame", type = "tame", phase = 10,
            needs = { race = "Human" },
            after = { "human-94793" },
            note = "Tame Beast and the pet abilities come from the four pet quests. Tame a pet; "
                .. "done once you have a pet out." },
        { id = "dwarf-6064", type = "quest", quest = 6064, phase = 10,
            needs = { race = "Dwarf" },
            note = "Taming the Beast: use the Taming Rod on a Large Crag Boar (48.0, 56.7), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Dun Morogh", x = 45.8, y = 53.0, status = "reported",
                    place = "Kharanos", npc = "Grif Wildheart" },
            } },
        { id = "dwarf-6084", type = "quest", quest = 6084, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-6064" },
            note = "Taming the Beast: use the Taming Rod on a Snow Leopard (48.5, 59.1), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Dun Morogh", x = 45.8, y = 53.0, status = "reported",
                    place = "Kharanos", npc = "Grif Wildheart" },
            } },
        { id = "dwarf-6085", type = "quest", quest = 6085, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-6084" },
            note = "Taming the Beast: use the Taming Rod on an Ice Claw Bear (46.4, 63.4), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Dun Morogh", x = 45.8, y = 53.0, status = "reported",
                    place = "Kharanos", npc = "Grif Wildheart" },
            } },
        { id = "dwarf-6086", type = "quest", quest = 6086, phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-6085" },
            note = "Training the Beast: walk to the pet trainer.",
            location = {
                { point = "turnin", zone = "Ironforge", x = 70.9, y = 85.8, status = "reported",
                    place = "Hall of Arms", npc = "Belia Thundergranite" },
            } },
        { id = "dwarf-tame", type = "tame", phase = 10,
            needs = { race = "Dwarf" },
            after = { "dwarf-6086" },
            note = "Tame Beast and the pet abilities come from the four pet quests. Tame a pet; "
                .. "done once you have a pet out." },
        { id = "nightelf-6063", type = "quest", quest = 6063, phase = 10,
            needs = { race = "NightElf" },
            note = "Taming the Beast: use the Taming Rod on a Webwood Lurker (53.5, 61.9), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Teldrassil", x = 56.7, y = 59.5, status = "reported",
                    place = "Dolanaar", npc = "Dazalar" },
            } },
        { id = "nightelf-6101", type = "quest", quest = 6101, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-6063" },
            note = "Taming the Beast: use the Taming Rod on a Nightsaber Stalker (50.9, 77.2), "
                .. "then return.",
            location = {
                { point = "giver", zone = "Teldrassil", x = 56.7, y = 59.5, status = "reported",
                    place = "Dolanaar", npc = "Dazalar" },
            } },
        { id = "nightelf-6102", type = "quest", quest = 6102, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-6101" },
            note = "Taming the Beast: use the Taming Rod on a Strigid Screecher (51.9, 77.4), then "
                .. "return.",
            location = {
                { point = "giver", zone = "Teldrassil", x = 56.7, y = 59.5, status = "reported",
                    place = "Dolanaar", npc = "Dazalar" },
            } },
        { id = "nightelf-6103", type = "quest", quest = 6103, phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-6102" },
            note = "Training the Beast: walk to the pet trainer.",
            location = {
                { point = "turnin", zone = "Darnassus", x = 40.3, y = 8.9, status = "reported",
                    place = "Cenarion Enclave", npc = "Jocaste" },
            } },
        { id = "nightelf-tame", type = "tame", phase = 10,
            needs = { race = "NightElf" },
            after = { "nightelf-6103" },
            note = "Tame Beast and the pet abilities come from the four pet quests. Tame a pet; "
                .. "done once you have a pet out." },
        { id = "buy-small-quiver", type = "buy", item = 5439, phase = 10 },

        -- Professions (section 8): Engineering from the start, no Leatherworking
        -- level proposed:
        { id = "prof-learn-engineering", type = "train", phase = 10, doneWhen = { learned = { "Engineering" } },
            note = "Learn Engineering, and keep it: its items need the skill to be used." },
        -- level proposed:
        { id = "prof-learn-skinning", type = "train", phase = 10, doneWhen = { learned = { "Skinning" } },
            note = "Learn Skinning as the second profession. Mining is the alternative: it feeds "
                .. "Engineering." },
        -- level proposed:
        { id = "prof-learn-fishing", type = "train", phase = 10, doneWhen = { learned = { "Fishing" } },
            note = "Learn Fishing: the fishing contest's hat and boots need Fishing 1 to wear." },
        -- level proposed:
        { id = "prof-engineering-150", type = "note", phase = 10,
            doneWhen = { profession = "Engineering", rank = "journeyman" },
            after = { "prof-learn-engineering" },
            note = "Engineering to 150, the cap at 19: Shadow Goggles need 120, the Recombobulator "
                .. "140." },

        -- Tunic of Westfall (section 5)
        { id = "westfall-65", type = "quest", quest = 65, phase = 14,
            needs = { carry = true },
            note = "The Defias Brotherhood, quest 1 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
            } },
        { id = "westfall-132", type = "quest", quest = 132, phase = 14,
            needs = { carry = true },
            after = { "westfall-65" },
            note = "The Defias Brotherhood, quest 2 of 7",
            location = {
                { point = "giver", zone = "Redridge Mountains", x = 21.4, y = 45.4, status = "reported",
                    npc = "Wiley the Black" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-135", type = "quest", quest = 135, phase = 14,
            needs = { carry = true },
            after = { "westfall-132" },
            note = "The Defias Brotherhood, quest 3 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "westfall-141", type = "quest", quest = 141, phase = 14,
            needs = { carry = true },
            after = { "westfall-135" },
            note = "The Defias Brotherhood, quest 4 of 7",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-142", type = "quest", quest = 142, phase = 14,
            needs = { carry = true },
            after = { "westfall-141" },
            note = "The Defias Brotherhood, quest 5 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-155", type = "quest", quest = 155, phase = 14,
            needs = { carry = true },
            after = { "westfall-142" },
            note = "The Defias Brotherhood, quest 6 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 55.7, y = 47.5, status = "reported",
                    npc = "The Defias Traitor" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        { id = "westfall-166", type = "quest", quest = 166, phase = 14,
            needs = { carry = true },
            after = { "westfall-155" },
            note = "The Defias Brotherhood, quest 7 of 7",
            location = {
                { point = "giver", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
                { point = "turnin", zone = "Westfall", x = 56.3, y = 47.5, status = "reported",
                    place = "Sentinel Hill", npc = "Gryan Stoutmantle" },
            } },
        -- Talbar Mantle, Tarnished Locket, Seal of Wrynn (section 5)
        { id = "wc-6981", type = "quest", quest = 6981, phase = 15,
            needs = { carry = true },
            note = "The Glowing Shard (the item drops from Mutanus, Wailing Caverns)",
            location = {
                { point = "turnin", zone = "The Barrens", x = 63.0, y = 37.2, status = "reported",
                    place = "Ratchet", npc = "Sputtervalve" },
            } },
        { id = "wc-3370", type = "quest", quest = 3370, phase = 15,
            needs = { carry = true },
            after = { "wc-6981" },
            note = "In Nightmares",
            location = {
                { point = "giver", zone = "The Barrens", x = 48.2, y = 32.8, status = "reported",
                    npc = "Falla Sagewind" },
                { point = "turnin", zone = "Darnassus", x = 35.4, y = 8.4, status = "reported",
                    npc = "Mathrengyl Bearwalker" },
            } },
        { id = "lordaeron-92415", type = "quest", quest = 92415, phase = 15,
            needs = { carry = true },
            note = "Remember That I Love You, quest 1 of 2",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
            } },
        { id = "lordaeron-95161", type = "quest", quest = 95161, phase = 15,
            needs = { carry = true },
            after = { "lordaeron-92415" },
            note = "Remember That I Love You, quest 2 of 2",
            location = {
                { point = "giver", zone = "Stormwind City", x = 56.3, y = 54.0, status = "reported",
                    npc = "Orphan Matron Nightingale" },
                { point = "turnin", zone = "Duskwood", x = 73.0, y = 44.4, status = "reported",
                    place = "Darkshire", npc = "Avette Fellwood" },
            } },
        { id = "wrynn-373", type = "quest", quest = 373, phase = 16,
            needs = { carry = true },
            note = "Seal of Wrynn, quest 1 of 12",
            location = {
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-389", type = "quest", quest = 389, phase = 16,
            needs = { carry = true },
            after = { "wrynn-373" },
            note = "Seal of Wrynn, quest 2 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
            } },
        { id = "wrynn-391", type = "quest", quest = 391, phase = 16,
            needs = { carry = true },
            after = { "wrynn-389" },
            note = "Seal of Wrynn, quest 3 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
                { point = "turnin", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
            } },
        { id = "wrynn-392", type = "quest", quest = 392, phase = 16,
            needs = { carry = true },
            after = { "wrynn-391" },
            note = "Seal of Wrynn, quest 4 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 51.5, y = 69.4, status = "reported",
                    npc = "Warden Thelwater" },
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-393", type = "quest", quest = 393, phase = 16,
            needs = { carry = true },
            after = { "wrynn-392" },
            note = "Seal of Wrynn, quest 5 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "wrynn-350", type = "quest", quest = 350, phase = 16,
            needs = { carry = true },
            after = { "wrynn-393" },
            note = "Seal of Wrynn, quest 6 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
            } },
        { id = "wrynn-2745", type = "quest", quest = 2745, phase = 16,
            needs = { carry = true },
            after = { "wrynn-350" },
            note = "Seal of Wrynn, quest 7 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
                { point = "turnin", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
            } },
        { id = "wrynn-2746", type = "quest", quest = 2746, phase = 16,
            needs = { carry = true },
            after = { "wrynn-2745" },
            note = "Seal of Wrynn, quest 8 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
                { point = "turnin", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
            } },
        { id = "wrynn-434", type = "quest", quest = 434, phase = 16,
            needs = { carry = true },
            after = { "wrynn-2746" },
            note = "Seal of Wrynn, quest 9 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 73.2, y = 35.6, status = "reported",
                    npc = "Tyrion" },
                { point = "turnin", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
            } },
        { id = "wrynn-394", type = "quest", quest = 394, phase = 16,
            needs = { carry = true },
            after = { "wrynn-434" },
            note = "Seal of Wrynn, quest 10 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 66.0, y = 74.1, status = "reported",
                    npc = "Elling Trias" },
                { point = "turnin", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
            } },
        { id = "wrynn-395", type = "quest", quest = 395, phase = 16,
            needs = { carry = true },
            after = { "wrynn-394" },
            note = "Seal of Wrynn, quest 11 of 12",
            location = {
                { point = "giver", zone = "Stormwind City", x = 78.3, y = 70.7, status = "reported",
                    npc = "Master Mathias Shaw" },
                { point = "turnin", zone = "Stormwind City", x = 57.7, y = 47.9, status = "reported",
                    npc = "Baros Alexston" },
            } },
        { id = "wrynn-396", type = "quest", quest = 396, phase = 16,
            needs = { carry = true },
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
        { id = "dungeon-segmented-spider-leg", type = "dungeon", item = 271203, phase = 15,
            dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "damage" },
            note = "Segmented Spider Leg, from Witherfang: 2.29% in one source, so expect many "
                .. "runs." },
        { id = "dungeon-meathook-slicer", type = "dungeon", item = 271204, phase = 15, dungeon = "Ruins of Lordaeron",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-belt-of-the-fang", type = "dungeon", item = 10412, phase = 16, dungeon = "WC",
            needs = { carry = true, set = "utility" } },
        -- level proposed:
        { id = "note-skill-guns", type = "note", phase = 16, manual = true,
            needs = { set = "damage" },
            note = "Lil Timmy's Peashooter needs the Guns skill. Which weapon your race starts "
                .. "with is not known; if it is not guns, learn them for 10 silver. A first visit "
                .. "to a city gives XP: go before 19.",
            location = {
                { point = "trainer", zone = "Ironforge", x = 62.2, y = 89.6, status = "reported",
                    place = "Timberline Arms", npc = "Buliwyf Stonehand" },
            } },
        -- level proposed:
        { id = "note-skill-bows", type = "note", phase = 17, manual = true,
            note = "Venomstrike needs the Bows skill. If you do not have it, learn it for 10 "
                .. "silver. A first visit to a city gives XP: go before 19.",
            location = {
                { point = "trainer", zone = "Darnassus", x = 57.6, y = 46.7, status = "reported",
                    place = "Warrior's Terrace", npc = "Ilyenia Moonfire" },
            } },
        { id = "buy-lil-timmys-peashooter", type = "buy", item = 13136, phase = 16,
            needs = { gold = "some", set = "damage" } },
        { id = "dungeon-leggings-of-the-fang", type = "dungeon", item = 10410, phase = 17, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-footpads-of-the-fang", type = "dungeon", item = 10411, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-blackened-defias-belt", type = "dungeon", item = 10403, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-sporid-cape", type = "dungeon", item = 6629, phase = 17, dungeon = "WC",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-blackened-defias-armor", type = "dungeon", item = 10399, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        { id = "dungeon-first-mate-band", type = "dungeon", item = 284715, phase = 17, dungeon = "DM",
            needs = { carry = true, set = "flag" } },
        -- level proposed:
        { id = "note-final-pet", type = "note", phase = 17, manual = true,
            note = "Tame and bond the pet you want to keep before 19. Two sources say a pet only "
                .. "grows by kills that give you XP, so one tamed at 19 may stay as it is. Not "
                .. "checked in game." },
        -- level proposed:
        { id = "note-arrive-at-18", type = "note", phase = 17, doneWhen = { level = 18 },
            needs = { carry = true },
            note = "Arrive at level 18 with at most 5,849 XP in the bar: In Search of Thaelrid "
                .. "(5,700) and Blackfathom Villainy (7,850) are planned at 13,550 of the 19,400 "
                .. "XP of level 18." },

        -- Level 18
        { id = "note-armguards-or-quiver", type = "note", phase = 18, manual = true,
            note = "The plan takes Cultist's Armguards: 13,550 XP at 18. The Quiver of the Night "
                .. "Watch is optional and has no steps: its three quests are planned at 6,000 XP, "
                .. "plus 64 kills in the open world whose XP is not known. Both come to 19,550 XP, "
                .. "more than the 19,400 of level 18. The quiver gives 11% ranged attack speed, a "
                .. "vendor's 10%." },
        { id = "dungeon-serpents-shoulders", type = "dungeon", item = 5404, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-glowing-lizardscale-cloak", type = "dungeon", item = 6449, phase = 18, dungeon = "WC",
            needs = { carry = true, set = "damage" } },
        { id = "dungeon-buzz-saw", type = "dungeon", item = 1937, phase = 18, dungeon = "DM",
            needs = { carry = true, set = "utility" } },
        -- level proposed:
        { id = "craft-double-stitched-shoulders", type = "craft", item = 4314, phase = 18,
            needs = { set = "flag" },
            note = "Double-Stitched Woolen Shoulders: Tailoring 85, so from another character, or "
                .. "the auction house." },
        { id = "buy-scouting-gloves", type = "buy", item = 6586, phase = 18,
            needs = { gold = "some", set = "flag" } },
        { id = "buy-deviate-scale-belt", type = "buy", item = 6468, phase = 18,
            needs = { gold = "some", set = "flag" } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true, set = "damage" } },
        -- level proposed:
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18,
            needs = { set = "damage" },
            after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18, -- level proposed
            after = { "prof-engineering-150" } },
        { id = "rep-sentinels-medallion", type = "item", item = 20444, phase = 18,
            needs = { faction = "Alliance", set = "damage" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-protectors-band", type = "item", item = 20439, phase = 18,
            needs = { set = "damage" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "rep-outrunners-bow", type = "item", item = 20438, phase = 18,
            needs = { set = "flag" },
            location = {
                { point = "vendor", zone = "Ashenvale", status = "reported",
                    npc = "Illiyana Moonblaze" },
            } },
        { id = "pvp-greater-insignia-alliance", type = "item", item = 274445, phase = 18, -- level proposed
            needs = { faction = "Alliance" } },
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
        { id = "buy-feathered-arrow", type = "buy", item = 3464, phase = 18, needs = { gold = "some" } },

        -- The level 18 quests, then the trade whose XP is not known
        { id = "bfd-1198", type = "quest", quest = 1198, phase = 18,
            needs = { carry = true },
            note = "In Search of Thaelrid",
            location = {
                { point = "giver", zone = "Darnassus", x = 55.4, y = 25.0, status = "reported",
                    npc = "Dawnwatcher Shaedlass" },
            } },
        { id = "bfd-1200", type = "quest", quest = 1200, phase = 18,
            needs = { carry = true },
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
            after = { "bfd-1200", "trade-malignant-root" } },

        -- Left for the target level: what needs 19 to equip. Nothing here is a quest (section 5).
        { id = "dungeon-venomstrike", type = "dungeon", item = 6469, phase = 19, atTarget = true, dungeon = "WC",
            needs = { carry = true },
            note = "Enter Wailing Caverns once before 19: a first visit gives XP." },
        { id = "buy-sentry-cloak", type = "buy", item = 2059, phase = 19, atTarget = true,
            needs = { gold = "some" } },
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
            { item = 3390, common = true },
            { item = 2454, common = true },
            { item = 3389, common = true },
            { item = 21151, common = true },
            { item = 2871, common = true },
            { item = 14530, common = true },
            { item = 4380, common = true },
            { item = 4384, common = true },
        },
        ammo = { { item = 3464 } },
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
}

-- Training (section 2.1), at the levels with something to train.
-- One step per level for the whole faction, because a step has one place.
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
    { id = "alliance", needs = ALLIANCE, location = {
        { point = "trainer", zone = "Stormwind City", x = 67.4, y = 36.4, status = "reported",
            place = "Dwarven District", npc = "Einris Brightspear" },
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
