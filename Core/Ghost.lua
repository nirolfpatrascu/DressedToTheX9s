-- The ghost: which XP preview the guard's bar shows right now, if any. No
-- frames. A preview comes from a source: "turnin" (an open reward window),
-- "tracker" (the hovered next step section) or "route" (a hovered step). The turn-in preview wins over every
-- hover.
--
-- A preview never outlives its cause: while one is set, a slow look checks that
-- the reward window is still open and that the mouse is still over what was
-- hovered, for the cases in which no event says so.
--
-- It listens to TurnIn.OnWindow and only reads: it never changes the
-- evaluation, the warning or the Complete button. Its listener and its own
-- handlers are protected, so nothing here can stop the turn-in warning.

local addonName, ns = ...

local Ghost = {}
ns.Ghost = Ghost

local TURNIN = "turnin"

local previews = {} -- source -> { source, xp (nil: unknown), status, owner }
local lastHover -- the source of the newest hover preview
local handlers = {}

local LOOK_SECONDS = 0.2
local looker -- the ticker, nil while no preview is set
local wasOpen = false -- the look has seen the reward window of the preview

local function Report(message)
    if ns.ReportError then
        ns.ReportError(message)
    end
end

local function Notify()
    for _, handler in ipairs(handlers) do
        local succeeded, message = pcall(handler)
        if not succeeded then
            Report(message)
        end
    end
end

-- Calls handler() after the showing preview changes.
function Ghost.OnChange(handler)
    table.insert(handlers, handler)
end

-- UNVERIFIED NEW: frame:IsMouseOver() is false once the mouse has left the
-- frame. Without it, OnLeave alone ends the preview.
local function IsHovered(owner)
    if type(owner) ~= "table" or type(owner.IsMouseOver) ~= "function" then
        return true
    end
    local called, over = pcall(owner.IsMouseOver, owner)
    return not called or ns.IsSecret(over) or over ~= false
end

-- TurnIn.IsRewardStillOpen() is also false when the client cannot tell, so
-- the window must have been seen open before its absence counts.
local function Look()
    if previews[TURNIN] then
        if ns.TurnIn.IsRewardStillOpen() then
            wasOpen = true
        elseif wasOpen then
            Ghost.Clear(TURNIN)
        end
    end
    for source, preview in pairs(previews) do
        if preview.owner and not IsHovered(preview.owner) then
            Ghost.Clear(source)
        end
    end
end

local function LookSafely()
    local succeeded, message = pcall(Look)
    if not succeeded then
        looker:Cancel()
        looker = nil
        Report(message)
    end
end

-- Looks only while there is a preview.
local function UpdateLooker()
    if next(previews) == nil then
        if looker then
            looker:Cancel()
            looker = nil
        end
    elseif not looker and C_Timer and C_Timer.NewTicker then
        looker = C_Timer.NewTicker(LOOK_SECONDS, LookSafely)
    end
end

-- Sets the preview of a source. xp nil (or secret) means "XP unknown". owner:
-- the hovered frame, nil for the reward window.
function Ghost.Set(source, xp, status, owner)
    if ns.IsSecret(xp) or type(xp) ~= "number" then
        xp = nil
    end
    previews[source] = { source = source, xp = xp, status = status, owner = owner }
    if source ~= TURNIN then
        lastHover = source
    end
    UpdateLooker()
    Notify()
end

function Ghost.Clear(source)
    if previews[source] == nil then
        return
    end
    previews[source] = nil
    if lastHover == source then
        lastHover = nil
    end
    UpdateLooker()
    Notify()
end

-- The preview to show: the turn-in's if a reward window is open, else the
-- newest hover, else nil.
function Ghost.Get()
    return previews[TURNIN] or (lastHover and previews[lastHover]) or nil
end

-- A reward window shows its XP as the preview; an offer window or a closed
-- window shows none. Read only, and protected. recheck: a window that was open
-- already is judged again; when its preview is gone, so is the window.
ns.TurnIn.OnWindow(function(kind, evaluation, recheck)
    local succeeded, message = pcall(function()
        if recheck and not previews[TURNIN] then
            return
        end
        wasOpen = (recheck and wasOpen) or ns.TurnIn.IsRewardStillOpen()
        if kind == "reward" and type(evaluation) == "table" then
            local xp = evaluation.xp
            Ghost.Set(TURNIN, xp, (xp == nil) and "unknown" or nil)
        else
            Ghost.Clear(TURNIN)
        end
    end)
    if not succeeded then
        Report(message)
    end
end)

-- The event can belong to the quest before: while the window is still on the
-- screen the look above ends the preview.
ns.On("QUEST_FINISHED", function()
    if ns.TurnIn.IsRewardStillOpen() then
        wasOpen = true
    else
        Ghost.Clear(TURNIN)
    end
end)
