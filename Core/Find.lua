-- Find: one search over the active plan's steps, items and quests, and the
-- addon's settings. No frames here; UI\FindWindow.lua shows the results.
--
-- Reads only: pack data, step states and names the client has already
-- loaded (Core\Packs.lua asks for the missing ones, so a second search finds
-- them by name). A name not loaded yet is still found by its ID. Nothing
-- here changes the plan or touches the guard.

local addonName, ns = ...
local L = ns.L

local Find = {}
ns.Find = Find

local MAX_RESULTS = 40
local MIN_LETTERS = 2

-- The settings a search can name: label, extra words to match, where it is
-- ("setup": the Setup tab; "options": the addon's page under Options,
-- AddOns), and the command that does the same, when there is one.
local SETTINGS = {
    { text = "SETUP_PLAN", where = "setup" },
    { text = "SETUP_SPEC", where = "setup" },
    { text = "SETUP_CARRY", where = "setup" },
    { text = "SETUP_GOLD", where = "setup" },
    { text = "SETUP_MATERIALS", where = "setup" },
    { text = "SETUP_CRAFTERS", where = "setup" },
    { text = "SETUP_EXTRA_TALENTS", where = "setup" },
    { text = "SETUP_SETS", where = "setup" },
    { text = "SETUP_EVERY_VARIANT", where = "setup" },
    { text = "SETUP_LEVELLING_ROUTE", where = "setup" },
    { text = "SETUP_PINS_MAP", where = "setup", command = "/x9 marks map on|off" },
    { text = "SETUP_PINS_MINIMAP", where = "setup", command = "/x9 marks minimap on|off" },
    { text = "SETUP_MARK_TARGETS", where = "setup", command = "/x9 marks targets on|off" },
    { text = "SETUP_TARGET", where = "options", command = "/x9 target <level>" },
    { text = "SETUP_HARD_RESERVE", where = "options", command = "/x9 reserve hard <xp>" },
    { text = "SETUP_TARGET_RESERVE", where = "options", command = "/x9 reserve target <xp>" },
    { text = "SETTINGS_HOLD", where = "options", command = "/x9 hold <seconds>" },
    { text = "SETTINGS_SOUND", where = "options", command = "/x9 sound on|off" },
    { text = "SETTINGS_GUARD_SHOWN", where = "options", command = "/x9 guard" },
    { text = "SETTINGS_GUARD_LOCKED", where = "options", command = "/x9 lock" },
    { text = "SETTINGS_GUARD_SCALE", where = "options" },
    { text = "SETUP_NEXT_STEP", where = "setup", command = "/x9 tracker" },
    { text = "SETUP_WHERE_TO_GO", where = "setup", command = "/x9 marks arrow on|off" },
    { text = "SETTINGS_WINDOW_SCALE", where = "options" },
    { text = "SETTINGS_THEME", where = "options", command = "/x9 theme <classic|horde|midnight>" },
    { text = "SETTINGS_ANIMATIONS", where = "options", command = "/x9 animations on|off" },
    { text = "SETTINGS_COMPACT", where = "options", command = "/x9 compact" },
    { text = "SETTINGS_CELEBRATIONS", where = "options", command = "/x9 celebrations on|off" },
    { text = "SETTINGS_SESSION", where = "options", command = "/x9 last on|off" },
    { text = "SETTINGS_QM", where = "options", command = "/x9 quartermaster on|off" },
    { text = "SETTINGS_MARKS", where = "options", command = "/x9 marks" },
    { text = "SETTINGS_UNDO", where = "options", command = "/x9 undo" },
    { text = "SETTINGS_RESTORE_SKIPPED", where = "options" },
    { text = "SETTINGS_CLEAR_LOG", where = "options", command = "/x9 log clear" },
    { text = "FIND_SETTING_EXPORT", where = "command", command = "/x9 export" },
    { text = "FIND_SETTING_CARD", where = "command", command = "/x9 card" },
    { text = "FIND_SETTING_BUG", where = "command", command = "/x9 bug" },
    { text = "FIND_SETTING_PACKS", where = "command", command = "/x9 packs" },
}

