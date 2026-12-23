-- /x9 probe: reports which parts of the API exist in this client.
-- A function is called only when its entry is marked "sample".

local addonName, ns = ...
local L = ns.L

-- Functions, tables, strings and frames, looked up by name from _G.
-- sample = true  print the value, or what the function returns
-- unit           argument for the sample call
local GLOBALS = {
    { name = "GetBuildInfo", sample = true },
    { name = "issecretvalue" },

    -- Experience
    { name = "UnitLevel", sample = true, unit = "player" },
    { name = "UnitXP", sample = true, unit = "player" },
    { name = "UnitXPMax", sample = true, unit = "player" },
    { name = "GetXPExhaustion", sample = true },
    { name = "GetRewardXP" },
    { name = "GetQuestLogRewardXP" },

    -- Quests
    { name = "C_QuestLog.IsQuestFlaggedCompleted" },
    { name = "C_QuestLog.GetAllCompletedQuestIDs" },
    { name = "C_QuestLog.IsOnQuest" },
    { name = "C_QuestLog.IsComplete" },
    { name = "C_QuestLog.ReadyForTurnIn" },
    { name = "C_QuestLog.GetTitleForQuestID" },
    { name = "C_QuestLog.RequestLoadQuestByID" },

    -- Zones and discovery
    { name = "ERR_ZONE_EXPLORED_XP", sample = true },
    { name = "ERR_ZONE_EXPLORED", sample = true },
    { name = "GetZoneText", sample = true },
    { name = "GetSubZoneText", sample = true },
    { name = "C_Map.GetBestMapForUnit" },
    { name = "C_MapExplorationInfo.GetExploredAreaIDs" },
    { name = "C_Map.GetAreaInfo" },

    -- Group and instance
    { name = "GetNumGroupMembers" },
    { name = "IsInRaid" },
    { name = "IsInInstance" },
    { name = "GetInstanceInfo" },

    -- Items, bags and equipment
    { name = "C_Item.GetItemInfo" },
    { name = "C_Item.GetItemCount" },
    { name = "C_Item.IsEquippedItem" },
    { name = "C_Item.RequestLoadItemDataByID" },
    { name = "C_Item.GetItemQualityColor" },
    { name = "C_Container.GetContainerNumSlots" },
    { name = "C_Container.GetContainerItemID" },
    { name = "GetInventoryItemID" },

    -- Reputation, professions, auras, battlegrounds
    { name = "C_Reputation.GetFactionDataByID" },
    { name = "GetProfessions" },
    { name = "GetProfessionInfo" },
    { name = "C_TradeSkillUI.GetProfessionInfoBySkillLineID" },
    { name = "C_UnitAuras.GetAuraDataByIndex" },
    { name = "GetBattlefieldStatus" },

    -- Tooltip, settings, addons
    { name = "GameTooltip.SetOwner" },
    { name = "GameTooltip.SetText" },
    { name = "GameTooltip.AddLine" },
    { name = "TooltipDataProcessor.AddTooltipPostCall" },
    { name = "Settings.RegisterCanvasLayoutCategory" },
    { name = "Settings.RegisterAddOnCategory" },
    { name = "C_AddOns.IsAddOnLoaded" },

    -- The Complete button of the quest window (a frame)
    { name = "QuestFrameCompleteQuestButton" },

    -- Timer and combat
    { name = "C_Timer.NewTicker" },
    { name = "InCombatLockdown" },
    { name = "GetTime" },
    { name = "GetServerTime" },
    { name = "time" },
    { name = "date" },

    -- User interface
    { name = "GameFontNormal" },
    { name = "GameFontHighlight" },
    { name = "GameFontDisable" },
    { name = "GameFontNormalSmall" },
    { name = "NORMAL_FONT_COLOR" },
    { name = "C_Texture.GetAtlasInfo" },
    { name = "UISpecialFrames" },
    { name = "ScrollUtil" },
    { name = "CreateDataProvider" },
    { name = "PanelTemplates_SetNumTabs" },
    { name = "PanelTemplates_SetTab" },
    { name = "PanelTemplates_TabResize" },
    { name = "ButtonFrameTemplate_HideButtonBar" },
    { name = "ButtonFrameTemplate_HideAttic" },
    { name = "ButtonFrameTemplate_HidePortrait" },
    { name = "BACKDROP_TUTORIAL_16_16" },
    { name = "ScrollUtil.InitScrollBoxListWithScrollBar" },
    { name = "CreateScrollBoxListLinearView" },
    { name = "HIGHLIGHT_FONT_COLOR" },
    { name = "DISABLED_FONT_COLOR" },
    { name = "LIGHTGRAY_FONT_COLOR" },
    { name = "GREEN_FONT_COLOR" },
    { name = "ORANGE_FONT_COLOR" },
    { name = "RED_FONT_COLOR" },

    -- Turn-in guard and alarms (S3)
    { name = "GetQuestID" },
    { name = "QuestFrame" },
    { name = "PlaySound" },
    { name = "SOUNDKIT.RAID_WARNING", sample = true },

    -- Packs (S5)
    { name = "UnitClass", sample = true, unit = "player" },
    { name = "UnitFactionGroup", sample = true, unit = "player" },

    -- Setup and route (S6)
    { name = "UnitRace", sample = true, unit = "player" },

    -- Gear (S8)
    { name = "C_Spell.GetSpellName" },
    { name = "Enum.TooltipDataType.Item", sample = true },

    -- Prep (S9)
    { name = "GetMaxBattlefieldID", sample = true },

    -- Settings and addon compartment (S10)
    { name = "AddonCompartmentFrame" },

    -- Fixes after the first in-game test
    { name = "geterrorhandler" },
}

