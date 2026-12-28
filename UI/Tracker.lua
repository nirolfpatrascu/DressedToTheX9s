-- The next step: a section of the addon's box (UI\GuardDisplay.lua) that shows
-- the current route step, its note, what it gives and what it does to the XP
-- bar, with Skip, Undo and Done buttons. Undo (Core\Undo.lua) is always there,
-- greyed out while there is nothing to take back. Hidden while its toggle is off, while no
-- pack is active and while the active pack's route has no steps.
-- A step that lists things to get (a training step's abilities) shows "Train
-- 1/3" and one line per thing, each with its mark, ticked as it is learned.
-- Long lines wrap (up to trackerMaxLines each, empty ones left out) and the
-- section grows to fit, outside combat; hovering it shows the full text.
-- While the character levels freely (below the pack's strict level) it shows
-- one goal, the progress towards it and what comes at that level: no step,
-- no buttons, nothing that holds the player back.
--
-- Its switch is Box.IsOn("nextStep") (Core\Box.lua).

local _, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local Tracker = {}
ns.Tracker = Tracker

local LINE_HEIGHT = Style.SIZES.lineHeight
local SMALL_LINE_HEIGHT = Style.SIZES.smallLineHeight
local MAX_WRAP = Style.SIZES.trackerMaxLines
local MAX_LIST = Style.SIZES.stepListMaxLines
local NEWLINE = "\n"
local GAP = Style.SPACE.xs
local LINE_GAP = Style.SPACE.xxs
local BUTTON_HEIGHT = Style.SIZES.buttonHeight
local BUTTON_WIDTH = Style.SIZES.viewButtonWidth
-- Under the title. Items: a step's list of things to get, one per line.
-- Hint: when the step may need the Done button.
local LINES = { "What", "Items", "Hint", "Note", "Where", "Why", "XP", "Also", "Next" }
local MAX_ALSO = 2

local panel -- the section, nil until the box is built
local current -- the step on the section
local hovered = false -- the mouse is over the section
local fullText = {} -- line key -> its whole text, for the tooltip

--------------------------------------------------------------------------------
-- Text
--------------------------------------------------------------------------------

local function JoinNames(steps, limit)
    local names = {}
    for index, step in ipairs(steps) do
        if index > limit then
            return table.concat(names, L.LIST_SEPARATOR) .. L.TRACKER_MORE:format(#steps - limit)
        end
        table.insert(names, (ns.Route.GetStepText(step)))
    end
    return table.concat(names, L.LIST_SEPARATOR)
end

-- The pack's items a step gives: its own item, or the items whose source is
-- its quest.
local function GetGivenItems(step, pack)
    local items = {}
    for _, item in ipairs(pack.items or {}) do
        local source = item.source or {}
        if (step.item and item.id == step.item)
            or (step.type == "quest" and source.type == "quest" and source.quest == step.quest) then
            table.insert(items, item)
        end
    end
    return items
end

local function GetSetTitles(item, pack)
    local titles = {}
    for _, setID in ipairs(item.sets or {}) do
        for _, set in ipairs(pack.sets or {}) do
            if set.id == setID then
                table.insert(titles, set.title)
            end
        end
    end
    return table.concat(titles, L.LIST_SEPARATOR)
end

-- Why: "Gives: <item> (<sets>)", or "" when the step gives no pack item.
function Tracker.GetWhyText(step, pack)
    local parts = {}
    for _, item in ipairs(GetGivenItems(step, pack)) do
        local info = ns.Packs.GetItemInfo(item.id)
        local name = info and info.name or L.ITEM_ID:format(item.id)
        local sets = GetSetTitles(item, pack)
        table.insert(parts, sets ~= "" and L.TRACKER_ITEM_SETS:format(name, sets) or name)
    end
    if #parts == 0 then
        return ""
    end
    return L.TRACKER_WHY:format(table.concat(parts, L.LIST_SEPARATOR))
end

-- Where: the pack's dungeon key for the step, or nil.
function Tracker.GetWhere(step, pack)
    if step.dungeon then
        return step.dungeon
    end
    local quest = step.type == "quest" and pack.quests and pack.quests[step.quest]
    if quest and quest.dungeon then
        return quest.dungeon
    end
    for _, item in ipairs(GetGivenItems(step, pack)) do
        if item.source and item.source.dungeon then
            return item.source.dungeon
        end
    end
    -- Else the zone (and place) of where the step points now.
    return ns.Locate.DescribePlace(ns.Locate.GetTarget(step))
end

-- The XP line and the status for the tag (nil: no tag).
function Tracker.GetXPText(step)
    local row = ns.Ledger.GetExpected(step)
    if not row then
        return L.TRACKER_NO_XP, nil
    end
    if row.unknown or not row.xpGained or not row.levelAfter then
        return L.TRACKER_XP_UNKNOWN, row.status
    end
    return L.TRACKER_XP:format(row.xpGained, row.levelAfter, row.xpInBarAfter), row.status
end

--------------------------------------------------------------------------------
-- Section
--------------------------------------------------------------------------------

-- The top edge of the first line, below the section's title.
local FIRST_LINE_Y = -Widgets.PANEL_TITLE_HEIGHT

local function PreviewStep(frame)
    local xp, status = ns.Ledger.GetXPNow(current)
    if xp ~= nil or status ~= nil then
        ns.Ghost.Set("tracker", xp, status, frame)
    else
        ns.Ghost.Clear("tracker")
    end
end

-- What a click on Undo would take back, or why it is greyed out.
local function ShowUndoTooltip(button)
    if not (GameTooltip and GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine) then
        return
    end
    local color = Style.COLORS.body
    local entry, reason = ns.Undo.GetNext()
    GameTooltip:SetOwner(button, "ANCHOR_BOTTOMRIGHT")
    GameTooltip:SetText(L.UNDO_BUTTON)
    GameTooltip:AddLine(entry and L.UNDO_TIP_NEXT:format(entry.text) or L.UNDO_TIP_NONE:format(reason),
        color.r, color.g, color.b, true)
    GameTooltip:AddLine(L.UNDO_TIP_COMMAND, color.r, color.g, color.b, true)
    GameTooltip:Show()
end

-- Greys the Undo button out or not, and renews its open tooltip. It stays
-- where it is and as large as it is, so this may run in a fight.
local function RefreshUndo()
    local button = panel and panel.Undo
    if not button then
        return
    end
    if ns.Undo.GetNext() then
        if button.Enable then
            button:Enable()
        end
    elseif button.Disable then
        button:Disable()
    end
    if GameTooltip and GameTooltip.IsOwned and GameTooltip:IsOwned(button) then
        ShowUndoTooltip(button)
    end
end

-- Builds the section on the box, width wide. Called once by the box.
function Tracker.CreateSection(box, width)
    local frame = Widgets.CreateSection(box, width, { title = L.TRACKER_TITLE, lines = L.TRACKER_HELP })
    frame.Title = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    frame.Title:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    frame.Title:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    frame.Title:SetJustifyH("LEFT")
    frame.Title:SetWordWrap(false)
    Widgets.PaintText(frame.Title, "title")

    for _, key in ipairs(LINES) do
        local font = key == "What" and Style.FONTS.body or Style.FONTS.small
        local line = frame:CreateFontString(nil, "OVERLAY", font)
        if key == "Note" or key == "Hint" then
            Widgets.PaintText(line, "quiet")
        elseif key == "Items" then
            Widgets.PaintText(line, "body") -- the open ones stay as readable as the known ones
        elseif key ~= "What" then
            Widgets.PaintText(line, "title")
        end
        line:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, FIRST_LINE_Y)
        line:SetWidth(width)
        line:SetJustifyH("LEFT")
        -- UNVERIFIED NEW: SetJustifyV("TOP") keeps a cut line's first lines.
        -- Without it the text sits in the middle, which is the same while the
        -- line is as high as its text.
        if line.SetJustifyV then
            line:SetJustifyV("TOP")
        end
        line.x9LineHeight = key == "What" and LINE_HEIGHT or SMALL_LINE_HEIGHT
        line.x9MaxLines = key == "Items" and MAX_LIST or MAX_WRAP
        -- The XP line ends where the tag starts.
        line.x9Width = key == "XP" and (width - Style.SIZES.tagWidth - GAP) or width
        frame[key] = line
    end

    -- The tag hangs from the section, level with the top of the XP line.
    frame.Tag = Widgets.CreateTag(frame, "unknown")
    frame.Tag.Text:SetText("")
    frame.Tag:SetPoint("TOPRIGHT", frame, "TOPRIGHT", 0, FIRST_LINE_Y)

    -- The tooltip starts with the whole text of every line.
    frame.AddTooltipContent = function(_, addLine)
        local header = frame.Title:GetText()
        if header and header ~= "" and header ~= L.TRACKER_TITLE then
            addLine(header)
        end
        for _, key in ipairs(LINES) do
            if fullText[key] and fullText[key] ~= "" then
                addLine(fullText[key])
            end
        end
    end

    -- Hovering the section previews the current step's XP on the guard's bar
    -- (the section's tooltip stays). A step without XP previews nothing.
    Widgets.AddScript(frame, "OnEnter", function()
        hovered = true
        PreviewStep(frame)
    end)
    Widgets.AddScript(frame, "OnLeave", function()
        hovered = false
        ns.Ghost.Clear("tracker")
    end)

    frame.Skip = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Skip:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    frame.Skip:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    frame.Skip:SetText(L.TRACKER_SKIP)
    frame.Skip:SetScript("OnClick", function()
        if current then
            ns.Route.Skip(current)
        end
    end)

    -- UNVERIFIED NEW: SetMotionScriptsWhileDisabled(true) keeps the tooltip of
    -- a disabled button. Without it a greyed out Undo has no tooltip.
    frame.Undo = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Undo:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    frame.Undo:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", BUTTON_WIDTH + GAP, 0) -- its place also without Skip
    frame.Undo:SetText(L.UNDO_BUTTON)
    if frame.Undo.SetMotionScriptsWhileDisabled then
        frame.Undo:SetMotionScriptsWhileDisabled(true)
    end
    frame.Undo:SetScript("OnClick", ns.Undo.Run)
    frame.Undo:SetScript("OnEnter", ShowUndoTooltip)
    frame.Undo:SetScript("OnLeave", function()
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)

    frame.Done = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Done:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
    frame.Done:SetPoint("LEFT", frame.Undo, "RIGHT", GAP, 0)
    frame.Done:SetText(L.TRACKER_DONE)
    frame.Done:SetScript("OnClick", function()
        if current then
            ns.Route.MarkDone(current)
        end
    end)
    panel = frame
    return frame
end

-- Free levelling: the goal, what comes at the strict level right under it,
-- and the progress on the XP line. Text only.
local function FillFree(strictLevel, level)
    panel.Title:SetText(L.FREE_TITLE)
    panel.What:SetText(L.FREE_GOAL:format(strictLevel))
    panel.Note:SetText(L.FREE_THEN:format(strictLevel))
    local guard = ns.XPGuard.GetState()
    if type(guard.xp) == "number" and type(guard.xpMax) == "number" and guard.xpMax > 0 then
        panel.XP:SetText(L.FREE_PROGRESS:format(level, strictLevel, math.floor(100 * guard.xp / guard.xpMax)))
    else
        panel.XP:SetText(L.FREE_PROGRESS_LEVEL:format(level, strictLevel))
    end
end

-- Text only, so it may run in combat.
local function FillText()
    local pack = ns.Packs.GetActive()
    if not (panel and pack) then
        return
    end
    local step, also, upcoming = ns.Route.GetCurrent()
    if hovered and step ~= current then
        current = step
        PreviewStep(panel) -- the step changed under the mouse
    end
    current = step

    for _, key in ipairs(LINES) do
        panel[key]:SetText("")
    end
    fullText = {}
    panel.Tag.Text:SetText("")

    local strictLevel, level = ns.Route.GetFreeGoal()
    if strictLevel then
        FillFree(strictLevel, level)
    elseif step then
        local left = ns.Route.CountLeftInPhase(step)
        panel.Title:SetText(L.TRACKER_HEADER:format(left))
        local state = ns.Route.GetState(step)
        -- A step that lists things shows "Train 1/3" and one line per thing.
        local text, items, note = ns.Route.GetStepDetail(step)
        if state ~= "available" then
            text = L.TRACKER_STATE:format(text, L.STEP_STATES[state])
        end
        panel.What:SetText(text)
        if items then
            panel.Items:SetText(table.concat(items, NEWLINE))
        end
        if ns.Detect.IsStepDone(step) == nil then
            panel.Hint:SetText(ns.Detect.GetDoneHint(step) or "")
        end
        -- The note, and the dungeon's carry note under it.
        local carryNote = ns.Route.GetCarryNote(step)
        local noteLines = {}
        if note then
            table.insert(noteLines, L.STEP_NOTE:format(note))
        end
        if carryNote then
            table.insert(noteLines, L.STEP_CARRY:format(carryNote))
        end
        if #noteLines > 0 then
            panel.Note:SetText(table.concat(noteLines, NEWLINE))
        end
        local where = Tracker.GetWhere(step, pack)
        if where then
            panel.Where:SetText(L.TRACKER_WHERE:format(where))
        end
        panel.Why:SetText(Tracker.GetWhyText(step, pack))
        local xpText, status = Tracker.GetXPText(step)
        panel.XP:SetText(xpText)
        if status then
            panel.Tag:SetStatus(status)
        end
        if #also > 0 then
            panel.Also:SetText(L.TRACKER_ALSO:format(JoinNames(also, MAX_ALSO)))
            fullText.Also = L.TRACKER_ALSO:format(JoinNames(also, #also))
        end
    else
        local allClosed = true
        for _, routeStep in ipairs(ns.Route.GetSteps()) do
            if not ns.Route.IsClosed(routeStep) then
                allClosed = false
            end
        end
        panel.Title:SetText(L.TRACKER_TITLE)
        panel.What:SetText(allClosed and L.TRACKER_ALL_DONE or L.TRACKER_NONE)
    end
    if #upcoming > 0 then
        panel.Next:SetText(L.TRACKER_NEXT:format(JoinNames(upcoming, #upcoming)))
    end
    for _, key in ipairs(LINES) do
        fullText[key] = fullText[key] or panel[key]:GetText()
    end
end

-- Stacks the lines under the title, each wrapped to its width and at most
-- MAX_WRAP lines high, leaves the empty ones out, puts the tag level with the
-- XP line and sizes the section to fit, with a row for the buttons. Outside combat only: in a fight the text changes in place and the end
-- of the fight lays it out again.
local function Layout()
    if InCombatLockdown() or not panel then
        return
    end
    local y = FIRST_LINE_Y
    for _, key in ipairs(LINES) do
        local line = panel[key]
        local text = line:GetText()
        if text == nil or text == "" then
            line:Hide()
        else
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", panel, "TOPLEFT", 0, y)
            if key == "XP" then
                panel.Tag:ClearAllPoints()
                panel.Tag:SetPoint("TOPRIGHT", panel, "TOPRIGHT", 0, y)
            end
            local height = Widgets.FitWrapped(line, line.x9Width, line.x9LineHeight, line.x9MaxLines)
            line:Show()
            y = y - height - LINE_GAP
        end
    end
    panel:SetHeight(-y + GAP + BUTTON_HEIGHT)
end

-- Whether the section is part of the box now. Nothing to show without a pack,
-- or with a route of no steps: the Route tab says why.
function Tracker.IsWanted()
    return panel ~= nil and ns.Box.IsOn("nextStep") and ns.Packs.GetActive() ~= nil and #ns.Route.GetSteps() > 0
end

-- Shows or hides the section and its buttons. Does nothing in combat: the end
-- of the fight calls it again.
local function ApplySettings()
    if InCombatLockdown() or not panel then
        return
    end
    local wanted = Tracker.IsWanted()
    FillText()
    RefreshUndo()
    if current then
        panel.Skip:Show()
    else
        panel.Skip:Hide()
    end
    if current and ns.Detect.IsStepDone(current) == nil then
        panel.Done:Show()
    else
        panel.Done:Hide()
    end
    Layout()
    if wanted then
        panel:Show()
    else
        panel:Hide()
    end
    if not panel:IsVisible() then -- its toggle, or the whole box
        hovered = false
        ns.Ghost.Clear("tracker")
    end
    ns.GuardDisplay.Refit()
end
Tracker.Refresh = ApplySettings

local function Update()
    if InCombatLockdown() then
        FillText()
    else
        ApplySettings()
    end
end

ns.XPGuard.OnEnterWorld(ApplySettings)
ns.On("PLAYER_REGEN_ENABLED", ApplySettings)
ns.Route.OnChange(Update)
ns.XPGuard.OnChange(Update)
ns.Packs.OnNameLoaded(Update)
ns.Undo.OnChange(RefreshUndo)
ns.Locate.OnChange(Update) -- the "Where" line follows the quest log and the zone