-- The words of a query, lower case. nil when it is too short to search.
local function GetWords(query)
    local words = {}
    for word in tostring(query or ""):lower():gmatch("%S+") do
        table.insert(words, word)
    end
    if #words == 0 or #table.concat(words) < MIN_LETTERS then
        return nil
    end
    return words
end

local function Matches(haystack, words)
    haystack = haystack:lower()
    for _, word in ipairs(words) do
        if not haystack:find(word, 1, true) then
            return false
        end
    end
    return true
end

local function StepState(step)
    local record = ns.Route.GetRecord(step)
    if record and record.skipped then
        return L.FIND_STATES.skipped
    elseif ns.Route.IsDone(step) then
        return L.FIND_STATES.done
    elseif not ns.Route.IsInRoute(step.id) then
        return L.FIND_STATES.notInRoute
    end
    return L.FIND_STATES.open
end

local function StepDetail(step)
    local level = ns.Route.GetMinLevel(step)
    local levelText = type(level) == "number" and level > 0 and L.FIND_LEVEL:format(level) or L.FIND_ANY_LEVEL
    return L.FIND_STEP_DETAIL:format(levelText, StepState(step))
end

-- Every result for a query, in the order steps, items, quests, settings, at
-- most MAX_RESULTS. Each: kind ("step", "item", "quest", "setting"), text,
-- detail, and tab (the main window's tab that shows it, or nil). Returns
-- the list and whether it was cut; nil when the query is too short.
function Find.Search(query)
    local words = GetWords(query)
    if not words then
        return nil
    end
    local results, cut = {}, false
    local function Add(result)
        if #results >= MAX_RESULTS then
            cut = true
            return
        end
        table.insert(results, result)
    end

    local pack = ns.Packs.GetActive()
    if pack then
        local seen = {}
        for _, steps in ipairs({ ns.Route.GetSteps() or {}, ns.Route.GetPlannedSteps() or {} }) do
            for _, step in ipairs(steps) do
                if not seen[step.id] then
                    seen[step.id] = true
                    local text = ns.Route.GetStepText(step)
                    local hay = text .. " " .. (step.note or "") .. " " .. tostring(step.id)
                        .. " " .. tostring(step.quest or "") .. " " .. tostring(step.item or "")
                    if Matches(hay, words) then
                        Add({ kind = "step", text = text, detail = StepDetail(step), tab = "route", step = step })
                    end
                end
            end
        end
        for _, item in ipairs(pack.items or {}) do
            local info = ns.Packs.GetItemInfo(item.id)
            local name = info and info.name or L.FIND_ITEM_UNNAMED:format(item.id)
            local slot = tostring(item.slot or L.GEAR_NO_SLOT)
            if Matches(name .. " " .. item.id .. " " .. slot, words) then
                Add({ kind = "item", text = name,
                    detail = L.FIND_ITEM_DETAIL:format(slot, ns.Gear.GetSourceText(item) or L.UNKNOWN),
                    tab = "gear", item = item })
            end
        end
        local questIDs = {}
        for questID in pairs(pack.quests or {}) do
            table.insert(questIDs, questID)
        end
        table.sort(questIDs)
        for _, questID in ipairs(questIDs) do
            local title = ns.Packs.GetQuestTitle(questID) or L.FIND_QUEST_UNNAMED:format(questID)
            if Matches(title .. " " .. questID, words) then
                local step = ns.Route.FindQuestStep(questID)
                Add({ kind = "quest", text = title,
                    detail = step and L.FIND_QUEST_DETAIL:format(questID, StepDetail(step))
                        or L.FIND_QUEST_NO_STEP:format(questID),
                    tab = "route", quest = questID })
            end
        end
    end

    for _, setting in ipairs(SETTINGS) do
        local label = L[setting.text]
        if type(label) == "string" and Matches(label .. " " .. (setting.command or ""), words) then
            local where = L.FIND_WHERE[setting.where]
            Add({ kind = "setting", text = label,
                detail = setting.command and setting.where ~= "command" and L.FIND_SETTING_DETAIL:format(where, setting.command)
                    or setting.command and setting.where == "command" and setting.command or where,
                tab = setting.where == "setup" and "setup" or nil })
        end
    end
    return results, cut
end

Find.MIN_LETTERS = MIN_LETTERS
