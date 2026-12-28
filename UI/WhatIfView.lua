-- The What if view of the Route tab: the route's steps with a tick each, a
-- fixed result panel ("Now" and "With these changes"), and Discard and Apply.
-- Nothing is written until Apply, which writes the trial at once: no hold,
-- because the whole plan can be taken back (Core\Undo.lua, the Undo toast).
-- Leaving the view or closing the window drops the trial, and opening it
-- again starts from the saved plan. It never touches the guard's settings,
-- the turn-in decision or the alarms.
-- UI\RouteTab.lua owns the page and calls Create and Refresh.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS = Style.SIZES, Style.SPACE, Style.COLORS

ns.WhatIfView = {}

local PADDING = SPACE.m

-- One result in words, and its colour (danger past the target).
local function DescribeResult(result)
    if result.kind == "known" then
        return L.WHATIF_KNOWN:format(result.headroom, Style.GUARD_STATES[result.state].word),
            Style.GUARD_STATES[result.state].color
    elseif result.kind == "below" then
        return L.WHATIF_BELOW:format(result.level), COLORS.body
    elseif result.kind == "past" then
        return L.WHATIF_PAST, COLORS.danger
    elseif (result.noValue or 0) > 0 then
        return L.WHATIF_UNKNOWN:format(result.noValue), COLORS.body
    end
    return L.WHATIF_UNKNOWN_SIZE, COLORS.body
end

local function SetEnabled(button, enabled)
    if enabled and button.Enable then
        button:Enable()
    elseif not enabled and button.Disable then
        button:Disable()
    end
end

