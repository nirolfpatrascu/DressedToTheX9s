-- The route: the active pack's steps whose conditions hold for the setup
-- answers, in the order to do them, and where the character stands on it.
--
-- Step state is saved per character in ns.charDB.steps[packID][stepID]:
--   done         the game showed the step as done
--   skipped      the player skipped it
--   skippedWith  the step whose skip took this one along
--   manualDone   the player pressed Done
-- Every other state is computed. The player's own marks (skipped,
-- skippedWith, manualDone) can be taken back: Core\Undo.lua.
--
-- Two phases (Route.GetPlayPhase). Below the pack's strict level
-- (Route.GetStrictLevel) the character levels freely: no step is current,
-- unless the player switched the levelling route on in setup. From the strict
-- level the route is played in order, and its first step is one training step
-- made here from the pack's training steps up to that level (their records
-- stay theirs: it is done when they all are, or by its own record). Quest
-- steps below the strict level are the levelling route, in the route only
-- while that switch is on; other steps below it move to the strict level.

local addonName, ns = ...
local L = ns.L

local Route = {}
ns.Route = Route

local UPCOMING_COUNT = 3
local CHANGE_NAMES = 2 -- step names named in the route-changed line, per side
local EMPTY = {}

-- Setup answers a step's needs can read. The others (the helper's level, every
-- variant, done) never change which steps are in the route.
local ROUTE_KEYS = {
    packID = true, spec = true, carry = true, gold = true, materials = true,
    crafters = true, extraTalents = true, sets = true, levellingRoute = true,
}

local route = {} -- the ordered steps of the active pack
local inRoute = {} -- step id -> true for the steps in the route
local stepsByID = {} -- step id -> step, for every step of the active pack
local planned = {} -- every step the setup answers keep, ordered as before the two phases
local phaseOverride = {} -- step -> its phase in the route, when not the pack's
local levelling = {} -- step -> true for the levelling route's steps in the route
local foldedInto = {} -- id of a training step folded into the first one -> that step's id
local knownLevel -- the last plain level read this session
local TRAINING_ID = "x9-training-to-%d" -- the id of the first strict step, by level
local routePackID
local changeHandlers = {}
local routeChangedHandlers = {}
local inWorld = false -- false until the first login has built the route

--------------------------------------------------------------------------------
-- Saved state
--------------------------------------------------------------------------------

-- The saved records of the active pack, created on first use.
local function GetRecords()
    local pack = ns.Packs.GetActive()
    if not pack then
        return nil
    end
    ns.charDB.steps = ns.charDB.steps or {}
    ns.charDB.steps[pack.id] = ns.charDB.steps[pack.id] or {}
    return ns.charDB.steps[pack.id]
end

-- A step's saved record, to read. An empty table when there is none.
function Route.GetRecord(step)
    local records = GetRecords()
    return records and records[step.id] or EMPTY
end

-- A step's saved record, created to be written. nil without an active pack.
function Route.EditRecord(step)
    local records = GetRecords()
    if not records then
        return nil
    end
    records[step.id] = records[step.id] or {}
    return records[step.id]
end

--------------------------------------------------------------------------------
-- Order
--------------------------------------------------------------------------------

-- A step's phase as the pack writes it. A step left for the target level
-- counts from the pack's target level, wherever its phase says.
local function GetPackPhase(step, pack)
    local phase = step.phase or 0
    if step.atTarget and pack and pack.targetLevel and pack.targetLevel > phase then
        phase = pack.targetLevel
    end
    return phase
end

-- A step's phase in the route: the pack's, except for steps below the strict
-- level that move to it, and the first strict step.
function Route.GetPhase(step, pack)
    return phaseOverride[step] or GetPackPhase(step, pack)
end

--------------------------------------------------------------------------------
-- The strict level
--------------------------------------------------------------------------------

-- Item sources a step can lead to gear from: a quest reward, a dungeon drop,
-- a craft. A tame step leads to the pet. Vendors, reputation, PvP, world drops
-- and events do not count.
local GEAR_SOURCES = { quest = true, dungeon = true, craft = true }
local strictLevels = setmetatable({}, { __mode = "k" }) -- pack -> its strict level (false: none)

