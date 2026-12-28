-- The twink card: one full-screen picture of the character, its set, its
-- headroom and how complete the plan is, made to be screenshotted. Opened by
-- /x9 card or the Gear tab's button, never by itself. Escape or a click on
-- the background closes it. It is not hidden when a fight starts (hiding a
-- frame in combat is forbidden): it stays until the player presses Escape.
-- While the turn-in warning shows it cannot be opened.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS = Style.SIZES, Style.SPACE, Style.COLORS

ns.TwinkCard = {}

local CARD_NAME = "DressedToTheX9sTwinkCard"
local WIDTH, HEIGHT = SIZES.cardWidth, SIZES.cardHeight
local MODEL_WIDTH = SIZES.cardModelWidth
local PADDING = SPACE.l
local MAX_PICKS = SIZES.cardMaxPicks

local card -- nil before the first try, false when it could not be built
local parts = {}

-- UNVERIFIED UI11: UnitName("player") returns the character's name as a plain
-- value outside combat. A secret or missing name is left out.
local function GetPlayerName()
    if type(UnitName) ~= "function" or InCombatLockdown() then
        return nil
    end
    local called, name = pcall(UnitName, "player")
    if called and not ns.IsSecret(name) and type(name) == "string" and name ~= "" then
        return name
    end
    return nil
end

-- UNVERIFIED UI13: a frame with SetFrameStrata("FULLSCREEN_DIALOG") and
-- SetAllPoints(UIParent) covers the screen. Returns the frame, or nil: the
-- card is then a large centred window.
local function CreateFullScreen()
    local frame = CreateFrame("Frame", CARD_NAME, UIParent)
    if not frame.SetAllPoints then
        return nil
    end
    frame:SetAllPoints(UIParent)
    if frame.SetFrameStrata then
        pcall(frame.SetFrameStrata, frame, "FULLSCREEN_DIALOG")
    end
    local background = frame:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", frame, "TOPLEFT", 0, 0)
    background:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    Widgets.PaintTexture(background, "panelBackground", Style.ALPHA.cardBackground)
    frame:EnableMouse(true)
    frame:SetScript("OnMouseUp", function()
        Widgets.AfterCombat(CARD_NAME, function()
            frame:Hide()
        end)
    end)
    table.insert(UISpecialFrames, CARD_NAME)
    return frame
end

