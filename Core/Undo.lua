-- Undo: a short history of the player's own changes to the plan, and the way
-- back from the last one. A skip, a Done press, a restore, an applied What
-- if, and a change of the sets or the role in setup each leave one entry.
-- One chat line says so. The Undo button of the box's next step section
-- (UI\Tracker.lua) and /x9 undo take the last one back, /x9 undo list prints
-- the history.
--
-- Only the player's own marks are written back: a step's skipped,
-- skippedWith and manualDone, and the sets and role answers. What the game
-- showed as done stays done. The XP guard is not part of it: a hold or a
-- block of the turn-in warning never leaves an entry and is never undone,
-- and nothing here reads or changes the guard.
--
-- Saved per character in ns.charDB.undo, oldest first, at most MAX_HISTORY
-- entries:
--   kind   what was done (a key of L.UNDO_KINDS)
--   text   the change in words, as it was said when it happened
--   at     when (time()), nil when the client has no clock
--   pack   the pack it belongs to
--   steps  step id -> the marks the step had before
--   sets   the sets answer before (a set of set IDs), nil when unchanged
--   role   the role before (false for none), only with sets
-- Entries are undone newest first, so a step's marks always go back to what
-- they were before that change. A new pack empties the history.

local addonName, ns = ...
local L = ns.L

local Undo = {}
ns.Undo = Undo

local MAX_HISTORY = 10
local TEXT_BYTES = 60 -- of a step's words in an entry
local MARKS = { "skipped", "skippedWith", "manualDone" }
local EMPTY = {}

local handlers = {}
local applying = false -- true while an entry is written back: that is no new change
local depth = 0 -- open Begin calls: only the outermost leaves an entry
local openedAt = 0 -- ns.Now() of the outermost one

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    if type(ns.charDB.undo) ~= "table" then
        ns.charDB.undo = {}
    end
    -- The place of the Undo panel that builds up to 7b0afe1 had.
    if type(ns.charDB.ui) == "table" then
        ns.charDB.ui.undo = nil
    end
end)

