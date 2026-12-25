-- Template pack: an empty class pack to copy. Schema version 1, see
-- docs\PACK-SCHEMA.md, and briefs\PACK-CONVERSION.md for how a research file
-- becomes a pack, section by section.
--
-- As shipped it registers nothing and prints nothing: it stops while class is
-- empty. To start a pack, copy this file to Packs\<Faction>_<Class>_<Level>.lua
-- (Packs\<Class>_<Level>.lua for both factions), fill the header, add the copy
-- to the TOC after Packs\Common.lua, and fill the sections from the research.
-- It is not packaged: the TOC wraps it in do-not-package lines and .pkgmeta
-- ignores it.
--
-- Every value comes from the research file with its status label, never from
-- memory. A row without an ID stays out and goes to the missing file. The
-- example lines in comments show the format only; their IDs are placeholders.

local addonName, ns = ...

local pack = {
    -- Header ---------------------------------------------------------------
    id = "",            -- unique, such as "<faction>-<class>-<level>" in lower case
    schema = 1,
    title = "",         -- shown in setup and /x9 packs, such as "<Class> <level> (<Faction>)"
    class = "",         -- /dump select(2, UnitClass("player"))
    faction = "",       -- /dump UnitFactionGroup("player"); or { "Horde", "Alliance" }
    -- races = { },     -- optional: /dump select(2, UnitRace("player")) for each race served
    targetLevel = 0,
    dataBuild = 0,      -- the client build the research was checked on
    dataDate = "",      -- the research date, YYYY-MM-DD
    specs = {},

    -- Sets and roles -------------------------------------------------------
    -- sets = { { id = "damage", title = "Max damage" } },
    -- roles = { { id = "dps", title = "Damage", sets = { "damage" } } },  -- only with two or more
    sets = {},

    -- Level sizes: the common pack's, unless the research gives class values.
    xpPerLevel = "common",

    -- Items ----------------------------------------------------------------
    -- { id = 0, slot = "CHEST", sets = { "damage" }, best = { "damage" }, tier = "must",
    --   source = { type = "dungeon", dungeon = "WC" }, status = "reported" },
    -- { id = 0, common = true, sets = { "flag" }, tier = "optional" },     -- a common item
    -- enchant = { id = 0, common = true },                                 -- a common enchant
    -- needs = { faction = "Alliance" },                                    -- for one faction only
    items = {},

    -- Quests ---------------------------------------------------------------
    -- [0] = { level = 0, minLevel = 0, xp = { value = 0, low = 0, status = "conflicting" } },
    -- [0] = "common",                                                      -- a common quest
    quests = {},

    -- Quests whose turn-in the warning treats as the strongest danger.
    neverTurnIn = {},

    -- Dungeons: usually every one is a common row.
    -- RFC = "common",
    dungeons = {},

    -- Steps ----------------------------------------------------------------
    -- { id = "quest-0", type = "quest", quest = 0, phase = 0, needs = { race = "<race>" } },
    -- { id = "train-2", type = "train", phase = 2, spells = { "<spellbook name>" } },
    steps = {},

    -- Prep -----------------------------------------------------------------
    -- consumables = { { item = 0, count = 5, common = true } },
    prep = {
        professions = {},
        consumables = {},
        ammo = {},
        petFood = {},
        buffs = {},
        campBuffs = {},
    },
}

if pack.class == "" then
    return
end

ns.RegisterPack(pack)
