-- The Road view of the Route tab: the route's level milestones up to the
-- target level, as nodes on a road that winds onto further lines (left to
-- right, then right to left) and scrolls when the lines do not fit. Each node
-- has its level, a state word, "done/total" and one dot per step (shape, not
-- colour alone: done filled, current white, open hollow, skipped hollow with a
-- bar, locked small and grey; beyond the limit "+N"). A marker stands at the
-- character's level. Clicking a node lists its steps below with the Steps
-- view's rows; the current milestone is selected when the view opens.
-- UI\RouteTab.lua owns the page and calls Create, Refresh and GetSummary.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS = Style.SIZES, Style.SPACE, Style.COLORS

ns.RoadView = {}

local NODE = SIZES.roadNode
local GAP = SIZES.roadGap
local LINE = SIZES.roadLineHeight
local MARKER_SPACE = SIZES.roadMarkerSpace
local DOT = SIZES.roadDot
local BORDER = SIZES.borderWidth

-- The colour role of a node's border, by state. The word inside the node
-- says the state too.
local NODE_BORDER = { done = "good", current = "title", locked = "panelBorder" }

local function StepDotKind(step, current)
    local state = ns.Route.GetState(step)
    if state == "done" then
        return "done"
    elseif state == "skipped" then
        return "skipped"
    elseif step == current then
        return "current"
    elseif state == "upcoming" then
        return "locked"
    end
    return "open"
end

-- A dot: a filled square, with a dark hole when hollow and a bar when
-- skipped. Textures in fixed colours only.
local function CreateDot(parent)
    local dot = CreateFrame("Frame", nil, parent)
    dot.Fill = dot:CreateTexture(nil, "ARTWORK")
    dot.Fill:SetPoint("TOPLEFT", dot, "TOPLEFT", 0, 0)
    dot.Fill:SetPoint("BOTTOMRIGHT", dot, "BOTTOMRIGHT", 0, 0)
    dot.Hole = dot:CreateTexture(nil, "ARTWORK", nil, 1)
    dot.Hole:SetPoint("TOPLEFT", dot, "TOPLEFT", BORDER, -BORDER)
    dot.Hole:SetPoint("BOTTOMRIGHT", dot, "BOTTOMRIGHT", -BORDER, BORDER)
    dot.Hole:SetColorTexture(COLORS.black.r, COLORS.black.g, COLORS.black.b, 1)
    dot.Bar = dot:CreateTexture(nil, "ARTWORK", nil, 2)
    dot.Bar:SetPoint("LEFT", dot, "LEFT", 0, 0)
    dot.Bar:SetPoint("RIGHT", dot, "RIGHT", 0, 0)
    dot.Bar:SetHeight(BORDER)

    function dot:SetKind(kind)
        local color = (kind == "done" and COLORS.good) or ((kind == "skipped" or kind == "locked") and COLORS.disabled)
            or COLORS.body
        local size = kind == "locked" and SIZES.roadDotSmall or DOT
        self:SetSize(size, size)
        self.Fill:SetColorTexture(color.r, color.g, color.b, 1)
        self.Bar:SetColorTexture(color.r, color.g, color.b, 1)
        if kind == "open" or kind == "skipped" then
            self.Hole:Show()
        else
            self.Hole:Hide()
        end
        if kind == "skipped" then
            self.Bar:Show()
        else
            self.Bar:Hide()
        end
    end
    return dot
end

-- The XP the open steps of a milestone add in total, or nil when one is unknown.
local function GetOpenXP(milestone)
    local total = 0
    for _, step in ipairs(milestone.steps) do
        if not ns.Route.IsClosed(step) then
            local row = ns.Ledger.GetExpected(step)
            if row then
                if not row.xpGained then
                    return nil
                end
                total = total + row.xpGained
            end
        end
    end
    return total
end

