-- Fills the Route tab and owns its page. A view choice switches between the
-- Road (UI\RoadView.lua), the Steps (the route's steps grouped by phase, each
-- with its state, XP, tag and a Skip or Restore button, and the steps left
-- for the target level at the end), the Ledger rows, and What if
-- (UI\WhatIfView.lua). The chosen view is saved, What if excepted: the tab
-- never reopens in What if.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local ROW_HEIGHT = SIZES.routeRowHeight
local TOP_HEIGHT = SIZES.tabTopHeight

local VIEWS = { "road", "steps", "ledger", "whatif" }

local page, summary, viewChoice, list, roadView, whatIfView
local tried = false
local isOpen = false
local view = "road"

ns.RouteTab = {}

--------------------------------------------------------------------------------
-- Rows
--------------------------------------------------------------------------------

local function InitHeader(row, item)
    row:SetHeader(true)
    row:SetLeftColor(Style.COLORS.title)
    row:SetLeft(item.text)
    row:SetRight("")
    row:SetTag(nil)
    row:SetButton(nil)
end

local function InitStep(row, item)
    local step = item.step
    local state = ns.Route.GetState(step)
    row:SetLeft(L.ROUTE_ROW:format(item.isNext and L.STEP_NEXT or L.STEP_STATES[state], ns.Route.GetStepText(step)))
    row:SetHighlight(item.isNext == true)

    local expected = ns.Ledger.GetExpected(step)
    if expected then
        row:SetRight(expected.xpGained and L.ROUTE_XP:format(expected.xpGained) or L.UNKNOWN)
        row:SetTag(expected.status)
    else
        row:SetRight("")
        row:SetTag(nil)
    end

    local record = ns.Route.GetRecord(step)
    if state == "skipped" or (record.manualDone and not record.done) then
        row:SetButton(L.ROUTE_RESTORE, function()
            ns.Route.Restore(step)
        end)
    elseif state ~= "done" then
        row:SetButton(L.TRACKER_SKIP, function()
            ns.Route.Skip(step)
        end)
    else
        row:SetButton(nil)
    end
end

local function GetLedgerRight(data)
    if data.unknown or not data.xpGained or not data.levelAfter then
        return L.UNKNOWN
    end
    local text = L.LEDGER_GAIN:format(data.xpGained, data.percent or 100)
        .. L.LEDGER_AFTER:format(data.levelAfter, data.xpInBarAfter)
    if data.headroomAfter then
        text = text .. L.LEDGER_HEADROOM:format(data.headroomAfter)
    end
    if data.logXP and data.logXP ~= data.xpGained then
        text = text .. L.LEDGER_LOG:format(data.logXP)
    end
    return text
end

local function InitLedger(row, item)
    local data = item.row
    row:SetButton(nil)
    if data.filler then
        row:SetLeft(L.LEDGER_FILLER:format(data.levelAfter))
        row:SetRight(data.xpGained and L.ROUTE_XP:format(data.xpGained) or L.UNKNOWN)
        row:SetTag(nil)
        return
    end
    local left = L.LEDGER_ROW:format(data.charLevel and tostring(data.charLevel) or L.UNKNOWN,
        ns.Route.GetStepText(data.step))
    if data.questLevel then
        local levelText = data.levelProposed and L.LEDGER_QUEST_LEVEL_PROPOSED or L.LEDGER_QUEST_LEVEL
        left = left .. levelText:format(data.questLevel)
    end
    row:SetLeft(left)
    row:SetRight(GetLedgerRight(data))
    row:SetTag(data.status)
end

local INIT_BY_KIND = { header = InitHeader, step = InitStep, ledger = InitLedger }

-- Previews a row's step XP on the guard's bar. A step without XP, a header or
-- a filler row previews nothing.
local function ShowStepGhost(row)
    local item = row.x9Item
    local step = item and (item.step or (item.row and not item.row.filler and item.row.step))
    local xp, status
    if step then
        xp, status = ns.Ledger.GetXPNow(step)
    end
    if xp ~= nil or status ~= nil then
        ns.Ghost.Set("route", xp, status, row)
    else
        ns.Ghost.Clear("route")
    end
end

