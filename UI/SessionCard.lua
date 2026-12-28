-- The "where you left off" card: after a login (not a reload), what the last
-- session did and the next three steps of the plan. Core\Session.lua keeps
-- the numbers. It is information only: it holds nothing back and confirms
-- nothing. While "Finish setup" was not pressed, a plan in use still gets the
-- card, with a line that says so. It opens left of the guard display and sits
-- in the LOW strata: the guard display, the compact strip (both MEDIUM) and the warnings are drawn
-- over it wherever they or the card are dragged, so it never covers them. It
-- is never shown or hidden in a fight: a login into a fight shows it when the
-- fight ends. /x9 last shows it again.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE = Style.SIZES, Style.SPACE

local WIDTH = SIZES.sessionWidth
local PADDING = Widgets.PANEL_PADDING
local TEXT_WIDTH = WIDTH - 2 * PADDING

local SessionCard = {}
ns.SessionCard = SessionCard

local panel -- nil before the first try, false when it could not be built
local wanted = false

local function CreateCard()
    local frame = Widgets.CreatePanel("session", nil, { title = L.SESSION_TITLE, lines = L.SESSION_HELP })
    frame:SetWidth(WIDTH)
    frame:SetDefaultPoint("TOP", UIParent, "TOP", SIZES.sessionDefaultX, SIZES.sessionDefaultY)
    if frame.SetFrameStrata then
        frame:SetFrameStrata("LOW")
    end

    frame.Text = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    frame.Text:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -SPACE.xs)
    frame.Text:SetJustifyH("LEFT")
    if frame.Text.SetJustifyV then
        frame.Text:SetJustifyV("TOP")
    end

    frame.Close = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Close:SetText(L.UI_CLOSE)
    frame.Close:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, PADDING)

    frame.Open = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    frame.Open:SetText(L.SESSION_OPEN)
    frame.Open:SetPoint("RIGHT", frame.Close, "LEFT", -SPACE.xs, 0)
    return frame
end

-- The card's lines, as one text. Also used by /x9 last when the panel
-- cannot be built.
function SessionCard.GetLines()
    local summary = ns.Session.GetSummary()
    local lines = {}
    local previous = summary.previous
    if previous then
        local day = date and date(L.SESSION_DATE_FORMAT, previous.at) or L.UNKNOWN
        if not previous.samePlan then
            table.insert(lines, L.SESSION_LAST_OTHER:format(day))
        else
            table.insert(lines, L.SESSION_LAST:format(day, previous.done))
            if previous.startLevel and previous.level and previous.level > previous.startLevel then
                table.insert(lines, L.SESSION_LEVELS:format(previous.startLevel, previous.level))
            end
        end
    else
        table.insert(lines, L.SESSION_FIRST)
    end
    if not summary.hasPlan then
        table.insert(lines, L.SESSION_NO_PLAN)
    elseif summary.freeGoal then
        table.insert(lines, L.SESSION_NEXT)
        table.insert(lines, L.SESSION_STEP:format(1, L.FREE_GOAL:format(summary.freeGoal)))
    elseif #summary.next == 0 then
        table.insert(lines, L.SESSION_NOTHING_OPEN)
    else
        table.insert(lines, L.SESSION_NEXT)
        for index, step in ipairs(summary.next) do
            table.insert(lines, L.SESSION_STEP:format(index, ns.Undo.Short(ns.Route.GetStepText(step), SIZES.sessionStepBytes)))
        end
    end
    if summary.setupOpen then
        table.insert(lines, L.SESSION_SETUP_OPEN)
    end
    return lines
end

local function Apply()
    if InCombatLockdown() then
        return
    end
    if not wanted then
        if panel then
            panel:Hide()
        end
        return
    end
    if panel == nil then
        panel = false -- one try: a failed build is not repeated
        panel = Widgets.IsSupported() and CreateCard() or false
        if panel then
            panel.Close:SetScript("OnClick", function()
                wanted = false
                Apply()
            end)
            panel.Open:SetScript("OnClick", function()
                wanted = false
                Apply()
                ns.MainWindow.Show("route")
            end)
        end
    end
    if not panel then
        return
    end
    panel.Text:SetText(table.concat(SessionCard.GetLines(), "\n"))
    local textHeight = Widgets.FitWrapped(panel.Text, TEXT_WIDTH, SIZES.lineHeight, SIZES.sessionMaxLines)
    local _, buttonHeight = Widgets.FitButton(panel.Close, { L.UI_CLOSE }, TEXT_WIDTH / 2)
    Widgets.FitButton(panel.Open, { L.SESSION_OPEN }, TEXT_WIDTH / 2)
    panel:SetHeight(2 * PADDING + Widgets.PANEL_TITLE_HEIGHT + textHeight + buttonHeight + 2 * SPACE.xs)
    panel:Show()
end

-- Shows the card now (/x9 last). Without the panel the lines go to chat.
function SessionCard.Show()
    wanted = true
    Apply()
    if not panel then
        print(L.SESSION_TITLE)
        for _, line in ipairs(SessionCard.GetLines()) do
            print(line)
        end
    end
end

ns.Session.OnLogin(function()
    if ns.Session.IsCardOn() and ns.Session.GetSummary().hasPlan then
        wanted = true
        Apply()
    end
end)

-- Step detection runs a moment after login: the open card follows it.
ns.Route.OnChange(function()
    if wanted and panel and panel:IsShown() then
        Apply()
    end
end)

ns.On("PLAYER_REGEN_ENABLED", Apply)
