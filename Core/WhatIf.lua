-- What if: a trial plan of the route, in memory only. No frames. The player
-- switches steps on and off and sees how the final headroom changes; nothing
-- is written until Apply, which goes through Route.ApplyPlan. The trial is
-- never saved: closing the view, a /reload or a logout drops it, and so does
-- a change of the active pack.
--
-- The trial is a table stepID -> "skip" or "keep", holding only the steps
-- whose trial state differs from the saved one.

local addonName, ns = ...

local WhatIf = {}
ns.WhatIf = WhatIf

local EMPTY = {}

local trial = {}
local trialPackID

local function ActivePackID()
    local pack = ns.Packs.GetActive()
    return pack and pack.id
end

-- Whether the saved plan has the step on (not skipped).
local function SavedOn(step)
    return not ns.Route.GetRecord(step).skipped
end

-- Starts from the saved plan: an empty trial. Copies nothing, writes nothing.
function WhatIf.Start()
    trial = {}
    trialPackID = ActivePackID()
end

function WhatIf.Discard()
    trial = {}
end

-- Whether a step is on in the trial (a done step is always on).
function WhatIf.IsOn(step)
    if ns.Route.IsDone(step) then
        return true
    end
    local change = trial[step.id]
    if change == "skip" then
        return false
    elseif change == "keep" then
        return true
    end
    return SavedOn(step)
end

local function SetOn(step, on, changed)
    if ns.Route.IsDone(step) or WhatIf.IsOn(step) == on then
        return
    end
    if on == SavedOn(step) then
        trial[step.id] = nil
    else
        trial[step.id] = on and "keep" or "skip"
    end
    table.insert(changed, step)
end

-- The route steps that have this step in their after lists, directly or
-- through others, whatever their saved state (the trial decides).
local function GetAllDependents(step)
    local found, seen, queue = {}, { [step.id] = true }, { step.id }
    while #queue > 0 do
        local id = table.remove(queue, 1)
        for _, other in ipairs(ns.Route.GetSteps()) do
            if not seen[other.id] then
                for _, afterID in ipairs(other.after or EMPTY) do
                    if afterID == id then
                        seen[other.id] = true
                        table.insert(queue, other.id)
                        table.insert(found, other)
                        break
                    end
                end
            end
        end
    end
    return found
end

-- Switches a step. Off also switches off its dependents that are on; on also
-- switches on the steps it depends on (its after steps, and theirs) that are
-- off. A done step cannot be switched. Returns the steps that changed.
function WhatIf.Toggle(step)
    local changed = {}
    if ns.Route.IsDone(step) then
        return changed
    end
    if WhatIf.IsOn(step) then
        SetOn(step, false, changed)
        for _, other in ipairs(GetAllDependents(step)) do
            SetOn(other, false, changed)
        end
    else
        local queue = { step }
        while #queue > 0 do
            local current = table.remove(queue, 1)
            SetOn(current, true, changed)
            for _, afterID in ipairs(current.after or EMPTY) do
                local before = ns.Route.FindStep(afterID)
                if before and ns.Route.IsInRoute(afterID) and not WhatIf.IsOn(before) then
                    table.insert(queue, before)
                end
            end
        end
    end
    return changed
end

-- The steps whose trial state differs from the saved one: a list of
-- { step, change } in route order.
function WhatIf.GetChanges()
    local changes = {}
    for _, step in ipairs(ns.Route.GetSteps()) do
        if trial[step.id] then
            table.insert(changes, { step = step, change = trial[step.id] })
        end
    end
    return changes
end

-- The result of the trial: before and after (each from
-- Ledger.GetFinalHeadroom), and xpDelta, the XP the changes add (kept steps)
-- minus the XP they take out (skipped steps), when every changed step's XP is
-- known; nil otherwise.
function WhatIf.GetResult()
    local beforeRows = ns.Ledger.Build()
    local afterRows = ns.Ledger.Build(trial)
    local function XPByStep(rows)
        local map = {}
        for _, row in ipairs(rows) do
            if not row.filler then
                map[row.step.id] = row.xpGained or false
            end
        end
        return map
    end
    local beforeXP, afterXP = XPByStep(beforeRows), XPByStep(afterRows)
    local delta = 0
    for stepID, change in pairs(trial) do
        local xp
        if change == "keep" then
            xp = afterXP[stepID]
        else
            xp = beforeXP[stepID]
            xp = xp and -xp
        end
        if xp == false then
            delta = nil
            break
        elseif xp then
            delta = delta + xp
        end
    end
    return {
        before = ns.Ledger.GetFinalHeadroom(beforeRows),
        after = ns.Ledger.GetFinalHeadroom(afterRows),
        xpDelta = delta,
    }
end

-- Writes the trial through Route.ApplyPlan, then empties it.
function WhatIf.Apply()
    local changes = {}
    for stepID, change in pairs(trial) do
        changes[stepID] = change
    end
    trial = {}
    ns.Route.ApplyPlan(changes)
end

-- A new active pack drops the trial.
ns.Route.OnChange(function()
    if ActivePackID() ~= trialPackID then
        trial = {}
        trialPackID = ActivePackID()
    end
end)
