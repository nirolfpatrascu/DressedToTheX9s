-- The common pack: rows that are the same for every class. Schema version 1,
-- see docs\PACK-SCHEMA.md ("The common pack").
--
-- A class pack takes a row from here by its ID: xpPerLevel = "common",
-- quests[id] = "common", dungeons[key] = "common", common = true on an item,
-- on an item's enchant or on a prep entry, and a profession cap's ID as a
-- doneWhen rank or maxRank. The rows are copied into the class pack when it
-- registers, so a value corrected here is corrected in every pack that refers
-- to it. This file must load before the class packs (see the TOC).
--
-- Only class-neutral data lives here, moved out of the Hunter 19 (Horde) pack
-- on 25 December 2026 with its values unchanged. Like that pack, it is
-- research, not measurement, from the files in briefs\resources\pack-data\
-- (23 December 2026), none of it checked in game:
--   level sizes      hunter-19-orc-route-1-to-12.md, section 3 (levels 1 to 13);
--                    levels 14 to 17 given by Florin (Classic curve);
--                    levels 18 and 19 from hunter-19-pack-data-batch1.md, section 5
--   dungeons         batch1, section 4; the two new dungeons from batch2, section 1
--   quests           batch1, section 3; the Wailing Caverns quests and the
--                    Leaders of the Fang chain from hunter-19-barrens-route-12-to-17.md, section 3
--   items            batch2, section 2 (Warsong Outriders)
--   enchants         batch1, section 6
--   consumables      batch1, section 6
--   profession caps  hunter-19-bis-and-profession-order.md, section 1
-- Added on 28 December 2026 from warrior-19-pack-data.md (25 December 2026, both
-- factions): the entry levels, the gear quests with their chains, the gear, the
-- Alliance reputation items, enchants and consumables that other classes' research
-- files name too. Where a row was here already, it keeps its value and label.
-- Added on the same day from paladin-19-pack-data.md (25 December 2026): the Seal
-- of Wrynn chain, The Stockade, and gear, enchants and consumables for healers.
-- What the files have no ID for stays out (briefs\P-missing.md).

local addonName, ns = ...