local function Build()
    local holder = CreateFullScreen()
    local layout
    if holder then
        layout = CreateFrame("Frame", nil, holder)
        layout:SetSize(WIDTH, HEIGHT)
        layout:SetPoint("CENTER", holder, "CENTER", 0, 0)
        Widgets.AddPanelLook(layout)
        layout:EnableMouse(true) -- a click on the card itself does not close it
    else
        holder = Widgets.CreateWindow(CARD_NAME, "twinkCard", L.CARD_TITLE, WIDTH, HEIGHT)
        layout = holder.Content
    end
    holder:Hide()

    parts.model = Widgets.CreateModel(layout)
    if parts.model then
        parts.model:SetPoint("TOPLEFT", layout, "TOPLEFT", PADDING, -PADDING)
        parts.model:SetSize(MODEL_WIDTH, SIZES.cardModelHeight)
    end
    -- Without a model the right column takes the whole card, centred.
    local column = CreateFrame("Frame", nil, layout)
    if parts.model then
        column:SetPoint("TOPLEFT", layout, "TOPLEFT", PADDING + MODEL_WIDTH + PADDING, -PADDING)
    else
        column:SetPoint("TOPLEFT", layout, "TOPLEFT", PADDING, -PADDING)
    end
    column:SetPoint("BOTTOMRIGHT", layout, "BOTTOMRIGHT", -PADDING, PADDING)
    local justify = parts.model and "LEFT" or "CENTER"

    local function AddText(font, anchor, gap)
        local text = column:CreateFontString(nil, "OVERLAY", font)
        if anchor then
            text:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -(gap or 0))
        else
            text:SetPoint("TOPLEFT", column, "TOPLEFT", 0, 0)
        end
        text:SetPoint("RIGHT", column, "RIGHT", 0, 0)
        text:SetJustifyH(justify)
        text:SetWordWrap(false)
        return text
    end

    parts.name = AddText(Style.GetFont("huge"))
    Widgets.PaintText(parts.name, "title")
    parts.plan = AddText(Style.FONTS.small, parts.name, SPACE.xxs)
    Widgets.PaintText(parts.plan, "title")

    -- The set: ring, title, buttons to switch it, and the picks as icons.
    parts.setRow = CreateFrame("Frame", nil, column)
    parts.setRow:SetPoint("TOPLEFT", parts.plan, "BOTTOMLEFT", 0, -SPACE.l)
    parts.setRow:SetPoint("RIGHT", column, "RIGHT", 0, 0)
    parts.setRow:SetHeight(SIZES.ringSize)
    parts.ring = Widgets.CreateRing(parts.setRow)
    parts.ring:SetPoint("LEFT", parts.setRow, "LEFT", 0, 0)
    parts.setTitle = parts.setRow:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
    parts.setTitle:SetPoint("LEFT", parts.ring, "RIGHT", SPACE.m, 0)
    Widgets.PaintText(parts.setTitle, "title")
    parts.setButtons = {}
    parts.picksRow = CreateFrame("Frame", nil, column)
    parts.picksRow:SetPoint("TOPLEFT", parts.setRow, "BOTTOMLEFT", 0, -SPACE.s)
    parts.picksRow:SetPoint("RIGHT", column, "RIGHT", 0, 0)
    parts.picksRow:SetHeight(SIZES.iconSlot)
    parts.picks = {}
    for index = 1, MAX_PICKS do
        local button = Widgets.CreateItemButton(parts.picksRow, SIZES.iconSlot)
        button:SetPoint("TOPLEFT", parts.picksRow, "TOPLEFT", (index - 1) * (SIZES.iconSlot + SPACE.xs), 0)
        button:Hide()
        parts.picks[index] = button
    end

    -- The headroom.
    parts.headroomLabel = AddText(Style.FONTS.title, parts.picksRow, SPACE.l)
    parts.headroomLabel:SetText(L.CARD_HEADROOM)
    Widgets.PaintText(parts.headroomLabel, "title")
    parts.bar = Widgets.CreateBar(column)
    parts.bar:SetPoint("TOPLEFT", parts.headroomLabel, "BOTTOMLEFT", 0, -SPACE.xs)
    parts.bar:SetPoint("RIGHT", column, "RIGHT", 0, 0)
    parts.bar:SetHeight(SIZES.barHeight)
    parts.headroom = AddText(Style.GetFont("huge"), parts.bar, SPACE.xs)
    parts.toTarget = AddText(Style.FONTS.body, parts.headroom, SPACE.xxs)

    -- The completion counts.
    parts.completionLabel = AddText(Style.FONTS.title, parts.toTarget, SPACE.l)
    parts.completionLabel:SetText(L.CARD_COMPLETION)
    Widgets.PaintText(parts.completionLabel, "title")
    parts.steps = AddText(Style.FONTS.body, parts.completionLabel, SPACE.xs)
    parts.gear = AddText(Style.FONTS.body, parts.steps)
    parts.ready = AddText(Style.FONTS.body, parts.gear)

    -- The footer: help line, then the addon, its version and the data date.
    parts.help = layout:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    parts.help:SetPoint("BOTTOMLEFT", layout, "BOTTOMLEFT", PADDING, PADDING + SIZES.lineHeight)
    parts.help:SetPoint("RIGHT", layout, "RIGHT", -PADDING, 0)
    parts.help:SetJustifyH(justify)
    parts.help:SetText(L.CARD_HELP)
    parts.help:SetTextColor(COLORS.quiet.r, COLORS.quiet.g, COLORS.quiet.b)
    parts.footer = layout:CreateFontString(nil, "OVERLAY", Style.FONTS.disabled)
    parts.footer:SetPoint("BOTTOMLEFT", layout, "BOTTOMLEFT", PADDING, PADDING)
    parts.footer:SetPoint("RIGHT", layout, "RIGHT", -PADDING, 0)
    parts.footer:SetJustifyH(justify)
    return holder
end

local function GetSelectedSet(pack)
    local saved = Widgets.GetSaved("mainWindow").gearSet
    local first
    for _, set in ipairs(ns.Gear.GetGearSets(pack)) do
        first = first or set
        if set.id == saved then
            return set
        end
    end
    return first
end