-- Whether a step leads to a gear item: a tame step; a dungeon or craft step
-- with an item; a quest step whose quest is a pack item's source; any step
-- whose item comes from a quest, a dungeon or a craft.
local function LeadsToGear(step, questGear, itemSources)
    if step.type == "tame" then
        return true
    elseif (step.type == "dungeon" or step.type == "craft") and step.item then
        return true
    elseif step.type == "quest" and step.quest and questGear[step.quest] then
        return true
    end
    return step.item ~= nil and GEAR_SOURCES[itemSources[step.item]] == true
end

-- The level from which the route is played step by step: the pack's
-- strictFrom, else the lowest phase of any step that leads to a gear item
-- (steps of "any level" do not count). nil when the pack has neither: the
-- whole route is strict, as before.
function Route.GetStrictLevel(pack)
    pack = pack or ns.Packs.GetActive()
    if not pack then
        return nil
    end
    if type(pack.strictFrom) == "number" then
        return pack.strictFrom
    end
    if strictLevels[pack] == nil then
        local questGear, itemSources = {}, {}
        for _, item in ipairs(pack.items or EMPTY) do
            local source = item.source or EMPTY
            itemSources[item.id] = source.type
            if source.type == "quest" and source.quest then
                questGear[source.quest] = true
            end
        end
        local lowest = false
        for _, step in ipairs(pack.steps or EMPTY) do
            local phase = GetPackPhase(step, pack)
            if phase > 0 and (not lowest or phase < lowest) and LeadsToGear(step, questGear, itemSources) then
                lowest = phase
            end
        end
        strictLevels[pack] = lowest
    end
    return strictLevels[pack] or nil
end

-- The steps whose needs hold, by phase, then each after its after steps, then
-- in pack order.
-- What the two phases do with a step: "kept" where the pack has it,
-- "folded" into the first strict step (a training step with abilities, up to
-- the strict level), "levelling" (a quest step below it) or "moved" to it
-- (any other step below it). Steps of any level stay where they are.
local function GetRole(step, pack, strictLevel)
    local phase = GetPackPhase(step, pack)
    if not strictLevel or phase <= 0 or phase > strictLevel then
        return "kept"
    elseif step.type == "train" and (type(step.spells) == "table" or type(step.ranks) == "table") then
        return "folded"
    elseif phase == strictLevel then
        return "kept"
    end
    return step.type == "quest" and "levelling" or "moved"
end

-- Adds the names of a list to another, each once.
local function AddNames(into, seen, names)
    for _, name in ipairs(names or EMPTY) do
        if not seen[name] then
            seen[name] = true
            table.insert(into, name)
        end
    end
end

-- The first strict step: one training step with every ability (and rank) of
-- the folded training steps, in their order, and the place of the last one
-- that has a place.
local function BuildTrainingStep(strictLevel, parts)
    local step = {
        id = TRAINING_ID:format(strictLevel), type = "train", phase = strictLevel,
        spells = {}, ranks = {}, x9Parts = parts, x9UpTo = strictLevel,
    }
    local seen = {}
    for _, part in ipairs(parts) do
        AddNames(step.spells, seen, part.spells)
        AddNames(step.ranks, seen, part.ranks)
        step.location = part.location or step.location
    end
    return step
end

-- Places candidates by phase (phaseOf), then pack order, then after lists.
local function Arrange(candidates, phaseOf)
    table.sort(candidates, function(a, b)
        local phaseA, phaseB = phaseOf(a.step), phaseOf(b.step)
        if phaseA ~= phaseB then
            return phaseA < phaseB
        end
        return a.index < b.index
    end)

    local wanted = {}
    for _, candidate in ipairs(candidates) do
        wanted[candidate.step.id] = true
    end

    local ordered, placed = {}, {}
    local function IsReady(step)
        for _, afterID in ipairs(step.after or EMPTY) do
            afterID = foldedInto[afterID] or afterID
            if wanted[afterID] and not placed[afterID] then
                return false
            end
        end
        return true
    end

    while #candidates > 0 do
        local pick = 1 -- when the after lists loop, the first step breaks the loop
        for index, candidate in ipairs(candidates) do
            if IsReady(candidate.step) then
                pick = index
                break
            end
        end
        local step = table.remove(candidates, pick).step
        placed[step.id] = true
        table.insert(ordered, step)
    end
    return ordered, wanted
