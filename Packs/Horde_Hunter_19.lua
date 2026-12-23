-- Pack: hunter, Horde, target level 19. Schema version 1, see docs\PACK-SCHEMA.md.
--
-- The data is research, not measurement. Every ID, level and XP value comes
-- from the research files hunter-19-pack-data-batch1.md, -batch2.md, -batch3.md,
-- hunter-19-bis-and-profession-order.md, hunter-19-orc-route-1-to-12.md and
-- hunter-19-barrens-route-12-to-17.md (23 December 2026), none of it checked
-- in game except quest 97279 (measured 17 December 2026). The level sizes 14 to
-- 17 were given by Florin (Classic curve), not by those files. Run /x9 packcheck
-- and the in-game checks C1 to C24 of those files before trusting any of it.
-- C25 (added with the training spells): open the spellbook after each training
-- and check that the training step turned done by itself; if it did not, a
-- name in its spells differs from the game's (press Done and report it).
-- C26 (added with doneWhen): the profession names (Leatherworking, Skinning,
-- Engineering) and zone names (Orgrimmar, Warsong Gulch) are written as the
-- research files write them; a step whose doneWhen names one differently from
-- the game never completes by itself (press Done and report it). Journeyman's
-- highest rank, 150, is REPORTED [IV] (bis-and-profession-order, section 1).
-- What stayed out, and why, is listed in briefs\P-missing.md.
--
-- Route: the Orc start in Durotar for levels 1 to 12 (needs race "Orc"), then
-- the Barrens and Wailing Caverns for 12 to 17, which every Horde race does.
-- Dungeon quests are planned at their highest reported XP.
--
-- Sets: damage (max damage), utility (utility and sustain), flag (flag
-- carrying). Within a slot, best items come first, then the runner-up the
-- research names, then the rest.

local addonName, ns = ...

