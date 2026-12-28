-- The ledger: the XP of the route, simulated step by step from the
-- character's real level and XP. It never guesses: when a value it needs is
-- missing, the rows from there on are marked unknown.

local addonName, ns = ...
local L = ns.L

local Ledger = {}
ns.Ledger = Ledger

local EMPTY = {}

--------------------------------------------------------------------------------
-- Rules
--------------------------------------------------------------------------------

-- Percent of a quest's XP by the character's level minus the quest's level:
-- 5 or less 100, then 80, 60, 40, 20, and 10 from 10 levels on (baseline).
local FALLOFF = { [6] = 80, [7] = 60, [8] = 40, [9] = 20 }

function Ledger.GetFalloffPercent(charLevel, questLevel)
    local difference = charLevel - questLevel
    if difference <= 5 then
        return 100
    end
    return FALLOFF[difference] or 10
end

-- UNVERIFIED A03: GetQuestLogRewardXP(questID) returns the XP the quest gives
-- at the character's current level while it is in the quest log, and 0 or
-- nil when it is not.
local function GetLogRewardXP(questID)
    if type(GetQuestLogRewardXP) ~= "function" or not questID then
        return nil
    end
    local called, xp = pcall(GetQuestLogRewardXP, questID)
    if called and not ns.IsSecret(xp) and type(xp) == "number" and xp > 0 then
        return xp
    end
    return nil
end

-- Whether a step carries XP. Then also its planned base XP (nil when
-- unknown), the status of that value, the quest level, whether it is a quest
-- turn-in (which the falloff applies to), and whether that quest level is
-- only a proposal.
local function GetStepXP(step, pack)
    if step.type == "quest" then
        if (step.action or "turnin") ~= "turnin" then
            return false
        end
        local quest = pack.quests and pack.quests[step.quest] or EMPTY
        local base = ns.Packs.PlannedXP(quest.xp)
        return true, base, quest.xp and quest.xp.status or "unknown", quest.level, true,
            quest.levelProposed == true
    elseif step.xp then
        local base = ns.Packs.PlannedXP(step.xp)
        return true, base, step.xp.status or "unknown", nil, false
    end
    return false
end

-- The percent a step's XP is planned at for a character level, or nil. A
-- proposed quest level never reduces it: were the real level higher, the
-- quest would give more than planned.
local function GetPercent(isQuest, charLevel, questLevel, proposed)
    if not isQuest then
        return 100
    end
    if charLevel and questLevel then
        if proposed then
            return 100
        end
        return Ledger.GetFalloffPercent(charLevel, questLevel)
    end
    return nil
end

-- The XP a step gives if it is done at the character's level right now, and
-- its status: the planned base XP times the falloff for the current level for
-- a quest turn-in, the step's own xp otherwise. nil and the status when the
-- base XP or the level is unknown or secret; nil when the step carries no XP.
-- This is not Ledger.GetExpected, which is the XP at the step's planned moment.
function Ledger.GetXPNow(step)
    local pack = ns.Packs.GetActive()
    if not (pack and step) then
        return nil
    end
    local bearing, base, status, questLevel, isQuest, proposed = GetStepXP(step, pack)
    if not bearing then
        return nil
    end
    local level = UnitLevel("player")
    if base == nil or ns.IsSecret(base) or ns.IsSecret(level) or type(level) ~= "number" then
        return nil, status
    end
    local percent = GetPercent(isQuest, level, questLevel, proposed)
    if not percent then
        return nil, status
    end
    return math.floor(base * percent / 100), status
end

--------------------------------------------------------------------------------
-- The simulation
--------------------------------------------------------------------------------

-- One row per XP-bearing step that is not done and not skipped, in route
-- order, with filler rows where the route waits for a level:
--   step, charLevel, questLevel, levelProposed, baseXP, percent, xpGained, levelAfter,
--   xpInBarAfter, headroomAfter (at the target level only), status,
--   logXP (from the quest log, when the quest is in it), pastTarget, unknown
-- A filler row has filler = true, charLevel, levelAfter, xpInBarAfter = 0,
-- and xpGained when every level it crosses is known.
--
-- whatIf (optional, What if mode): stepID -> "skip" or "keep". With it, a step
-- counts as closed when it is done, or "skip", or skipped in the saved records
-- without a "keep". Without it the build is exactly as it always was.

-- Whether a step is closed for this build.
local function IsClosedFor(step, whatIf)
    if not whatIf then
        return ns.Route.IsClosed(step)
    elseif ns.Route.IsDone(step) then
        return true
    end
    local change = whatIf[step.id]
    if change == "skip" then
        return true
    elseif change == "keep" then
        return false
    end
    return ns.Route.GetRecord(step).skipped == true