end

-- The route of a pack, and the steps in it by id. Also fills planned (every
-- step the answers keep, at the pack's phases: what the turn-in guard reads),
-- phaseOverride, levelling and foldedInto.
local function Order(pack)
    local strictLevel = Route.GetStrictLevel(pack)
    local showLevelling = ns.Profile.Get().levellingRoute == true
    phaseOverride, levelling, foldedInto = {}, {}, {}
    local candidates, all, parts = {}, {}, {}
    for index, step in ipairs(pack.steps or EMPTY) do
        if ns.Profile.NeedsHold(step.needs) then
            table.insert(all, { step = step, index = index })
            local role = GetRole(step, pack, strictLevel)
            if role == "folded" then
                table.insert(parts, step)
            elseif role ~= "levelling" or showLevelling then
                if role == "moved" then
                    phaseOverride[step] = strictLevel
                elseif role == "levelling" then
                    levelling[step] = true
                end
                table.insert(candidates, { step = step, index = index })
            end
        end
    end
    planned = Arrange(all, function(step)
        return GetPackPhase(step, pack)
    end)
    if #parts > 0 then
        local first = BuildTrainingStep(strictLevel, parts)
        for _, part in ipairs(parts) do
            foldedInto[part.id] = first.id
        end
        phaseOverride[first] = strictLevel
        stepsByID[first.id] = first
        table.insert(candidates, { step = first, index = 0 }) -- first at its level
    end
    return Arrange(candidates, function(step)
        return Route.GetPhase(step, pack)
    end)
end

-- Calls handler() when the route or the state of a step changes.
function Route.OnChange(handler)
    table.insert(changeHandlers, handler)
end

function Route.NotifyChange()
    -- One view that fails is reported and does not stop the others.
    for _, handler in ipairs(changeHandlers) do
        local succeeded, message = pcall(handler)
        if not succeeded then
            ns.ReportError(message)
        end
    end
end

-- Builds the route again. Returns the numbers of steps added and removed, and
-- the lists of those steps (removed ones as they were in the old route).
function Route.Recalculate()
    local pack = ns.Packs.GetActive()
    local oldRoute, oldInRoute, oldPackID = route, inRoute, routePackID

    stepsByID = {}
    if pack then
        for _, step in ipairs(pack.steps or EMPTY) do
            stepsByID[step.id] = step
        end
        route, inRoute = Order(pack)
    else
        route, inRoute, planned = {}, {}, {}
        phaseOverride, levelling, foldedInto = {}, {}, {}
    end
    routePackID = pack and pack.id

    local addedSteps, removedSteps = {}, {}
    for _, step in ipairs(route) do
        if oldPackID ~= routePackID or not oldInRoute[step.id] then
            table.insert(addedSteps, step)
        end
    end
    for _, step in ipairs(oldRoute) do
        if oldPackID ~= routePackID or not inRoute[step.id] then
            table.insert(removedSteps, step)
        end
    end
    Route.NotifyChange()
    return #addedSteps, #removedSteps, addedSteps, removedSteps
end

-- Calls handler(added, removed) once each time a setup answer really changes
-- the route after login: never for a step completing, never at login.
function Route.OnRouteChanged(handler)
    table.insert(routeChangedHandlers, handler)
end

-- The ordered steps of the route.
function Route.GetSteps()
    return route
end

-- Every step the setup answers keep, at the pack's phases and in the order
-- the route had before the two phases: the levelling route's steps and each
-- training step, whatever the levelling route switch says. The turn-in
-- guard's views read these, so the two phases change nothing for it.
function Route.GetPlannedSteps()
    return planned
end

-- Whether a step of the route belongs to the levelling route (a quest step
-- below the strict level, in the route while that switch is on).
function Route.IsLevellingStep(step)
    return levelling[step] == true
end

-- The training steps the first strict step lists, or nil for any other step.
function Route.GetFoldedSteps(step)
    return step.x9Parts
end

--------------------------------------------------------------------------------
-- Phases
--------------------------------------------------------------------------------

-- The character's level as a plain number, or nil. A secret level gives the
-- last plain one of this session.
function Route.GetLevel()
    local level = UnitLevel("player")
    if type(level) == "number" and not ns.IsSecret(level) then
        knownLevel = level
    end
    return knownLevel
end

-- "free" below the strict level, "strict" from it (and when the pack has no
-- strict level or the level cannot be read: nothing is held back). Also
-- returns the strict level and the level.
function Route.GetPlayPhase()
    local strictLevel = Route.GetStrictLevel()
    local level = Route.GetLevel()
    if strictLevel and level and level < strictLevel then
        return "free", strictLevel, level
    end
    return "strict", strictLevel, level
end

-- Whether the levelling route switch of setup is on.
function Route.ShowsLevellingRoute()
    local profile = ns.charDB and ns.Profile.Get()
    return profile ~= nil and profile.levellingRoute == true
end

-- While the character levels freely with no step to follow (below the strict
-- level, the levelling route off): the strict level and the level. nil
-- otherwise.
function Route.GetFreeGoal()
    local phase, strictLevel, level = Route.GetPlayPhase()
    if phase == "free" and not Route.ShowsLevellingRoute() then
        return strictLevel, level
    end
    return nil
end

-- Any step of the active pack by its id, in the route or not.
function Route.FindStep(stepID)
    return stepsByID[stepID]
end

function Route.IsInRoute(stepID)
    return inRoute[stepID] == true
end

--------------------------------------------------------------------------------
-- State
--------------------------------------------------------------------------------

function Route.IsDone(step)
    local record = Route.GetRecord(step)
    if record.done == true or record.manualDone == true then
        return true
    end
    -- The first strict step: done when every training step it lists is.
    if step.x9Parts then
        for _, part in ipairs(step.x9Parts) do
            if not Route.IsDone(part) then
                return false
            end
        end
        return true
    end
    return false
end

-- Done, or skipped by the player.
function Route.IsClosed(step)
    return Route.IsDone(step) or Route.GetRecord(step).skipped == true
end

-- The level from which a step can be done: its phase, and its quest's
-- minimum level. asPlanned: from the pack's phase, as before the two phases.
function Route.GetMinLevel(step, asPlanned)
    local pack = ns.Packs.GetActive()
    local level = asPlanned and GetPackPhase(step, pack) or Route.GetPhase(step, pack)
    local quest = step.quest and pack and pack.quests and pack.quests[step.quest]
    if quest and quest.minLevel and quest.minLevel > level then
        level = quest.minLevel
    end
    return level
end

local function IsLevelReached(step)
    local level = UnitLevel("player")
    if ns.IsSecret(level) then
        return true -- cannot tell: do not hold the step back
    end
    return level >= Route.GetMinLevel(step)
end

-- Whether a step's after steps are out of the way: done, skipped by the
-- player, or not in the route.
local function AreAfterStepsDone(step)
    for _, afterID in ipairs(step.after or EMPTY) do
        afterID = foldedInto[afterID] or afterID
        local other = stepsByID[afterID]
        if other and inRoute[afterID] and not Route.IsClosed(other) then
            return false
        end
    end
    return true
end

-- done, skipped, ready (a quest in the log whose objectives are complete),
-- inProgress (a quest in the log), available or upcoming.
function Route.GetState(step)
    if Route.IsDone(step) then
        return "done"
    elseif Route.GetRecord(step).skipped then
        return "skipped"
    end
    if step.type == "quest" and step.quest and ns.Detect.IsQuestInLog(step.quest) then
        if ns.Detect.AreObjectivesComplete(step.quest) then
            return "ready"
        end
        return "inProgress"
    end
    if AreAfterStepsDone(step) and IsLevelReached(step) then
        return "available"
    end
    return "upcoming"
end

-- Whether a state means the step can be worked on now.
function Route.IsActiveState(state)
    return state == "available" or state == "inProgress" or state == "ready"
end

-- The step of a quest among the planned steps (levelling route or not), or
-- nil. The turn-in guard's alarms read it.
function Route.FindQuestStep(questID)
    for _, step in ipairs(planned) do
        if step.type == "quest" and step.quest == questID then
            return step
        end
    end
    return nil
end

-- The open steps of the route at the phase of a step: not done, not skipped.
function Route.CountLeftInPhase(step)
    local pack = ns.Packs.GetActive()
    local phase, left = Route.GetPhase(step, pack), 0
    for _, other in ipairs(route) do
        if Route.GetPhase(other, pack) == phase and not Route.IsClosed(other) then
            left = left + 1
        end
    end
    return left, phase
end

--------------------------------------------------------------------------------
-- Skip, restore, Done
--------------------------------------------------------------------------------

-- The open steps of the route that have this step in their after lists,
-- directly or through other steps.
function Route.GetDependents(step)
    local dependents, seen, queue = {}, { [step.id] = true }, { step.id }
    while #queue > 0 do
        local id = table.remove(queue, 1)
        for _, other in ipairs(route) do
            if not seen[other.id] then
                for _, afterID in ipairs(other.after or EMPTY) do
                    if (foldedInto[afterID] or afterID) == id then
                        seen[other.id] = true
                        table.insert(queue, other.id)
                        if not Route.IsClosed(other) then
                            table.insert(dependents, other)
                        end
                        break
                    end
                end
            end
        end
    end
    return dependents
end

-- Skips a step and the open steps that depend on it, at once: no second
-- click. The change can be taken back (Core\Undo.lua), and when other steps
-- went along one chat line names them. Skipping never changes the guard.
function Route.Skip(step)
    local dependents = Route.GetDependents(step)
    local undo = ns.Undo.Begin()
    local before = ns.Ledger.Build()
    local record = Route.EditRecord(step)
    if not record then
        ns.Undo.Commit(undo)
        return false
    end
    record.skipped = true
    local skipped = { [step.id] = true }
    local names = {}
    for _, other in ipairs(dependents) do
        local otherRecord = Route.EditRecord(other)
        otherRecord.skipped = true
        otherRecord.skippedWith = step.id
        skipped[other.id] = true
        table.insert(names, (Route.GetStepText(other)))
    end
    Route.NotifyChange()
    local text = Route.GetStepText(step)
    if #dependents > 0 then
        print(L.SKIP_ALSO:format(text, table.concat(names, L.LIST_SEPARATOR)))
    end
    ns.Ledger.ReportSkip(before, skipped)
    ns.Undo.Commit(undo, "skip", #dependents > 0 and L.UNDO_KINDS.skipMany:format(ns.Undo.Short(text), #dependents)
        or L.UNDO_KINDS.skip:format(ns.Undo.Short(text)))
    return true
end

-- Undoes a skip, with every step that was skipped along with it, and undoes
-- a Done press.
function Route.Restore(step)
    local records = GetRecords()
    if not records then
        return
    end
    local undo = ns.Undo.Begin()
    local record = records[step.id]
    if record then
        record.skipped, record.skippedWith, record.manualDone = nil, nil, nil
    end
    for _, other in pairs(records) do
        if other.skippedWith == step.id then
            other.skipped, other.skippedWith = nil, nil
        end
    end
    Route.NotifyChange()
    ns.Undo.Commit(undo, "restore", L.UNDO_KINDS.restore:format(ns.Undo.Short((Route.GetStepText(step)))))
end

-- Applies a trial plan of the What if view in one pass. changes: stepID ->
-- "skip" (skips the step) or "keep" (restores a skipped step). Done steps are
-- left alone. One change notice, and one report of the XP the plan lost
-- (Ledger.ReportSkip, with the build from before). No confirmation: the
-- whole plan is one entry that can be taken back (Core\Undo.lua).
function Route.ApplyPlan(changes)
    local undo = ns.Undo.Begin()
    local before = ns.Ledger.Build()
    local skipped = {}
    local count = 0
    for stepID, change in pairs(changes) do
        local step = stepsByID[stepID]
        local record = step and not Route.IsDone(step) and Route.EditRecord(step)
        if record and change == "skip" then
            record.skipped = true
            skipped[stepID] = true
            count = count + 1
        elseif record and change == "keep" then
            record.skipped, record.skippedWith = nil, nil
            count = count + 1
        end
    end
    Route.NotifyChange()
    ns.Ledger.ReportSkip(before, skipped)
    ns.Undo.Commit(undo, "plan", L.UNDO_KINDS.plan:format(count))
end

-- Undoes every skip of the active pack. Returns how many steps came back.
function Route.RestoreAll()
    local undo = ns.Undo.Begin()
    local restored = 0
    for _, record in pairs(GetRecords() or EMPTY) do
        if record.skipped then
            record.skipped, record.skippedWith = nil, nil
            restored = restored + 1
        end
    end
    Route.NotifyChange()
    ns.Undo.Commit(undo, "restoreAll", L.UNDO_KINDS.restoreAll:format(restored))
    return restored
end

-- The player says the step is done.
function Route.MarkDone(step)
    local undo = ns.Undo.Begin()
    local record = Route.EditRecord(step)
    if record then
        record.manualDone = true
        Route.NotifyChange()
    end
    ns.Undo.Commit(undo, "done", L.UNDO_KINDS.done:format(ns.Undo.Short((Route.GetStepText(step)))))
end

-- The current step, the other steps also available, and the next upcoming
-- steps (at most three). The current step is the first available one in
-- route order. While levelling freely there is none (nothing to follow, no
-- marks), unless the levelling route is on; from the strict level the
-- levelling route's steps are left behind.
function Route.GetCurrent()
    local current, also, upcoming = nil, {}, {}
    if Route.GetFreeGoal() then
        return current, also, upcoming
    end
    local phase = Route.GetPlayPhase()
    for _, step in ipairs(route) do
        local state = (phase == "strict" and levelling[step]) and "left" or Route.GetState(step)
        if Route.IsActiveState(state) then
            if current then
                table.insert(also, step)
            else
                current = step
            end
        elseif state == "upcoming" and #upcoming < UPCOMING_COUNT then
            table.insert(upcoming, step)
        end
    end
    return current, also, upcoming
end

-- The level milestones of the active pack's route, in level order: one per
-- distinct phase of the route's steps (phase 0, "any level", first when it
-- has steps), plus the pack's target level when no step has it. Steps with
-- atTarget belong to the target milestone. The free levels below the strict
-- level are one stretch, from level 1 to the one before the strict level,
-- with the levelling route's steps when that switch is on. Each milestone:
--   level, steps (route order), done, skipped, open (counts), isTarget,
--   isFree and lastLevel (the stretch),
--   state: done (no step open), current (it holds the current step, or the
--          character's level is at or past it with open steps), locked
function Route.GetMilestones()
    local pack = ns.Packs.GetActive()
    if not pack then
        return {}
    end
    local byLevel, levels = {}, {}
    local function Milestone(level)
        if not byLevel[level] then
            byLevel[level] = { level = level, steps = {}, done = 0, skipped = 0, open = 0 }
            table.insert(levels, level)
        end
        return byLevel[level]
    end
    local strictLevel = Route.GetStrictLevel(pack)
    local freeLast = strictLevel and strictLevel > 1 and strictLevel - 1 or nil
    if freeLast then
        local stretch = Milestone(1)
        stretch.isFree, stretch.lastLevel = true, freeLast
    end
    for _, step in ipairs(route) do
        local phase = Route.GetPhase(step, pack)
        if freeLast and phase >= 1 and phase <= freeLast then
            phase = 1 -- in the stretch
        end
        table.insert(Milestone(phase).steps, step)
    end
    if pack.targetLevel then
        Milestone(pack.targetLevel)
    end
    table.sort(levels)

    local level = UnitLevel("player")
    if ns.IsSecret(level) or type(level) ~= "number" then
        level = nil
    end
    local milestones = {}
    for _, at in ipairs(levels) do
        local milestone = byLevel[at]
        for _, step in ipairs(milestone.steps) do
            if Route.IsDone(step) then
                milestone.done = milestone.done + 1
            elseif Route.GetRecord(step).skipped then
                milestone.skipped = milestone.skipped + 1
            else
                milestone.open = milestone.open + 1
            end
        end
        milestone.isTarget = at == pack.targetLevel
        -- current: the character's level, and only that one. target: the
        -- target level, until it is reached. locked: above the character's
        -- level. open: below it (or any level), with steps still open. The
        -- free stretch is current while the character is in it and done once
        -- past it (its levelling steps are left behind there).
        if milestone.isFree then
            milestone.state = level == nil and "open"
                or (level <= milestone.lastLevel and "current" or "done")
        elseif level ~= nil and at > 0 and at == level then
            milestone.state = "current"
        elseif milestone.isTarget and (level == nil or level < at) then
            milestone.state = "target"
        elseif #milestone.steps > 0 and milestone.open == 0 then
            milestone.state = "done"
        elseif level ~= nil and at > level then
            milestone.state = "locked"
        else
            milestone.state = "open"
        end
        table.insert(milestones, milestone)
    end
    return milestones
end

--------------------------------------------------------------------------------
-- Words
--------------------------------------------------------------------------------

local QUEST_ACTIONS = {
    turnin = L.STEP_TURN_IN,
    accept = L.STEP_ACCEPT,
    complete = L.STEP_COMPLETE,
}

local ITEM_STEPS = {
    item = L.STEP_GET,
    dungeon = L.STEP_DUNGEON,
    craft = L.STEP_CRAFT,
    buy = L.STEP_BUY,
}

-- A profession's name for a skill line, or its ID in words.
function Route.GetSkillName(skillLine)
    local _, name = ns.Detect.GetSkill(skillLine)
    return name or L.SKILL_LINE_ID:format(skillLine)
end

-- A faction's name, or its ID in words.
function Route.GetFactionName(factionID)
    local _, name = ns.Detect.GetStanding(factionID)
    return name or L.FACTION_ID:format(factionID)
end

-- What to do, in words: the name from the client, else the pack's note, else
-- the ID. Returns the text and whether the client had the name.
function Route.GetStepText(step)
    if step.type == "quest" and step.quest then
        local title = ns.Packs.GetQuestTitle(step.quest)
        local action = QUEST_ACTIONS[step.action or "turnin"] or L.STEP_TURN_IN
        return action:format(title or step.note or L.QUEST_ID:format(step.quest)), title ~= nil
    elseif ITEM_STEPS[step.type] and step.item then
        local info = ns.Packs.GetItemInfo(step.item)
        return ITEM_STEPS[step.type]:format(info and info.name or step.note or L.ITEM_ID:format(step.item)),
            info ~= nil
    elseif step.type == "explore" and step.area then
        local name = ns.Packs.GetAreaName(step.area)
        return L.STEP_EXPLORE:format(name or step.note or L.AREA_ID:format(step.area)), name ~= nil
    elseif step.type == "level" and step.level then
        return L.STEP_LEVEL:format(step.level), true
    elseif step.type == "skill" and step.skillLine then
        return L.STEP_SKILL:format(Route.GetSkillName(step.skillLine), step.skill or 0), true
    elseif step.type == "reputation" and step.faction then
        return L.STEP_REPUTATION:format(Route.GetFactionName(step.faction), step.standing or 0), true
    elseif step.x9UpTo then
        return L.STEP_TRAIN_UP_TO:format(step.x9UpTo), true -- the first strict step
    elseif step.type == "train" and step.note == nil and type(step.spells) == "table" and #step.spells > 0 then
        -- A training step without a note is named by its abilities, ranks last.
        local names = {}
        for _, name in ipairs(step.spells) do
            table.insert(names, name)
        end
        for _, rank in ipairs(type(step.ranks) == "table" and step.ranks or EMPTY) do
            table.insert(names, rank)
        end
        return L.STEP_TRAIN:format(table.concat(names, L.STEP_TRAIN_SEPARATOR)), true
    end
    return step.note or L.STEP_TYPES[step.type] or step.id, true
end

-- A step's list of things to get, in words: the header ("Train 1/3") and one
-- line per thing with its mark ("[x] ...", "[ ] ..."). nil for a step that
-- lists nothing. Reads only what the last check found.
function Route.GetProgressText(step)
    local progress = ns.Detect.GetProgress(step)
    if not progress then
        return nil
    end
    local label = L.PROGRESS_LABELS[progress.kind]
    local header = progress.readable and L.PROGRESS_HEADER:format(label, progress.known, progress.total)
        or L.PROGRESS_HEADER_UNKNOWN:format(label, progress.total)
    local lines = {}
    for _, item in ipairs(progress.items) do
        table.insert(lines, L.PROGRESS_MARKS[item.state]:format(item.text))
    end
    return header, lines
end

-- The step as the tracker and the arrow show it: its text, or for a step that
-- lists things the header ("Train 1/3"); the list's lines (nil when it lists
-- nothing); and its note (nil when there is none or the text already has it).
function Route.GetStepDetail(step)
    local header, lines = Route.GetProgressText(step)
    if not header then
        return Route.GetStepText(step), nil, Route.GetStepNote(step)
    end
    local note = type(step.note) == "string" and step.note ~= "" and step.note or nil
    return header, lines, note