-- A step's words can be a paragraph. An entry keeps the start of them, cut
-- between characters, never inside one. bytes: another length (the session
-- card's steps).
function Undo.Short(text, bytes)
    text = tostring(text or "")
    bytes = type(bytes) == "number" and bytes or TEXT_BYTES
    if #text <= bytes then
        return text
    end
    local cut = bytes
    while cut > 0 and text:byte(cut + 1) >= 128 and text:byte(cut + 1) < 192 do
        cut = cut - 1
    end
    return text:sub(1, cut) .. L.UNDO_CUT
end

-- Calls handler(entry) after a change left an entry, and handler(nil) after
-- the history changed in any other way (an undo, a new pack).
function Undo.OnChange(handler)
    table.insert(handlers, handler)
end

-- One view that fails is reported and does not stop the others.
local function Notify(entry)
    for _, handler in ipairs(handlers) do
        local succeeded, message = pcall(handler, entry)
        if not succeeded then
            ns.ReportError(message)
        end
    end
end

-- The history, oldest first.
function Undo.GetHistory()
    return ns.charDB and ns.charDB.undo or EMPTY
end

-- The newest entry, or nil.
function Undo.GetLast()
    local history = Undo.GetHistory()
    return history[#history]
end

local function ActivePackID()
    local pack = ns.Packs.GetActive()
    return pack and pack.id
end

local function GetRecords(packID)
    local steps = ns.charDB and ns.charDB.steps
    return packID and steps and steps[packID] or nil
end

local function CopySet(set)
    local copy = {}
    for key, value in pairs(set or EMPTY) do
        copy[key] = value
    end
    return copy
end

local function SameSet(a, b)
    for key, value in pairs(a) do
        if b[key] ~= value then
            return false
        end
    end
    for key, value in pairs(b) do
        if a[key] ~= value then
            return false
        end
    end
    return true
end

-- Call before a change of the player's: returns what Commit compares with,
-- or nil or false when nothing is to be kept (an undo is being written back,
-- another change is already open, or there is no pack). Every Begin needs its
-- Commit. An error between the two loses the entry of that one change only: a
-- change is over within the moment it began, so one still open from an earlier
-- moment was cut off by an error and is dropped here.
function Undo.Begin()
    if applying or not ns.charDB then
        return false -- not counted: Commit leaves the open changes alone
    end
    local now = ns.Now()
    if depth > 0 and now ~= openedAt then
        depth = 0
    end
    if depth == 0 then
        openedAt = now
    end
    depth = depth + 1
    if depth > 1 then
        return nil
    end
    local packID = ActivePackID()
    if not packID then
        return nil
    end
    local marks = {}
    for stepID, record in pairs(GetRecords(packID) or EMPTY) do
        marks[stepID] = { skipped = record.skipped, skippedWith = record.skippedWith,
            manualDone = record.manualDone }
    end
    local profile = ns.Profile.Get()
    return { pack = packID, marks = marks, sets = CopySet(profile.sets), role = profile.role or false }
end

-- Call after the change, with what Begin returned (whatever it was), the kind
-- and the words for it. Leaves an entry when a mark, the sets or the role
-- really changed. Returns the entry or nil.
function Undo.Commit(before, kind, text)
    if before == false then
        return nil
    end
    depth = math.max(0, depth - 1)
    if not before or before.pack ~= ActivePackID() then
        return nil
    end
    local steps, changed = {}, false
    for stepID, record in pairs(GetRecords(before.pack) or EMPTY) do
        local old = before.marks[stepID] or EMPTY
        for _, mark in ipairs(MARKS) do
            if old[mark] ~= record[mark] then
                steps[stepID] = { skipped = old.skipped, skippedWith = old.skippedWith,
                    manualDone = old.manualDone }
                changed = true
                break
            end
        end
    end
    local entry = { kind = kind, text = text, at = time and time() or nil, pack = before.pack, steps = steps }
    local profile = ns.Profile.Get()
    if not SameSet(before.sets, profile.sets) or before.role ~= (profile.role or false) then
        entry.sets, entry.role = before.sets, before.role
        changed = true
    end
    if not changed then
        return nil
    end
    local history = ns.charDB.undo
    table.insert(history, entry)
    while #history > MAX_HISTORY do
        table.remove(history, 1)
    end
    print(L.UNDO_CHAT:format(entry.text))
    Notify(entry)
    return entry
end

-- What UndoLast would take back: the entry, or nil and the reason.
function Undo.GetNext()
    local entry = Undo.GetLast()
    if not entry then
        return nil, L.UNDO_NOTHING
    end
    if entry.pack ~= ActivePackID() then
        return nil, L.UNDO_OTHER_PLAN
    end
    return entry
end

-- Takes the newest change back. Returns true and its words, or false and
-- the reason.
function Undo.UndoLast()
    local entry, reason = Undo.GetNext()
    if not entry then
        return false, reason
    end
    table.remove(Undo.GetHistory())

    applying = true
    local records = GetRecords(entry.pack)
    for stepID, old in pairs(entry.steps or EMPTY) do
        if not records then
            ns.charDB.steps = ns.charDB.steps or {}
            ns.charDB.steps[entry.pack] = {}
            records = ns.charDB.steps[entry.pack]
        end
        records[stepID] = records[stepID] or {}
        for _, mark in ipairs(MARKS) do
            records[stepID][mark] = old[mark]
        end
    end
    local succeeded, message = true, nil
    if entry.sets then
        -- Tells the route, which builds itself again and tells the views.
        succeeded, message = pcall(ns.Profile.RestoreSets, entry.sets, entry.role or nil)
    else
        succeeded, message = pcall(ns.Route.NotifyChange)
    end
    applying = false
    if not succeeded then
        ns.ReportError(message)
    end
    Notify(nil)
    return true, entry.text
end

-- The same, and says in the chat what happened: /x9 undo and every button.
function Undo.Run()
    local undone, text = Undo.UndoLast()
    print((undone and L.UNDO_DONE or L.UNDO_FAILED):format(text))
end

-- A new pack: its steps and sets are others, so the history ends.
ns.Profile.OnChange(function(key)
    if key == "packID" and ns.charDB and #Undo.GetHistory() > 0 then
        ns.charDB.undo = {}
        Notify(nil)
    end
end)