ns.RegisterPack({
    id = "horde-hunter-19",
    schema = 1,
    title = "Hunter 19 (Horde)",
    class = "HUNTER",
    faction = "Horde",
    targetLevel = 19,
    specs = {},
    dataBuild = 71427,
    dataDate = "2026-12-23",

    sets = {
        { id = "damage", title = "Max damage" },
        { id = "flag", title = "Flag carrying" },
        { id = "utility", title = "Utility and sustain" },
    },

    xpPerLevel = {
        -- Levels 1 to 17: the Classic curve. 1 to 13 from the Orc file, section 3;
        -- 14 to 17 given by Florin on 24 December 2026 (12 to 17 add up to 82,500,
        -- the gap between 44,000 and 126,500 in the Barrens file). The client's own
        -- size replaces each one on reaching that level.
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

    items = {
        -- Head
        { id = 4373, slot = "HEAD", sets = { "damage" }, best = { "damage" },
            source = { type = "craft", profession = "Engineering" }, status = "reported" },
        { id = 19972, slot = "HEAD", sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 8221 }, status = "reported" },

        -- Neck
        { id = 20442, slot = "NECK", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "reputation" },
            enchant = { kind = "spell", id = 1249059, status = "reported" }, status = "confirmed" },
        { id = 277204, slot = "NECK", sets = { "flag" }, best = { "flag" },
            tier = "optional", source = { type = "quest", quest = 78150 },
            enchant = { kind = "spell", id = 1249059, status = "reported" }, status = "reported" },

        -- Shoulder
        { id = 5404, slot = "SHOULDER", sets = { "damage" }, best = { "damage" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 10657, slot = "SHOULDER", sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "quest", quest = 3369 }, status = "reported" },
        { id = 4314, slot = "SHOULDER", sets = { "flag" }, best = { "flag" }, status = "reported" },

        -- Back
        { id = 6449, slot = "BACK", sets = { "damage" }, best = { "damage" },
            source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 2059, slot = "BACK", sets = { "damage", "utility" }, best = { "utility" },
            tier = "must", source = { type = "world" }, status = "confirmed" },
        { id = 6629, slot = "BACK", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 20427, slot = "BACK", tier = "optional", source = { type = "reputation" }, status = "reported" },
        { id = 5193, slot = "BACK", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },

        -- Chest
        { id = 252491, slot = "CHEST", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "craft", profession = "Leatherworking" },
            enchant = { kind = "spell", id = 20025, status = "reported" }, status = "reported" },
        { id = 10399, slot = "CHEST", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "DM" },
            enchant = { kind = "spell", id = 20025, status = "reported" }, status = "reported" },

        -- Wrist
        { id = 270032, slot = "WRIST", sets = { "damage", "utility", "flag" }, best = { "damage", "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 6561 }, status = "reported" },

        -- Hands
        { id = 10413, slot = "HANDS", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "world" },
            enchant = { kind = "spell", id = 25080, status = "reported" }, status = "reported" },
        { id = 6586, slot = "HANDS", sets = { "flag" }, best = { "flag" },
            enchant = { kind = "spell", id = 25080, status = "reported" }, status = "reported" },

        -- Waist
        { id = 10403, slot = "WAIST", sets = { "damage" }, best = { "damage" },
            source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 10412, slot = "WAIST", sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 6468, slot = "WAIST", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "craft", profession = "Leatherworking" }, status = "reported" },
        { id = 16987, slot = "WAIST", source = { type = "quest" }, status = "reported" },

        -- Legs
        { id = 10410, slot = "LEGS", sets = { "damage", "utility" }, best = { "damage", "utility" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
        { id = 270260, slot = "LEGS", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "Hall of Thanes" }, status = "reported" },

        -- Feet
        { id = 10411, slot = "FEET", sets = { "damage", "utility" }, best = { "damage" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" },
            enchant = { kind = "spell", id = 1328948, status = "reported" }, status = "reported" },
        { id = 19969, slot = "FEET", sets = { "utility", "flag" }, best = { "flag" },
            tier = "want", source = { type = "quest", quest = 8225 },
            enchant = { kind = "spell", id = 1328948, status = "reported" }, status = "reported" },

        -- Finger (worn twice: both rings can be best in one set)
        { id = 6414, slot = "FINGER", sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "must", source = { type = "quest", quest = 1014 }, status = "reported" },
        { id = 284715, slot = "FINGER", sets = { "damage", "utility", "flag" }, best = { "utility", "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 20429, slot = "FINGER", tier = "optional", source = { type = "reputation" }, status = "reported" },
        { id = 20426, slot = "FINGER", tier = "optional", source = { type = "reputation" }, status = "reported" },

        -- Trinket (worn twice)
        { id = 274444, slot = "TRINKET", sets = { "damage", "utility", "flag" }, best = { "damage", "utility", "flag" },
            tier = "must", source = { type = "pvp" }, status = "reported" },
        { id = 273298, slot = "TRINKET", sets = { "damage" }, best = { "damage" },
            tier = "optional", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 4381, slot = "TRINKET", sets = { "utility", "flag" }, best = { "utility", "flag" },
            tier = "want", source = { type = "craft", profession = "Engineering" }, status = "reported" },

        -- Main hand
        { id = 6505, slot = "MAINHAND", sets = { "damage" }, best = { "damage" },
            source = { type = "quest", quest = 914 }, status = "reported" },
        { id = 1937, slot = "MAINHAND", sets = { "utility" }, best = { "utility" },
            tier = "want", source = { type = "dungeon", dungeon = "DM" }, status = "reported" },
        { id = 271204, slot = "MAINHAND", sets = { "flag" }, best = { "flag" },
            tier = "want", source = { type = "dungeon", dungeon = "Ruins of Lordaeron" }, status = "reported" },

        -- Ranged
        { id = 13136, slot = "RANGED", sets = { "damage" }, best = { "damage" },
            source = { type = "world" },
            enchant = { kind = "spell", id = 1217206, status = "reported" }, status = "reported" },
        { id = 6469, slot = "RANGED", sets = { "utility" }, best = { "utility" },
            tier = "must", source = { type = "dungeon", dungeon = "WC" },
            enchant = { kind = "spell", id = 1217206, status = "reported" }, status = "reported" },
        { id = 20437, slot = "RANGED", sets = { "flag" }, best = { "flag" },
            tier = "optional", source = { type = "reputation" },
            enchant = { kind = "spell", id = 1217206, status = "reported" }, status = "reported" },

        -- Quiver and ammunition
        { id = 5439, slot = "QUIVER", sets = { "damage", "utility", "flag" },
            tier = "must", source = { type = "vendor" }, status = "reported" },
        { id = 3464, slot = "AMMO", sets = { "utility", "flag" },
            tier = "want", source = { type = "world" }, status = "unknown" },
    },

    quests = {
        [1014] = { level = 27, minLevel = 18, dungeon = "SFK",
            xp = { value = 8850, low = 3300, status = "conflicting" } },
        [6561] = { level = 27, minLevel = 18, dungeon = "BFD",
            xp = { value = 7850, low = 3300, status = "conflicting" } },
        [6981] = { level = 26, minLevel = 15, dungeon = "WC",
            xp = { value = 7700, low = 2650, status = "conflicting" } },
        [3369] = { level = 25, minLevel = 15, dungeon = "WC", xp = { value = 2000, status = "reported" } },
        [8221] = { xp = { value = 0, status = "reported" } },
        [8225] = { xp = { value = 0, status = "reported" } },
        [78150] = { level = 20, xp = { status = "unknown" } },

        -- Durotar (Orc file, section 4)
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

        -- The Barrens (Barrens file, section 2)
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
        [886] = { level = 10, minLevel = 10, xp = { value = 85, status = "reported" } }, -- The Barrens Oases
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
        -- The Forgotten Pools
        [870] = { level = 13, minLevel = 10, xp = { value = 675, status = "reported" } },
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
        [880] = { level = 16, minLevel = 10, xp = { value = 1150, status = "reported" } }, -- Altered Beings
        [881] = { level = 16, minLevel = 10, xp = { value = 1450, status = "reported" } }, -- Echeyakee
        -- The Stagnant Oasis
        [877] = { level = 16, minLevel = 10, xp = { value = 1150, status = "reported" } },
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

        -- Wailing Caverns (Barrens file, section 3; 6981 and 3369 are above)
        [1489] = { level = 16, minLevel = 12, xp = { value = 290, status = "reported" } }, -- Hamuul Runetotem
        [1490] = { level = 16, minLevel = 12, xp = { value = 120, status = "reported" } }, -- Nara Wildmane
        -- Leaders of the Fang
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
    },

    neverTurnIn = {},

    dungeons = {
        RFC = { enemyMaxLevel = 16, status = "reported" },
        WC = { enemyMaxLevel = 24, status = "conflicting" },
        DM = { enemyMaxLevel = 21, status = "conflicting" },
        SFK = { enemyMaxLevel = 26, status = "reported" },
        BFD = { enemyMaxLevel = 28, status = "reported" },
        ["Hall of Thanes"] = { enemyMaxLevel = 20, status = "conflicting" },
        ["Ruins of Lordaeron"] = { enemyMaxLevel = 20, status = "conflicting" },
    },

    steps = {
        -- The profession route (order A): Leatherworking, craft the chest,
        -- check it, drop Leatherworking, then Engineering.
        { id = "prof-learn-lw-skinning", type = "train", phase = 5,
            doneWhen = { learned = { "Leatherworking", "Skinning" } },
            note = "Learn Leatherworking and Skinning, in Razor Hill or Orgrimmar (not confirmed: "
                .. "check C21). "
                .. "Leatherworking is only for the Trapper's chest and is dropped later; Skinning stays. "
                .. "The route learns First Aid, Fishing and Cooking at the same time." },
        { id = "prof-lw-50", type = "note", phase = 10, after = { "prof-learn-lw-skinning" },
            doneWhen = { profession = "Leatherworking", rank = 50, maxRank = 150 },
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
        { id = "prof-drop-lw", type = "note", phase = 15, after = { "prof-check-chest",
            "craft-deviate-scale-belt" },
            doneWhen = { dropped = "Leatherworking" },
            note = "Unlearn Leatherworking. This cannot be undone: every Leatherworking recipe is lost." },
        { id = "prof-learn-engineering", type = "train", phase = 15, after = { "prof-drop-lw" },
            doneWhen = { learned = { "Engineering" } },
            note = "Learn Engineering, and keep it: the Engineering items need the skill to be used." },
        { id = "prof-engineering-150", type = "note", phase = 15, after = { "prof-learn-engineering" },
            doneWhen = { profession = "Engineering", rank = 150 },
            note = "Engineering to 150. Journeyman needs level 10; Expert needs level 20, so 150 is the "
                .. "cap at 19." },

        -- Levels 1 to 12: the Orc start in Durotar (Orc file, section 5). Every quest step
        -- needs race "Orc". Training steps are for every hunter. Their spells are the
        -- ability names of the Orc file's "Hunter training levels up to 12" (REPORTED);
        -- "pet skills" (level 10) is not a name, so it is left out. A training step is
        -- done once the spellbook has every name (check C25); Done stays as a backup.
        { id = "train-1", type = "train", phase = 1,
            spells = { "Auto Shot", "Raptor Strike", "Track Beasts" },
            note = "Train: Auto Shot, Raptor Strike, Track Beasts." },
        { id = "orc-4641", type = "quest", quest = 4641, phase = 1, needs = { race = "Orc" },
            note = "Your Place in the World" },
        { id = "orc-788", type = "quest", quest = 788, phase = 1, needs = { race = "Orc" },
            note = "Cutting Teeth" },
        { id = "orc-97279", type = "quest", quest = 97279, phase = 1, needs = { race = "Orc" },
            note = "Wayward Weapons" },
        { id = "orc-790", type = "quest", quest = 790, phase = 1, needs = { race = "Orc" },
            note = "Sarkoth" },
        { id = "orc-804", type = "quest", quest = 804, phase = 1, needs = { race = "Orc" },
            note = "Sarkoth (report)" },
        { id = "orc-789", type = "quest", quest = 789, phase = 1, needs = { race = "Orc" },
            note = "Sting of the Scorpid" },
        { id = "orc-4402", type = "quest", quest = 4402, phase = 1, needs = { race = "Orc" },
            note = "Galgar's Cactus Apple Surprise" },
        { id = "orc-5441", type = "quest", quest = 5441, phase = 1, needs = { race = "Orc" },
            note = "Lazy Peons" },
        { id = "orc-6394", type = "quest", quest = 6394, phase = 1, needs = { race = "Orc" },
            note = "Thazz'ril's Pick" },
        { id = "train-4", type = "train", phase = 4, spells = { "Aspect of the Monkey", "Serpent Sting" },
            note = "Train: Aspect of the Monkey, Serpent Sting." },
        { id = "orc-794", type = "quest", quest = 794, phase = 5, needs = { race = "Orc" },
            note = "Burning Blade Medallion" },
        { id = "orc-805", type = "quest", quest = 805, phase = 5, needs = { race = "Orc" },
            note = "Report to Sen'jin Village" },
        { id = "orc-2161", type = "quest", quest = 2161, phase = 5, needs = { race = "Orc" },
            note = "A Peon's Burden" },
        { id = "train-6", type = "train", phase = 6, spells = { "Arcane Shot", "Hunter's Mark" },
            note = "Train: Arcane Shot, Hunter's Mark." },
        { id = "orc-96821", type = "quest", quest = 96821, phase = 6, needs = { race = "Orc" },
            note = "Legging It" },
        { id = "orc-96825", type = "quest", quest = 96825, phase = 6, needs = { race = "Orc" },
            note = "This Fruit Could Bite Back" },
        { id = "orc-96822", type = "quest", quest = 96822, phase = 6, needs = { race = "Orc" },
            note = "For Honor" },
        { id = "orc-784", type = "quest", quest = 784, phase = 6, needs = { race = "Orc" },
            note = "Vanquish the Betrayers" },
        { id = "orc-791", type = "quest", quest = 791, phase = 6, needs = { race = "Orc" },
            note = "Carry Your Weight" },
        { id = "orc-830", type = "quest", quest = 830, phase = 6, needs = { race = "Orc" },
            note = "The Admiral's Orders" },
        { id = "orc-831", type = "quest", quest = 831, phase = 6, needs = { race = "Orc" },
            note = "The Admiral's Orders" },
        { id = "orc-818", type = "quest", quest = 818, phase = 6, needs = { race = "Orc" },
            note = "A Solvent Spirit" },
        { id = "orc-823", type = "quest", quest = 823, phase = 6, needs = { race = "Orc" },
            note = "Report to Orgnil" },
        { id = "train-8", type = "train", phase = 8, spells = { "Concussive Shot" },
            note = "Train: Concussive Shot." },
        { id = "orc-786", type = "quest", quest = 786, phase = 8, needs = { race = "Orc" },
            note = "Thwarting Kolkar Aggression" },
        { id = "orc-99123", type = "quest", quest = 99123, phase = 8, needs = { race = "Orc" },
            note = "Lost in the Shadows" },
        { id = "orc-815", type = "quest", quest = 815, phase = 8, needs = { race = "Orc" },
            note = "Break a Few Eggs" },
        { id = "orc-825", type = "quest", quest = 825, phase = 8, needs = { race = "Orc" },
            note = "From The Wreckage...." },
        { id = "orc-817", type = "quest", quest = 817, phase = 8, needs = { race = "Orc" },
            note = "Practical Prey" },
        { id = "orc-96873", type = "quest", quest = 96873, phase = 8, needs = { race = "Orc" },
            note = "A Pain in the Neck" },
        { id = "orc-96876", type = "quest", quest = 96876, phase = 8, needs = { race = "Orc" },
            note = "Ukor's Lost Pack" },
        { id = "orc-808", type = "quest", quest = 808, phase = 9, needs = { race = "Orc" },
            note = "Minshina's Skull" },
        { id = "orc-97225", type = "quest", quest = 97225, phase = 9, needs = { race = "Orc" },
            note = "Forgotten Loa Idols" },
        { id = "orc-97223", type = "quest", quest = 97223, phase = 9, needs = { race = "Orc" },
            note = "Bloodtalon Matriarch" },
        { id = "orc-834", type = "quest", quest = 834, phase = 9, needs = { race = "Orc" },
            note = "Winds in the Desert" },
        { id = "orc-812", type = "quest", quest = 812, phase = 9, needs = { race = "Orc" },
            note = "Need for a Cure" },
        { id = "orc-99048", type = "quest", quest = 99048, phase = 9, needs = { race = "Orc" },
            note = "A Missing Hand" },
        { id = "orc-99049", type = "quest", quest = 99049, phase = 9, needs = { race = "Orc" },
            note = "Threat from Below" },
        { id = "train-10", type = "train", phase = 10,
            spells = { "Tame Beast", "Aspect of the Hawk", "Track Humanoids" },
            note = "Train: Tame Beast, Aspect of the Hawk, pet skills, Track Humanoids." },
        { id = "orc-826", type = "quest", quest = 826, phase = 10, needs = { race = "Orc" },
            note = "Zalazane" },
        { id = "orc-837", type = "quest", quest = 837, phase = 10, needs = { race = "Orc" },
            note = "Encroachment" },
        { id = "orc-96874", type = "quest", quest = 96874, phase = 10, needs = { race = "Orc" },
            note = "This Is Spinal Axe" },
        { id = "orc-96875", type = "quest", quest = 96875, phase = 10, needs = { race = "Orc" },
            note = "Beasts of Thunder Ridge" },
        { id = "orc-97282", type = "quest", quest = 97282, phase = 10, needs = { race = "Orc" },
            note = "Stormy Potential" },
        { id = "orc-tame", type = "tame", phase = 10, needs = { race = "Orc" },
            note = "Do the hunter pet quests at the trainer, then tame a pet. The pet quests have no "
                .. "IDs yet (check C19), so they are not steps. Done once you have a pet out." },
        { id = "orc-orgrimmar", type = "note", phase = 10, needs = { race = "Orc" },
            doneWhen = { zone = "Orgrimmar", flightMap = true },
            note = "First visit to Orgrimmar: take the flight path." },
        { id = "buy-small-quiver", type = "buy", item = 5439, phase = 10 },
        { id = "orc-warsong-gulch", type = "note", phase = 10, needs = { race = "Orc" },
            doneWhen = { zone = "Warsong Gulch" },
            note = "First walk through Warsong Gulch. It may give discovery XP, which is free at this "
                .. "level." },
        { id = "orc-835", type = "quest", quest = 835, phase = 11, needs = { race = "Orc" },
            note = "Securing the Lines" },
        { id = "orc-816", type = "quest", quest = 816, phase = 11, needs = { race = "Orc" },
            note = "Lost But Not Forgotten" },
        { id = "orc-97281", type = "quest", quest = 97281, phase = 11, needs = { race = "Orc" },
            note = "A Simmering Storm" },
        { id = "orc-99051", type = "quest", quest = 99051, phase = 11, needs = { race = "Orc" },
            note = "Threat from Below" },
        { id = "orc-99052", type = "quest", quest = 99052, phase = 11, needs = { race = "Orc" },
            note = "Threat from Below" },
        { id = "train-12", type = "train", phase = 12,
            spells = { "Mend Pet", "Distracting Shot", "Wing Clip" },
            note = "Train: Mend Pet, Distracting Shot, Wing Clip." },
        { id = "orc-806", type = "quest", quest = 806, phase = 12, needs = { race = "Orc" },
            note = "Dark Storms" },
        { id = "orc-828", type = "quest", quest = 828, phase = 12, needs = { race = "Orc" },
            note = "Margoz" },
        { id = "orc-827", type = "quest", quest = 827, phase = 12, needs = { race = "Orc" },
            note = "Skull Rock" },
        { id = "orc-829", type = "quest", quest = 829, phase = 12, needs = { race = "Orc" },
            note = "Neeru Fireblade" },
        { id = "orc-832", type = "quest", quest = 832, phase = 12, needs = { race = "Orc" },
            note = "Burning Shadows" },
        { id = "orc-96877", type = "quest", quest = 96877, phase = 12, needs = { race = "Orc" },
            note = "Halikor's Hoof" },
        { id = "orc-840", type = "quest", quest = 840, phase = 12, needs = { race = "Orc" },
            note = "Conscript of the Horde" },
        { id = "orc-842", type = "quest", quest = 842, phase = 12, needs = { race = "Orc" },
            note = "Crossroads Conscription" },

        -- Levels 12 to 17: the Barrens (Barrens file, section 4), the same for every Horde race.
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
        -- Durotar's "later" row: the Barrens file plays these at 12.
        { id = "orc-809", type = "quest", quest = 809, phase = 12, needs = { race = "Orc" },
            note = "Ak'Zeloth" },
        { id = "orc-924", type = "quest", quest = 924, phase = 12, needs = { race = "Orc" },
            note = "The Demon Seed" },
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
        -- The Leaders of the Fang chain: two steps in Thunder Bluff, then Wailing Caverns.
        { id = "wc-1489", type = "quest", quest = 1489, phase = 14, after = { "bar-880" },
            needs = { carry = true }, note = "Hamuul Runetotem" },
        { id = "wc-1490", type = "quest", quest = 1490, phase = 14, after = { "wc-1489" },
            needs = { carry = true }, note = "Nara Wildmane" },
        { id = "buy-gloves-of-the-fang", type = "buy", item = 10413, phase = 14, needs = { gold = "some" } },
        -- Carried Wailing Caverns runs (Barrens file, section 3)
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
        { id = "buy-lil-timmys-peashooter", type = "buy", item = 13136, phase = 16, needs = { gold = "some" } },
        -- Level 17: only as much as fits before 18 (read the note first).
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
        -- Held for the second plan (Barrens file, section 6): objectives only, no turn-in step.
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

        { id = "dungeon-serpents-shoulders", type = "dungeon", item = 5404, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-glowing-lizardscale-cloak", type = "dungeon", item = 6449, phase = 18, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-lookies-spyglass", type = "dungeon", item = 273298, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        { id = "dungeon-buzz-saw", type = "dungeon", item = 1937, phase = 18, dungeon = "DM",
            needs = { carry = true } },
        { id = "craft-shadow-goggles", type = "craft", item = 4373, phase = 18, after = { "prof-engineering-150" } },
        { id = "craft-minor-recombobulator", type = "craft", item = 4381, phase = 18,
            after = { "prof-engineering-150" } },
        { id = "rep-outriders-bow", type = "item", item = 20437, phase = 18 },
        { id = "rep-battle-healers-cloak", type = "item", item = 20427, phase = 18 },
        { id = "rep-legionnaires-band", type = "item", item = 20429, phase = 18 },
        { id = "rep-advisors-ring", type = "item", item = 20426, phase = 18 },
        { id = "buy-feathered-arrow", type = "buy", item = 3464, phase = 18, needs = { gold = "some" } },
        -- The two level 18 quests come last, then the ding.
        { id = "quest-arugal-must-die", type = "quest", quest = 1014, phase = 18, needs = { carry = true } },
        { id = "quest-blackfathom-villainy", type = "quest", quest = 6561, phase = 18, needs = { carry = true } },
        { id = "level-19", type = "level", level = 19, phase = 18,
            after = { "quest-arugal-must-die", "quest-blackfathom-villainy" } },

        -- Left for the target level: level 19 items and no-XP steps placed at 19
        { id = "dungeon-venomstrike", type = "dungeon", item = 6469, phase = 19, atTarget = true, dungeon = "WC",
            needs = { carry = true } },
        { id = "dungeon-cape-of-the-brotherhood", type = "dungeon", item = 5193, phase = 19, atTarget = true,
            dungeon = "DM", needs = { carry = true } },
        { id = "buy-sentry-cloak", type = "buy", item = 2059, phase = 19, atTarget = true, needs = { gold = "some" } },
        { id = "rep-scouts-medallion", type = "item", item = 20442, phase = 19, atTarget = true },
        { id = "pvp-greater-insignia", type = "item", item = 274444, phase = 19, atTarget = true },
        -- The fishing contest: item steps for the hat and the boots, so the ledger does not need
        -- the quests' levels (not in the files). The quest rows and the items' sources stay.
        { id = "quest-fishing-hat", type = "item", item = 19972, phase = 19, atTarget = true,
            note = "Reported 0 XP. Check the XP in the reward window before you hand in." },
        { id = "quest-fishing-boots", type = "item", item = 19969, phase = 19, atTarget = true,
            note = "Reported 0 XP. Check the XP in the reward window before you hand in." },
    },

    prep = {
        professions = {},
        consumables = {
            { item = 929, count = 5 },
            { item = 3385, count = 5 },
            { item = 2459, count = 5 },
            { item = 21151, count = 5 },
            { item = 3390, count = 5 },
            { item = 3389, count = 5 },
            { item = 2454, count = 5 },
            { item = 7676, count = 5 },
        },
        ammo = { { item = 3464, count = 1000 } },
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
})
