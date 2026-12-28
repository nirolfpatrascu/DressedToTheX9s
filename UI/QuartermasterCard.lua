-- The Quartermaster card: on any character, what the player's other
-- characters still need that this one could make, buy or send
-- (Core\Quartermaster.lua). After a login it shows once when another
-- character needs something; /x9 quartermaster shows it at any time, with
-- this character's own list first. Information only, MEDIUM strata, never
-- shown or hidden in a fight.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE = Style.SIZES, Style.SPACE

local WIDTH = SIZES.quartermasterWidth
local PADDING = Widgets.PANEL_PADDING
local TEXT_WIDTH = WIDTH - 2 * PADDING

local QuartermasterCard = {}
ns.QuartermasterCard = QuartermasterCard

local panel -- nil before the first try, false when it could not be built
local wanted = false
local withSelf = false

local function ItemName(itemID)
    local info = ns.Packs.GetItemInfo(itemID)
    return info and info.name or L.FIND_ITEM_UNNAMED:format(itemID)
end

-- One need as a line, with what this character has for it in words.
local function NeedLine(need, isSelf)
    local line
    if need.kind == "bags" then
        return L.QM_BAGS:format(need.count)
    elseif need.kind == "craft" then
        line = need.profession and L.QM_CRAFT:format(ItemName(need.item), need.profession)
            or L.QM_CRAFT_ANY:format(ItemName(need.item))
    elseif need.kind == "buy" then
        line = L.QM_BUY:format(ItemName(need.item))
    else
        line = L.QM_SEND:format(need.count or 1, ItemName(need.item))
    end
    if isSelf then
        return line
    end
    local carried, rank = ns.Quartermaster.GetOwn(need)
    if need.kind == "craft" and rank then
        line = line .. " " .. L.QM_OWN_RANK:format(need.profession, rank)
    end
    if carried and carried > 0 then
        line = line .. " " .. L.QM_OWN_CARRIED:format(carried)
    end
    return line
end

-- Every line of the card.
function QuartermasterCard.GetLines(includeSelf)
    local lines = {}
    for _, list in ipairs(ns.Quartermaster.GetLists(includeSelf)) do
        local day = list.at and date and date(L.SESSION_DATE_FORMAT, list.at) or L.UNKNOWN
        local header = (list.isSelf and L.QM_HEADER_SELF or L.QM_HEADER):format(list.name, list.title or L.UNKNOWN, day)
        if list.otherRealm then
            header = header .. " " .. L.QM_OTHER_REALM:format(list.realm)
        end
        if list.otherFaction then
            header = header .. " " .. L.QM_OTHER_FACTION
        end
        table.insert(lines, header)
        for _, need in ipairs(list.needs) do
            table.insert(lines, L.QM_LINE:format(NeedLine(need, list.isSelf)))
        end
    end
    if #lines == 0 then
        table.insert(lines, L.QM_EMPTY)
    end
    return lines
end

local function CreateCard()
    local frame = Widgets.CreatePanel("quartermaster", nil, { title = L.QM_TITLE, lines = L.QM_HELP })
    frame:SetWidth(WIDTH)
    frame:SetDefaultPoint("TOP", UIParent, "TOP", SIZES.quartermasterDefaultX, SIZES.sessionDefaultY)
    if frame.SetFrameStrata then
        frame:SetFrameStrata("MEDIUM")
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
    -- The tooltip has every line, also the ones the card had no room for.
    frame.AddTooltipContent = function(_, addLine)
        for _, line in ipairs(QuartermasterCard.GetLines(withSelf)) do
            addLine(line)
        end
    end
    return frame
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
        end
    end
    if not panel then
        return
    end
    local lines = QuartermasterCard.GetLines(withSelf)
    local shown = {}
    for index = 1, math.min(#lines, SIZES.quartermasterMaxRows) do
        shown[index] = lines[index]
    end
    if #lines > #shown then
        table.insert(shown, L.QM_MORE:format(#lines - #shown))
    end
    panel.Text:SetText(table.concat(shown, "\n"))
    local textHeight = Widgets.FitWrapped(panel.Text, TEXT_WIDTH, SIZES.lineHeight, SIZES.quartermasterMaxLines)
    local _, buttonHeight = Widgets.FitButton(panel.Close, { L.UI_CLOSE }, TEXT_WIDTH / 2)
    panel:SetHeight(2 * PADDING + Widgets.PANEL_TITLE_HEIGHT + textHeight + buttonHeight + 2 * SPACE.xs)
    panel:Show()
end

-- Shows the card now, with this character's own list (/x9 quartermaster),
-- and prints every line to chat when the panel cannot be built.
function QuartermasterCard.Show()
    wanted, withSelf = true, true
    Apply()
    if not panel then
        QuartermasterCard.Print()
    end
end

-- Every line, in chat (/x9 quartermaster print).
function QuartermasterCard.Print()
    print(L.QM_TITLE)
    for _, line in ipairs(QuartermasterCard.GetLines(true)) do
        print(line)
    end
end

ns.Session.OnLogin(function()
    if ns.Quartermaster.IsCardOn() and #ns.Quartermaster.GetLists(false) > 0 then
        wanted, withSelf = true, false
        Apply()
    end
end)

local function Follow()
    if wanted and panel and panel:IsShown() then
        Apply()
    end
end

ns.Quartermaster.OnChange(Follow)
ns.On("ITEM_DATA_LOAD_RESULT", Follow) -- names load a moment after they are asked for
ns.On("PLAYER_REGEN_ENABLED", Apply)
