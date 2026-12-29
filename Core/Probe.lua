-- /x9 probe: reports which parts of the API exist in this client.
-- A function is called only when its entry is marked "sample".

local addonName, ns = ...
local L = ns.L

-- Functions, tables, strings and frames, looked up by name from _G.
-- sample = true  print the value, or what the function returns
-- unit           argument for the sample call
local GLOBALS = {
    -- The foundation: used by every window or command, not probed until 28 December 2026
    { name = "CreateFrame" },
    { name = "UIParent" },
    { name = "SlashCmdList" },
    { name = "C_AddOns.GetAddOnMetadata" },
    { name = "GameTooltip.IsOwned" },
    { name = "Minimap.GetWidth" },
    { name = "Minimap.GetFrameLevel" },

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

    -- Packs (S5): UNVERIFIED ID01 (class, second value) and ID03 (faction, first value)
    { name = "UnitClass", sample = true, unit = "player" },
    { name = "UnitFactionGroup", sample = true, unit = "player" },

    -- Setup and route (S6): UNVERIFIED ID02 (race, second value)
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

    -- UNVERIFIED UI04, UI06, UI08, UI11: candidates, not confirmed in Forever
    { name = "GetInventorySlotInfo" },                    -- UI08 doll slots
    { name = "UnitName", sample = true, unit = "player" }, -- UI11 card name
    { name = "GameFontNormalLarge" },                     -- UI04 larger fonts
    { name = "GameFontHighlightLarge" },
    { name = "GameFontNormalHuge" },
    { name = "SOUNDKIT.UI_EPICLOOT_TOAST", sample = true }, -- UI06 toast sound
    { name = "SOUNDKIT.UI_LEGENDARY_LOOT_TOAST", sample = true },
    { name = "SOUNDKIT.IG_QUEST_LIST_COMPLETE", sample = true },
    { name = "SOUNDKIT.READY_CHECK", sample = true },     -- UI06 seal sound
    { name = "SOUNDKIT.ACHIEVEMENT_MENU_OPEN", sample = true },
    { name = "SOUNDKIT.TELL_MESSAGE", sample = true },    -- UI06 the alert sound (route changed, strict level)
    { name = "SOUNDKIT.MAP_PING", sample = true },
    { name = "GameTooltip.SetItemByID" },                 -- NEW (U4): the game's item tooltip
    { name = "C_Spell.GetSpellTexture" },                 -- NEW (U5): a buff's icon on the ready check

    -- Training and taming steps done by themselves (fixes for 1a171ae)
    { name = "GetNumSpellTabs", sample = true },
    { name = "GetSpellTabInfo" },
    { name = "GetSpellBookItemName" },
    { name = "C_SpellBook.GetNumSpellBookSkillLines" },
    { name = "C_SpellBook.GetSpellBookSkillLineInfo" },
    { name = "C_SpellBook.GetSpellBookItemName" },
    { name = "Enum.SpellBookSpellBank.Player", sample = true },
    { name = "UnitExists", sample = true, unit = "pet" },

    -- Step marks (map pins, minimap pin, arrow): UNVERIFIED NEW
    { name = "C_Map.GetMapInfo" },
    { name = "C_Map.GetMapChildrenInfo" },
    { name = "C_Map.GetMapRectOnMap" },
    { name = "C_Map.GetWorldPosFromMapPos" },
    { name = "C_Map.GetPlayerMapPosition" },
    { name = "Enum.UIMapType.Zone", sample = true },
    { name = "CreateVector2D" },
    { name = "C_QuestLog.GetQuestsOnMap" },
    { name = "C_QuestLog.GetNextWaypoint" },
    { name = "GetPlayerFacing" },
    { name = "C_Minimap.GetViewRadius" },
    { name = "GetMinimapShape" },
    { name = "C_CVar.GetCVar" },
    { name = "GetCVar" },
    { name = "Minimap" },
    { name = "WorldMapFrame" },
    { name = "WorldMapFrame.GetCanvas" },
    { name = "WorldMapFrame.GetMapID" },

    -- The marker key (UI\MarkKey.lua)
    { name = "UnitGUID" }, -- MEASURED, build 71619: the NPC ID is its sixth part
    { name = "GetRaidTargetIndex" },
    { name = "C_QuestLog.GetQuestObjectives" }, -- UNVERIFIED NEW

    -- Bug report (/x9 bug): UNVERIFIED NEW
    { name = "GetLocale", sample = true },
    { name = "GetRealmName" },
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
    "PLAYER_REGEN_DISABLED", -- UNVERIFIED UI09: candidate, not confirmed in Forever
    "SPELLS_CHANGED", -- UNVERIFIED NEW: training steps (fixes for 1a171ae)
    "LEARNED_SPELL_IN_TAB",
    "UNIT_PET", -- UNVERIFIED NEW: the taming step
    "TAXIMAP_OPENED", -- UNVERIFIED NEW: doneWhen flightMap
    "SKILL_LINES_CHANGED", -- UNVERIFIED NEW: doneWhen professions
    "ADDON_ACTION_BLOCKED", -- UNVERIFIED NEW: the bug report's errors
    "ADDON_ACTION_FORBIDDEN",
}