-- A step row's tooltip: the whole step text, its state, its list of things
-- to get ("Train 1/3" and one line per thing, with its mark) and its note. A
-- header or a filler row has none. Not in combat. AddLine's wrap is
-- UNVERIFIED NEW (see UI\Widgets.lua); without it the tooltip is wider.
local function ShowStepTooltip(row)
    local item = row.x9Item
    local step = item and (item.step or (item.row and not item.row.filler and item.row.step))
    if not step or InCombatLockdown() or not (GameTooltip and GameTooltip.SetOwner and GameTooltip.AddLine) then
        return
    end
    local body, quiet = Style.COLORS.body, Style.COLORS.quiet
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText((ns.Route.GetStepText(step)))
    GameTooltip:AddLine(L.ROUTE_TIP_STATE:format(L.STEP_STATES[ns.Route.GetState(step)]), body.r, body.g, body.b)
    local header, lines = ns.Route.GetProgressText(step)
    if header then
        GameTooltip:AddLine(header, body.r, body.g, body.b)
        for _, line in ipairs(lines) do
            GameTooltip:AddLine(line, body.r, body.g, body.b, true)
        end
    end
    local hint = not ns.Route.IsClosed(step) and ns.Detect.IsStepDone(step) == nil and ns.Detect.GetDoneHint(step)
    if hint then
        GameTooltip:AddLine(hint, quiet.r, quiet.g, quiet.b, true)
    end
    local note = ns.Route.GetStepNote(step)
    if note then
        GameTooltip:AddLine(L.STEP_NOTE:format(note), quiet.r, quiet.g, quiet.b, true)
    end
    local carryNote = ns.Route.GetCarryNote(step)
    if carryNote then
        GameTooltip:AddLine(L.STEP_CARRY:format(carryNote), quiet.r, quiet.g, quiet.b, true)
    end
    GameTooltip:Show()
end

