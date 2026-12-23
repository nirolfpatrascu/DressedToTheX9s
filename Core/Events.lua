-- One event frame for the whole addon, with a small dispatcher.

local addonName, ns = ...
local L = ns.L

local handlers = {} -- event name -> list of handler functions
local frame = CreateFrame and CreateFrame("Frame")

-- Calls handler(event, ...) every time the event fires.
function ns.On(event, handler)
    if not frame then
        return
    end

    if not handlers[event] then
        frame:RegisterEvent(event)
        handlers[event] = {}
    end
    table.insert(handlers[event], handler)
end

-- UNVERIFIED NEW: geterrorhandler() returns the client's error handler, which
-- shows the message like any other Lua error (with /console scriptErrors 1).
-- Without it, the message goes to the chat.
local function ReportError(message)
    if type(geterrorhandler) == "function" then
        local handler = geterrorhandler()
        if type(handler) == "function" then
            handler(message)
            return
        end
    end
    print(L.HANDLER_ERROR:format(tostring(message)))
end
ns.ReportError = ReportError -- for other callers that protect their handlers

-- A handler that fails is reported and the others still run, so one broken
-- part cannot stop the rest of the addon from loading.
if frame then
    frame:SetScript("OnEvent", function(_, event, ...)
        for _, handler in ipairs(handlers[event]) do
            local succeeded, message = pcall(handler, event, ...)
            if not succeeded then
                ReportError(message)
            end
        end
    end)
end