function ns.WhatIfView.Create(parent)
    local frame = CreateFrame("Frame", nil, parent)

    -- The result panel, fixed at the top.
    local result = CreateFrame("Frame", nil, frame)
    result:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    result:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    result:SetHeight(SIZES.whatIfResultHeight)
    local background = result:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", result, "TOPLEFT", 0, 0)
    background:SetPoint("BOTTOMRIGHT", result, "BOTTOMRIGHT", 0, 0)
    Widgets.PaintTexture(background, "headerBackground")

    local function AddLine(anchor, font)
        local line = result:CreateFontString(nil, "OVERLAY", font or Style.FONTS.body)
        if anchor then
            line:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, 0)
        else
            line:SetPoint("TOPLEFT", result, "TOPLEFT", PADDING, -SPACE.xs)
        end
        line:SetPoint("RIGHT", result, "RIGHT", -PADDING, 0)
        line:SetJustifyH("LEFT")
        line:SetWordWrap(false)
        return line
    end
    local nowLine = AddLine(nil)
    local withLine = AddLine(nowLine)
    local diffLine = AddLine(withLine, Style.FONTS.small)
    Widgets.PaintText(diffLine, "title")

    local discard = CreateFrame("Button", nil, result, "UIPanelButtonTemplate")
    discard:SetText(L.WHATIF_DISCARD)
    Widgets.FitButton(discard, { L.WHATIF_DISCARD }, SIZES.holdButtonWidth)
    discard:SetPoint("BOTTOMLEFT", result, "BOTTOMLEFT", PADDING, SPACE.xs)
    local apply = CreateFrame("Button", nil, result, "UIPanelButtonTemplate")
    apply:SetText(L.WHATIF_APPLY)
    Widgets.FitButton(apply, { L.WHATIF_APPLY }, SIZES.holdButtonWidth)
    apply:SetPoint("LEFT", discard, "RIGHT", SPACE.xs, 0)

    local list

    local function Toggle(step)
        if InCombatLockdown() then
            diffLine:SetText(L.WHATIF_COMBAT)
            return
        end
        ns.WhatIf.Toggle(step)
        frame:Refresh()
    end

    local function InitRow(row, item)
        local step = item.step
        row:SetLeftColor(nil)
        row:SetIcon(nil)
        if row.x9Check == nil then
            row.x9Check = Widgets.CreateCheck(row) or false
            if row.x9Check then
                row.x9Check:SetPoint("LEFT", row, "LEFT", SPACE.xxs, 0)
                row.x9Check:SetScript("OnClick", function(self)
                    if self.x9Step then
                        Toggle(self.x9Step)
                    end
                end)
            end
        end
        local check = row.x9Check
        local done = ns.Route.IsDone(step)
        local on = ns.WhatIf.IsOn(step)
        row:SetButton(nil)
        if check then
            row:SetIndent(SIZES.checkSize)
            row:SetIcon(nil)
            check.x9Step = step
            check:SetChecked(on)
            if done then
                check:Hide()
            else
                check:Show()
            end
        elseif not done then
            row:SetButton(on and L.WHATIF_TICK_ON or L.WHATIF_TICK_OFF, function()
                Toggle(step)
            end)
        end
        local text = ns.Route.GetStepText(step)
        if done then
            text = L.ROUTE_ROW:format(L.STEP_STATES.done, text)
        elseif not on then
            row:SetLeftColor(COLORS.disabled)
        end
        row:SetLeft(text)
        local expected = ns.Ledger.GetExpected(step)
        if expected then
            row:SetRight(expected.xpGained and L.ROUTE_XP:format(expected.xpGained) or L.UNKNOWN)
            row:SetTag(expected.status)
        else
            row:SetRight("")
            row:SetTag(nil)
        end
    end

    list = Widgets.CreateList(frame, SIZES.routeRowHeight, InitRow)
    list:SetPoint("TOPLEFT", result, "BOTTOMLEFT", 0, -SPACE.xs)
    list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)

    discard:SetScript("OnClick", function()
        if InCombatLockdown() then
            return
        end
        ns.WhatIf.Discard()
        frame:Refresh()
    end)

    -- Applies at once. In combat the view waits: applying moves frames.
    apply:SetScript("OnClick", function()
        if InCombatLockdown() then
            diffLine:SetText(L.WHATIF_COMBAT)
            return
        end
        if #ns.WhatIf.GetChanges() == 0 then
            return
        end
        ns.WhatIf.Apply()
        ns.WhatIf.Start()
        frame:Refresh()
    end)

    -- Outside combat only: in combat the view shows one line and waits.
    function frame:Refresh()
        if InCombatLockdown() then
            diffLine:SetText(L.WHATIF_COMBAT)
            return
        end
        local outcome = ns.WhatIf.GetResult()
        local changes = ns.WhatIf.GetChanges()
        local nowText, nowColor = DescribeResult(outcome.before)
        nowLine:SetText(L.WHATIF_NOW:format(nowText))
        nowLine:SetTextColor(nowColor.r, nowColor.g, nowColor.b)
        if #changes == 0 then
            withLine:SetText(L.WHATIF_WITH:format(L.WHATIF_NO_CHANGE))
            withLine:SetTextColor(COLORS.body.r, COLORS.body.g, COLORS.body.b)
            diffLine:SetText("")
        else
            local withText, withColor = DescribeResult(outcome.after)
            withLine:SetText(L.WHATIF_WITH:format(withText))
            withLine:SetTextColor(withColor.r, withColor.g, withColor.b)
            local parts = {}
            if outcome.before.kind == "known" and outcome.after.kind == "known" then
                table.insert(parts, L.WHATIF_DIFF:format(outcome.after.headroom - outcome.before.headroom))
            end
            if outcome.xpDelta then
                table.insert(parts, L.WHATIF_XP_DELTA:format(outcome.xpDelta))
            end
            table.insert(parts, L.WHATIF_CHANGES:format(#changes))
            diffLine:SetText(table.concat(parts, L.LIST_SEPARATOR))
        end
        SetEnabled(apply, #changes > 0)
        local items = {}
        for _, step in ipairs(ns.Route.GetSteps()) do
            table.insert(items, { step = step })
        end
        list:SetData(items)
    end

    -- Opening starts from the saved plan; leaving or closing drops the trial.
    frame:SetScript("OnShow", function()
        ns.WhatIf.Start()
    end)
    frame:SetScript("OnHide", function()
        ns.WhatIf.Discard()
    end)
    return frame
end
