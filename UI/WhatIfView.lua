-- The What if view of the Route tab: the route's steps with a tick each, a
-- fixed result panel ("Now" and "With these changes"), and Discard and Apply.
-- Nothing is written until Apply is confirmed with a hold; releasing early
-- applies nothing. Leaving the view or closing the window drops the trial,
-- and opening it again starts from the saved plan. It never touches the
-- guard's settings, the turn-in decision or the alarms.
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

-- The final headroom of a result in words, for the confirmation line.
local function HeadroomWord(result)
    if result.kind == "known" then
        return tostring(result.headroom)
    end
    return L.WHATIF_HEADROOM_WORDS[result.kind]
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

    -- The confirmation: one summary line and a hold button.
    local confirm = CreateFrame("Frame", nil, frame)
    confirm:SetPoint("TOPLEFT", result, "BOTTOMLEFT", 0, 0)
    confirm:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    confirm:SetHeight(SIZES.whatIfConfirmHeight)
    confirm:Hide()
    local confirmLine = confirm:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    confirmLine:SetPoint("TOPLEFT", confirm, "TOPLEFT", PADDING, -SPACE.xs)
    confirmLine:SetPoint("RIGHT", confirm, "RIGHT", -PADDING, 0)
    confirmLine:SetJustifyH("LEFT")
    Widgets.PaintText(confirmLine, "title")

    local list
    local hold = Widgets.CreateHoldButton(confirm, Style.TIMING.applyHold, function()
        if InCombatLockdown() then
            diffLine:SetText(L.WHATIF_COMBAT) -- applying would hide and move frames
            return
        end
        ns.WhatIf.Apply()
        confirm:Hide()
        ns.WhatIf.Start()
        frame:Refresh()
    end)
    hold:SetText(L.WHATIF_HOLD)
    hold:SetPoint("TOPLEFT", confirmLine, "BOTTOMLEFT", 0, -SPACE.xs)

    local function Toggle(step)
        if InCombatLockdown() then
            diffLine:SetText(L.WHATIF_COMBAT)
            return
        end
        ns.WhatIf.Toggle(step)
        confirm:Hide()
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
        confirm:Hide()
        frame:Refresh()
    end)

    apply:SetScript("OnClick", function()
        if InCombatLockdown() then
            return
        end
        local changes = ns.WhatIf.GetChanges()
        if #changes == 0 then
            return
        end
        local skips, restores = 0, 0
        for _, change in ipairs(changes) do
            if change.change == "skip" then
                skips = skips + 1
            else
                restores = restores + 1
            end
        end
        local outcome = ns.WhatIf.GetResult()
        confirmLine:SetText(L.WHATIF_CONFIRM:format(skips, restores, HeadroomWord(outcome.before),
            HeadroomWord(outcome.after)))
        list:ClearAllPoints()
        list:SetPoint("TOPLEFT", confirm, "BOTTOMLEFT", 0, -SPACE.xs)
        list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        confirm:Show()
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
        if not confirm:IsShown() then
            list:ClearAllPoints()
            list:SetPoint("TOPLEFT", result, "BOTTOMLEFT", 0, -SPACE.xs)
            list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
        end
        local items = {}
        for _, step in ipairs(ns.Route.GetSteps()) do
            table.insert(items, { step = step })
        end
        list:SetData(items)
    end

    -- Opening starts from the saved plan; leaving or closing drops the trial.
    frame:SetScript("OnShow", function()
        ns.WhatIf.Start()
        confirm:Hide()
    end)
    frame:SetScript("OnHide", function()
        ns.WhatIf.Discard()
        confirm:Hide()
    end)
    return frame
end