-- Methods a slider (UI03) and a check box (UI10) would need
local SLIDER_PARTS = { "SetMinMaxValues", "SetValueStep", "SetObeyStepOnDrag", "SetValue", "GetValue" }
local CHECK_PARTS = { "SetChecked", "GetChecked" }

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
    { type = "Button", name = "SecureActionButtonTemplate", parts = { "SetAttribute", "RegisterForClicks" } },

    -- UNVERIFIED UI03: candidates, not confirmed in Forever (sliders)
    { type = "Slider", name = "OptionsSliderTemplate", parts = SLIDER_PARTS },
    { type = "Slider", name = "UISliderTemplate", parts = SLIDER_PARTS },
    { type = "Slider", name = "HorizontalSliderTemplate", parts = SLIDER_PARTS },
    -- UNVERIFIED UI10: candidates, not confirmed in Forever (check boxes)
    { type = "CheckButton", name = "UICheckButtonTemplate", parts = CHECK_PARTS },
    { type = "CheckButton", name = "InterfaceOptionsCheckButtonTemplate", parts = CHECK_PARTS },
    { type = "CheckButton", name = "ChatConfigCheckButtonTemplate", parts = CHECK_PARTS },
}

-- UNVERIFIED UI05: candidates, not confirmed in Forever. Each is checked with
-- C_Texture.GetAtlasInfo(name) ~= nil.
local ATLASES = {
    "common-icon-checkmark", "UI-LFG-ReadyMark", "checkmark-minimal", -- check mark
    "loottoast-glow", "bags-glow-white", "GarrLanding-CircleGlow",    -- glow
    "UI-Achievement-Shield", "AchievementTitle", "honorsystem-icon-prestige-9", -- seal
    "Garr_Lock", "Forge-Lock", "AdventureMapIcon-Lock",                -- lock
    -- road pins (fixes for 1a171ae): now, open, target
    "Navigation-Tracked-Icon", "Waypoint-MapPin-Tracked", "Waypoint-MapPin-Untracked",
    "QuestNormal", "QuestDaily",
    "auctionhouse-icon-favorite", "PetJournal-FavoritesIcon", "VignetteEvent",
    -- step marks (item 2 of the remaining items): the arrow
    "Navigation-Tracked-Arrow", "MiniMap-QuestArrow",
    "GM-icon-settings", -- the settings button of every panel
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
-- motion, art, model: animation, texture and model methods of the U sprints,
--        each tested where it is used, with a fallback.
-- move, used: called without a test, like basic, but only reported here: they
--        are not part of the check that decides whether windows open. Without
--        a move method no panel can be built, the turn-in warning included
--        (the turn-in then stays locked: UI\TurnInWarning.lua).

-- An animation group on the test frame, or nil when the client has none.
local function CreateTestAnimationGroup(frame)
    if not (frame and frame.CreateAnimationGroup) then
        return nil
    end
    local created, group = pcall(frame.CreateAnimationGroup, frame)
    return created and group or nil
end

-- A timer that never gets to run, already cancelled when the client can.
local function CreateTestTimer()
    if not (C_Timer and C_Timer.NewTicker) then
        return nil
    end
    local created, timer = pcall(C_Timer.NewTicker, 3600, function() end, 1)
    if created and timer and timer.Cancel then
        timer:Cancel()
    end
    return created and timer or nil
end

local WIDGET_METHODS = {
    -- UNVERIFIED NEW: moving a panel. First, because every panel needs them.
    {
        name = "Frame",
        group = "move",
        methods = { "SetMovable", "SetClampedToScreen", "RegisterForDrag", "StartMoving", "StopMovingOrSizing",
            "GetPoint" },
        create = function(frame) return frame end,
    },
    -- UNVERIFIED NEW: the other methods used without a probe before
    {
        name = "Frame",
        group = "used",
        methods = { "CreateFontString", "CreateTexture", "SetPoint", "SetSize", "SetHeight", "Show", "Hide",
            "RegisterEvent", "SetScript", "SetScale", "SetFrameLevel", "GetFrameLevel", "IsVisible" },
        create = function(frame) return frame end,
    },
    {
        name = "Button",
        group = "used",
        methods = { "RegisterForClicks" },
        create = function() return CreateFrame("Button") end,
    },
    {
        name = "Timer",
        group = "used",
        methods = { "Cancel" },
        create = CreateTestTimer,
    },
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
        methods = { "SetFrameStrata", "IsMouseOver" }, -- IsMouseOver: NEW (previews on the guard display)
        create = function(frame) return frame end,
    },
    {
        name = "Button",
        group = "extra",
        methods = { "LockHighlight", "UnlockHighlight" }, -- NEW (the view buttons of the Route tab)
        create = function() return CreateFrame("Button") end,
    },
    {
        name = "FontString",
        group = "extra",
        methods = { "GetStringHeight", "GetStringWidth", "SetWidth", "SetJustifyV" }, -- SetJustifyV: NEW (tracker)
        create = function(frame) return frame:CreateFontString(nil, "OVERLAY", "GameFontNormal") end,
    },
    {
        name = "Button",
        group = "extra",
        -- SetMotionScriptsWhileDisabled: NEW (the tooltip of a greyed out Undo)
        methods = { "Enable", "Disable", "GetFontString", "SetMotionScriptsWhileDisabled" },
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

    -- UNVERIFIED UI01, UI02, UI07, UI13: candidates, not confirmed in Forever.
    -- Every creation goes through pcall and returns nil when it fails.
    {
        name = "Frame",
        group = "motion",
        methods = { "CreateAnimationGroup" },
        create = function(frame) return frame end,
    },
    {
        name = "AnimationGroup",
        group = "motion",
        methods = { "CreateAnimation", "SetLooping", "Play", "Stop", "IsPlaying", "SetScript" },
        create = function(frame) return CreateTestAnimationGroup(frame) end,
    },
    {
        name = "Alpha",
        group = "motion",
        methods = { "SetFromAlpha", "SetToAlpha", "SetDuration" },
        create = function(frame)
            local group = CreateTestAnimationGroup(frame)
            if not (group and group.CreateAnimation) then
                return nil
            end
            local created, animation = pcall(group.CreateAnimation, group, "Alpha")
            return created and animation or nil
        end,
    },
    {
        name = "Frame",
        group = "art",
        methods = { "SetAlpha", "SetAllPoints" },
        create = function(frame) return frame end,
    },
    {
        name = "Texture",
        group = "art",
        methods = { "SetAlpha", "SetVertexColor", "SetDesaturated", "SetBlendMode", "SetTexCoord", "SetAtlas" },
        create = function(frame) return frame:CreateTexture(nil, "ARTWORK") end,
    },
    {
        -- UNVERIFIED NEW (step marks): a group of its own, so the other art
        -- stays when it is missing. Without it the arrow is words only.
        name = "Texture",
        group = "rotate",
        methods = { "SetRotation" },
        create = function(frame) return frame:CreateTexture(nil, "ARTWORK") end,
    },
    {
        name = "PlayerModel",
        group = "model",
        methods = { "SetUnit", "SetPortraitZoom", "SetCamDistanceScale", "SetFacing" },
        create = function(frame)
            local created, model = pcall(CreateFrame, "PlayerModel", nil, frame)
            if created and model and model.Hide then
                model:Hide()
            end
            return created and model or nil
        end,
    },
}

-- UNVERIFIED NEW: the scripts the windows set. SetScript with a name the kind
-- of frame does not know raises an error, so each is set inside pcall on a
-- hidden test frame that is then left alone. It shows that the client knows
-- the script, not that it fires.
local SCRIPTS = {
    { type = "Frame", names = { "OnDragStart", "OnDragStop", "OnUpdate", "OnMouseDown", "OnMouseUp", "OnMouseWheel",
        "OnEnter", "OnLeave", "OnShow", "OnHide", "OnSizeChanged", "OnEvent" } },
    { type = "Button", names = { "OnClick" } },
    { type = "EditBox", names = { "OnTextChanged", "OnCursorChanged", "OnEditFocusGained", "OnEditFocusLost",
        "OnEnterPressed", "OnEscapePressed" } },
    { type = "Slider", names = { "OnValueChanged" } },
    { type = "AnimationGroup", names = { "OnFinished" } },
}

-- Calls report(name, exists) for each script of SCRIPTS.
local function CheckScripts(report)
    for _, entry in ipairs(SCRIPTS) do
        local created, object
        if CreateFrame then
            local isGroup = entry.type == "AnimationGroup"
            created, object = pcall(CreateFrame, isGroup and "Frame" or entry.type)
            if created and object and object.Hide then
                object:Hide() -- so a test edit box cannot take the keyboard
            end
            if created and isGroup then
                object = CreateTestAnimationGroup(object)
            end
        end
        for _, name in ipairs(entry.names) do
            local known = created and object and object.SetScript
                and pcall(object.SetScript, object, name, function() end) or false
            if known then
                pcall(object.SetScript, object, name, nil)
            end
            report(L.PROBE_PART:format(entry.type, name), known)
        end
    end
end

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

-- Whether the client knows an atlas name. GetAtlasInfo exists in build 71427;
-- pcall in case a name makes it raise an error.
local function CheckAtlas(name)
    if not (C_Texture and C_Texture.GetAtlasInfo) then
        return false
    end
    local called, info = pcall(C_Texture.GetAtlasInfo, name)
    return called and info ~= nil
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
    CheckScripts(Report)

    for _, atlas in ipairs(ATLASES) do
        Report(L.PROBE_ATLAS:format(atlas), CheckAtlas(atlas))
    end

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
