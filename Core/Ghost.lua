-- The ghost: which XP preview the guard's bar shows right now, if any. No
-- frames. A preview comes from a source: "turnin" (an open reward window),
-- "tracker" or "route" (a hovered step). The turn-in preview wins over every
-- hover.
--
-- It listens to TurnIn.OnWindow and only reads: it never changes the
-- evaluation, the warning or the Complete button. Its listener and its own
-- handlers are protected, so nothing here can stop the turn-in warning.

local addonName, ns = ...

local Ghost = {}
ns.Ghost = Ghost

local TURNIN = "turnin"

local previews = {} -- source -> { source, xp (nil: unknown), status }
local lastHover -- the source of the newest hover preview
local handlers = {}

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

-- Sets the preview of a source. xp nil (or secret) means "XP unknown".
function Ghost.Set(source, xp, status)
    if ns.IsSecret(xp) or type(xp) ~= "number" then
        xp = nil
    end
    previews[source] = { source = source, xp = xp, status = status }
    if source ~= TURNIN then
        lastHover = source
    end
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
    Notify()
end

-- The preview to show: the turn-in's if a reward window is open, else the
-- newest hover, else nil.
function Ghost.Get()
    return previews[TURNIN] or (lastHover and previews[lastHover]) or nil
end

-- A reward window shows its XP as the preview; an offer window or a closed
-- window shows none. Read only, and protected.
ns.TurnIn.OnWindow(function(kind, evaluation)
    local succeeded, message = pcall(function()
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

ns.On("QUEST_FINISHED", function()
    Ghost.Clear(TURNIN)
end)