end

function Ledger.Build(whatIf)
    local rows = {}
    local pack = ns.Packs.GetActive()
    if not pack then
        return rows
    end

    local guard = ns.XPGuard.GetState()
    local target = guard.target
    local level, xp, xpMax = guard.level, guard.xp, guard.xpMax
    local known = guard.state ~= "hidden" and type(xpMax) == "number" and xpMax > 0

    -- Adds XP and levels up as often as the bar fills. Returns false when the
    -- size of a level is not known.
    local function Gain(amount)
        xp = xp + amount
        while xp >= xpMax do
            xp = xp - xpMax
            level = level + 1
            xpMax = ns.XPGuard.GetLevelXP(level)
            if not xpMax or xpMax <= 0 then
                return false
            end
        end
        return true
    end

    for _, step in ipairs(ns.Route.GetSteps()) do
        local bearing, base, status, questLevel, isQuest, proposed = false
        if not IsClosedFor(step, whatIf) then
            bearing, base, status, questLevel, isQuest, proposed = GetStepXP(step, pack)
        end
        if bearing then
            local minLevel = ns.Route.GetMinLevel(step)
            if known and level < minLevel then
                local needed = xpMax - xp
                for crossed = level + 1, minLevel - 1 do
                    local size = ns.XPGuard.GetLevelXP(crossed)
                    if not size then
                        needed = nil
                        break
                    end
                    needed = needed + size
                end
                table.insert(rows, {
                    filler = true, step = step, charLevel = level, levelAfter = minLevel,
                    xpInBarAfter = 0, xpGained = needed,
                })
                -- The start of a level is known even when the way there is not.
                level, xp = minLevel, 0
                xpMax = ns.XPGuard.GetLevelXP(level)
                known = xpMax ~= nil and xpMax > 0
            end

            local row = { step = step, questLevel = questLevel, levelProposed = proposed, baseXP = base,
                status = status, isQuest = isQuest }
            if isQuest then
                row.logXP = GetLogRewardXP(step.quest)
            end
            row.charLevel = known and level or nil
            row.percent = GetPercent(isQuest, row.charLevel, questLevel, proposed)
            if base and row.percent then
                row.xpGained = math.floor(base * row.percent / 100)
            end

            known = known and row.xpGained ~= nil and Gain(row.xpGained)
            if known then
                row.levelAfter, row.xpInBarAfter = level, xp
                if target and level == target then
                    row.headroomAfter = xpMax - 1 - xp
                end
                row.pastTarget = target ~= nil and level > target
            end
            row.unknown = not known
            table.insert(rows, row)
        end
    end
    return rows
end

-- Where the route ends: level and xp of the last known row (the character's
-- own without rows), unknown when a row is unknown, dingRow (the row that
-- reaches the target level) and past (a row goes beyond the target level).
function Ledger.Summarize(rows)
    local summary = { unknown = false, past = false }
    local target = ns.XPGuard.GetSettings().target
    local guard = ns.XPGuard.GetState()
    if guard.state ~= "hidden" then
        summary.level, summary.xp = guard.level, guard.xp
    end
    for _, row in ipairs(rows) do
        if not row.filler then
            if row.unknown then
                summary.unknown = true
            else
                summary.level, summary.xp = row.levelAfter, row.xpInBarAfter
                if target and not summary.dingRow and row.levelAfter >= target
                    and row.charLevel and row.charLevel < target then
                    summary.dingRow = row
                end
                summary.past = summary.past or row.pastTarget
            end
        end
    end
    return summary
end

-- Where a build ends, as one of four kinds (never a number for unknown):
--   known    the route ends at the target level: headroom and its guard state
--   below    the route ends under the target level: level
--   past     a row goes beyond the target level
--   unknown  a row is unknown, or the target level's size is. noValue counts
--            the steps whose own XP cannot be planned (no value, or a quest
--            without its level)
function Ledger.GetFinalHeadroom(rows)
    local summary = Ledger.Summarize(rows)
    local target = ns.XPGuard.GetSettings().target
    if summary.unknown or not summary.level then
        local noValue = 0
        for _, row in ipairs(rows) do
            if not row.filler and (row.baseXP == nil or (row.isQuest and row.questLevel == nil)) then
                noValue = noValue + 1
            end
        end
        return { kind = "unknown", noValue = noValue }
    elseif summary.past or (target and summary.level > target) then
        return { kind = "past" }
    elseif not target or summary.level < target then
        return { kind = "below", level = summary.level }
    end
    local size = ns.XPGuard.GetLevelXP(summary.level)
    if not size then
        return { kind = "unknown", noValue = 0 }
    end
    local headroom = size - 1 - summary.xp
    return { kind = "known", headroom = headroom, state = ns.XPGuard.GetHeadroomState(headroom) }
