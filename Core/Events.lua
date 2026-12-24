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

--------------------------------------------------------------------------------
-- The last errors of this addon, for the bug report (/x9 bug)
--------------------------------------------------------------------------------

local MAX_RECENT_ERRORS = 5
local MAX_ERROR_LENGTH = 300 -- characters kept of one error

local recentErrors = {} -- { text, time }, oldest first; the saved list once it exists

local function Trim()
    while #recentErrors > MAX_RECENT_ERRORS do
        table.remove(recentErrors, 1)
    end
end

-- Escapes a text for use as a plain pattern.
local function Plain(text)
    return (text:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"))
end

-- UNVERIFIED NEW: GetRealmName() returns the realm's name; UnitName("player")
-- the character's. An error that happens to contain either gets a
-- placeholder instead, so the report never carries them. Without the
-- functions the text is kept as it is (the addon's own errors do not
-- normally name the character).
local function Clean(message)
    local text = tostring(message):sub(1, MAX_ERROR_LENGTH)
    local hidden = {
        { value = type(UnitName) == "function" and UnitName("player"), word = L.BUG_HIDDEN_NAME },
        { value = type(GetRealmName) == "function" and GetRealmName(), word = L.BUG_HIDDEN_REALM },
    }
    for _, entry in ipairs(hidden) do
        local value = entry.value
        if type(value) == "string" and not ns.IsSecret(value) and value ~= "" then
            text = text:gsub(Plain(value), (entry.word:gsub("%%", "%%%%")))
        end
    end
    return text
end

-- Keeps one error of this addon.
local function RememberError(message)
    table.insert(recentErrors, { text = Clean(message), time = time and time() or nil })
    Trim()
end
ns.RememberError = RememberError

-- The last errors, oldest first: { text, time }.
function ns.GetRecentErrors()
    return recentErrors
end

-- From now on the errors are kept in saved (a saved list), after the ones it
-- already holds; those of this session so far move there too.
function ns.KeepErrorsIn(saved)
    if type(saved) ~= "table" or saved == recentErrors then
        return
    end
    for _, entry in ipairs(recentErrors) do
        table.insert(saved, entry)
    end
    recentErrors = saved
    Trim()
end

-- Empties the kept errors (the bug report's "Clear errors").
function ns.ClearRecentErrors()
    for index = #recentErrors, 1, -1 do
        recentErrors[index] = nil
    end
end

-- UNVERIFIED NEW: geterrorhandler() returns the client's error handler, which
-- shows the message like any other Lua error (with /console scriptErrors 1).
-- Without it, the message goes to the chat.
local function ReportError(message)
    RememberError(message)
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

-- UNVERIFIED NEW: ADDON_ACTION_BLOCKED and ADDON_ACTION_FORBIDDEN fire with
-- the addon's folder name and the blocked function when an addon calls a
-- protected function. Only this addon's are kept. Without the events nothing
-- is kept for them.
local function OnBlocked(event, blockedAddon, func)
    if blockedAddon == addonName then
        RememberError(L.BUG_BLOCKED:format(event, tostring(func)))
    end
end
pcall(ns.On, "ADDON_ACTION_BLOCKED", OnBlocked)
pcall(ns.On, "ADDON_ACTION_FORBIDDEN", OnBlocked)
