-- Fills the Route tab: the route's steps grouped by phase, each with its
-- state, XP, tag and a Skip or Restore button, and the steps left for the
-- target level at the end. A button switches to the ledger rows.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local ROW_HEIGHT = SIZES.routeRowHeight
local TOP_HEIGHT = SIZES.routeTopHeight

local page, summary, toggle, list
local tried = false
local isOpen = false
local showLedger = false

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
    row:SetLeft(L.ROUTE_ROW:format(L.STEP_STATES[state], ns.Route.GetStepText(step)))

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
        row:SetButton(ns.Route.IsSkipPending(step) and L.TRACKER_SKIP_ALL or L.TRACKER_SKIP, function()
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
        left = left .. L.LEDGER_QUEST_LEVEL:format(data.questLevel)
    end
    row:SetLeft(left)
    row:SetRight(GetLedgerRight(data))
    row:SetTag(data.status)
end

local INIT_BY_KIND = { header = InitHeader, step = InitStep, ledger = InitLedger }

-- Previews a row's step XP on the guard's bar. A step without XP, a header or
-- a filler row previews nothing.
local function ShowStepGhost(item)
    local step = item and (item.step or (item.row and not item.row.filler and item.row.step))
    if not step then
        return
    end
    local xp, status = ns.Ledger.GetXPNow(step)
    if xp ~= nil or status ~= nil then
        ns.Ghost.Set("route", xp, status)
    end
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
        ShowStepGhost(self.x9Item)
    end)
    row:SetScript("OnLeave", function()
        ns.Ghost.Clear("route")
    end)
end

local function InitRow(row, item)
    row.x9Item = item
    EnableRowHover(row)
    row:SetIcon(nil)
    row:SetLeftColor(nil)
    INIT_BY_KIND[item.kind](row, item)
end

--------------------------------------------------------------------------------
-- Views
--------------------------------------------------------------------------------

local function BuildStepItems(steps)
    local pack = ns.Packs.GetActive()
    local items, atTarget = {}, {}
    local phase
    for _, step in ipairs(steps) do
        if step.atTarget then
            table.insert(atTarget, step)
        else
            local stepPhase = ns.Route.GetPhase(step, pack)
            if stepPhase ~= phase then
                phase = stepPhase
                table.insert(items, { kind = "header",
                    text = phase > 0 and L.ROUTE_PHASE:format(phase) or L.ROUTE_PHASE_ANY })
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
    SetShown(toggle, not empty)
    SetShown(list, not empty)
    if empty then
        return
    end

    toggle:SetText(showLedger and L.ROUTE_SHOW_STEPS or L.ROUTE_SHOW_LEDGER)
    if showLedger then
        local rows = ns.Ledger.Build()
        summary:SetText(GetLedgerSummary(rows))
        list:SetData(BuildLedgerItems(rows))
    else
        summary:SetText(GetStepSummary(steps))
        list:SetData(BuildStepItems(steps))
    end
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

    toggle = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    toggle:SetSize(SIZES.viewButtonWidth, SIZES.smallButtonHeight)
    toggle:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, 0)
    toggle:SetScript("OnClick", function()
        showLedger = not showLedger
        Refresh()
    end)
    summary:SetPoint("RIGHT", toggle, "LEFT", -SPACE.xs, 0)

    list = Widgets.CreateList(page, ROW_HEIGHT, InitRow)
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
    list:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)

    page:SetScript("OnShow", function()
        isOpen = true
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
