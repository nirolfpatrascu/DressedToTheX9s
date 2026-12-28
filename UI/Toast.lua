-- The toast: one small panel near the top of the screen that announces the
-- moments of Core\Celebrate.lua ("New piece", "Level N phase finished", "Set
-- complete"). It fades in, stays, fades out; one at a time from its own queue.
--
-- It waits: never in combat, never while the turn-in warning shows (and not
-- within a second after it), never while the quest window is open, so it
-- never covers or follows a warning. It uses neither the alarm sound nor the
-- alarm line. Clicking it closes it. Frames are shown, hidden and moved only
-- outside combat (through ns.Widgets.AfterCombat where needed).

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, TIMING = Style.SIZES, Style.SPACE, Style.TIMING

local Toast = {}
ns.Toast = Toast

local TOAST_SOUNDS = { "UI_EPICLOOT_TOAST", "UI_LEGENDARY_LOOT_TOAST", "IG_QUEST_LIST_COMPLETE" }
local ROUTE_SOUNDS = { "TELL_MESSAGE", "MAP_PING", "IG_QUEST_LIST_COMPLETE" }
local GLOW_ATLASES = { "loottoast-glow", "bags-glow-white", "GarrLanding-CircleGlow" }

local panel -- nil before the first try, false when it could not be built
local queue = {}
local showing = false
local stayTicker, retryTicker
local lastWarning = 0 -- when the turn-in warning was last seen shown

-- UNVERIFIED UI06: one of SOUNDKIT.UI_EPICLOOT_TOAST, UI_LEGENDARY_LOOT_TOAST
-- or IG_QUEST_LIST_COMPLETE is a sound kit ID that PlaySound plays. Never the
-- alarm's sound. Played only while the alarm sound setting is on.
local function PlayToastSound()
    if not (ns.XPGuard.GetSettings().sound and type(PlaySound) == "function" and type(SOUNDKIT) == "table") then
        return
    end
    for _, key in ipairs(TOAST_SOUNDS) do
        local id = SOUNDKIT[key]
        if type(id) == "number" and not ns.IsSecret(id) then
            pcall(PlaySound, id, "Master")
            return
        end
    end
end

-- UNVERIFIED UI06: one of SOUNDKIT.TELL_MESSAGE, MAP_PING or
-- IG_QUEST_LIST_COMPLETE is a sound kit ID that PlaySound plays: the alert
-- sound, one short sound when the route changes and with the warning at the
-- strict level (UI\PhaseWarning.lua). Never the alarm's sound. Played only
-- while the alarm sound setting is on; without a sound kit, no sound.
function Toast.PlayAlertSound()
    if not (ns.XPGuard.GetSettings().sound and type(PlaySound) == "function" and type(SOUNDKIT) == "table") then
        return
    end
    for _, key in ipairs(ROUTE_SOUNDS) do
        local id = SOUNDKIT[key]
        if type(id) == "number" and not ns.IsSecret(id) then
            pcall(PlaySound, id, "Master")
            return
        end
    end
end

-- The alert sound when a setup answer changes the route, only while the
-- celebrations setting is on too.
local function PlayRouteSound()
    if ns.Celebrate.IsOn() then
        Toast.PlayAlertSound()
    end
end

-- Whether the toast may show now: no fight, no turn-in warning (nor in the
-- second after it), no quest window.
local function CanShowNow()
    if InCombatLockdown() then
        return false
    end
    local warning = _G.DressedToTheX9sTurnInWarning
    if warning and warning:IsShown() then
        lastWarning = ns.Now()
        return false
    end
    if ns.Now() - lastWarning < TIMING.toastAfterWarning then
        return false
    end
    local questWindow = _G.QuestFrame
    if type(questWindow) == "table" and questWindow.IsShown and questWindow:IsShown() then
        return false
    end
    return true
end

local function StopTicker(ticker)
    if ticker then
        ticker:Cancel()
    end
    return nil
end

local function CreateToast()
    local frame = Widgets.CreatePanel("toast", nil, { title = L.TOAST_TITLE, lines = L.TOAST_HELP })
    frame:SetSize(SIZES.toastWidth, SIZES.toastHeight)
    frame:SetDefaultPoint("TOP", UIParent, "TOP", 0, SIZES.toastDefaultY)
    if frame.SetFrameStrata then
        frame:SetFrameStrata("MEDIUM") -- under the turn-in warning's DIALOG strata
    end

    frame.Icon = Widgets.CreateItemButton(frame, SIZES.toastIcon)
    frame.Icon:SetPoint("LEFT", frame, "LEFT", Widgets.PANEL_PADDING, 0)
    frame.Icon:EnableMouse(false)
    frame.Ring = Widgets.CreateRing(frame)
    frame.Ring:SetPoint("CENTER", frame.Icon, "CENTER", 0, 0)

    -- The panel's title line is the toast's title, beside the icon.
    frame.Title:ClearAllPoints()
    frame.Title:SetPoint("TOPLEFT", frame.Icon, "TOPRIGHT", SPACE.m, 0)
    frame.SettingsButton:ClearAllPoints()
    frame.SettingsButton:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -Widgets.PANEL_PADDING,
        -(SIZES.toastHeight - SIZES.toastIcon) / 2)
    frame.Title:SetPoint("RIGHT", frame.SettingsButton, "LEFT", 0, 0)
    frame.Detail = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    frame.Detail:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -SPACE.xxs)
    frame.Detail:SetPoint("RIGHT", frame, "RIGHT", -Widgets.PANEL_PADDING, 0)
    frame.Detail:SetJustifyH("LEFT")
    frame.Detail:SetWordWrap(false)

    frame.Glow = frame:CreateTexture(nil, "BACKGROUND", nil, 1)
    frame.Glow:SetPoint("TOPLEFT", frame, "TOPLEFT", -SPACE.m, SPACE.m)
    frame.Glow:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", SPACE.m, -SPACE.m)
    local glowAtlas = Widgets.FindAtlas(GLOW_ATLASES)
    if glowAtlas and frame.Glow.SetAtlas then
        frame.Glow:SetAtlas(glowAtlas)
    else
        frame.Glow:Hide()
    end
    return frame
