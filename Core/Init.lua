-- Namespace, version and the /x9 slash command.

local addonName, ns = ...
local L = ns.L

-- Until the packager replaces it, the version is the placeholder from the TOC.
ns.version = C_AddOns and C_AddOns.GetAddOnMetadata
    and C_AddOns.GetAddOnMetadata(addonName, "Version")
    or L.UNKNOWN

-- Whether a value is secret. Ask this first, because a secret value must not be
-- compared, calculated with or printed.
function ns.IsSecret(value)
    return issecretvalue ~= nil and issecretvalue(value)
end

-- Seconds on a running clock, to measure short waits.
function ns.Now()
    if GetTime then
        return GetTime()
    end
    return time and time() or 0
end

-- Turns any value into printable text.
function ns.ToText(value)
    if ns.IsSecret(value) then
        return L.SECRET
    end
    return tostring(value)
end

local function PrintInfo()
    print(L.INFO_ADDON:format(ns.version))

    if GetBuildInfo then
        local version, build, buildDate, interface = GetBuildInfo()
        print(L.INFO_CLIENT:format(
            ns.ToText(version), ns.ToText(build), ns.ToText(buildDate), ns.ToText(interface)))
    else
        print(L.INFO_CLIENT_MISSING)
    end

    print(L.INFO_PROJECT:format(ns.ToText(WOW_PROJECT_ID)))
end

-- Prints the reason when a setting was refused, or the line that confirms it.
local function Report(accepted, reason, confirmation)
    print(accepted and confirmation or reason)
end

local function ReportSwitch(isOn, onText, offText)
    print(isOn and onText or offText)
end

local function RunTarget(option)
    if option == "off" then
        ns.XPGuard.SetTarget(nil)
        print(L.TARGET_OFF)
        return
    end

    local level = tonumber(option:match("^%d+$"))
    if not level then
        return false
    end
    local accepted, reason = ns.XPGuard.SetTarget(level)
    Report(accepted, reason, L.TARGET_SET:format(level))
end

local function RunReserve(option)
    local kind, amount = option:match("^(%a+)%s+(%d+)$")
    amount = tonumber(amount)
    if kind == "hard" then
        local accepted, reason = ns.XPGuard.SetHardReserve(amount)
        Report(accepted, reason, L.RESERVE_HARD_SET:format(amount))
    elseif kind == "target" then
        local accepted, reason = ns.XPGuard.SetTargetReserve(amount)
        Report(accepted, reason, L.RESERVE_TARGET_SET:format(amount))
    else
        return false
    end
end

-- Emptying the log takes the same command twice within ten seconds.
local CLEAR_SECONDS = 10
local clearAskedAt

local function RunLog(option)
    if option ~= "clear" then
        return false
    end
    if clearAskedAt and ns.Now() - clearAskedAt <= CLEAR_SECONDS then
        clearAskedAt = nil
        ns.Log.Clear()
        print(L.LOG_CLEARED)
    else
        clearAskedAt = ns.Now()
        print(L.LOG_CLEAR_ASK:format(CLEAR_SECONDS))
    end
end

local function RunAlarm(option)
    if option ~= "clear" then
        return false
    end
    ns.Alarms.ClearAll()
    print(L.ALARMS_CLEARED)
end

local function RunHold(option)
    local seconds = tonumber(option:match("^%d+$"))
    if not seconds then
        return false
    end
    local accepted, reason = ns.XPGuard.SetHoldSeconds(seconds)
    Report(accepted, reason, L.HOLD_SET:format(seconds))
end

local function RunSound(option)
    if option ~= "on" and option ~= "off" then
        return false
    end
    ns.XPGuard.SetSound(option == "on")
    ReportSwitch(option == "on", L.SOUND_ON, L.SOUND_OFF)
end

