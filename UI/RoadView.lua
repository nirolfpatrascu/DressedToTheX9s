-- The Road view of the Route tab: the route's levels as stops on a trail down
-- the left edge, one row per level, each read left to right: a pin, the level
-- ("Any level" for the steps without one), a state word, one slim progress bar
-- and done/total. Five looks, each with its word, so colour never carries a
-- state alone: now (the stop at the character's level only), done, open (below
-- the character's level with steps still open), locked (above it) and target.
-- When the character's level has no stop, a "You" stop stands in its place.
-- The trail stays in the pin column, so it never crosses text: the theme's
-- accent behind the "now" stop, the border colour ahead of it. Each column is
-- as wide as its widest text, so nothing overlaps. Clicking a stop lists its
-- steps below with the Steps view's rows, its next step highlighted; the "now"
-- stop is selected and scrolled into sight each time the view opens.
-- UI\RouteTab.lua owns the page and calls Create, Refresh and GetSummary.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS, ALPHA = Style.SIZES, Style.SPACE, Style.COLORS, Style.ALPHA

ns.RoadView = {}

local ROW = SIZES.roadRowHeight
local TRAIL = SIZES.roadTrailWidth
local PIN = SIZES.roadPin
local PIN_SMALL = SIZES.roadPinSmall
local PIN_ART = SIZES.roadPinArt
local PIN_HOLE = SIZES.roadPinHole
local PIN_DOT = SIZES.roadPinDot
local LINE = SIZES.roadTrail
local BAR = SIZES.roadBarHeight
local BORDER = SIZES.borderWidth

-- UNVERIFIED UI05: candidates, not confirmed in Forever (each is in the atlas
-- list of Core\Probe.lua). The first one the client has draws the pin; without
-- one, the plain pin below is drawn. The word is shown either way.
local PIN_ATLASES = {
    done = { "common-icon-checkmark", "UI-LFG-ReadyMark", "checkmark-minimal" },
    current = { "Navigation-Tracked-Icon", "Waypoint-MapPin-Tracked", "Waypoint-MapPin-Untracked" },
    open = { "QuestNormal", "QuestDaily" },
    locked = { "Garr_Lock", "Forge-Lock", "AdventureMapIcon-Lock" },
    target = { "auctionhouse-icon-favorite", "PetJournal-FavoritesIcon", "VignetteEvent" },
}

-- Each look: the colour role of its pin and word, of its level text, and the
-- shape of its plain pin (a filled square, a hollow one, a hollow one with a
-- dot, or a small one; "now" has a white edge).
local LOOKS = {
    done = { role = "good", label = "body" },
    current = { role = "title", label = "title", ring = true },
    open = { role = "caution", label = "body", hollow = true },
    locked = { role = "disabled", label = "disabled", small = true },
    target = { role = "title", label = "title", hollow = true, dot = true },
}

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

local function GetLevelName(milestone)
    if milestone.isFree then
        return milestone.lastLevel > milestone.level and L.ROAD_FREE:format(milestone.level, milestone.lastLevel)
            or L.ROAD_FREE_ONE:format(milestone.level)
    end
    return milestone.level > 0 and L.ROAD_LEVEL:format(milestone.level) or L.ROAD_ANY
end

-- Whether a level (nil when hidden) falls on a milestone: its level, or
-- within the free stretch.
local function IsOnMilestone(milestone, level)
    if level == nil then
        return false
    end
    return level == milestone.level or (milestone.isFree == true and level >= milestone.level
        and level <= milestone.lastLevel)
end

local function ShowStopTooltip(row)
    local milestone = row.milestone
    if InCombatLockdown() or not milestone or not (GameTooltip and GameTooltip.SetOwner) then
        return
    end
    local color, quiet = COLORS.body, COLORS.disabled
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    GameTooltip:SetText(milestone.isTarget and L.ROAD_TIP_TARGET:format(GetLevelName(milestone))
        or GetLevelName(milestone))
    if milestone.isFree then
        GameTooltip:AddLine(L.ROAD_TIP_FREE:format(milestone.lastLevel + 1), color.r, color.g, color.b, true)
    end
    GameTooltip:AddLine(L.ROAD_TIP_COUNTS:format(milestone.done, #milestone.steps, milestone.skipped,
        milestone.open), color.r, color.g, color.b)
    local xp = GetOpenXP(milestone)
    GameTooltip:AddLine(xp and L.ROAD_TIP_XP:format(xp) or L.ROAD_TIP_XP_UNKNOWN, color.r, color.g, color.b)
    GameTooltip:AddLine(L.ROAD_TIP_CLICK, quiet.r, quiet.g, quiet.b)
    GameTooltip:Show()
end

local function HideTooltip()
    if GameTooltip then
        GameTooltip:Hide()
    end
end

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

-- The step of a milestone to highlight: the route's next step when the
-- milestone holds it, else its first open step.
local function GetNextStep(milestone)
    local current = ns.Route.GetCurrent()
    local firstOpen
    for _, step in ipairs(milestone.steps) do
        if step == current then
            return step
        end
        if not firstOpen and not ns.Route.IsClosed(step) then
            firstOpen = step
        end
    end
    return firstOpen
end

-- One stop row: the selection band, the pin's parts, the level, the word,
-- the bar and the count.
local function CreateStopRow(road)
    local row = CreateFrame("Button", nil, road)
    row:SetHeight(ROW)

    row.Band = row:CreateTexture(nil, "BACKGROUND")
    row.Band:SetPoint("TOPLEFT", row, "TOPLEFT", TRAIL, 0)
    row.Band:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", 0, 0)
    Widgets.PaintTexture(row.Band, "headerBackground")

    local function PinPart(sublevel)
        local texture = row:CreateTexture(nil, "ARTWORK", nil, sublevel)
        texture:SetPoint("CENTER", row, "LEFT", TRAIL / 2, 0)
        return texture
    end
    row.Ring = PinPart(0)
    row.Ring:SetSize(PIN + 2 * BORDER, PIN + 2 * BORDER)
    Widgets.PaintTexture(row.Ring, "body")
    row.Fill = PinPart(1)
    row.Hole = PinPart(2)
    row.Hole:SetSize(PIN - 2 * PIN_HOLE, PIN - 2 * PIN_HOLE)
    Widgets.PaintTexture(row.Hole, "black")
    row.Dot = PinPart(3)
    row.Dot:SetSize(PIN_DOT, PIN_DOT)
    row.Art = PinPart(4)
    row.Art:SetSize(PIN_ART, PIN_ART)

    row.Level = row:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    row.Level:SetJustifyH("LEFT")
    row.Word = row:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    row.Word:SetJustifyH("LEFT")
    row.Count = row:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    row.Count:SetJustifyH("RIGHT")

    row.Track = row:CreateTexture(nil, "ARTWORK")
    row.Track:SetHeight(BAR)
    row.Track:SetColorTexture(COLORS.black.r, COLORS.black.g, COLORS.black.b, ALPHA.barBackground)
    row.DoneBar = row:CreateTexture(nil, "ARTWORK", nil, 1)
    row.DoneBar:SetHeight(BAR)
    Widgets.PaintTexture(row.DoneBar, "accent")
    row.SkipBar = row:CreateTexture(nil, "ARTWORK", nil, 1)
    row.SkipBar:SetHeight(BAR)
    Widgets.PaintTexture(row.SkipBar, "disabled")

    -- Shows the look's pin: its art when the client has it, else the plain pin.
    function row:SetLook(look, atlas)
        local style = LOOKS[look]
        local plain = atlas == nil
        SetShown(self.Art, not plain)
        if not plain then
            self.Art:SetAtlas(atlas)
        end
        local size = style.small and PIN_SMALL or PIN
        self.Fill:SetSize(size, size)
        Widgets.PaintTexture(self.Fill, style.role)
        Widgets.PaintTexture(self.Dot, style.role)
        SetShown(self.Fill, plain)
        SetShown(self.Ring, plain and style.ring == true)
        SetShown(self.Hole, plain and style.hollow == true)
        SetShown(self.Dot, plain and style.dot == true)
        Widgets.PaintText(self.Level, style.label)
        Widgets.PaintText(self.Word, style.role)
        Widgets.PaintText(self.Count, look == "locked" and "disabled" or "body")
    end
    return row
end

function ns.RoadView.Create(parent)
    local frame = CreateFrame("Frame", nil, parent)
    local milestones, stops = {}, {}
    local selectedLevel
    local scrollPending = true
    local rows, segments = {}, {}

    -- The first atlas the client has for each look, or nil. The art needs
    -- Texture:SetAtlas too.
    local atlases = {}
    local probe = frame:CreateTexture(nil, "ARTWORK")
    if probe.SetAtlas then
        for look, names in pairs(PIN_ATLASES) do
            atlases[look] = Widgets.FindAtlas(names)
        end
    end
    probe:Hide()

    -- The road itself, scrolling when its stops do not fit.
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

    local note = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    note:SetPoint("TOPLEFT", roadHolder, "BOTTOMLEFT", SPACE.xs, -SPACE.xxs)
    note:SetJustifyH("LEFT")

    local header = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    header:SetPoint("TOPLEFT", note, "BOTTOMLEFT", -SPACE.xs, -SPACE.xxs)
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

    local function GetRow(index)
        local row = rows[index]
        if not row then
            row = CreateStopRow(road)
            row:SetScript("OnClick", function(self)
                if self.milestone and not InCombatLockdown() then
                    Select(self.milestone.level)
                end
            end)
            row:SetScript("OnEnter", ShowStopTooltip)
            row:SetScript("OnLeave", HideTooltip)
            rows[index] = row
        end
        return row
    end

    local function GetSegment(index)
        local segment = segments[index]
        if not segment then
            segment = road:CreateTexture(nil, "BACKGROUND")
            segment:SetWidth(LINE)
            segments[index] = segment
        end
        return segment
    end

    -- The stops: every milestone, and a "You" stop in the character's place
    -- when its level has no milestone. Returns the index of the "now" stop.
    local function BuildStops(level)
        stops = {}
        local nowIndex
        local placed = level == nil
        for _, milestone in ipairs(milestones) do
            if IsOnMilestone(milestone, level) then
                placed = true
            end
        end
        for _, milestone in ipairs(milestones) do
            if not placed and milestone.level > level then
                table.insert(stops, { you = true, level = level })
                nowIndex, placed = #stops, true
            end
            table.insert(stops, { milestone = milestone })
            if milestone.state == "current" then
                nowIndex = #stops
            end
        end
        if not placed then
            table.insert(stops, { you = true, level = level })
            nowIndex = #stops
        end
        return nowIndex
    end

    -- The milestone selected when the view opens: the "now" one, else the
    -- one holding the route's next step, else the first with open steps.
    local function GetDefaultLevel()
        local current = ns.Route.GetCurrent()
        local holding, firstOpen
        for _, milestone in ipairs(milestones) do
            if milestone.state == "current" then
                return milestone.level
            end
            for _, step in ipairs(milestone.steps) do
                if step == current then
                    holding = holding or milestone.level
                end
            end
            if not firstOpen and milestone.open > 0 then
                firstOpen = milestone.level
            end
        end
        return holding or firstOpen or (milestones[1] and milestones[1].level)
    end

    -- Fills a row's texts and look. Widths are set later, once measured.
    local function FillRow(row, stop)
        if stop.you then
            row.milestone = nil
            row.Level:SetText(L.ROAD_YOU:format(stop.level))
            row.Word:SetText(L.ROAD_STATES.current)
            row.Count:SetText("")
            row:SetLook("current", atlases.current)
            row.Band:Hide()
        else
            local milestone = stop.milestone
            local look = milestone.state
            row.milestone = milestone
            row.Level:SetText(GetLevelName(milestone))
            row.Word:SetText(L.ROAD_STATES[look])
            row.Count:SetText(L.ROAD_COUNT:format(milestone.done, #milestone.steps))
            row:SetLook(look, atlases[look])
            SetShown(row.Band, milestone.level == selectedLevel)
        end
    end

    -- Places a row's texts and bar in the measured columns.
    local function PlaceRow(row, stop, columns)
        local levelWidth = stop.you and Widgets.MeasureText(row.Level) or columns.level
        row.Level:ClearAllPoints()
        row.Level:SetPoint("LEFT", row, "LEFT", columns.levelX, 0)
        row.Level:SetWidth(levelWidth)
        row.Word:ClearAllPoints()
        row.Word:SetPoint("LEFT", row, "LEFT", columns.levelX + levelWidth + SPACE.s, 0)
        row.Word:SetWidth(columns.word)
        row.Count:ClearAllPoints()
        row.Count:SetPoint("RIGHT", row, "RIGHT", -SPACE.xs, 0)
        row.Count:SetWidth(columns.count)

        local milestone = stop.milestone
        local barWidth = columns.barWidth
        local hasBar = milestone ~= nil and #milestone.steps > 0 and barWidth >= SIZES.roadBarMin
        SetShown(row.Track, hasBar)
        row.DoneBar:Hide()
        row.SkipBar:Hide()
        if not hasBar then
            return
        end
        row.Track:ClearAllPoints()
        row.Track:SetPoint("LEFT", row, "LEFT", columns.barX, 0)
        row.Track:SetWidth(barWidth)
        local total = #milestone.steps
        local doneWidth = math.floor(barWidth * milestone.done / total)
        local skipWidth = math.floor(barWidth * milestone.skipped / total)
        if doneWidth > 0 then
            row.DoneBar:ClearAllPoints()
            row.DoneBar:SetPoint("LEFT", row.Track, "LEFT", 0, 0)
            row.DoneBar:SetWidth(doneWidth)
            row.DoneBar:Show()
        end
        if skipWidth > 0 then
            row.SkipBar:ClearAllPoints()
            row.SkipBar:SetPoint("LEFT", row.Track, "LEFT", doneWidth, 0)
            row.SkipBar:SetWidth(skipWidth)
            row.SkipBar:Show()
        end
    end

    -- Lays the road out again. Outside combat only (UI\RouteTab.lua calls it
    -- from its refresh, which waits for the end of a fight).
    function frame:Refresh()
        if InCombatLockdown() then
            return
        end
        milestones = ns.Route.GetMilestones()
        local level = ns.XPGuard.GetState().level
        if ns.IsSecret(level) or type(level) ~= "number" then
            level = nil
        end
        local nowIndex = BuildStops(level)
        if not selectedLevel then
            selectedLevel = GetDefaultLevel()
        end
        note:SetText(level == nil and L.ROAD_LEVEL_HIDDEN or "")

        local width = area and area:GetContentWidth() or frame:GetWidth()
        if ns.IsSecret(width) or type(width) ~= "number" or width < TRAIL then
            width = SIZES.mainWindowWidth
        end

        -- Texts first, then every column as wide as its widest text.
        local columns = { level = 0, word = 0, count = 0 }
        for index, stop in ipairs(stops) do
            local row = GetRow(index)
            FillRow(row, stop)
            columns.word = math.max(columns.word, Widgets.MeasureText(row.Word))
            if not stop.you then
                columns.level = math.max(columns.level, Widgets.MeasureText(row.Level))
                columns.count = math.max(columns.count, Widgets.MeasureText(row.Count))
            end
        end
        columns.levelX = TRAIL + SPACE.xs
        columns.barX = columns.levelX + columns.level + SPACE.s + columns.word + SPACE.s
        columns.barWidth = width - SPACE.xs - columns.count - SPACE.s - columns.barX

        for index, stop in ipairs(stops) do
            local row = rows[index]
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", road, "TOPLEFT", 0, -(index - 1) * ROW)
            row:SetWidth(width)
            PlaceRow(row, stop, columns)
            row:Show()
        end
        for index = #stops + 1, #rows do
            rows[index]:Hide()
        end

        -- The trail between neighbouring pins: the road behind the "now" stop
        -- in the accent, the road ahead in the border colour.
        for index = 1, #stops - 1 do
            local segment = GetSegment(index)
            segment:ClearAllPoints()
            segment:SetPoint("TOP", road, "TOPLEFT", TRAIL / 2, -((index - 1) * ROW + ROW / 2))
            segment:SetHeight(ROW)
            Widgets.PaintTexture(segment, (nowIndex and index < nowIndex) and "accent" or "panelBorder")
            segment:Show()
        end
        for index = math.max(1, #stops), #segments do
            segments[index]:Hide()
        end

        local visibleRows = math.max(1, math.min(#stops, SIZES.roadVisibleRows))
        roadHolder:SetHeight(visibleRows * ROW)
        if area then
            area:SetContentHeight(#stops * ROW)
            if scrollPending and nowIndex then
                area:ScrollTo((nowIndex - 1 - math.floor(SIZES.roadVisibleRows / 2)) * ROW)
            end
        end
        scrollPending = false

        -- The selected milestone's steps, its next step highlighted.
        local items, selected = {}, nil
        for _, milestone in ipairs(milestones) do
            if milestone.level == selectedLevel then
                selected = milestone
            end
        end
        if selected then
            header:SetText(L.ROAD_SELECTED:format(GetLevelName(selected), L.ROAD_STATES[selected.state],
                selected.done, #selected.steps))
            if selected.isFree then
                -- The goal of the free levels, above their levelling steps (if shown).
                local strictLevel = selected.lastLevel + 1
                table.insert(items, { kind = "header", text = L.FREE_GOAL:format(strictLevel) })
                table.insert(items, { kind = "header", text = L.FREE_THEN:format(strictLevel) })
            end
            local nextStep = GetNextStep(selected)
            for _, step in ipairs(selected.steps) do
                table.insert(items, { kind = "step", step = step, isNext = step == nextStep or nil })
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

    -- The "now" stop is selected and scrolled into sight each time the view opens.
    frame:SetScript("OnShow", function()
        selectedLevel = nil
        scrollPending = true
    end)
    return frame
end
