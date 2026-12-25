-- The setup answers of this character, in ns.charDB.profile, and whether a
-- step's conditions (needs) hold for them.
--
-- ns.charDB.profile:
--   done          setup was finished
--   packID        the chosen pack's id, false for "no pack, guard only", nil
--                 while no pack was ever offered
--   spec          one of the pack's specs, or nil
--   carry         someone carries the character through dungeons
--   helperLevel   the level of that helper
--   gold          "none", "some" or "plenty"
--   materials     materials are ready
--   crafters      set of profession names whose crafters the player can use
--   extraTalents  extra talent points
--   sets          set of set IDs the player wants
--   everyVariant  collect every variant of an item, not only the pick
--   levellingRoute  show the pack's quest steps below the strict level (the
--                 levelling route) while levelling freely; off by default
-- The target level and the reserves stay in ns.XPGuard, which setup writes.

local addonName, ns = ...
local L = ns.L

local Profile = {}
ns.Profile = Profile

local GOLD_RANK = { none = 0, some = 1, plenty = 2 }

local DEFAULTS = {
    done = false,
    carry = false,
    helperLevel = 0,
    gold = "none",
    materials = false,
    extraTalents = false,
    everyVariant = false,
    levellingRoute = false,
}

local changeHandlers = {}

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    ns.charDB.profile = ns.charDB.profile or {}
    local profile = ns.charDB.profile
    for key, value in pairs(DEFAULTS) do
        if profile[key] == nil then
            profile[key] = value
        end
    end
    profile.crafters = profile.crafters or {}
    profile.sets = profile.sets or {}
end)

-- The saved table itself.
function Profile.Get()
    return ns.charDB.profile
end

-- Calls handler(key) after an answer changes.
function Profile.OnChange(handler)
    table.insert(changeHandlers, handler)
end

local function Notify(key)
    for _, handler in ipairs(changeHandlers) do
        handler(key)
    end
end

-- Sets one answer: spec, carry, helperLevel, gold, materials, extraTalents,
-- everyVariant or levellingRoute. An answer set to the value it already has changes nothing and
-- tells no one.
function Profile.Set(key, value)
    local profile = ns.charDB.profile
    if profile[key] == value then
        return
    end
    profile[key] = value
    Notify(key)
end

-- Adds a name to, or removes it from, the crafters or sets answer.
function Profile.SetMember(key, name, on)
    local members = ns.charDB.profile[key]
    local value = on or nil
    if members[name] == value then
        return
    end
    members[name] = value
    Notify(key)
end

-- Chooses a pack by id, or false for "guard only". A pack brings its first
-- spec and all its sets, and its target level unless keepTarget is set and the
-- guard already has a target.
function Profile.SelectPack(id, keepTarget)
    local profile = ns.charDB.profile
    local pack = id and ns.Packs.Get(id)
    profile.packID = pack and pack.id or false
    if pack then
        profile.spec = pack.specs and pack.specs[1] or nil
        profile.sets = {}
        for _, set in ipairs(pack.sets or {}) do
            profile.sets[set.id] = true
        end
        if not (keepTarget and ns.XPGuard.GetSettings().target) then
            local accepted, reason = ns.XPGuard.SetTarget(pack.targetLevel)
            if not accepted then
                print(reason)
            end
        end
    end
    Notify("packID")
end

function Profile.Finish()
    Profile.Set("done", true)
end

--------------------------------------------------------------------------------
-- Conditions
--------------------------------------------------------------------------------

-- Whether every condition of a step's needs holds for the answers and for the
-- character (race and faction, as ns.Packs.GetCharacter reads them).
function Profile.NeedsHold(needs)
    if type(needs) ~= "table" then
        return true
    end
    local profile = ns.charDB.profile
    for key, value in pairs(needs) do
        local holds
        if key == "carry" or key == "materials" or key == "extraTalents" then
            holds = (profile[key] == true) == value
        elseif key == "gold" then
            holds = (GOLD_RANK[profile.gold] or 0) >= (GOLD_RANK[value] or 0)
        elseif key == "crafter" then
            holds = profile.crafters[value] == true
        elseif key == "set" then
            holds = profile.sets[value] == true
        elseif key == "race" then
            holds = select(2, ns.Packs.GetCharacter()) == value -- nil when unknown: never holds
        elseif key == "faction" then
            holds = select(3, ns.Packs.GetCharacter()) == value
        elseif key == "spec" then
            holds = profile.spec == value
        else
            holds = false
        end
        if not holds then
            return false
        end
    end
    return true
end

--------------------------------------------------------------------------------
-- The pack at login
--------------------------------------------------------------------------------

-- At login, a character without a plan it can use (none chosen yet, or the
-- chosen pack is gone or does not match) gets the pack that serves it
-- (Packs.GetBest) until the player chooses otherwise in setup. A target the
-- player set stays, and so does "guard only" once chosen. When no pack serves
-- the character, the addon runs as the guard only and one chat line says so,
-- once, until a pack is active again (ns.charDB.noPackNoticed).
ns.XPGuard.OnEnterWorld(function()
    local profile = ns.charDB.profile
    local chosen = profile.packID
    if chosen == nil or (chosen ~= false and not ns.Packs.GetActive()) then
        local best = ns.Packs.GetBest()
        if best then
            Profile.SelectPack(best.id, true)
        end
    end
    if ns.Packs.GetActive() then
        ns.charDB.noPackNoticed = nil
    elseif not ns.Packs.GetBest() and not ns.charDB.noPackNoticed then
        ns.charDB.noPackNoticed = true
        print(L.NO_PACK_NOTICE)
    end
end)