local function RunPacks()
    local all = ns.Packs.GetAll()
    local active = ns.Packs.GetActive()
    local matching = {}
    for _, pack in ipairs(ns.Packs.GetMatching()) do
        matching[pack] = true
    end

    local class, race, faction = ns.Packs.GetCharacter()
    print(L.PACKS_CHARACTER:format(class or L.PACKS_UNKNOWN, race or L.PACKS_UNKNOWN, faction or L.PACKS_UNKNOWN))
    print(#all > 0 and L.PACKS_HEADER:format(#all) or L.PACKS_NONE)
    for _, pack in ipairs(all) do
        print(L.PACKS_LINE:format(pack.id, pack.title,
            matching[pack] and L.PACKS_MATCHING or "", active and pack.id == active.id and L.PACKS_ACTIVE or ""))
    end
    print(active and L.PACKS_ACTIVE_LINE:format(active.title) or L.PACKS_NO_ACTIVE)
    if ns.Packs.GetRefusedCount() > 0 then
        print(L.PACKS_REFUSED:format(ns.Packs.GetRefusedCount()))
    end
end

-- /x9 packcheck: asks the game for the name of every ID in the active pack,
-- waits once for the data to arrive, then prints the IDs still without a name.
-- A second run in the session answers at once. Reads only; not in combat.
local packcheckTicker -- the pending wait, kept so it is never started twice
local packcheckAsked = false -- the names were requested once this session

local function ReportPackcheck()
    packcheckTicker = nil
    local found, total, unchecked = ns.Packs.CheckNames(function(kind, id)
        print(L.PACKCHECK_MISSING:format(L.PACKCHECK_KINDS[kind], id))
    end)
    if not found then
        print(L.PACKCHECK_NO_PACK)
        return
    end
    print(L.PACKCHECK_SUMMARY:format(found, total))
    for kind in pairs(unchecked) do
        print(L.PACKCHECK_UNCHECKED:format(L.PACKCHECK_KINDS[kind]))
    end
    if found < total then
        print(L.PACKCHECK_HINT)
    end
end

local function RunPackcheck(option)
    if option ~= "" then
        return false
    end
    if InCombatLockdown() then
        print(L.PACKCHECK_IN_COMBAT)
        return
    elseif packcheckTicker then
        print(L.PACKCHECK_BUSY)
        return
    elseif not ns.Packs.GetActive() then
        print(L.PACKCHECK_NO_PACK)
        return
    end
    if packcheckAsked or not (C_Timer and C_Timer.NewTicker) then
        ReportPackcheck()
        return
    end
    packcheckAsked = true
    local _, total = ns.Packs.CheckNames(nil) -- requests every name
    local wait = ns.Style.TIMING.packcheckWait -- UI\Style.lua is loaded by the time a command runs
    print(L.PACKCHECK_WAITING:format(total, wait))
    packcheckTicker = C_Timer.NewTicker(wait, ReportPackcheck, 1)
end

-- /x9 theme <name>, /x9 animations on|off, /x9 compact. The Style and Widgets
-- functions are looked up when the command runs: UI\ loads after Core\.
local function RunTheme(option)
    if option == "" then
        print(L.THEME_USAGE)
        return
    end
    local accepted, reason = ns.Style.SetTheme(option)
    print(accepted and L.THEME_SET:format(ns.Style.THEME_NAMES[option]) or reason)
end

local function RunAnimations(option)
    if option ~= "on" and option ~= "off" then
        return false
    end
    ns.Style.SetAnimations(option == "on")
    ReportSwitch(option == "on", L.ANIMATIONS_ON, L.ANIMATIONS_OFF)
end

local function RunCompact(option)
    if option ~= "" then
        return false
    end
    local on = not ns.Widgets.IsCompact()
    ReportSwitch(on, L.COMPACT_ON, L.COMPACT_OFF)
    ns.Widgets.SetCompact(on)
end

local function RunCelebrations(option)
    if option ~= "on" and option ~= "off" then
        return false
    end
    ns.db.ui = ns.db.ui or {}
    ns.db.ui.celebrations = option == "on"
    ReportSwitch(option == "on", L.CELEBRATIONS_ON, L.CELEBRATIONS_OFF)
end

local function RunLast(option)
    if option == "" then
        ns.SessionCard.Show()
        return
    elseif option ~= "on" and option ~= "off" then
        return false
    end
    ns.Session.SetCardOn(option == "on")
    ReportSwitch(option == "on", L.SESSION_ON, L.SESSION_OFF)
end

local function RunQuartermaster(option)
    local forget = option:match("^forget%s+(%S+)$")
    if option == "" then
        ns.QuartermasterCard.Show()
    elseif option == "print" then
        ns.QuartermasterCard.Print()
    elseif option == "on" or option == "off" then
        ns.Quartermaster.SetCardOn(option == "on")
        ReportSwitch(option == "on", L.QM_ON, L.QM_OFF)
    elseif forget then
        local removed = ns.Quartermaster.Forget(forget)
        print(removed > 0 and L.QM_FORGOT:format(removed) or L.QM_FORGOT_NONE)
    else
        return false
    end
end

-- Says what a section's switch is now, and why it may not be on the screen.
local function ReportSection(key)
    print(L.BOX_SET:format(L.BOX_SECTIONS[key], ns.Box.IsOn(key) and L.MARK_ON or L.MARK_OFF))
    if InCombatLockdown() then
        print(L.UI_IN_COMBAT)
    elseif ns.Box.IsOn(key) and (ns.Widgets.IsCompact() or not ns.XPGuard.GetSettings().shown) then
        print(L.BOX_NOT_SHOWN)
    end
end

-- /x9 tracker switches the next step section of the box.
local function RunTracker(option)
    if option ~= "" then
        return false
    end
    ns.Box.Toggle("nextStep")
    ReportSection("nextStep")
end

-- /x9 marks: the state of the step marks. /x9 marks map|minimap|arrow on|off
-- switches one of them; arrow is the where to go section of the box, targets
-- the marker key.
local function RunMarks(option)
    local Marks = ns.Marks
    if option == "" then
        local function Word(kind)
            return Marks.IsOn(kind) and L.MARK_ON or L.MARK_OFF
        end
        print(L.MARK_STATUS:format(Word("map"), Word("minimap"),
            ns.Box.IsOn("whereToGo") and L.MARK_ON or L.MARK_OFF))
        return
    end
    local kind, value = option:match("^(%S+)%s+(%S+)$")
    if not (kind == "arrow" or kind == "targets" or kind and L.MARK_KINDS[kind]) or (value ~= "on" and value ~= "off") then
        return false
    end
    if kind == "targets" then
        ns.MarkKey.Set(value == "on") -- prints what it is now
        return
    elseif kind == "arrow" then
        ns.Box.Set("whereToGo", value == "on")
        ReportSection("whereToGo")
        return
    end
    Marks.Set(kind, value == "on")
    print(L.MARK_SET:format(L.MARK_KINDS[kind], value == "on" and L.MARK_ON or L.MARK_OFF))
    if InCombatLockdown() then
        print(L.UI_IN_COMBAT)
    end
end

-- /x9 undo takes the last change of the plan back; /x9 undo list prints the
-- short history, newest first.
local function RunUndo(option)
    if option == "list" then
        local history = ns.Undo.GetHistory()
        if #history == 0 then
            print(L.UNDO_LIST_EMPTY)
            return
        end
        print(L.UNDO_LIST_HEADER)
        for index = #history, 1, -1 do
            print(L.UNDO_LIST_LINE:format(#history - index + 1, history[index].text))
        end
        return
    elseif option ~= "" then
        return false
    end
    local undone, text = ns.Undo.UndoLast()
    print((undone and L.UNDO_DONE or L.UNDO_FAILED):format(text))
end

-- What each sub-command does. A function that returns false did not understand
-- its option.
local COMMANDS = {
    [""] = function()
        ns.MainWindow.Toggle()
    end,
    info = PrintInfo,
    ui = function()
        ns.Widgets.TogglePage()
    end,
    probe = function(option)
        if option ~= "" and option ~= "missing" then
            return false
        end
        ns.RunProbe(option == "missing")
    end,
    target = RunTarget,
    reserve = RunReserve,
    guard = function()
        ns.XPGuard.ToggleShown()
        ReportSwitch(ns.XPGuard.GetSettings().shown, L.GUARD_SHOWN, L.GUARD_HIDDEN)
        if InCombatLockdown() then
            print(L.UI_IN_COMBAT)
        end
    end,
    lock = function()
        ns.XPGuard.ToggleLocked()
        ReportSwitch(ns.XPGuard.GetSettings().locked, L.GUARD_LOCKED, L.GUARD_UNLOCKED)
    end,
    log = RunLog,
    alarm = RunAlarm,
    hold = RunHold,
    release = function(option)
        return ns.TurnInWarning.Release(option)
    end,
    sound = RunSound,
    export = function()
        ns.ExportWindow.Open()
    end,
    packs = RunPacks,
    packcheck = RunPackcheck,
    theme = RunTheme,
    animations = RunAnimations,
    compact = RunCompact,
    celebrations = RunCelebrations,
    last = RunLast,
    quartermaster = RunQuartermaster,
    qm = RunQuartermaster,
    find = function(option)
        ns.FindWindow.Open(option)
    end,
    card = function(option)
        if option ~= "" then
            return false
        end
        ns.TwinkCard.Open()
    end,
    tracker = RunTracker,
    marks = RunMarks,
    undo = RunUndo,
    bug = function(option)
        if option ~= "" then
            return false
        end
        ns.BugReport.Open()
    end,
}

local function HandleSlash(message)
    local command, option = (message or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    local run = COMMANDS[command]
    if not run or run(option) == false then
        print(L.USAGE)
    end
end

if SlashCmdList then
    SLASH_DRESSEDTOTHEX9S1 = "/x9"
    SlashCmdList.DRESSEDTOTHEX9S = HandleSlash
end