local function ShowNodeTooltip(node)
    local milestone = node.milestone
    if InCombatLockdown() or not milestone or not (GameTooltip and GameTooltip.SetOwner) then
        return
    end
    local color = COLORS.body
    GameTooltip:SetOwner(node, "ANCHOR_RIGHT")
    GameTooltip:SetText(milestone.isTarget and L.ROAD_TIP_TARGET:format(milestone.level)
        or L.ROAD_TIP_LEVEL:format(milestone.level))
    GameTooltip:AddLine(L.ROAD_TIP_COUNTS:format(milestone.done, #milestone.steps, milestone.skipped,
        milestone.open), color.r, color.g, color.b)
    local xp = GetOpenXP(milestone)
    GameTooltip:AddLine(xp and L.ROAD_TIP_XP:format(xp) or L.ROAD_TIP_XP_UNKNOWN, color.r, color.g, color.b)
    GameTooltip:Show()
end

local function HideTooltip()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

function ns.RoadView.Create(parent)
    local frame = CreateFrame("Frame", nil, parent)
    local milestones = {}
    local selectedLevel
    local nodes, connectors = {}, {}
    local markerAt -- the last place of the marker, to fade it in only when it moves

    -- The road itself, scrolling when its lines do not fit.
    local road
    local area = Widgets.CreateScrollArea(frame, function()
        if frame:IsShown() then
            frame:Refresh()
        end
    end)
    if area then
        road = area.Child
        area:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        area:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    else
        road = CreateFrame("Frame", nil, frame)
        road:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
        road:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    end
    local roadHolder = area or road

    local marker = road:CreateTexture(nil, "OVERLAY")
    marker:SetSize(SIZES.roadMarker, SIZES.roadMarker)
    marker:SetColorTexture(COLORS.body.r, COLORS.body.g, COLORS.body.b, 1)
    local markerLabel = road:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    markerLabel:SetText(L.ROAD_YOU)
    Widgets.PaintText(markerLabel, "title")

    local note = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    note:SetPoint("TOPLEFT", roadHolder, "BOTTOMLEFT", SPACE.xs, 0)
    note:SetJustifyH("LEFT")

    local header = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    header:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, 0)
    header:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    header:SetJustifyH("LEFT")
    header:SetWordWrap(false)
    Widgets.PaintText(header, "title")

    local list = Widgets.CreateList(frame, SIZES.routeRowHeight, function(row, item)
        ns.RouteTab.InitRow(row, item)
    end)
    list:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -SPACE.xs)
    list:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)

    local function Select(level)
        selectedLevel = level
        frame:Refresh()
        Widgets.Fade(list, 0, 1, Style.TIMING.select)
    end

    local function GetNode(index)
        local node = nodes[index]
        if node then
            return node
        end
        node = CreateFrame("Button", nil, road)
        node:SetSize(NODE, NODE)
        local background = node:CreateTexture(nil, "BACKGROUND")
        background:SetPoint("TOPLEFT", node, "TOPLEFT", 0, 0)
        background:SetPoint("BOTTOMRIGHT", node, "BOTTOMRIGHT", 0, 0)
        Widgets.PaintTexture(background, "panelBackground")
        node.Edges = {}
        for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
            { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
            local edge = node:CreateTexture(nil, "BORDER")
            edge:SetPoint(side[1], node, side[1], 0, 0)
            edge:SetPoint(side[2], node, side[2], 0, 0)
            if side[1] == "TOPLEFT" and side[2] == "BOTTOMLEFT" or side[1] == "TOPRIGHT" then
                edge:SetWidth(SIZES.roadEdge)
            else
                edge:SetHeight(SIZES.roadEdge)
            end
            table.insert(node.Edges, edge)
        end
        node.Level = node:CreateFontString(nil, "OVERLAY", Style.GetFont("large"))
        node.Level:SetPoint("TOP", node, "TOP", 0, -SPACE.xxs)
        node.Word = node:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
        node.Word:SetPoint("BOTTOM", node, "BOTTOM", 0, SPACE.xxs)
        node.Count = road:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
        node.Count:SetPoint("TOPLEFT", node, "BOTTOMLEFT", 0, -SPACE.xxs)
        node.Dots = {}
        node.More = road:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
        node:SetScript("OnClick", function(self)
            if self.milestone and not InCombatLockdown() then
                Select(self.milestone.level)
            end
        end)
        node:SetScript("OnEnter", ShowNodeTooltip)
        node:SetScript("OnLeave", HideTooltip)
        nodes[index] = node
        return node
    end

    local function GetConnector(index)
        connectors[index] = connectors[index] or road:CreateTexture(nil, "BACKGROUND")
        Widgets.PaintTexture(connectors[index], "panelBorder")
        return connectors[index]
    end

    local function FillNode(node, milestone, current)
        node.milestone = milestone
        local role = milestone.level == selectedLevel and "accent" or NODE_BORDER[milestone.state]
        for _, edge in ipairs(node.Edges) do
            Widgets.PaintTexture(edge, role)
        end
        node.Level:SetText(milestone.level > 0 and tostring(milestone.level) or L.ROAD_ANY)
        node.Word:SetText(milestone.isTarget and L.ROAD_STATES.target or L.ROAD_STATES[milestone.state])
        node.Count:SetText(L.ROAD_COUNT:format(milestone.done, #milestone.steps))

        local shown = math.min(#milestone.steps, SIZES.roadDotsMax)
        for i = 1, shown do
            local dot = node.Dots[i] or CreateDot(road)
            node.Dots[i] = dot
            dot:SetKind(StepDotKind(milestone.steps[i], current))
            dot:ClearAllPoints()
            dot:SetPoint("TOPLEFT", node.Count, "BOTTOMLEFT", (i - 1) * (DOT + SPACE.xxs), -SPACE.xxs)
            dot:Show()
        end
        for i = shown + 1, #node.Dots do
            node.Dots[i]:Hide()
        end
        if #milestone.steps > shown then
            node.More:SetText(L.ROAD_MORE:format(#milestone.steps - shown))
            node.More:ClearAllPoints()
            node.More:SetPoint("LEFT", node.Dots[shown], "RIGHT", SPACE.xxs, 0)
            node.More:Show()
        else
            node.More:Hide()
        end
        node:Show()
        node.Count:Show()
    end

    -- Where the marker stands: at the character's level on the road, moved
    -- along towards the next milestone by xp / xpMax when both are known.
    local function PlaceMarker(centers, lines)
        local guard = ns.XPGuard.GetState()
        local level = guard.level
        if level == nil or ns.IsSecret(level) then
            marker:Hide()
            markerLabel:Hide()
            note:SetText(L.ROAD_LEVEL_HIDDEN)
            return
        end
        note:SetText("")
        local before
        for index, milestone in ipairs(milestones) do
            if milestone.level <= level then
                before = index
            end
        end
        local x, line
        if not before then
            x, line = centers[1] - NODE / 2, lines[1]
        else
            x, line = centers[before], lines[before]
            local nextIndex = before + 1
            local nextMilestone = milestones[nextIndex]
            if nextMilestone and lines[nextIndex] == line then
                local progress = level - milestones[before].level
                if guard.state ~= "hidden" and type(guard.xp) == "number" and type(guard.xpMax) == "number"
                    and guard.xpMax > 0 then
                    progress = progress + guard.xp / guard.xpMax
                end
                local fraction = math.min(1, math.max(0, progress / (nextMilestone.level - milestones[before].level)))
                x = x + (centers[nextIndex] - x) * fraction
            end
        end
        local y = -(line * LINE)
        marker:ClearAllPoints()
        marker:SetPoint("TOP", road, "TOPLEFT", x, y - SPACE.xxs)
        markerLabel:ClearAllPoints()
        markerLabel:SetPoint("LEFT", marker, "RIGHT", SPACE.xxs, 0)
        marker:Show()
        markerLabel:Show()
        local at = x .. ":" .. line
        if at ~= markerAt then
            markerAt = at
            Widgets.Fade(marker, 0, 1, Style.TIMING.marker)
        end
    end

    -- Lays the road out again. Outside combat only (UI\RouteTab.lua calls it
    -- from its refresh, which waits for the end of a fight).
    function frame:Refresh()
        if InCombatLockdown() then
            return
        end
        milestones = ns.Route.GetMilestones()
        local current = ns.Route.GetCurrent()
        local width = area and area:GetContentWidth() or frame:GetWidth()
        if ns.IsSecret(width) or type(width) ~= "number" or width < NODE then
            width = SIZES.mainWindowWidth
        end
        local perLine = math.max(1, math.floor((width + GAP) / (NODE + GAP)))

        if not selectedLevel then
            for _, milestone in ipairs(milestones) do
                if not selectedLevel and milestone.state == "current" then
                    selectedLevel = milestone.level
                end
            end
            selectedLevel = selectedLevel or (milestones[1] and milestones[1].level)
        end

        local centers, lines = {}, {}
        for index, milestone in ipairs(milestones) do
            local line = math.floor((index - 1) / perLine)
            local column = (index - 1) % perLine
            if line % 2 == 1 then
                column = perLine - 1 - column -- the road winds back
            end
            local node = GetNode(index)
            local x = column * (NODE + GAP)
            node:ClearAllPoints()
            node:SetPoint("TOPLEFT", road, "TOPLEFT", x, -(line * LINE + MARKER_SPACE))
            FillNode(node, milestone, current)
            centers[index], lines[index] = x + NODE / 2, line
        end
        for index = #milestones + 1, #nodes do
            nodes[index]:Hide()
            nodes[index].Count:Hide()
            nodes[index].More:Hide()
            for _, dot in ipairs(nodes[index].Dots) do
                dot:Hide()
            end
        end

        -- Connectors between neighbours: along a line, or down at its end.
        local used = 0
        for index = 2, #milestones do
            used = used + 1
            local connector = GetConnector(used)
            connector:ClearAllPoints()
            local a, b = nodes[index - 1], nodes[index]
            if lines[index] == lines[index - 1] then
                local left, right = a, b
                if centers[index] < centers[index - 1] then
                    left, right = b, a
                end
                connector:SetPoint("LEFT", left, "RIGHT", 0, 0)
                connector:SetPoint("RIGHT", right, "LEFT", 0, 0)
                connector:SetHeight(SIZES.roadEdge)
            else
                connector:SetPoint("TOP", a, "BOTTOM", 0, 0)
                connector:SetPoint("BOTTOM", b, "TOP", 0, 0)
                connector:SetWidth(SIZES.roadEdge)
            end
            connector:Show()
        end
        for index = used + 1, #connectors do
            connectors[index]:Hide()
        end

        local lineCount = math.max(1, math.ceil(#milestones / perLine))
        local visible = math.min(lineCount, SIZES.roadMaxLines) * LINE
        roadHolder:SetHeight(visible)
        if area then
            area:SetContentHeight(lineCount * LINE)
        end
        if #milestones > 0 then
            PlaceMarker(centers, lines)
        end

        -- The selected milestone's steps.
        local items, selected = {}, nil
        for _, milestone in ipairs(milestones) do
            if milestone.level == selectedLevel then
                selected = milestone
            end
        end
        if selected then
            header:SetText((selected.isTarget and L.ROAD_SELECTED_TARGET or L.ROAD_SELECTED):format(
                selected.level, selected.done, #selected.steps))
            for _, step in ipairs(selected.steps) do
                table.insert(items, { kind = "step", step = step })
            end
        else
            header:SetText("")
        end
        list:SetData(items)
    end

    function frame:GetSummary()
        local done, total = 0, 0
        for _, milestone in ipairs(milestones) do
            done = done + milestone.done
            total = total + #milestone.steps
        end
        return L.ROAD_SUMMARY:format(#milestones, done, total)
    end

    -- The current milestone is selected each time the view opens.
    frame:SetScript("OnShow", function()
        selectedLevel = nil
    end)
    return frame
end