end

-- In the level before the target: the pending XP steps that would cross into
-- the target level from the bar as it is, sorted by overflow (smallest
-- first). Each: { step, xpGained, overflow, status }.
function Ledger.GetDingOptions()
    local options = {}
    local pack = ns.Packs.GetActive()
    local guard = ns.XPGuard.GetState()
    if not pack or guard.state == "hidden" or not guard.target or guard.level + 1 ~= guard.target then
        return options
    end

    -- The planned steps at the pack's phases: the two phases of the route (and
    -- the levelling route switch) change nothing for the turn-in guard.
    for _, step in ipairs(ns.Route.GetPlannedSteps()) do
        if not ns.Route.IsClosed(step) and not step.atTarget
            and ns.Route.GetMinLevel(step, true) <= guard.level then
            local bearing, base, status, questLevel, isQuest, proposed = GetStepXP(step, pack)
            local percent = GetPercent(isQuest, guard.level, questLevel, proposed)
            if bearing and base and percent then
                local gained = math.floor(base * percent / 100)
                if guard.xp + gained >= guard.xpMax then
                    table.insert(options, {
                        step = step, xpGained = gained, status = status,
                        overflow = guard.xp + gained - guard.xpMax,
                    })
                end
            end
        end
    end
    table.sort(options, function(a, b)
        return a.overflow < b.overflow
    end)
    return options
end

--------------------------------------------------------------------------------
-- Planned against real
--------------------------------------------------------------------------------

local expected = {} -- step id -> the row of its last build, kept after the step closes
local expectedPackID

local function KeepExpected(rows)
    local pack = ns.Packs.GetActive()
    if (pack and pack.id) ~= expectedPackID then
        expected = {}
        expectedPackID = pack and pack.id
    end
    for _, row in ipairs(rows) do
        if not row.filler then
            expected[row.step.id] = row
        end
    end
end

-- The step among steps a logged gain belongs to: the quest step of its
-- quest, or the explore step of its area.
local function FindStepIn(steps, entry)
    for _, step in ipairs(steps or EMPTY) do
        if entry.source == "quest" and step.type == "quest" and step.quest == entry.questID then
            return step
        end
        if entry.source == "discovery" and step.type == "explore" and step.area
            and ns.Packs.GetAreaName(step.area) == entry.area then
            return step
        end
    end
    return nil
end

-- The route's step first (the one the setup answers keep), then any step of
-- the pack: a quest can have two steps, one planned and one held.
local function FindStep(entry)
    local pack = ns.Packs.GetActive()
    return FindStepIn(ns.Route.GetSteps(), entry) or FindStepIn(ns.Route.GetPlannedSteps(), entry)
        or FindStepIn(pack and pack.steps, entry)
end

-- After a logged gain: compares the real XP with the row the ledger expected
-- for it, prints one line when they differ, and rebuilds.
function Ledger.Compare(entry)
    if entry and not entry.uncertain then
        local step = FindStep(entry)
        local row = step and expected[step.id]
        if row and row.xpGained and row.xpGained ~= entry.amount then
            print(L.LEDGER_DIFFERS:format(ns.Route.GetStepText(step), entry.amount, row.xpGained))
        end
    end
    KeepExpected(Ledger.Build())
end

-- The row of a step in the last build, kept after the step closes. nil when
-- the step carries no XP.
function Ledger.GetExpected(step)
    return expected[step.id]
end

-- After a skip: what the skipped steps took out of the plan. before is the
-- build from just before the skip, skipped a set of step IDs. Prints only
-- when one of them carried XP.
function Ledger.ReportSkip(before, skipped)
    local lost, carried = 0, false
    for _, row in ipairs(before) do
        if not row.filler and skipped[row.step.id] then
            carried = true
            lost = lost + (row.xpGained or 0)
        end
    end
    if not carried then
        return
    end

    local old, new = Ledger.Summarize(before), Ledger.Summarize(Ledger.Build())
    if new.unknown or not new.level then
        print(L.LEDGER_SKIP_XP_UNKNOWN:format(lost))
    else
        print(L.LEDGER_SKIP_XP:format(lost, new.level, new.xp))
    end
    local target = ns.XPGuard.GetSettings().target
    if target and old.level and old.level >= target and not new.unknown
        and new.level and new.level < target then
        print(L.LEDGER_NO_DING:format(target))
    end
end

ns.Log.OnEntry(Ledger.Compare)
ns.Route.OnChange(function()
    KeepExpected(Ledger.Build())
end)
