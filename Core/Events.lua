-- One event frame for the whole addon, with a small dispatcher.

local addonName, ns = ...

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

if frame then
    frame:SetScript("OnEvent", function(_, event, ...)
        for _, handler in ipairs(handlers[event]) do
            handler(event, ...)
        end
    end)
end