end

-- The step's note, when its text does not already show it: a note stands in
-- for a name only until the client has the name, and some step types show a
-- text of their own. nil when there is nothing more to show.
function Route.GetStepNote(step)
    local note = step.note
    if type(note) ~= "string" or note == "" then
        return nil
    end
    if Route.GetStepText(step):find(note, 1, true) then
        return nil
    end
    return note
end

-- The pack's note on being carried through the dungeon of a step (the
-- dungeon step's own, or the dungeon of its quest), such as the helper level
-- that keeps kill XP at zero. nil when the step has no dungeon or the
-- dungeon no note.
function Route.GetCarryNote(step)
    local pack = ns.Packs.GetActive()
    if not pack then
        return nil
    end
    local quest = step.quest and pack.quests and pack.quests[step.quest]
    local key = step.dungeon or (type(quest) == "table" and quest.dungeon) or nil
    local dungeon = key and pack.dungeons and pack.dungeons[key]
    local note = type(dungeon) == "table" and dungeon.carryNote or nil
    if type(note) ~= "string" or note == "" then
        return nil
    end
    return note
end

--------------------------------------------------------------------------------
-- When to rebuild
--------------------------------------------------------------------------------

-- Up to CHANGE_NAMES step names, then how many more.
local function NameSteps(steps)
    local names = {}
    for index = 1, math.min(#steps, CHANGE_NAMES) do
        table.insert(names, (Route.GetStepText(steps[index])))
    end
    local text = table.concat(names, L.ROUTE_NAME_SEPARATOR)
    if #steps > CHANGE_NAMES then
        text = L.ROUTE_MORE:format(text, #steps - CHANGE_NAMES)
    end
    return text
end

-- One line saying what a real change did to the route.
local function PrintChange(key, addedSteps, removedSteps)
    if key == "packID" then
        local pack = ns.Packs.GetActive()
        if pack then
            print(L.ROUTE_PLAN:format(pack.title or pack.id, #route))
        else
            print(L.ROUTE_PLAN_NONE)
        end
        return
    end
    local parts = {}
    if #addedSteps > 0 then
        table.insert(parts, L.ROUTE_ADDED:format(#addedSteps, NameSteps(addedSteps)))
    end
    if #removedSteps > 0 then
        table.insert(parts, L.ROUTE_REMOVED:format(#removedSteps, NameSteps(removedSteps)))
    end
    print(L.ROUTE_CHANGED:format(table.concat(parts, L.LIST_SEPARATOR)))
end

-- An answer that steps can read builds the route again. Only a real change,
-- after login and after setup, prints one line and tells the route-changed
-- handlers (the alert sound). Other answers only refresh the views.
ns.Profile.OnChange(function(key)
    if not ROUTE_KEYS[key] then
        Route.NotifyChange()
        return
    end
    local added, removed, addedSteps, removedSteps = Route.Recalculate()
    if added + removed == 0 or not inWorld or not ns.Profile.Get().done then
        return
    end
    PrintChange(key, addedSteps, removedSteps)
    for _, handler in ipairs(routeChangedHandlers) do
        handler(added, removed)
    end
end)

-- The play phase follows the level: when it changes, the views follow (the
-- tracker's goal gives way to the steps, the marks come). The level may lag
-- behind on PLAYER_LEVEL_UP, hence PLAYER_XP_UPDATE too.
local lastPlayPhase
local function CheckPlayPhase()
    if not inWorld then
        return
    end
    local phase = Route.GetPlayPhase()
    local changed = lastPlayPhase ~= nil and phase ~= lastPlayPhase
    lastPlayPhase = phase
    if changed then
        Route.NotifyChange()
    end
end
ns.On("PLAYER_LEVEL_UP", CheckPlayPhase)
ns.On("PLAYER_XP_UPDATE", CheckPlayPhase)

-- Profile.lua loads first, so the first pack is chosen before this runs. The
-- login build never prints.
ns.XPGuard.OnEnterWorld(function()
    Route.Recalculate()
    inWorld = true
    lastPlayPhase = Route.GetPlayPhase()
end)