local EVENTS = {
    "PLAYER_XP_UPDATE",
    "PLAYER_LEVEL_UP",
    "CHAT_MSG_COMBAT_XP_GAIN",
    "QUEST_TURNED_IN",
    "QUEST_DETAIL",
    "QUEST_PROGRESS",
    "QUEST_COMPLETE",
    "QUEST_FINISHED",
    "QUEST_ACCEPTED",
    "QUEST_REMOVED",
    "QUEST_LOG_UPDATE",
    "UI_INFO_MESSAGE",
    "ZONE_CHANGED",
    "ZONE_CHANGED_NEW_AREA",
    "ZONE_CHANGED_INDOORS",
    "BAG_UPDATE_DELAYED",
    "BANKFRAME_OPENED",
    "PLAYER_EQUIPMENT_CHANGED",
    "UPDATE_BATTLEFIELD_STATUS",
    "ITEM_DATA_LOAD_RESULT",
    "PLAYER_REGEN_ENABLED",
    "PLAYER_ENTERING_WORLD",
    "UPDATE_EXHAUSTION",
    "GROUP_ROSTER_UPDATE",
    "BANKFRAME_CLOSED",
    "QUEST_DATA_LOAD_RESULT",
    "UNIT_AURA",
}

-- parts: child keys and methods the windows use on a frame of that template
local TEMPLATES = {
    { type = "Frame", name = "ButtonFrameTemplate",
        parts = { "SetTitle", "TitleContainer", "CloseButton", "Inset", "SetToplevel" } },
    { type = "Frame", name = "PortraitFrameTemplate",
        parts = { "SetTitle", "TitleContainer", "CloseButton" } },
    { type = "Button", name = "UIPanelButtonTemplate", parts = { "HookScript" } },
    { type = "Button", name = "PanelTabButtonTemplate" },
    { type = "Frame", name = "WowScrollBoxList", parts = { "SetDataProvider" } },
    { type = "Frame", name = "BackdropTemplate", parts = { "SetBackdrop" } },
    { type = "EventFrame", name = "MinimalScrollBar" },
}

-- Methods of the object that CreateScrollBoxListLinearView returns
local VIEW_PARTS = { "SetElementExtent", "SetElementInitializer" }

-- Widget methods, in groups.
-- basic: the windows call these without a test at each call. They have no
--        useful fallback, so ns.Widgets checks this group once and opens no
--        window when one is missing.
-- extra: tested where they are used. Without them a window still works.
-- edit:  the edit boxes and scroll frames without a template. Windows that
--        use them check this group before they open.
local WIDGET_METHODS = {
    {
        name = "Frame",
        group = "basic",
        methods = { "ClearAllPoints", "EnableMouse", "IsShown", "GetWidth", "GetHeight" },
        create = function(frame) return frame end,
    },
    {
        name = "FontString",
        group = "basic",
        methods = { "SetText", "SetTextColor", "SetJustifyH", "SetWordWrap" },
        create = function(frame) return frame:CreateFontString(nil, "OVERLAY", "GameFontNormal") end,
    },
    {
        name = "Texture",
        group = "basic",
        methods = { "SetColorTexture", "SetTexture", "SetWidth" },
        create = function(frame) return frame:CreateTexture(nil, "ARTWORK") end,
    },
    {
        name = "Button",
        group = "basic",
        methods = { "SetText" },
        create = function() return CreateFrame("Button") end,
    },
    {
        name = "Frame",
        group = "extra",
        methods = { "SetFrameStrata" },
        create = function(frame) return frame end,
    },
    {
        name = "FontString",
        group = "extra",
        methods = { "GetStringHeight", "GetStringWidth", "SetWidth" },
        create = function(frame) return frame:CreateFontString(nil, "OVERLAY", "GameFontNormal") end,
    },
    {
        name = "Button",
        group = "extra",
        methods = { "Enable", "Disable", "GetFontString" },
        create = function() return CreateFrame("Button") end,
    },
    {
        name = "EditBox",
        group = "edit",
        methods = { "SetAutoFocus", "SetMultiLine", "SetMaxLetters", "SetFontObject", "SetWidth",
            "SetFocus", "ClearFocus", "HighlightText", "SetText", "GetText", "SetNumeric",
            "SetJustifyH" },
        create = function(frame) return CreateFrame("EditBox", nil, frame) end,
    },
    {
        name = "ScrollFrame",
        group = "edit",
        methods = { "SetScrollChild", "EnableMouseWheel", "GetVerticalScroll",
            "GetVerticalScrollRange", "SetVerticalScroll" },
        create = function(frame) return CreateFrame("ScrollFrame", nil, frame) end,
    },
}