ns.RegisterCommon({
    schema = 1,
    dataBuild = 71427,
    dataDate = "2026-12-23",

    -- The XP from the start of each level to the next. Levels 1 to 17: the Classic
    -- curve. The client's own size replaces each one on reaching that level.
    xpPerLevel = {
        [1] = { value = 400, status = "baseline" },
        [2] = { value = 900, status = "baseline" },
        [3] = { value = 1400, status = "baseline" },
        [4] = { value = 2100, status = "baseline" },
        [5] = { value = 2800, status = "baseline" },
        [6] = { value = 3600, status = "baseline" },
        [7] = { value = 4500, status = "baseline" },
        [8] = { value = 5400, status = "baseline" },
        [9] = { value = 6500, status = "baseline" },
        [10] = { value = 7600, status = "baseline" },
        [11] = { value = 8800, status = "baseline" },
        [12] = { value = 10100, status = "baseline" },
        [13] = { value = 11400, status = "baseline" },
        [14] = { value = 12900, status = "baseline" },
        [15] = { value = 14400, status = "baseline" },
        [16] = { value = 16000, status = "baseline" },
        [17] = { value = 17700, status = "baseline" },
        [18] = { value = 19400, status = "reported" },
        [19] = { value = 21300, status = "reported" },
    },

    -- enemyMaxLevel is the highest enemy level, for the carry rule (a helper more
    -- than 12 levels above the enemies gets you no kill XP: CONFIRMED). carryNote is
    -- the helper level the research gives. entryLevel: warrior
    -- file, section 6 (REPORTED; whether the portal enforces it is unknown); none is
    -- listed for the two new dungeons. No file gives instance IDs (check C5).
    dungeons = {
        RFC = { enemyMaxLevel = 16, entryLevel = 10, status = "reported",
            carryNote = "A helper at level 29 or higher keeps your kill XP at zero." },
        WC = { enemyMaxLevel = 24, entryLevel = 10, status = "conflicting",
            carryNote = "A helper at level 35 or higher keeps your kill XP at zero; 37 if the enemies "
                .. "reach 24 (sources say 22 or 24)." },
        DM = { enemyMaxLevel = 21, entryLevel = 10, status = "conflicting",
            carryNote = "A helper at level 34 or higher keeps your kill XP at zero (sources say the "
                .. "enemies reach 20 or 21)." },
        SFK = { enemyMaxLevel = 26, entryLevel = 14, status = "reported",
            carryNote = "A helper at level 39 or higher keeps your kill XP at zero." },
        BFD = { enemyMaxLevel = 28, entryLevel = 15, status = "reported",
            carryNote = "A helper at level 41 or higher keeps your kill XP at zero." },
        ["Hall of Thanes"] = { enemyMaxLevel = 20, status = "conflicting",
            carryNote = "The two new dungeons have enemies up to 18 and 20 (helper 31 and 33); "
                .. "the source does not say which is which, so plan a helper at 33." },
        ["Ruins of Lordaeron"] = { enemyMaxLevel = 20, status = "conflicting",
            carryNote = "The two new dungeons have enemies up to 18 and 20 (helper 31 and 33); "
                .. "the source does not say which is which, so plan a helper at 33." },
        -- Druid, hunter-19-alliance, mage, priest and shaman files, dungeon sections
        Stockade = { enemyMaxLevel = 29, entryLevel = 15, status = "reported",
            carryNote = "A helper at level 42 or higher keeps your kill XP at zero." },
    },

    -- Gear quests any class can do, the quests done inside a dungeon, and the
    -- chain that leads to them. Dungeon quests are planned at their highest
    -- reported XP.
    quests = {
        -- Arugal Must Die (Seal of Sylvanas)
        [1014] = { level = 27, minLevel = 18, dungeon = "SFK",
            xp = { value = 8850, low = 3300, status = "conflicting" } },
        -- Blackfathom Villainy (Cultist's Armguards)
        [6561] = { level = 27, minLevel = 18, dungeon = "BFD",
            xp = { value = 7850, low = 3300, status = "conflicting" } },
        -- The Glowing Shard
        [6981] = { level = 26, minLevel = 15, dungeon = "WC",
            xp = { value = 7700, low = 2650, status = "conflicting" } },
        -- In Nightmares (Talbar Mantle)
        [3369] = { level = 25, minLevel = 15, dungeon = "WC", xp = { value = 2000, status = "reported" } },
        -- The fishing contest: Keefer's Angelfish (Lucky Fishing Hat) and Brownell's
        -- Blue Striped Racer (Nat Pagle's Extreme Anglin' Boots)
        [8221] = { xp = { value = 0, status = "reported" } },
        [8225] = { xp = { value = 0, status = "reported" } },
        -- Friend of the Library (Erudite's Amulet). missing-data-batch1.md, section 1.1: 160 XP
        -- once ([OOG]) or for each of the ten books (a player report), so 1,600 is planned
        -- until one book is measured. Level: about 23 there, 20 in the older files
        [78150] = { level = 23, xp = { value = 1600, low = 160, status = "conflicting" } },
        -- Wailing Caverns: the Leaders of the Fang chain (two steps in Thunder Bluff)
        [1489] = { level = 16, minLevel = 12, xp = { value = 290, status = "reported" } }, -- Hamuul Runetotem
        [1490] = { level = 16, minLevel = 12, xp = { value = 120, status = "reported" } }, -- Nara Wildmane
        -- Leaders of the Fang (Crescent Staff)
        [914] = { level = 22, minLevel = 15, dungeon = "WC", xp = { value = 2200, status = "reported" } },
        [1486] = { level = 17, minLevel = 13, dungeon = "WC", -- Deviate Hides
            xp = { value = 3100, low = 1600, status = "conflicting" } },
        -- Smart Drinks
        [1491] = { level = 18, minLevel = 13, dungeon = "WC", xp = { value = 1350, status = "reported" } },
        -- Serpentbloom
        [962] = { level = 18, minLevel = 14, dungeon = "WC", xp = { value = 1350, status = "reported" } },
        -- Trouble at the Docks
        [959] = { level = 18, minLevel = 14, dungeon = "WC", xp = { value = 1350, status = "reported" } },
        -- Deviate Eradication
        [1487] = { level = 21, minLevel = 15, dungeon = "WC", xp = { value = 2050, status = "reported" } },

        -- Added from warrior-19-pack-data.md, section 5. Where that file has no value, the
        -- other files in briefs\resources\pack-data\ are used (decided by Florin on 28
        -- December 2026) and the row names the file: "hunter-19-alliance" is
        -- hunter-19-alliance-pack-data.md, section 5.1. Files that disagree: the highest,
        -- conflicting. A quest no file has a value for has xp unknown.
        -- The Defias Brotherhood: the final quest (9,750 in the warrior file and six others;
        -- hunter-19-alliance also has 6,200), then the chain before it, in order
        -- (hunter-19-alliance)
        [166] = { level = 22, minLevel = 14, dungeon = "DM",
            xp = { value = 9750, low = 6200, status = "conflicting" } },
        [65] = { level = 18, minLevel = 14, xp = { value = 1350, status = "reported" } },
        [132] = { level = 18, minLevel = 14, xp = { value = 675, status = "reported" } },
        [135] = { level = 18, minLevel = 14, xp = { value = 675, status = "reported" } },
        [141] = { level = 18, minLevel = 14, xp = { value = 340, status = "reported" } },
        [142] = { level = 18, minLevel = 14, xp = { value = 1350, status = "reported" } },
        [155] = { level = 18, minLevel = 14, xp = { value = 1700, status = "reported" } },
        -- Blackfathom Villainy (Alliance), and In Search of Thaelrid before it
        -- (hunter-19-alliance; whether 1200 needs it is unknown)
        [1200] = { level = 27, minLevel = 18, dungeon = "BFD",
            xp = { value = 7850, low = 3300, status = "conflicting" } },
        [1198] = { level = 24, minLevel = 18, xp = { value = 5700, status = "reported" } },
        -- Raene's Cleansing: the final quest, then the chain before it, in order
        -- (missing-data-batch1.md, section 1.2, from [OOG]). All eleven need level 18 and
        -- give 17,385 XP together, of the 19,400 of level 18: no pack has steps for the
        -- chain. The final quest is "about 31" there, 30 in the older files
        [1046] = { level = 31, minLevel = 18, xp = { value = 3050, status = "reported" } },
        [991] = { level = 19, minLevel = 18, xp = { value = 1450, status = "reported" } },
        [1023] = { level = 21, minLevel = 18, xp = { value = 1250, status = "reported" } },
        [1024] = { level = 21, minLevel = 18, xp = { value = 825, status = "reported" } },
        [1026] = { level = 27, minLevel = 18, xp = { value = 2200, status = "reported" } },
        [1027] = { level = 28, minLevel = 18, xp = { value = 2300, status = "reported" } },
        [1028] = { level = 28, minLevel = 18, xp = { value = 1700, status = "reported" } },
        [1055] = { level = 28, minLevel = 18, xp = { value = 230, status = "reported" } },
        [1029] = { level = 28, minLevel = 18, xp = { value = 230, status = "reported" } },
        [1030] = { level = 28, minLevel = 18, xp = { value = 1700, status = "reported" } },
        [1045] = { level = 30, minLevel = 18, xp = { value = 2450, status = "reported" } },
        -- WANTED: Chok'sul (missing-data-batch1.md, section 1.1; "about 24" there, 22 before)
        [256] = { level = 24, minLevel = 17, xp = { value = 1750, status = "reported" } },
        -- Remember That I Love You: part 2, then the part before it (hunter-19-alliance)
        [95161] = { level = 22, minLevel = 15, xp = { value = 180, status = "reported" } },
        [92415] = { level = 22, minLevel = 15, dungeon = "Ruins of Lordaeron",
            xp = { value = 6200, status = "reported" } },
        -- Deathstalkers in Shadowfang: 5,350 in missing-data-batch1.md, section 1.1 ([OOG]),
        -- 2,000 in druid-19-pack-data.md, section 5 (a copy of a database from the beta)
        [1098] = { level = 25, minLevel = 18, dungeon = "SFK",
            xp = { value = 5350, low = 2000, status = "conflicting" } },
        -- Battle of Hillsbrad, the final quest (old comment: 2,250 XP; no Forever value).
        -- No pack has steps for it (Florin, 28 December 2026: not for now)
        [550] = { level = 32, minLevel = 19, xp = { status = "unknown" } },
        -- The chain before Leaders of the Fang (914), before Hamuul Runetotem (1489). The
        -- order is in the warrior file; level and XP are from
        -- hunter-19-barrens-route-12-to-17.md, section 2 (kept by Florin on 28 December 2026).
        [886] = { level = 10, minLevel = 10, xp = { value = 85, status = "reported" } }, -- The Barrens Oases
        [870] = { level = 13, minLevel = 10, xp = { value = 675, status = "reported" } }, -- The Forgotten Pools
        [877] = { level = 16, minLevel = 10, xp = { value = 1150, status = "reported" } }, -- The Stagnant Oasis
        [880] = { level = 16, minLevel = 10, xp = { value = 1150, status = "reported" } }, -- Altered Beings

        -- Added from paladin-19-pack-data.md, section 5, on 28 December 2026.
        -- In Nightmares, Alliance (2,000 XP in four files)
        [3370] = { level = 25, minLevel = 15, dungeon = "WC", xp = { value = 2000, status = "reported" } },
        -- The Seal of Wrynn chain, in order: levels and XP from hunter-19-alliance (the
        -- paladin file has the order, and 3,750 for the last quest from old comments only)
        -- The Unsent Letter (the item drops from Edwin VanCleef)
        [373] = { level = 22, minLevel = 16, dungeon = "DM", xp = { value = 2050, status = "reported" } },
        [389] = { level = 22, minLevel = 16, xp = { value = 440, status = "reported" } }, -- Bazil Thredd
        -- The Stockade Riots
        [391] = { level = 29, minLevel = 16, dungeon = "Stockade", xp = { value = 4950, status = "reported" } },
        [392] = { level = 29, minLevel = 16, xp = { value = 600, status = "reported" } }, -- The Curious Visitor
        [393] = { level = 29, minLevel = 16, xp = { value = 600, status = "reported" } }, -- Shadow of the Past
        [350] = { level = 31, minLevel = 16, xp = { value = 250, status = "reported" } }, -- Look to an Old Friend
        [2745] = { level = 31, minLevel = 16, xp = { value = 250, status = "reported" } }, -- Infiltrating the Castle
        [2746] = { level = 31, minLevel = 16, xp = { value = 625, status = "reported" } }, -- Items of Some Consequence
        [434] = { level = 31, minLevel = 16, xp = { value = 1900, status = "reported" } }, -- The Attack!
        [394] = { level = 31, minLevel = 16, xp = { value = 250, status = "reported" } }, -- The Head of the Beast
        [395] = { level = 31, minLevel = 16, xp = { value = 625, status = "reported" } }, -- Brotherhood's End
        [396] = { level = 31, minLevel = 16, xp = { value = 3750, status = "reported" } }, -- An Audience with the King
        -- Added from priest-19-pack-data.md, section 5 (druid and mage files too). XP, levels
        -- and the dungeon of 92401: missing-data-batch1.md, section 1.1 ([OOG])
        -- A Frightened Request ("about 24")
        [92401] = { level = 24, minLevel = 15, dungeon = "Ruins of Lordaeron",
            xp = { value = 4600, status = "reported" } },
        -- The Book of Ur
        [1013] = { level = 26, minLevel = 16, dungeon = "SFK", xp = { value = 5600, status = "reported" } },
        [981] = { minLevel = 13, xp = { status = "unknown" } }, -- The Tower of Althalaxx, the last quest
        -- Allegiance to the Old Gods, part 2 (warlock file, section 5): no minimum level, no XP
        [6565] = { level = 26, xp = { status = "unknown" } },

        -- Added from missing-data-batch1.md, section 1.1, on 28 December 2026 ([OOG], game data
        -- 1.60.1): quests whose ID no file had before. REPORTED.
        -- Horde Presence (Jutebraid Gloves; level 30, elite) and The Runed Scroll before it
        [3514] = { level = 30, minLevel = 15, xp = { value = 2950, status = "reported" } },
        [3513] = { level = 25, minLevel = 15, xp = { value = 2550, status = "reported" } },
        -- Retrieval for Mauren (Spellcrafter Wand)
        [1078] = { level = 26, minLevel = 17, xp = { value = 2100, status = "reported" } },
        -- Dangerous! (Charred Wand). It needs level 19: no pack has a step for it
        [567] = { level = 30, minLevel = 19, xp = { value = 2300, status = "reported" } },
        -- Hidden Enemies, in order (Kris of Orgrimmar, Axe of Orgrimmar). 5728 is done inside
        -- Ragefire Chasm. Which of them gives the reward is not known
        [5726] = { level = 12, minLevel = 9, xp = { value = 900, status = "reported" } },
        [5727] = { level = 12, minLevel = 9, xp = { value = 460, status = "reported" } },
        [5728] = { level = 16, minLevel = 9, dungeon = "RFC", xp = { value = 2350, status = "reported" } },
        [5729] = { level = 15, minLevel = 9, xp = { value = 110, status = "reported" } },
        [5730] = { level = 16, minLevel = 9, xp = { value = 1450, status = "reported" } },
        -- Old Ironforge Incursion (Ironforge Greathammer; the warrior file places it in the Hall
        -- of Thanes) and Underground Map before it
        [96393] = { level = 16, minLevel = 9, dungeon = "Hall of Thanes",
            xp = { value = 3200, status = "reported" } },
        [96391] = { level = 15, minLevel = 9, xp = { value = 1050, status = "reported" } },
        -- WANTED: Incinerator Gar'im (elite; Incinerator's Boots, Disjointed Shoes), Alliance
        [95999] = { level = 28, minLevel = 16, xp = { value = 2550, status = "reported" } },

        -- Added for the other hunter packs on 28 December 2026: the Barrens for levels 12 to 17, from
        -- hunter-19-barrens-route-12-to-17.md, section 2; the Orc pack has the same values.
        -- A Bundle of Hides
        [6361] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Tal the Wind Rider Master
        [6363] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Doras the Wind Rider Master
        [6385] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        [6364] = { level = 10, minLevel = 10, xp = { value = 1050, status = "reported" } }, -- Return to Jahan
        -- Return to the Crossroads
        [6386] = { level = 10, minLevel = 10, xp = { value = 1050, status = "reported" } },
        [860] = { level = 10, minLevel = 10, xp = { value = 85, status = "reported" } }, -- Sergra Darkthorn
        -- Meats to Orgrimmar
        [6365] = { level = 10, minLevel = 10, xp = { value = 210, status = "reported" } },
        -- Ride to Orgrimmar
        [6384] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Ride to Thunder Bluff
        [6362] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } },
        -- Wharfmaster Dizzywig
        [1492] = { level = 11, minLevel = 9, xp = { value = 440, status = "reported" } },
        -- Plainstrider Menace
        [844] = { level = 12, minLevel = 10, xp = { value = 900, status = "reported" } },
        -- Disrupt the Attacks
        [871] = { level = 12, minLevel = 9, xp = { value = 900, status = "reported" } },
        [869] = { level = 13, minLevel = 9, xp = { value = 900, status = "reported" } }, -- Raptor Thieves
        -- Journey to the Crossroads
        [98024] = { level = 13, minLevel = 7, xp = { value = 460, status = "reported" } },
        [845] = { level = 13, minLevel = 10, xp = { value = 900, status = "reported" } }, -- The Zhevra
        -- The Missing Shipment
        [890] = { level = 14, minLevel = 9, xp = { value = 100, status = "reported" } },
        -- The Missing Shipment
        [892] = { level = 14, minLevel = 9, xp = { value = 100, status = "reported" } },
        [894] = { level = 14, minLevel = 10, xp = { value = 750, status = "reported" } }, -- Samophlange
        [900] = { level = 14, minLevel = 10, xp = { value = 490, status = "reported" } }, -- Samophlange
        [901] = { level = 14, minLevel = 10, xp = { value = 750, status = "reported" } }, -- Samophlange
        -- Supplies for the Crossroads
        [5041] = { level = 14, minLevel = 9, xp = { value = 975, status = "reported" } },
        [855] = { level = 14, minLevel = 9, xp = { value = 1250, status = "reported" } }, -- Centaur Bracers
        -- Southsea Freebooters
        [887] = { level = 14, minLevel = 9, xp = { value = 750, status = "reported" } },
        -- Wenikee Boltbucket
        [3921] = { level = 14, minLevel = 10, xp = { value = 490, status = "reported" } },
        [819] = { level = 15, minLevel = 11, xp = { value = 1050, status = "reported" } }, -- Chen's Empty Keg
        [821] = { level = 15, minLevel = 11, xp = { value = 1350, status = "reported" } }, -- Chen's Empty Keg
        [3301] = { level = 15, minLevel = 10, xp = { value = 1050, status = "reported" } }, -- Mura Runetotem
        -- Prowlers of the Barrens
        [903] = { level = 15, minLevel = 10, xp = { value = 1050, status = "reported" } },
        [853] = { level = 15, minLevel = 10, xp = { value = 800, status = "reported" } }, -- Apothecary Zamah
        [848] = { level = 15, minLevel = 10, xp = { value = 1050, status = "reported" } }, -- Fungal Spores
        -- The Disruption Ends
        [872] = { level = 15, minLevel = 9, xp = { value = 1050, status = "reported" } },
        -- Parts and Pieces
        [97253] = { level = 15, minLevel = 9, xp = { value = 1050, status = "reported" } },
        [3922] = { level = 15, minLevel = 10, xp = { value = 1050, status = "reported" } }, -- Nugget Slugs
        [867] = { level = 15, minLevel = 12, xp = { value = 1050, status = "reported" } }, -- Harpy Raiders
        [902] = { level = 16, minLevel = 10, xp = { value = 1150, status = "reported" } }, -- Samophlange
        [881] = { level = 16, minLevel = 10, xp = { value = 1450, status = "reported" } }, -- Echeyakee
        [850] = { level = 16, minLevel = 11, xp = { value = 875, status = "reported" } }, -- Kolkar Leaders
        [888] = { level = 16, minLevel = 9, xp = { value = 1150, status = "reported" } }, -- Stolen Booty
        -- WANTED: Baron Longshore
        [895] = { level = 16, minLevel = 11, xp = { value = 1150, status = "reported" } },
        -- Harpy Lieutenants
        [875] = { level = 16, minLevel = 12, xp = { value = 1150, status = "reported" } },
        -- The Angry Scytheclaws
        [905] = { level = 17, minLevel = 10, xp = { value = 1250, status = "reported" } },
        -- Unwelcome Guests
        [95508] = { level = 18, minLevel = 14, xp = { value = 1350, status = "reported" } },
        [3261] = { level = 18, minLevel = 10, xp = { value = 140, status = "reported" } }, -- Jorn Skyseer
        -- Bruised Pride and Lion Hides
        [95494] = { level = 18, minLevel = 14, xp = { value = 1350, status = "reported" } },
        -- Trouble in the Valley
        [95621] = { level = 18, minLevel = 14, xp = { value = 1000, status = "reported" } },
        [95507] = { level = 18, minLevel = 14, xp = { value = 1000, status = "reported" } }, -- Vrang's Game
        [858] = { level = 18, minLevel = 13, xp = { value = 1350, status = "reported" } }, -- Ignition
        -- Verog the Dervish
        [851] = { level = 18, minLevel = 11, xp = { value = 1000, status = "reported" } },
        [896] = { level = 18, minLevel = 13, xp = { value = 1700, status = "reported" } }, -- Miner's Fortune
        [3281] = { level = 18, minLevel = 9, xp = { value = 1350, status = "reported" } }, -- Stolen Silver
        -- Enraged Thunder Lizards
        [907] = { level = 18, minLevel = 10, xp = { value = 1700, status = "reported" } },
        [865] = { level = 18, minLevel = 13, xp = { value = 1350, status = "reported" } }, -- Raptor Horns
        [863] = { level = 18, minLevel = 13, xp = { value = 1700, status = "reported" } }, -- The Escape
        -- The Hermit Tanner
        [95495] = { level = 18, minLevel = 14, xp = { value = 140, status = "reported" } },
        [3923] = { level = 18, minLevel = 10, xp = { value = 340, status = "reported" } }, -- Rilli Greasygob
        -- Samophlange Manual
        [3924] = { level = 19, minLevel = 10, xp = { value = 1800, status = "reported" } },
        [882] = { level = 19, minLevel = 10, xp = { value = 1800, status = "reported" } }, -- Ishamuhale
        [852] = { level = 19, minLevel = 11, xp = { value = 1100, status = "reported" } }, -- Hezrul Bloodmark
        [6541] = { level = 19, minLevel = 17, xp = { value = 150, status = "reported" } }, -- Report to Kadrak
        -- The Warsong Reports
        [6543] = { level = 19, minLevel = 17, xp = { value = 1800, status = "reported" } },
        -- Letter to Jin'Zil
        [1060] = { level = 20, minLevel = 15, xp = { value = 1550, status = "reported" } },
        -- The Guns of Northwatch
        [891] = { level = 20, minLevel = 13, xp = { value = 1550, status = "reported" } },
        [4921] = { level = 20, minLevel = 14, xp = { value = 1150, status = "reported" } }, -- Lost in Battle
        -- Her Name Is Olgra
        [95774] = { level = 20, minLevel = 14, xp = { value = 1550, status = "reported" } },
        -- Counterattack! (elite)
        [4021] = { level = 20, minLevel = 11, xp = { value = 1950, status = "reported" } },
        -- Serena Bloodfeather
        [876] = { level = 20, minLevel = 12, xp = { value = 1950, status = "reported" } },
        -- Consumed by Hatred
        [899] = { level = 20, minLevel = 14, xp = { value = 1950, status = "reported" } },
        -- Deepmoss Spider Eggs
        [1069] = { level = 20, minLevel = 15, xp = { value = 1950, status = "reported" } },
        -- Free From the Hold
        [898] = { level = 20, minLevel = 13, xp = { value = 1950, status = "reported" } },
        [92706] = { level = 20, minLevel = 15, xp = { value = 1950, status = "reported" } }, -- WANTED: Bruuz
        -- Cry of the Thunderhawk
        [913] = { level = 20, minLevel = 10, xp = { value = 1950, status = "reported" } },
        -- The hunter pet quests at 10 for Orc and Troll, in their order: hunter-19-alliance-
        -- pack-data.md, section 2.3 (from [OOG], game data 1.60.1). The XP is REPORTED
        [6062] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast
        [6083] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast
        [6082] = { level = 10, minLevel = 10, xp = { value = 850, status = "reported" } }, -- Taming the Beast
        [6081] = { level = 10, minLevel = 10, xp = { value = 420, status = "reported" } }, -- Training the Beast

        -- Durotar, levels 1 to 12: hunter-19-orc-route-1-to-12.md, section 4. Moved here from the
        -- Orc hunter pack on 28 December 2026, unchanged, for the Troll route of the other
        -- Horde hunter pack (hunter-19-tauren-troll-route-1-to-12.md: a Troll plays the Orc route)
        -- Your Place in the World
        [4641] = { level = 1, minLevel = 1, xp = { value = 40, status = "reported" } },
        [787] = { level = 1, minLevel = 1, xp = { value = 40, status = "reported" } }, -- The New Horde
        [788] = { level = 2, minLevel = 1, xp = { value = 170, status = "reported" } }, -- Cutting Teeth
        [97279] = { level = 2, minLevel = 1, xp = { value = 170, status = "measured" } }, -- Wayward Weapons
        -- Sting of the Scorpid
        [789] = { level = 3, minLevel = 1, xp = { value = 250, status = "reported" } },
        -- Galgar's Cactus Apple Surprise
        [4402] = { level = 3, minLevel = 1, xp = { value = 380, status = "reported" } },
        [6394] = { level = 4, minLevel = 3, xp = { value = 450, status = "reported" } }, -- Thazz'ril's Pick
        [5441] = { level = 4, minLevel = 3, xp = { value = 450, status = "reported" } }, -- Lazy Peons
        [792] = { level = 4, minLevel = 2, xp = { value = 450, status = "reported" } }, -- Vile Familiars
        [790] = { level = 5, minLevel = 1, xp = { value = 450, status = "reported" } }, -- Sarkoth
        [804] = { level = 5, minLevel = 1, xp = { value = 110, status = "reported" } }, -- Sarkoth (report)
        -- Burning Blade Medallion
        [794] = { level = 5, minLevel = 1, xp = { value = 675, status = "reported" } },
        -- Report to Sen'jin Village
        [805] = { level = 5, minLevel = 1, xp = { value = 230, status = "reported" } },
        [2161] = { level = 5, minLevel = 1, xp = { value = 110, status = "reported" } }, -- A Peon's Burden
        -- Legging It
        [96821] = { level = 6, minLevel = 1, xp = { value = 550, low = 410, status = "conflicting" } },
        -- This Fruit Could Bite Back
        [96825] = { level = 6, minLevel = 3, xp = { value = 550, low = 410, status = "conflicting" } },
        -- For Honor
        [96822] = { level = 7, minLevel = 3, xp = { value = 480, low = 410, status = "conflicting" } },
        [823] = { level = 7, minLevel = 4, xp = { value = 320, status = "reported" } }, -- Report to Orgnil
        -- The Admiral's Orders
        [830] = { level = 7, minLevel = 1, xp = { value = 625, status = "reported" } },
        -- The Admiral's Orders
        [831] = { level = 7, minLevel = 1, xp = { value = 625, status = "reported" } },
        [791] = { level = 7, minLevel = 4, xp = { value = 625, status = "reported" } }, -- Carry Your Weight
        [818] = { level = 7, minLevel = 5, xp = { value = 625, status = "reported" } }, -- A Solvent Spirit
        -- Vanquish the Betrayers
        [784] = { level = 7, minLevel = 3, xp = { value = 625, status = "reported" } },
        [96876] = { level = 8, minLevel = 5, xp = { value = 875, status = "reported" } }, -- Ukor's Lost Pack
        [815] = { level = 8, minLevel = 6, xp = { value = 700, status = "reported" } }, -- Break a Few Eggs
        -- From The Wreckage....
        [825] = { level = 8, minLevel = 3, xp = { value = 700, status = "reported" } },
        [817] = { level = 8, minLevel = 5, xp = { value = 700, status = "reported" } }, -- Practical Prey
        -- A Pain in the Neck
        [96873] = { level = 8, minLevel = 5, xp = { value = 525, status = "reported" } },
        -- Thwarting Kolkar Aggression
        [786] = { level = 8, minLevel = 5, xp = { value = 700, status = "reported" } },
        -- Lost in the Shadows
        [99123] = { level = 8, minLevel = 4, xp = { value = 700, status = "reported" } },
        [99049] = { level = 9, minLevel = 8, xp = { value = 390, status = "reported" } }, -- Threat from Below
        -- A Missing Hand
        [99048] = { level = 9, minLevel = 8, xp = { value = 90, low = 80, status = "conflicting" } },
        [812] = { level = 9, minLevel = 7, xp = { value = 975, status = "reported" } }, -- Need for a Cure
        [808] = { level = 9, minLevel = 4, xp = { value = 775, status = "reported" } }, -- Minshina's Skull
        [834] = { level = 9, minLevel = 7, xp = { value = 775, status = "reported" } }, -- Winds in the Desert
        -- Bloodtalon Matriarch
        [97223] = { level = 9, minLevel = 5, xp = { value = 775, low = 700, status = "conflicting" } },
        -- Forgotten Loa Idols
        [97225] = { level = 9, minLevel = 4, xp = { value = 775, status = "reported" } },
        [826] = { level = 10, minLevel = 4, xp = { value = 850, status = "reported" } }, -- Zalazane
        -- This Is Spinal Axe
        [96874] = { level = 10, minLevel = 6, xp = { value = 850, status = "reported" } },
        [837] = { level = 10, minLevel = 6, xp = { value = 625, status = "reported" } }, -- Encroachment
        -- Beasts of Thunder Ridge
        [96875] = { level = 10, minLevel = 6, xp = { value = 850, status = "reported" } },
        -- Stormy Potential
        [97282] = { level = 10, minLevel = 6, xp = { value = 875, low = 850, status = "conflicting" } },
        -- Lost But Not Forgotten
        [816] = { level = 11, minLevel = 8, xp = { value = 875, status = "reported" } },
        [835] = { level = 11, minLevel = 7, xp = { value = 875, status = "reported" } }, -- Securing the Lines
        -- Threat from Below
        [99051] = { level = 11, minLevel = 8, xp = { value = 875, status = "reported" } },
        -- Threat from Below
        [99052] = { level = 11, minLevel = 8, xp = { value = 1100, low = 900, status = "conflicting" } },
        -- A Simmering Storm
        [97281] = { level = 11, minLevel = 7, xp = { value = 875, status = "reported" } },
        -- Crossroads Conscription
        [842] = { level = 12, minLevel = 10, xp = { value = 900, status = "reported" } },
        [96877] = { level = 12, minLevel = 6, xp = { value = 1150, status = "reported" } }, -- Halikor's Hoof
        [829] = { level = 12, minLevel = 4, xp = { value = 460, status = "reported" } }, -- Neeru Fireblade
        [832] = { level = 12, minLevel = 4, xp = { value = 675, status = "reported" } }, -- Burning Shadows
        [828] = { level = 12, minLevel = 4, xp = { value = 90, status = "reported" } }, -- Margoz
        -- Conscript of the Horde
        [840] = { level = 12, minLevel = 10, xp = { value = 460, status = "reported" } },
        [827] = { level = 12, minLevel = 4, xp = { value = 900, status = "reported" } }, -- Skull Rock
        [806] = { level = 12, minLevel = 4, xp = { value = 900, status = "reported" } }, -- Dark Storms
        [809] = { level = 13, minLevel = 4, xp = { value = 460, status = "reported" } }, -- Ak'Zeloth
        [924] = { level = 14, minLevel = 9, xp = { value = 1250, status = "reported" } }, -- The Demon Seed
    },

    -- Warsong Gulch reputation items: the Warsong Outriders (batch2, section 2; vendor
    -- Kelm Hargunth in the northern Barrens), limited to the Horde. Their Alliance twins,
    -- the Silverwing Sentinels (vendor Illiyana Moonblaze in Ashenvale), follow them. A
    -- class pack adds its own sets, best, tier and enchant. The three without a slot
    -- have none in the hunter files, where these rows come from.
    items = {
        -- Honored
        { id = 20442, slot = "NECK", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "confirmed" }, -- Scout's Medallion
        { id = 20427, slot = "BACK", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Battle Healer's Cloak
        { id = 20429, slot = "FINGER", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Legionnaire's Band
        { id = 20426, slot = "FINGER", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Advisor's Ring
        -- Revered
        { id = 20437, slot = "RANGED", source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Outrider's Bow
        { id = 20430, source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Legionnaire's Sword
        { id = 20441, source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Scout's Blade
        { id = 20425, source = { type = "reputation" }, needs = { faction = "Horde" },
            status = "reported" }, -- Advisor's Gnarled Staff
        -- Silverwing Sentinels (warrior file, sections 4 and 7). Honored
        { id = 20444, slot = "NECK", source = { type = "reputation" }, needs = { faction = "Alliance" },
            status = "confirmed" }, -- Sentinel's Medallion
        { id = 20428, slot = "BACK", source = { type = "reputation" }, needs = { faction = "Alliance" },
            status = "reported" }, -- Caretaker's Cape
        { id = 20439, slot = "FINGER", source = { type = "reputation" }, needs = { faction = "Alliance" },
            status = "reported" }, -- Protector's Band
        -- Revered
        { id = 20438, slot = "RANGED", source = { type = "reputation" }, needs = { faction = "Alliance" },
            status = "reported" }, -- Outrunner's Bow
        { id = 20440, slot = "MAINHAND", source = { type = "reputation" }, needs = { faction = "Alliance" },
            status = "reported" }, -- Protector's Sword

        -- Gear that several classes' research files name (warrior file, section 4)
        { id = 19972, slot = "HEAD", source = { type = "quest", quest = 8221 },
            status = "reported" }, -- Lucky Fishing Hat
        { id = 279870, slot = "NECK", source = { type = "quest", quest = 95161 }, needs = { faction = "Alliance" },
            status = "reported" }, -- Tarnished Locket
        { id = 277204, slot = "NECK", source = { type = "quest", quest = 78150 },
            status = "reported" }, -- Erudite's Amulet
        { id = 3480, slot = "SHOULDER", source = { type = "craft", profession = "Blacksmithing" },
            status = "confirmed" }, -- Rough Bronze Shoulders
        { id = 6189, slot = "SHOULDER", source = { type = "quest", quest = 256 }, needs = { faction = "Alliance" },
            status = "reported" }, -- Durable Chain Shoulders
        { id = 270024, slot = "SHOULDER", source = { type = "quest", quest = 1098 }, needs = { faction = "Horde" },
            status = "reported" }, -- Bronzed Shoulderguards
        { id = 5444, slot = "BACK", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Miner's Cape
        { id = 6629, slot = "BACK", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Sporid Cape
        { id = 6627, slot = "CHEST", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Mutant Scale Breastplate
        { id = 10399, slot = "CHEST", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Blackened Defias Armor
        { id = 273293, slot = "WRIST", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Bandsaw Wristbands
        -- Blackfathom Villainy's rewards (one per character) have no source here: the quest
        -- is 1200 for the Alliance and 6561 for the Horde, so the class pack names it.
        { id = 270032, slot = "WRIST", status = "reported" }, -- Cultist's Armguards
        { id = 7002, slot = "OFFHAND", status = "reported" }, -- Arctic Buckler
        { id = 12994, slot = "HANDS", source = { type = "world" },
            status = "confirmed" }, -- Thorbia's Gauntlets
        { id = 6586, slot = "HANDS", source = { type = "world" },
            status = "reported" }, -- Scouting Gloves of Stamina
        { id = 6460, slot = "WAIST", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Cobrahn's Grasp
        { id = 271201, slot = "WAIST", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Atrophic Girdle
        { id = 6087, slot = "LEGS", source = { type = "quest", quest = 166 }, needs = { faction = "Alliance" },
            status = "reported" }, -- Chausses of Westfall
        { id = 10410, slot = "LEGS", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Leggings of the Fang
        { id = 270260, slot = "LEGS", source = { type = "dungeon", dungeon = "Hall of Thanes" },
            status = "reported" }, -- Direhammer Leggings
        { id = 19969, slot = "FEET", source = { type = "quest", quest = 8225 },
            status = "reported" }, -- Nat Pagle's Extreme Anglin' Boots
        { id = 282283, slot = "FINGER", source = { type = "world" }, needs = { faction = "Alliance" },
            status = "reported" }, -- Malignant Root (a trade, no quest)
        { id = 6414, slot = "FINGER", source = { type = "quest", quest = 1014 }, needs = { faction = "Horde" },
            status = "reported" }, -- Seal of Sylvanas
        { id = 284715, slot = "FINGER", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- First Mate Band
        { id = 274445, slot = "TRINKET", source = { type = "pvp" }, needs = { faction = "Alliance" },
            status = "confirmed" }, -- Greater Insignia of the Alliance
        { id = 274444, slot = "TRINKET", source = { type = "pvp" }, needs = { faction = "Horde" },
            status = "confirmed" }, -- Greater Insignia of the Horde
        { id = 4381, slot = "TRINKET", source = { type = "craft", profession = "Engineering" },
            status = "reported" }, -- Minor Recombobulator
        -- Glacial Stone: the last of Raene's Cleansing, 17,385 XP with the ten quests before it
        { id = 5815, slot = "MAINHAND", needs = { faction = "Alliance" }, status = "reported",
            source = { type = "quest", quest = 1046,
                chain = { 991, 1023, 1024, 1026, 1027, 1028, 1055, 1029, 1030, 1045 } } },
        { id = 270018, slot = "MAINHAND", source = { type = "quest", quest = 914 }, needs = { faction = "Horde" },
            status = "reported" }, -- Hammerbone
        { id = 3822, slot = "MAINHAND", source = { type = "quest", quest = 550 }, needs = { faction = "Horde" },
            status = "reported" }, -- Runic Darkblade
        { id = 1482, slot = "MAINHAND", source = { type = "world" },
            status = "confirmed" }, -- Shadowfang
        { id = 271204, slot = "MAINHAND", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Meathook Slicer
        { id = 12997, slot = "OFFHAND", source = { type = "world" },
            status = "confirmed" }, -- Redbeard Crest
        { id = 3761, slot = "OFFHAND", source = { type = "quest", quest = 550 }, needs = { faction = "Horde" },
            status = "reported" }, -- Deadskull Shield
        { id = 5443, slot = "OFFHAND", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Gold-plated Buckler
        { id = 285292, slot = "RANGED", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Dull Sawblade

        -- Added from paladin-19-pack-data.md, section 4, on 28 December 2026: gear that other
        -- classes' research files name too. Files that differ on a label: the lower one.
        { id = 4373, slot = "HEAD", source = { type = "craft", profession = "Engineering" },
            status = "reported" }, -- Shadow Goggles
        { id = 277203, slot = "NECK", source = { type = "quest", quest = 78150 },
            status = "reported" }, -- Scholarly Pendant
        -- The quest behind the next two differs by faction, so the class pack names it:
        -- In Nightmares (3370 or 3369) and Blackfathom Villainy (1200 or 6561)
        { id = 10657, slot = "SHOULDER", status = "reported" }, -- Talbar Mantle
        { id = 270031, slot = "LEGS", status = "reported" }, -- Dark Ritual Leggings
        { id = 1974, slot = "WRIST", source = { type = "world" },
            status = "reported" }, -- Mindthrust Bracers
        { id = 273289, slot = "LEGS", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Ogre Loincloth
        { id = 2933, slot = "FINGER", source = { type = "quest", quest = 396 }, needs = { faction = "Alliance" },
            status = "reported" }, -- Seal of Wrynn
        { id = 20431, slot = "FINGER", source = { type = "reputation" }, needs = { faction = "Alliance" },
            status = "confirmed" }, -- Lorekeeper's Ring
        { id = 6332, slot = "FINGER", source = { type = "world" },
            status = "reported" }, -- Black Pearl Ring
        { id = 273298, slot = "TRINKET", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Lookie's Spyglass
        { id = 272996, slot = "MAINHAND", source = { type = "dungeon", dungeon = "RFC" },
            status = "reported" }, -- Trogg Scepter

        -- Moved from the hunter pack on 28 December 2026, because the rogue's research names them
        -- too. Values and labels as they were there.
        { id = 5404, slot = "SHOULDER", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Serpent's Shoulders
        { id = 4314, slot = "SHOULDER",
            status = "reported" }, -- Double-Stitched Woolen Shoulders: Tailoring 85 or auction house
        { id = 6449, slot = "BACK", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Glowing Lizardscale Cloak
        { id = 2059, slot = "BACK", source = { type = "world" }, status = "confirmed" }, -- Sentry Cloak
        { id = 10413, slot = "HANDS", source = { type = "world" }, status = "reported" }, -- Gloves of the Fang
        { id = 10403, slot = "WAIST", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Blackened Defias Belt
        { id = 10412, slot = "WAIST", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Belt of the Fang
        { id = 6468, slot = "WAIST", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Deviate Scale Belt
        { id = 10411, slot = "FEET", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Footpads of the Fang
        { id = 1937, slot = "MAINHAND", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Buzz Saw
        { id = 6505, slot = "MAINHAND", source = { type = "quest", quest = 914 },
            status = "reported" }, -- Crescent Staff

        -- Added from rogue-19-pack-data.md, section 4, on 28 December 2026: gear that other
        -- classes' research files name too. Files that differ on a label: the lower one.
        { id = 2041, slot = "CHEST", source = { type = "quest", quest = 166 },
            needs = { faction = "Alliance" }, status = "reported" }, -- Tunic of Westfall
        { id = 3202, slot = "WRIST", source = { type = "world" }, status = "reported" }, -- Forest Leather Bracers
        { id = 7284, slot = "HANDS", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Red Whelp Gloves
        { id = 10400, slot = "LEGS", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Blackened Defias Leggings
        { id = 6504, slot = "MAINHAND", source = { type = "quest", quest = 914 },
            needs = { faction = "Horde" }, status = "reported" }, -- Wingblade
        -- Where it drops is CONFLICTING: Stonetalon Mountains or Stranglethorn Vale
        { id = 284386, slot = "MAINHAND", source = { type = "world" },
            status = "conflicting" }, -- Whipfang's Skinsearer

        -- Added from priest-19-pack-data.md, section 4, on 28 December 2026: gear that other
        -- classes' research files name too. Files that differ on a label: the lower one.
        { id = 273457, slot = "NECK", source = { type = "dungeon", dungeon = "SFK" },
            status = "reported" }, -- Sorcerer Collar
        -- Its quest (1098) is named in druid-19, its reward in both files
        { id = 3324, slot = "SHOULDER", source = { type = "quest", quest = 1098 },
            needs = { faction = "Horde" }, status = "reported" }, -- Ghostly Mantle
        { id = 4315, slot = "SHOULDER", source = { type = "craft", profession = "Tailoring" },
            status = "reported" }, -- Reinforced Woolen Shoulders
        { id = 253901, slot = "CHEST", source = { type = "craft", profession = "Tailoring" },
            status = "reported" }, -- Filigreed Pristine Gown
        { id = 286978, slot = "CHEST", source = { type = "world" }, status = "reported" }, -- Rotmender's Garb
        { id = 251486, slot = "WRIST", source = { type = "quest", quest = 92401 },
            needs = { faction = "Horde" }, status = "reported" }, -- Tabitha's Cuffs
        { id = 253913, slot = "HANDS", source = { type = "craft", profession = "Tailoring" },
            status = "confirmed" }, -- Pristine Gloves
        { id = 270030, slot = "HANDS", source = { type = "quest", quest = 1013 },
            needs = { faction = "Horde" }, status = "reported" }, -- Tattered Mittens
        { id = 253925, slot = "WAIST", source = { type = "craft", profession = "Tailoring" },
            status = "confirmed" }, -- Pristine Sash
        { id = 286980, slot = "WAIST", source = { type = "world" }, status = "reported" }, -- Rotmender's Sash
        { id = 10043, slot = "LEGS", source = { type = "quest", quest = 981 },
            needs = { faction = "Alliance" }, status = "reported" }, -- Pious Legwraps
        { id = 271207, slot = "LEGS", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Rotmender's Leggings
        { id = 271214, slot = "FEET", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Rotmender's Treads
        -- ID and quest: druid-19 and mage-19 (the priest file has neither)
        { id = 1449, slot = "FINGER", source = { type = "quest", quest = 256 },
            needs = { faction = "Alliance" }, status = "reported" }, -- Minor Channeling Ring
        { id = 2042, slot = "MAINHAND", source = { type = "quest", quest = 166 },
            needs = { faction = "Alliance" }, status = "reported" }, -- Staff of Westfall
        { id = 6631, slot = "MAINHAND", source = { type = "dungeon", dungeon = "WC" },
            status = "confirmed" }, -- Living Root
        { id = 1484, slot = "MAINHAND", source = { type = "world" }, status = "reported" }, -- Witching Stave
        { id = 271216, slot = "MAINHAND", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Scepter of the Abandoned
        -- The quest behind it differs by faction (1200 or 6561), so the class pack names it
        { id = 7001, slot = "RANGED", status = "confirmed" }, -- Gravestone Scepter
        -- Their quests, Retrieval for Mauren and Dangerous!, have no ID in any file
        { id = 6677, slot = "RANGED", source = { type = "quest", quest = 1078 },
            needs = { faction = "Alliance" }, status = "reported" }, -- Spellcrafter Wand
        { id = 5250, slot = "RANGED", source = { type = "quest", quest = 567 },
            needs = { faction = "Horde" }, status = "reported" }, -- Charred Wand
        { id = 11288, slot = "RANGED", source = { type = "craft", profession = "Enchanting" },
            status = "reported" }, -- Greater Magic Wand

        -- Added from shaman-19-pack-data.md, section 4, on 28 December 2026: gear that other
        -- classes' research files name too. Files that differ on a label: the lower one.
        { id = 6632, slot = "BACK", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Feyscale Cloak
        { id = 252492, slot = "CHEST", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Stormrider's Leather Armor
        { id = 252435, slot = "CHEST", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Totemic Leather Armor
        { id = 252493, slot = "CHEST", source = { type = "craft", profession = "Leatherworking" },
            status = "confirmed" }, -- Wisdom's Leather Armor
        { id = 15331, slot = "WRIST", source = { type = "world" },
            status = "reported" }, -- Wrangler's Wristbands (random suffix)
        { id = 5970, slot = "HANDS", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Serpent Gloves
        -- Jutebraid Gloves: Horde Presence, after The Runed Scroll
        { id = 10654, slot = "HANDS", source = { type = "quest", quest = 3514, chain = { 3513 } },
            needs = { faction = "Horde" }, status = "reported" },
        { id = 271210, slot = "WAIST", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Tuskwrap Belt
        { id = 252443, slot = "FEET", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Stormrider's Leather Boots
        { id = 252444, slot = "FEET", source = { type = "craft", profession = "Leatherworking" },
            status = "confirmed" }, -- Wisdom's Leather Boots
        { id = 252442, slot = "FEET", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Totemic Leather Boots

        -- Added from mage-19-pack-data.md, section 4, on 28 December 2026: gear that other
        -- classes' research files name too. Files that differ on a label: the lower one.
        -- ID and quest: warlock-19 (the mage file has the name only)
        { id = 17695, slot = "SHOULDER", source = { type = "quest", quest = 6565 },
            needs = { faction = "Horde" }, status = "reported" }, -- Chestnut Mantle
        -- Base ID: warlock-19. The suffix is random
        { id = 14179, slot = "BACK", source = { type = "world" }, status = "reported" }, -- Watcher's Cape
        -- Its dungeon: druid-19
        { id = 6226, slot = "CHEST", source = { type = "dungeon", dungeon = "SFK" },
            status = "reported" }, -- Bloody Apron
        { id = 9768, slot = "WRIST", source = { type = "world" },
            status = "reported" }, -- Greenweave Bracers (random suffix)
        { id = 286979, slot = "HANDS", source = { type = "world" }, status = "reported" }, -- Rotmender's Gloves
        { id = 12987, slot = "LEGS", source = { type = "world" }, status = "reported" }, -- Darkweave Breeches
        { id = 5201, slot = "MAINHAND", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Emberstone Staff

        -- Added for the other hunter packs on 28 December 2026: the Orc pack's own rows, unchanged
        -- (it keeps its copies), and Segmented Spider Leg from hunter-19-alliance-pack-data.md
        { id = 5193, slot = "BACK", source = { type = "dungeon", dungeon = "DM" },
            status = "reported" }, -- Cape of the Brotherhood
        { id = 252491, slot = "CHEST", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" }, -- Trapper's Leather Armor
        { id = 16987, slot = "WAIST", source = { type = "quest" }, status = "reported" }, -- Screecher Belt
        { id = 271203, slot = "MAINHAND", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" },
            status = "reported" }, -- Segmented Spider Leg, two-hand
        { id = 890, slot = "MAINHAND", source = { type = "world" },
            status = "reported" }, -- Twisted Chanter's Staff, two-hand
        { id = 13136, slot = "RANGED", source = { type = "world" }, status = "reported" }, -- Lil Timmy's Peashooter
        { id = 6469, slot = "RANGED", source = { type = "dungeon", dungeon = "WC" },
            status = "reported" }, -- Venomstrike
        { id = 5439, slot = "QUIVER", source = { type = "vendor" }, status = "reported" }, -- Small Quiver
        { id = 3464, slot = "AMMO", source = { type = "world" }, status = "unknown" }, -- Feathered Arrow

        -- Added from missing-data-batch1.md, section 2, on 28 December 2026: items the class files
        -- name without an ID. IDs, required levels and sources from [OOG], REPORTED.
        -- Guard's Chain Shirt: mail, requires 15, bind on pickup; Blacksmithing 80, plans from a drop
        { id = 250489, slot = "CHEST", source = { type = "craft", profession = "Blacksmithing" },
            status = "reported" },
        -- Brawler's Leather Gloves: requires 15, bind on pickup; Leatherworking 75
        { id = 252494, slot = "HANDS", source = { type = "craft", profession = "Leatherworking" },
            status = "reported" },
        -- Signet of the Zhevra: requires 18, bind on pickup; Swiftmane, a level 21 rare in the
        -- Barrens (open world: kill XP unless a helper removes it)
        { id = 285330, slot = "FINGER", source = { type = "world" }, status = "reported" },
        -- Lavishly Jeweled Ring: requires 17; Gilnid
        { id = 1156, slot = "FINGER", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        -- Sludge-Stained Band: requires 16, bind on equip; Sludge Beast (rare, the Barrens) or bought
        { id = 286535, slot = "FINGER", source = { type = "world" }, status = "reported" },
        -- Band of the Fist: Allegiance to the Old Gods, a choice with Chestnut Mantle
        { id = 17694, slot = "FINGER", source = { type = "quest", quest = 6565 },
            needs = { faction = "Horde" }, status = "reported" },
        -- Ironforge Greathammer and Axe of Orgrimmar, two-hand. [OOG] gives no source; the
        -- warrior file names these quests (REPORTED)
        { id = 279895, slot = "MAINHAND", source = { type = "quest", quest = 96393, chain = { 96391 } },
            needs = { faction = "Alliance" }, status = "reported" },
        { id = 15424, slot = "MAINHAND", needs = { faction = "Horde" }, status = "reported",
            source = { type = "quest", quest = 5730, chain = { 5726, 5727, 5728, 5729 } } },
    },

    -- Enchants by spell ID ([Mocha], REPORTED). Whether each applies to level 19 gear
    -- is still open (G21).
    enchants = {
        [15389] = { kind = "spell", id = 15389, status = "reported" }, -- head or legs: +100 health
        [15402] = { kind = "spell", id = 15402, status = "reported" }, -- head or legs: +8 Agility
        [1249059] = { kind = "spell", id = 1249059, status = "reported" }, -- neck: +5 Agility
        [1219587] = { kind = "spell", id = 1219587, status = "reported" }, -- back: +5 Agility
        [20014] = { kind = "spell", id = 20014, status = "reported" }, -- back: +5 resistances
        [20025] = { kind = "spell", id = 20025, status = "reported" }, -- chest: +4 stats
        [20011] = { kind = "spell", id = 20011, status = "reported" }, -- wrist: +9 Stamina
        [1248599] = { kind = "spell", id = 1248599, status = "reported" }, -- wrist: +9 Agility
        [25080] = { kind = "spell", id = 25080, status = "reported" }, -- gloves: +15 Agility
        [1328948] = { kind = "spell", id = 1328948, status = "reported" }, -- feet: speed
        [23804] = { kind = "spell", id = 23804, status = "reported" }, -- main hand: +22 Intellect
        [23800] = { kind = "spell", id = 23800, status = "reported" }, -- main hand: +15 Agility
        [1217206] = { kind = "spell", id = 1217206, status = "reported" }, -- ranged: Obsidian Scope
        [3976] = { kind = "spell", id = 3976, status = "reported" }, -- ranged: Accurate Scope (fallback)
        -- Added from warrior-19-pack-data.md, section 9.1
        [1249019] = { kind = "spell", id = 1249019, status = "reported" }, -- neck: +5 Strength
        [20026] = { kind = "spell", id = 20026, status = "reported" }, -- chest: +10 Stamina
        [1248640] = { kind = "spell", id = 1248640, status = "confirmed" }, -- gloves: +15 Strength
        [20032] = { kind = "spell", id = 20032, status = "confirmed" }, -- one-hand: Lifestealing
        [20034] = { kind = "spell", id = 20034, status = "conflicting" }, -- two-hand: Crusader
        [1219581] = { kind = "spell", id = 1219581, status = "confirmed" }, -- shield: +12 Stamina
        -- Added from paladin-19-pack-data.md, section 9.1. Confirmed there, reported in the
        -- druid file: the lower label
        [1249058] = { kind = "spell", id = 1249058, status = "reported" }, -- neck: +11 healing
        [23802] = { kind = "spell", id = 23802, status = "reported" }, -- wrist: +24 healing
        [25079] = { kind = "spell", id = 25079, status = "reported" }, -- gloves: +35 healing
        [22750] = { kind = "spell", id = 22750, status = "reported" }, -- main hand: +55 healing
        -- Added from priest-19, section 9.1 (the second: druid-19 and warlock-19)
        [1248636] = { kind = "spell", id = 1248636, status = "reported" }, -- staff: +100 healing
        [1219580] = { kind = "spell", id = 1219580, status = "reported" }, -- staff: +65 spell power
        -- Added from shaman-19-pack-data.md, section 9.1
        [1249057] = { kind = "spell", id = 1249057, status = "reported" }, -- neck: +6 spell power
        [1220624] = { kind = "spell", id = 1220624, status = "reported" }, -- wrist: +16 spell power
        [1248645] = { kind = "spell", id = 1248645, status = "reported" }, -- gloves: +20 Nature damage
        [22749] = { kind = "spell", id = 22749, status = "reported" }, -- main hand: +30 spell power
        [13898] = { kind = "spell", id = 13898, status = "reported" }, -- main hand: Fiery Weapon
        -- Added from druid-19-pack-data.md, section 9.1 (the mage and hunter files too)
        [1219577] = { kind = "spell", id = 1219577, status = "reported" }, -- held in off hand: +9 Intellect
    },

    -- Consumables and buffs ([Mocha], REPORTED). minLevel is the level to use the
    -- item; none where the research says none. A class pack picks its entries and
    -- sets its own count. No buff or camp buff spell ID is in the research yet.
    prep = {
        consumables = {
            { item = 929, minLevel = 12, status = "reported" }, -- Healing Potion
            { item = 3385, minLevel = 14, status = "reported" }, -- Lesser Mana Potion
            { item = 2459, minLevel = 5, status = "reported" }, -- Swiftness Potion
            { item = 21151, status = "reported" }, -- Rumsey Rum Black Label
            { item = 3390, minLevel = 18, status = "reported" }, -- Elixir of Lesser Agility
            { item = 3389, minLevel = 16, status = "reported" }, -- Elixir of Lesser Defense
            { item = 2454, status = "reported" }, -- Elixir of Minor Strength
            { item = 7676, minLevel = 5, status = "reported" }, -- Thistle Tea
            -- Added from warrior-19-pack-data.md, section 9.2
            { item = 2871, minLevel = 15, status = "confirmed" }, -- Heavy Sharpening Stone
            { item = 3241, minLevel = 15, status = "confirmed" }, -- Heavy Weightstone
            { item = 3665, minLevel = 15, status = "confirmed" }, -- Curiously Tasty Omelet
            { item = 14530, status = "reported" }, -- Heavy Runecloth Bandage (First Aid 225)
            { item = 6452, status = "reported" }, -- Anti-Venom
            { item = 4380, status = "reported" }, -- Big Bronze Bomb (Engineering 140)
            { item = 4384, status = "reported" }, -- Explosive Sheep (Engineering 150)
            -- Added from paladin-19-pack-data.md, section 9.2
            { item = 250933, minLevel = 15, status = "reported" }, -- Lesser Spellblasting Potion
            { item = 20744, minLevel = 5, status = "reported" }, -- Minor Wizard Oil
        },
        buffs = {},
        campBuffs = {},
    },

    -- Profession caps (REPORTED [IV]): the highest rank of each training, the
    -- character level and skill it needs. A level 19 character stops at
    -- journeyman (150): expert needs level 20.
    professionCaps = {
        journeyman = { maxRank = 150, minLevel = 10, minSkill = 50, status = "reported" },
        expert = { maxRank = 225, minLevel = 20, status = "reported" },
    },
})
