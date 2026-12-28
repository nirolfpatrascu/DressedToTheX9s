-- Sessions: what the last play session did to the plan, for the "where you
-- left off" card (UI\SessionCard.lua). No frames here.
--
-- Saved per character in ns.charDB.session:
--   current   the session being played: pack, startAt, at (times),
--             startDone, done (steps of the plan that are done),
--             startLevel, level, enter (see below)
--   previous  the session before it, the same fields
-- A login starts a new session; a reload of the interface continues the
-- current one, so the card is not shown again.
--
-- UNVERIFIED NEW: PLAYER_ENTERING_WORLD's first two values, isInitialLogin and
-- isReloadingUi (true and false at a login, false and true at a reload).
-- When they are not booleans the saved time decides: a session not touched
-- for RELOAD_GAP seconds is over. What the event gave is kept as text in
-- current.enter, so one line reads it after a login and after a reload:
--   /dump DressedToTheX9sCharDB.session.current.enter
-- (expect "true false" after a login, "false true" after a reload).
--
-- Reads level and step states only. Nothing here touches the guard.

local addonName, ns = ...

local Session = {}
ns.Session = Session

local RELOAD_GAP = 300 -- seconds; only used when the event gives no booleans
-- Seconds after entering the world during which progress counts as the
-- session's start: step detection runs a moment after login, and what was
-- done before must not count as done now (as in Core\Celebrate.lua).
local LOGIN_GRACE = 5
local NEXT_COUNT = 3

local handlers = {}
local entered = false -- the first time in the world since the files loaded
local isLogin = false -- that first time was a login, not a reload
local graceUntil = 0

-- Calls handler() once after a login (not a reload), when the summary can be read.
function Session.OnLogin(handler)
    table.insert(handlers, handler)
end

local function Now()
    return time and time() or 0
end

local function Clock()
    return type(GetTime) == "function" and GetTime() or 0
end

local function GetSaved()
    if not ns.charDB then
        return nil
    end
    ns.charDB.session = ns.charDB.session or {}
    return ns.charDB.session
end

-- Done steps of the plan: the planned steps and the route's own (the one
-- training step the strict level builds is only in the route), each once.
local function CountDone()
    local done, seen = 0, {}
    for _, steps in ipairs({ ns.Route.GetPlannedSteps() or {}, ns.Route.GetSteps() or {} }) do
        for _, step in ipairs(steps) do
            if not seen[step.id] then
                seen[step.id] = true
                if ns.Route.IsDone(step) then
                    done = done + 1
                end
            end
        end
    end
    return done
end

local function GetLevel()
    local level = UnitLevel("player")
    if ns.IsSecret(level) or type(level) ~= "number" then
        return nil
    end
    return level
end

-- Writes what is true now into the current session. Within the grace after
-- entering the world it is also the session's start.
local function Note()
    local saved = GetSaved()
    local current = saved and saved.current
    local pack = ns.Packs.GetActive()
    if not current or not entered then
        return
    end
    local packID = pack and pack.id or false
    local restart = current.pack ~= packID or Clock() < graceUntil
    current.pack = packID
    current.at = Now()
    current.done = CountDone()
    current.level = GetLevel() or current.level
    if restart then
        -- another plan counts from here: its steps are not the old plan's
        current.startDone, current.startLevel = current.done, current.level
    end
end

-- Whether the character plays the active plan although "Finish setup" was never
-- pressed (the addon picks a plan at the first login, so its steps count from
-- then on): a session before this one was on this plan, and a step is done.
function Session.IsPlanInUse()
    local pack = ns.Packs.GetActive()
    local saved = GetSaved()
    local previous = saved and saved.previous
    return pack ~= nil and previous ~= nil and previous.pack == pack.id and CountDone() > 0
end

-- What the card says:
--   previous  nil, or { at, done (steps done in that session), startLevel,
--             level, samePlan }
--   freeGoal  the level to reach freely, when the route has no steps yet
--   next      up to three steps: the current one, the others available, the
--             upcoming ones
--   hasPlan   a pack is active, and setup is finished or the plan is in use
--   setupOpen the plan is in use, but "Finish setup" was never pressed
function Session.GetSummary()
    local summary = { next = {} }
    local pack = ns.Packs.GetActive()
    local profile = ns.Profile.Get()
    local finished = profile ~= nil and profile.done == true
    summary.hasPlan = pack ~= nil and (finished or Session.IsPlanInUse())
    summary.setupOpen = summary.hasPlan and not finished
    local saved = GetSaved()
    local previous = saved and saved.previous
    if previous and previous.at then
        summary.previous = {
            at = previous.at,
            done = math.max(0, (previous.done or 0) - (previous.startDone or 0)),
            startLevel = previous.startLevel,
            level = previous.level,
            samePlan = pack ~= nil and previous.pack == pack.id,
        }
    end
    if not summary.hasPlan then
        return summary
    end
    summary.freeGoal = ns.Route.GetFreeGoal()
    local current, also, upcoming = ns.Route.GetCurrent()
    local function Add(step)
        if step and #summary.next < NEXT_COUNT then
            table.insert(summary.next, step)
        end
    end
    Add(current)
    for _, step in ipairs(also) do
        Add(step)
    end
    for _, step in ipairs(upcoming) do
        Add(step)
    end
    return summary
end

-- Whether the card shows at login.
function Session.IsCardOn()
    local ui = ns.db and ns.db.ui
    return ui == nil or ui.sessionCard ~= false
end

function Session.SetCardOn(on)
    ns.db.ui = ns.db.ui or {}
    ns.db.ui.sessionCard = on and true or false
end

ns.XPGuard.OnEnterWorld(function(_, isInitialLogin, isReloadingUi)
    local saved = GetSaved()
    if not saved or entered then
        return
    end
    entered = true
    local current = saved.current
    if type(isInitialLogin) == "boolean" and type(isReloadingUi) == "boolean" then
        isLogin = isInitialLogin or not isReloadingUi
    else
        isLogin = not current or Now() - (current.at or 0) > RELOAD_GAP
    end
    if isLogin or not current then
        if current then
            saved.previous = current
        end
        saved.current = { startAt = Now() }
        graceUntil = Clock() + LOGIN_GRACE
    end
    saved.current.enter = tostring(isInitialLogin) .. " " .. tostring(isReloadingUi)
    Note()
    if isLogin then
        for _, handler in ipairs(handlers) do
            local succeeded, message = pcall(handler)
            if not succeeded and ns.ReportError then
                ns.ReportError(message)
            end
        end
    end
end)

ns.Route.OnChange(Note)
