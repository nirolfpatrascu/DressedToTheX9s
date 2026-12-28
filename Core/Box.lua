-- Which sections the addon's one box shows under the XP guard's lines: the
-- next step (UI\Tracker.lua) and where to go (UI\Marks.lua). No frames here;
-- UI\GuardDisplay.lua owns the box, its toggles and its size.
--
-- Settings per character in ns.charDB.box: nextStep, whereToGo (both on by
-- default).
--
-- Up to build ad9a27f the two sections were panels of their own, with their
-- own place, scale and lock. A character from such a build gets each section
-- on when its panel was on, and the old settings are removed.

local addonName, ns = ...

local Box = {}
ns.Box = Box

Box.KEYS = { "nextStep", "whereToGo" } -- top to bottom

local handlers = {}

local function AsTable(value)
    return type(value) == "table" and value or {}
end

local function TakeOverOldPanels(charDB)
    if type(charDB.box) ~= "table" then
        local tracker, marking = AsTable(charDB.tracker), AsTable(charDB.marking)
        charDB.box = { nextStep = tracker.shown ~= false, whereToGo = marking.arrow ~= false }
        -- With the guard display hidden, the old panels still stood on the
        -- screen. They are in its box now, so the box has to show.
        local hadPanel = charDB.tracker ~= nil and charDB.box.nextStep
            or charDB.marking ~= nil and charDB.box.whereToGo
        if hadPanel and type(charDB.guard) == "table" and charDB.guard.shown == false then
            charDB.guard.shown = true
        end
    end
    charDB.tracker = nil
    if type(charDB.marking) == "table" then
        charDB.marking.arrow = nil
        if type(charDB.marking.restore) == "table" then
            charDB.marking.restore.arrow = nil
        end
    end
    if type(charDB.ui) == "table" then
        charDB.ui.tracker, charDB.ui.arrow = nil, nil
    end
end

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    TakeOverOldPanels(ns.charDB)
    for _, key in ipairs(Box.KEYS) do
        if ns.charDB.box[key] == nil then
            ns.charDB.box[key] = true
        end
    end
end)

function Box.IsOn(key)
    local settings = ns.charDB and ns.charDB.box
    return settings == nil or settings[key] ~= false
end

-- Calls handler() after a section was switched on or off.
function Box.OnChange(handler)
    table.insert(handlers, handler)
end

-- Saves the switch at once. The box itself follows now, or after the fight.
function Box.Set(key, on)
    ns.charDB.box[key] = on and true or false
    for _, handler in ipairs(handlers) do
        local succeeded, message = pcall(handler)
        if not succeeded then
            ns.ReportError(message)
        end
    end
end

function Box.Toggle(key)
    Box.Set(key, not Box.IsOn(key))
end