-- UNVERIFIED UI12: OnEnter and OnLeave fire on a list row once EnableMouse(true)
-- is set. Rows are reused by the list, so the scripts are set once per row and
-- read the row's current item. Without them, only the tracker previews.
local function EnableRowHover(row)
    if row.x9Hover then
        return
    end
    row.x9Hover = true
    if not (row.EnableMouse and row.SetScript) then
        return
    end
    row:EnableMouse(true)
    row:SetScript("OnEnter", function(self)
        self.x9Hovered = true
        ShowStepGhost(self)
        ShowStepTooltip(self)
    end)
    row:SetScript("OnLeave", function(self)
        self.x9Hovered = false
        ns.Ghost.Clear("route")
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
end

local function InitRow(row, item)
    local changed = row.x9Item ~= item
    row.x9Item = item
    EnableRowHover(row)
    if row.x9Hovered and changed then
        ShowStepGhost(row) -- another step came under the mouse
    end
    row:SetIndent(0)
    row:SetIcon(nil)
    row:SetLeftColor(nil)
    row:SetHighlight(false)
    INIT_BY_KIND[item.kind](row, item)
end

-- The Road view lists a milestone's steps with these rows.
ns.RouteTab.InitRow = InitRow

--------------------------------------------------------------------------------
-- Views
--------------------------------------------------------------------------------

local function BuildStepItems(steps)
    local pack = ns.Packs.GetActive()
    local items, atTarget = {}, {}
    local phase
    -- The levelling route's steps (below the strict level) share one header.
    local strictLevel = ns.Route.GetStrictLevel(pack)
    for _, step in ipairs(steps) do
        if step.atTarget then
            table.insert(atTarget, step)
        else
            local stepPhase = ns.Route.GetPhase(step, pack)
            if strictLevel and stepPhase > 0 and stepPhase < strictLevel then
                stepPhase = 1
            end
            if stepPhase ~= phase then
                phase = stepPhase
                local text = phase > 0 and L.ROUTE_PHASE:format(phase) or L.ROUTE_PHASE_ANY
                if strictLevel and phase == 1 and strictLevel > 1 then
                    text = L.ROUTE_PHASE_FREE:format(1, strictLevel - 1)
                end
                table.insert(items, { kind = "header", text = text })
            end
            table.insert(items, { kind = "step", step = step })
        end
    end
    if #atTarget > 0 then
        table.insert(items, { kind = "header", text = L.ROUTE_AT_TARGET })
        for _, step in ipairs(atTarget) do
            table.insert(items, { kind = "step", step = step })
        end
    end
    return items
end

local function BuildLedgerItems(rows)
    local items = {}
    for _, row in ipairs(rows) do
        table.insert(items, { kind = "ledger", row = row })
    end
    if #items == 0 then
        table.insert(items, { kind = "header", text = L.LEDGER_EMPTY })
    end
    return items
end

local function GetStepSummary(steps)
    local done, skipped = 0, 0
    for _, step in ipairs(steps) do
        if ns.Route.IsDone(step) then
            done = done + 1
        elseif ns.Route.GetRecord(step).skipped then
            skipped = skipped + 1
        end
    end
    return L.ROUTE_SUMMARY:format(#steps, done, skipped)
end

local function GetLedgerSummary(rows)
    local result = ns.Ledger.Summarize(rows)
    if result.unknown or not result.level then
        return L.LEDGER_SUMMARY_UNKNOWN
    end
    return L.LEDGER_SUMMARY:format(result.level, result.xp)
end

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

-- Rows are shown and hidden here, so a refresh waits until the fight is over.
local function Refresh()
    if not (page and isOpen) or InCombatLockdown() then
        return
    end

    local pack = ns.Packs.GetActive()
    local steps = ns.Route.GetSteps()
    local empty = not pack or #steps == 0
    page.Placeholder:SetText(pack and L.ROUTE_EMPTY or L.ROUTE_NO_PACK)
    SetShown(page.Placeholder, empty)
    SetShown(summary, not empty)
    SetShown(viewChoice, not empty)
    SetShown(list, not empty and (view == "steps" or view == "ledger"))
    if roadView then
        SetShown(roadView, not empty and view == "road")
    end
    if whatIfView then
        SetShown(whatIfView, not empty and view == "whatif")
    end
    if empty then
        return
    end

    viewChoice:SetValue(view)
    if view == "ledger" then
        local rows = ns.Ledger.Build()
        summary:SetText(GetLedgerSummary(rows))
        list:SetData(BuildLedgerItems(rows))
    elseif view == "steps" then
        summary:SetText(GetStepSummary(steps))
        list:SetData(BuildStepItems(steps))
    elseif view == "road" and roadView then
        roadView:Refresh()
        summary:SetText(roadView:GetSummary())
    elseif view == "whatif" and whatIfView then
        whatIfView:Refresh()
        summary:SetText(L.WHATIF_SUMMARY)
    end
end

-- The saved view, or the road. Never What if.
local function GetSavedView()
    local saved = Widgets.GetSaved("mainWindow").routeView
    for _, id in ipairs(VIEWS) do
        if id == saved and id ~= "whatif" then
            return id
        end
    end
    return "road"
end

local function FillTab()
    if tried or InCombatLockdown() then
        return
    end
    tried = true
    if not Widgets.IsSupported() then
        return
    end

    page = ns.MainWindow.GetTabFrame("route")

    summary = page:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    summary:SetPoint("TOPLEFT", page, "TOPLEFT", SPACE.xs, -SPACE.xs)
    summary:SetJustifyH("LEFT")

    viewChoice = Widgets.CreateChoiceButton(page, function(value)
        view = value
        if value ~= "whatif" then
            Widgets.GetSaved("mainWindow").routeView = value
        end
        Refresh()
    end)
    viewChoice:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, 0)
    local options = {}
    for _, id in ipairs(VIEWS) do
        table.insert(options, { value = id, text = L.ROUTE_VIEWS[id] })
    end
    viewChoice:SetOptions(options)
    viewChoice:SetShowNext(true)
    viewChoice:Fit(SIZES.viewButtonMaxWidth)
    summary:SetPoint("RIGHT", viewChoice, "LEFT", -SPACE.xs, 0)

    list = Widgets.CreateList(page, ROW_HEIGHT, InitRow)
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
    list:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)

    -- The two views of their own files, built now that every file is loaded.
    for _, built in ipairs({ { "RoadView", "road" }, { "WhatIfView", "whatif" } }) do
        local frame = ns[built[1]] and ns[built[1]].Create(page, Refresh)
        if frame then
            frame:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
            frame:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
            frame:Hide()
            if built[2] == "road" then
                roadView = frame
            else
                whatIfView = frame
            end
        end
    end
    view = GetSavedView()

    page:SetScript("OnShow", function()
        isOpen = true
        view = GetSavedView() -- never reopens in What if
        Refresh()
    end)
    page:SetScript("OnHide", function()
        isOpen = false
        ns.Ghost.Clear("route")
    end)
end

ns.XPGuard.OnEnterWorld(FillTab)
ns.On("PLAYER_REGEN_ENABLED", function()
    FillTab()
    Refresh()
end)
ns.Route.OnChange(Refresh)
ns.XPGuard.OnChange(Refresh)
ns.Packs.OnNameLoaded(Refresh)
