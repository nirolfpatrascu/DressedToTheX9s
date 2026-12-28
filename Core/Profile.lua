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
--   role          the id of the pack role chosen (pack.roles), nil for a pack
--                 without roles; choosing a role sets the sets answer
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

-- One view that fails is reported and does not stop the others.
local function Notify(key)
    for _, handler in ipairs(changeHandlers) do
        local succeeded, message = pcall(handler, key)
        if not succeeded then
            ns.ReportError(message)
        end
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
    -- A change of the sets after setup can be taken back (Core\Undo.lua).
    local before = key == "sets" and ns.charDB.profile.done == true and ns.Undo.Begin()
    members[name] = value
    Notify(key)
    ns.Undo.Commit(before, "sets", L.UNDO_KINDS.sets)
end

-- The sets answer for a role: its sets.
local function SetsOf(role)
    local sets = {}
    for _, setID in ipairs(role.sets) do
        sets[setID] = true
    end
    return sets
end

-- Chooses a pack by id, or false for "guard only". A pack brings its first
-- spec, its first role with that role's sets (all its sets when it offers no
-- roles), and its target level unless keepTarget is set and the guard
-- already has a target.
function Profile.SelectPack(id, keepTarget)
    local profile = ns.charDB.profile
    local pack = id and ns.Packs.Get(id)
    profile.packID = pack and pack.id or false
    if pack then
        profile.spec = pack.specs and pack.specs[1] or nil
        local role = pack.roles and pack.roles[1]
        profile.role = role and role.id or nil
        if role then
            profile.sets = SetsOf(role)
        else
            profile.sets = {}
            for _, set in ipairs(pack.sets or {}) do
                profile.sets[set.id] = not set.switch or nil -- a switch starts off
            end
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

-- Chooses one of the active pack's roles by id: the sets answer becomes that
-- role's sets (the set toggles can still change them one by one).
function Profile.SelectRole(id)
    local pack = ns.Packs.GetActive()
    for _, role in ipairs(pack and pack.roles or {}) do
        if role.id == id then
            local profile = ns.charDB.profile
            local before = profile.done == true and ns.Undo.Begin()
            profile.role = id
            profile.sets = SetsOf(role)
            Notify("sets")
            ns.Undo.Commit(before, "role", L.UNDO_KINDS.role:format(role.title))
            return
        end
    end
end

-- Puts the sets answer and the role back as they were (Core\Undo.lua).
function Profile.RestoreSets(sets, role)
    local profile = ns.charDB.profile
    profile.sets = {}
    for setID, on in pairs(sets) do
        profile.sets[setID] = on
    end
    profile.role = role
    Notify("sets")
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
            -- One set, or a list of sets: any one of them chosen is enough.
            if type(value) == "table" then
                holds = false
                for _, setID in ipairs(value) do
                    holds = holds or profile.sets[setID] == true
                end
            else
                holds = profile.sets[value] == true
            end
        elseif key == "race" then
            holds = select(2, ns.Packs.GetCharacter()) == value -- nil when unknown: never holds
        elseif key == "notRace" then
            -- Every race but the listed ones. Unknown race: never holds.
            local race = select(2, ns.Packs.GetCharacter())
            holds = race ~= nil
            for _, other in ipairs(type(value) == "table" and value or {}) do
                holds = holds and race ~= other
            end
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
        -- Without a pack nothing brings a target, and without one the warning only previews.
        print(L.NO_PACK_NOTICE .. (ns.XPGuard.GetSettings().target and "" or L.NO_PACK_NOTICE_TARGET))
    end
end)

--------------------------------------------------------------------------------
-- The target question
--------------------------------------------------------------------------------

-- A pack brings a target level; a character no pack serves is asked for one
-- (UI\TargetPrompt.lua), until it is answered once: ns.charDB.targetAsked.
-- Setting a target in any way is an answer too, so "/x9 target off" later
-- does not bring the question back.
local DEFAULT_TARGET = 19

local function NoteTarget()
    if ns.XPGuard.GetSettings().target then
        ns.charDB.targetAsked = true
    end
end
ns.XPGuard.OnEnterWorld(NoteTarget)
ns.XPGuard.OnChange(NoteTarget)

function Profile.IsTargetQuestionOpen()
    return not ns.charDB.targetAsked and not ns.XPGuard.GetSettings().target
        and not ns.Packs.GetActive() and not ns.Packs.GetBest()
end

-- The player wants no target: the question does not come back.
function Profile.CloseTargetQuestion()
    ns.charDB.targetAsked = true
    Notify("targetAsked")
end

-- 19, or for a character past it the next level that ends in 9 (a target
-- below the character's level is refused).
function Profile.GetSuggestedTarget()
    local level = UnitLevel("player")
    if ns.IsSecret(level) or type(level) ~= "number" or level <= DEFAULT_TARGET then
        return DEFAULT_TARGET
    end
    return math.floor(level / 10) * 10 + 9
end