local function Fill()
    local pack = ns.Packs.GetActive()
    local guard = ns.XPGuard.GetState()
    local name = GetPlayerName()
    local level = guard.level and L.CARD_LEVEL:format(guard.level) or ""
    parts.name:SetText(name and L.CARD_NAME_LEVEL:format(name, level) or level)
    if pack then
        parts.plan:SetText(L.CARD_PLAN:format(pack.title, pack.targetLevel))
    elseif guard.target then
        parts.plan:SetText(L.CARD_NO_PLAN_TARGET:format(guard.target))
    else
        parts.plan:SetText(L.CARD_NO_PLAN)
    end

    -- The set.
    local set = pack and GetSelectedSet(pack)
    if set then
        local progress = ns.Gear.GetSetProgress(set.id)
        local flags = {}
        for index, entry in ipairs(progress.slots) do
            table.insert(flags, entry.collected)
            local button = parts.picks[index]
            if button then
                local info = ns.Packs.GetItemInfo(entry.pick.id)
                button:SetItem(entry.pick.id, info and ns.GearTab.GetQualityColor(info.quality))
                button:SetState(ns.Gear.GetItemState(entry.pick.id))
                button:Show()
            end
        end
        for index = #progress.slots + 1, MAX_PICKS do
            parts.picks[index]:Hide()
        end
        parts.ring:SetProgress(flags)
        parts.setTitle:SetText(L.CARD_SET:format(set.title, progress.collected, progress.total))
        parts.setRow:Show()
        parts.picksRow:Show()
    else
        parts.setRow:Hide()
        parts.picksRow:Hide()
    end

    -- Set buttons on the card switch the selected set.
    local sets = ns.Gear.GetGearSets(pack)
    local x = 0
    for index, entry in ipairs(sets) do
        local button = parts.setButtons[index]
        if not button then
            button = CreateFrame("Button", nil, parts.setRow, "UIPanelButtonTemplate")
            button:SetScript("OnClick", function(self)
                if InCombatLockdown() then
                    return
                end
                Widgets.GetSaved("mainWindow").gearSet = self.setID
                Fill()
            end)
            parts.setButtons[index] = button
        end
        button.setID = entry.id
        button:SetText(entry.title)
        local width = Widgets.FitButton(button, { entry.title }, SIZES.cardSetButtonWidth)
        button:ClearAllPoints()
        button:SetPoint("RIGHT", parts.setRow, "RIGHT", -x, 0)
        x = x + width + SPACE.xs
        button:Show()
    end
    for index = #sets + 1, #parts.setButtons do
        parts.setButtons[index]:Hide()
    end

    -- The headroom, with the guard display's own marks and words.
    if guard.state == "hidden" then
        parts.bar:SetValue(0, 1)
        parts.bar:SetMarks(nil)
        parts.headroom:SetText(L.CARD_HIDDEN)
        parts.headroom:SetTextColor(COLORS.body.r, COLORS.body.g, COLORS.body.b)
        parts.toTarget:SetText("")
    else
        parts.bar:SetValue(guard.xp, guard.xpMax)
        parts.bar:SetState(guard.state == "pastTarget" and "hardReserve" or guard.state)
        parts.bar.Text:SetText(L.CARD_BAR:format(guard.xp, guard.xpMax))
        parts.bar:SetMarks(ns.GuardDisplay.GetMarks(guard))
        local _, second = ns.GuardDisplay.GetLines(guard)
        local style = Style.GUARD_STATES[guard.state]
        local color = (guard.state == "pastTarget" and COLORS.danger) or (style and style.color) or COLORS.body
        parts.headroom:SetText(guard.headroom and L.CARD_HEADROOM_VALUE:format(guard.headroom, style.word) or second)
        parts.headroom:SetTextColor(color.r, color.g, color.b)
        local toTarget = ns.XPGuard.GetXPToTarget and ns.XPGuard.GetXPToTarget(guard)
        if guard.state == "belowTarget" and toTarget then
            parts.toTarget:SetText(L.CARD_TO_TARGET:format(guard.level, toTarget, guard.target))
        else
            parts.toTarget:SetText("")
        end
    end

    -- The completion counts.
    if pack then
        local steps, done = ns.Route.GetSteps(), 0
        for _, step in ipairs(steps) do
            if ns.Route.IsDone(step) then
                done = done + 1
            end
        end
        local items = ns.Gear.GetItems(ns.Profile.Get().sets)
        local collected = 0
        for _, item in ipairs(items) do
            local state = ns.Gear.GetItemState(item.id)
            if state == "equipped" or state == "owned" or state == "bank" then
                collected = collected + 1
            end
        end
        local readiness = ns.Prep.GetReadiness()
        parts.steps:SetText(L.CARD_STEPS:format(done, #steps))
        parts.gear:SetText(L.CARD_GEAR:format(collected, #items))
        parts.ready:SetText(L.CARD_READY:format(readiness.ready, readiness.required))
        parts.completionLabel:Show()
    else
        parts.steps:SetText("")
        parts.gear:SetText("")
        parts.ready:SetText("")
        parts.completionLabel:Hide()
    end

    local footer = L.CARD_FOOTER:format(L.ADDON_TITLE, ns.version)
    if pack and pack.dataDate then
        footer = footer .. L.CARD_FOOTER_DATE:format(pack.dataDate)
    end
    parts.footer:SetText(footer)
end

-- Opens the card, now or after the fight. Not while the turn-in warning shows.
function ns.TwinkCard.Open()
    local warning = _G.DressedToTheX9sTurnInWarning
    if warning and warning:IsShown() then
        print(L.CARD_BLOCKED)
        return
    end
    if not Widgets.IsSupported() then
        return
    end
    Widgets.AfterCombat(CARD_NAME, function()
        if card == nil then
            card = false -- one try: a failed build is not repeated
            card = Build() or false
        end
        if not card then
            return
        end
        Fill()
        card:Show()
        Widgets.Fade(card, 0, 1, Style.TIMING.cardFade)
    end)
end