end

local ShowNext

-- Ends the shown toast: fades it out, hides it outside combat, shows the next.
local function Finish()
    stayTicker = StopTicker(stayTicker)
    if not (panel and showing) then
        return
    end
    Widgets.Fade(panel, 1, 0, TIMING.fadeOut, function()
        Widgets.AfterCombat("toast", function()
            panel:Hide()
            showing = false
            ShowNext()
        end)
    end)
end

-- Tries again every second while the queue waits for a fight or a warning to
-- end. The handle is kept and cancelled as soon as nothing waits.
local function ScheduleRetry()
    if retryTicker or not (C_Timer and C_Timer.NewTicker) then
        return
    end
    retryTicker = C_Timer.NewTicker(TIMING.toastRetry, function()
        if #queue == 0 or showing then
            retryTicker = StopTicker(retryTicker)
            return
        end
        if CanShowNow() then
            retryTicker = StopTicker(retryTicker)
            ShowNext()
        end
    end)
end

function ShowNext()
    if showing or #queue == 0 then
        return
    end
    if not CanShowNow() then
        ScheduleRetry()
        return
    end
    if panel == nil then
        panel = false -- one try: a failed build is not repeated
        panel = Widgets.IsSupported() and CreateToast() or false
        if panel then
            Widgets.AddScript(panel, "OnMouseUp", Finish)
        end
    end
    if not panel then
        queue = {}
        return
    end
    local toast = table.remove(queue, 1)
    if toast.item then
        local info = ns.Packs.GetItemInfo(toast.item)
        panel.Icon:SetItem(toast.item, info and ns.GearTab.GetQualityColor(info.quality))
        panel.Icon:SetState("owned")
        panel.Icon:Show()
        panel.Ring:Hide()
    elseif toast.ring then
        panel.Ring:SetProgress(toast.ring)
        panel.Ring:Show()
        panel.Icon:Hide()
    else
        panel.Icon:SetEmpty(L.ITEM_MARK_HAVE)
        panel.Icon:Show()
        panel.Ring:Hide()
    end
    panel.Title:SetText(toast.title)
    panel.Detail:SetText(toast.detail)
    showing = true
    panel:Show()
    Widgets.Fade(panel, 0, 1, TIMING.fadeIn)
    PlayToastSound()
    if C_Timer and C_Timer.NewTicker then
        stayTicker = C_Timer.NewTicker(TIMING.toastStay, Finish, 1)
    end
end

local function GetItemName(itemID)
    local info = ns.Packs.GetItemInfo(itemID)
    return info and info.name or L.ITEM_ID:format(itemID)
end

-- Turns a moment into a toast and queues it.
ns.Celebrate.OnMoment(function(kind, data)
    local toast
    if kind == "item" then
        local items = data.items
        if #items == 1 then
            toast = { item = items[1].id, title = L.TOAST_PIECE, detail = GetItemName(items[1].id) }
        else
            local names = {}
            for _, item in ipairs(items) do
                table.insert(names, GetItemName(item.id))
            end
            toast = { item = items[1].id, title = L.TOAST_PIECES:format(#items),
                detail = table.concat(names, L.LIST_SEPARATOR) }
        end
    elseif kind == "phase" then
        local milestone = data.milestone
        toast = { title = L.TOAST_PHASE:format(milestone.level),
            detail = L.TOAST_PHASE_DETAIL:format(milestone.done + milestone.skipped, #milestone.steps) }
    elseif kind == "set" then
        local flags = {}
        for _, entry in ipairs(data.progress.slots) do
            table.insert(flags, entry.collected)
        end
        toast = { title = L.TOAST_SET, detail = data.set.title, ring = flags }
    end
    if toast then
        table.insert(queue, toast)
        ShowNext()
    end
end)

ns.On("PLAYER_REGEN_ENABLED", ShowNext)
ns.Route.OnRouteChanged(PlayRouteSound)
