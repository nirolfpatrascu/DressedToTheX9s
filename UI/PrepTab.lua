-- Fills the Prep tab and owns its page. A view choice switches between the
-- Ready check (UI\ReadyView.lua, the default) and the List: profession
-- targets and the checklist of consumables, ammunition, pet food, buffs and
-- camp buffs. The chosen view is saved. Shows a small reminder when a
-- battleground queue is ready while checklist rows are open.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets

local SIZES, SPACE = Style.SIZES, Style.SPACE
local ROW_HEIGHT = SIZES.rowHeight
local REFRESH_SECONDS = Style.TIMING.prepRefresh -- time left on buffs, while the tab is open
local REMINDER_WIDTH = SIZES.reminderWidth
local REMINDER_LINE = SIZES.lineHeight
local REMINDER_MAX_LINES = SIZES.reminderMaxLines
local PADDING = SPACE.s
local SECONDS_PER_MINUTE = 60

local VIEWS = { "ready", "list" }
local TOP_HEIGHT = SIZES.tabTopHeight

local page, list, viewChoice, readyView
local tried = false
local isOpen = false
local ticker
local reminder
local view = "ready"

ns.PrepTab = {}

--------------------------------------------------------------------------------
-- Rows
--------------------------------------------------------------------------------

local function GetItemName(itemID)
    local info = ns.Packs.GetItemInfo(itemID)
    return info and info.name or L.ITEM_ID:format(itemID), info and info.icon
end

-- The name and the right-hand text of a checklist row.
local function Describe(row)
    if row.item then
        local name = GetItemName(row.item)
        return name, L.PREP_COUNT:format(row.have and tostring(row.have) or L.UNKNOWN, row.wanted)
    end
    local name = ns.Packs.GetSpellName(row.spell) or L.SPELL_ID:format(row.spell)
    if row.active == nil then
        return name, L.UNKNOWN
    elseif not row.active then
        return name, L.PREP_BUFF_OFF
    elseif row.timeLeft then
        return name, L.PREP_BUFF_TIME:format(math.ceil(row.timeLeft / SECONDS_PER_MINUTE))
    end
    return name, L.PREP_BUFF_ON
end

-- The ready check names its open rows with the same words.
ns.PrepTab.Describe = Describe

local function InitHeader(row, entry)
    row:SetHeader(true)
    row:SetIcon(nil)
    row:SetLeftColor(Style.COLORS.title)
    row:SetLeft(entry.text)
    row:SetRight("")
end

local function InitProfession(row, entry)
    local data = entry.data
    row:SetIcon(nil)
    row:SetLeftColor(nil)
    row:SetLeft(data.name or ns.Route.GetSkillName(data.skillLine))
    if not data.target then
        row:SetRight("")
    elseif data.rank then
        row:SetRight(L.PREP_SKILL:format(data.rank, data.target, data.targetLevel))
    else
        row:SetRight(L.PREP_SKILL_TARGET:format(data.target, data.targetLevel))
    end
end

local function InitCheck(row, entry)
    local data = entry.data
    local name, right = Describe(data)
    local icon = data.item and select(2, GetItemName(data.item)) or nil
    row:SetIcon(icon)
    row:SetLeftColor(data.done and Style.COLORS.good or nil)
    row:SetLeft((data.done and L.PREP_MARK_DONE or L.PREP_MARK_OPEN):format(name))
    row:SetRight(right)
end

local INIT_BY_KIND = { header = InitHeader, profession = InitProfession, check = InitCheck }

local function InitRow(row, entry)
    row:SetTag(nil)
    INIT_BY_KIND[entry.kind](row, entry)
end

local function BuildEntries()
    local entries = {}
    local professions = ns.Prep.GetProfessions()
    if #professions > 0 then
        table.insert(entries, { kind = "header", text = L.PREP_PROFESSIONS })
        for _, data in ipairs(professions) do
            table.insert(entries, { kind = "profession", data = data })
        end
    end
    for _, listName in ipairs(ns.Prep.LISTS) do
        local rows = ns.Prep.GetList(listName)
        if #rows > 0 then
            table.insert(entries, { kind = "header", text = L.PREP_LISTS[listName] })
            for _, data in ipairs(rows) do
                table.insert(entries, { kind = "check", data = data })
            end
        end
    end
    return entries
end

