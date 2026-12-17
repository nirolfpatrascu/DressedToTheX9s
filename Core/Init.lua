-- Namespace, version and the /x9 slash command.

local addonName, ns = ...
local L = ns.L

-- Until the packager replaces it, the version is the placeholder from the TOC.
ns.version = C_AddOns and C_AddOns.GetAddOnMetadata
    and C_AddOns.GetAddOnMetadata(addonName, "Version")
    or L.UNKNOWN

-- Turns any value into printable text. The secret check comes first, because
-- a secret value must not be compared, calculated with or printed.
function ns.ToText(value)
    if issecretvalue and issecretvalue(value) then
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