-- Walks a dotted name from _G. Returns nil when any part is missing.
local function Resolve(path)
    local value = _G
    for key in path:gmatch("[^%.]+") do
        if type(value) ~= "table" then
            return nil
        end
        value = value[key]
    end
    return value
end

-- Takes the results of pcall and joins everything the function returned.
local function JoinResults(succeeded, ...)
    if not succeeded then
        return L.PROBE_CALL_FAILED:format(ns.ToText((...)))
    end

    local parts = {}
    for i = 1, math.max(1, select("#", ...)) do
        parts[i] = ns.ToText((select(i, ...)))
    end
    return table.concat(parts, ", ")
end

local function GetSample(entry, value)
    if type(value) ~= "function" then
        return ns.ToText(value)
    end
    if entry.unit then
        return JoinResults(pcall(value, entry.unit))
    end
    return JoinResults(pcall(value))
end

-- Returns whether the name exists, and the sample text if the entry asks for one.
local function CheckGlobal(entry)
    local value = Resolve(entry.name)
    if type(value) == "nil" then
        return false
    end
    return true, entry.sample and GetSample(entry, value) or nil
end

-- Registering an event the client does not know raises an error, hence pcall.
local function CheckEvent(frame, event)
    if not (frame and frame.RegisterEvent and frame.UnregisterEvent) then
        return false
    end

    local exists = pcall(frame.RegisterEvent, frame, event)
    if exists then
        frame:UnregisterEvent(event)
    end
    return exists
end

-- Creating a frame from a template that does not exist raises an error, hence pcall.
-- Returns whether it exists, and the frame, hidden.
local function CheckTemplate(entry)
    if not CreateFrame then
        return false
    end

    local exists, created = pcall(CreateFrame, entry.type, nil, UIParent, entry.name)
    if not exists then
        return false
    end
    if created and created.Hide then
        created:Hide()
    end
    return true, created
end

-- Calls report(name, exists) for each child key or method.
local function CheckParts(report, name, object, parts)
    for _, part in ipairs(parts) do
        report(L.PROBE_PART:format(name, part), object and object[part] ~= nil)
    end
end

-- Calls report(name, exists) for every entry of WIDGET_METHODS in the group,
-- or in every group when group is nil.
function ns.CheckWidgetMethods(report, group)
    local frame = CreateFrame and CreateFrame("Frame")
    if frame and frame.Hide then
        frame:Hide() -- so a test edit box cannot take the keyboard
    end
    for _, entry in ipairs(WIDGET_METHODS) do
        if group == nil or entry.group == group then
            CheckParts(report, entry.name, frame and entry.create(frame), entry.methods)
        end
    end
end

-- Runs every check and stores the result. With onlyMissing, prints only the
-- missing entries and the summary.
function ns.RunProbe(onlyMissing)
    if InCombatLockdown and InCombatLockdown() then
        print(L.PROBE_IN_COMBAT)
        return
    end

    local lines = {}
    local existing, missing = 0, 0

    local function Report(name, exists, sample)
        local line
        if not exists then
            missing = missing + 1
            line = L.PROBE_LINE:format(name, L.PROBE_MISSING)
        else
            existing = existing + 1
            if sample then
                line = L.PROBE_LINE_SAMPLE:format(name, L.PROBE_EXISTS, sample)
            else
                line = L.PROBE_LINE:format(name, L.PROBE_EXISTS)
            end
        end

        table.insert(lines, line)
        if not (onlyMissing and exists) then
            print(line)
        end
    end

    for _, entry in ipairs(GLOBALS) do
        Report(entry.name, CheckGlobal(entry))
    end

    local eventFrame = CreateFrame and CreateFrame("Frame")
    for _, event in ipairs(EVENTS) do
        Report(event, CheckEvent(eventFrame, event))
    end

    for _, entry in ipairs(TEMPLATES) do
        local exists, created = CheckTemplate(entry)
        Report(L.PROBE_TEMPLATE:format(entry.name, entry.type), exists)
        CheckParts(Report, entry.name, created, entry.parts or {})
    end

    local view = CreateScrollBoxListLinearView and CreateScrollBoxListLinearView()
    CheckParts(Report, "CreateScrollBoxListLinearView", view, VIEW_PARTS)

    ns.CheckWidgetMethods(Report)

    local summary = L.PROBE_SUMMARY:format(existing + missing, existing, missing)
    print(summary)

    -- ns.db is the account table that Core\DB.lua set up in ADDON_LOADED.
    if ns.db then
        local build, buildDate
        if GetBuildInfo then
            build, buildDate = select(2, GetBuildInfo())
        end
        ns.db.probe = {
            build = ns.ToText(build),
            buildDate = ns.ToText(buildDate),
            checkedOn = date and date("%Y-%m-%d %H:%M") or L.UNKNOWN,
            summary = summary,
            lines = lines,
        }
    end
end