-- Rows are shown and hidden here, so a refresh waits until the fight is over.
local function Refresh()
    if not (page and isOpen) or InCombatLockdown() then
        return
    end
    local pack = ns.Packs.GetActive()
    local empty = not pack or (not ns.Prep.HasPrep() and #ns.Prep.GetEnchants() == 0)
    page.Placeholder:SetText(pack and L.PREP_EMPTY or L.PREP_NO_PACK)
    if empty then
        page.Placeholder:Show()
        list:Hide()
        viewChoice:Hide()
        if readyView then
            readyView:Hide()
        end
        return
    end
    page.Placeholder:Hide()
    viewChoice:Show()
    viewChoice:SetValue(view)
    if view == "ready" and readyView then
        list:Hide()
        readyView:Show()
        readyView:Refresh()
        return
    end
    if readyView then
        readyView:Hide()
    end
    list:Show()
    list:SetData(BuildEntries())
end

-- The saved view, or the ready check.
local function GetSavedView()
    local saved = Widgets.GetSaved("mainWindow").prepView
    for _, id in ipairs(VIEWS) do
        if id == saved then
            return id
        end
    end
    return "ready"
end

local function StopTicker()
    if ticker then
        ticker:Cancel()
        ticker = nil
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

    page = ns.MainWindow.GetTabFrame("prep")

    viewChoice = Widgets.CreateChoiceButton(page, function(value)
        view = value
        Widgets.GetSaved("mainWindow").prepView = value
        Refresh()
    end)
    viewChoice:SetSize(SIZES.viewButtonWidth, SIZES.buttonHeight)
    viewChoice:SetPoint("TOPRIGHT", page, "TOPRIGHT", 0, 0)
    local options = {}
    for _, id in ipairs(VIEWS) do
        table.insert(options, { value = id, text = L.PREP_VIEWS[id] })
    end
    viewChoice:SetOptions(options)
    Widgets.FitButton(viewChoice, { L.PREP_VIEWS.ready, L.PREP_VIEWS.list }, SIZES.holdButtonWidth)

    list = Widgets.CreateList(page, ROW_HEIGHT, InitRow)
    list:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
    list:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)

    -- The ready check, of its own file, built now that every file is loaded.
    readyView = ns.ReadyView and ns.ReadyView.Create(page)
    if readyView then
        readyView:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -TOP_HEIGHT)
        readyView:SetPoint("BOTTOMRIGHT", page, "BOTTOMRIGHT", 0, 0)
        readyView:Hide()
    end
    view = GetSavedView()
    if view == "ready" and not readyView then
        view = "list"
    end

    page:SetScript("OnShow", function()
        isOpen = true
        Refresh()
        StopTicker()
        if C_Timer and C_Timer.NewTicker then
            ticker = C_Timer.NewTicker(REFRESH_SECONDS, Refresh)
        end
    end)
    page:SetScript("OnHide", function()
        isOpen = false
        StopTicker()
    end)
end

--------------------------------------------------------------------------------
-- Queue reminder
--------------------------------------------------------------------------------

local function CreateReminder()
    local frame = Widgets.CreatePanel("prepReminder", nil,
        { title = L.PREP_REMINDER_TITLE, lines = L.PREP_REMINDER_HELP })
    frame:SetSize(REMINDER_WIDTH, PADDING * 2 + (REMINDER_MAX_LINES + 2) * REMINDER_LINE + SIZES.buttonHeight)
    frame:SetDefaultPoint("CENTER", UIParent, "CENTER", 0, 0)

    frame.Lines = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    frame.Lines:SetPoint("TOPLEFT", frame.Title, "BOTTOMLEFT", 0, -PADDING)
    frame.Lines:SetPoint("RIGHT", frame, "RIGHT", -PADDING, 0)
    frame.Lines:SetJustifyH("LEFT")

    local close = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    close:SetSize(SIZES.closeButtonWidth, SIZES.buttonHeight)
    close:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PADDING, PADDING)
    close:SetText(L.UI_CLOSE)
    close:SetScript("OnClick", function()
        Widgets.AfterCombat("prepReminder", function()
            frame:Hide()
        end)
    end)
    return frame
end

local function ShowReminder(openRows)
    if not Widgets.IsSupported() then
        return
    end
    Widgets.AfterCombat("prepReminder", function()
        reminder = reminder or CreateReminder()
        local lines = {}
        for index, row in ipairs(openRows) do
            if index > REMINDER_MAX_LINES then
                table.insert(lines, L.PREP_REMINDER_MORE:format(#openRows - REMINDER_MAX_LINES))
                break
            end
            local name, right = Describe(row)
            table.insert(lines, L.PREP_REMINDER_LINE:format(name, right))
        end
        reminder.Lines:SetText(table.concat(lines, "\n"))
        reminder:Show()
    end)
end

ns.XPGuard.OnEnterWorld(FillTab)
ns.On("PLAYER_REGEN_ENABLED", function()
    FillTab()
    Refresh()
end)
ns.On("BAG_UPDATE_DELAYED", Refresh)
ns.Prep.OnChange(Refresh)
ns.Prep.OnQueueReady(ShowReminder)
ns.Route.OnChange(Refresh)
ns.Packs.OnNameLoaded(Refresh)
