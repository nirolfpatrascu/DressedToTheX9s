-- Report a bug (/x9 bug, and the button in the main window's title bar): the
-- player writes what went wrong, sees what the report adds, and "Create
-- report" makes one plain-text block, selected for Ctrl+C, with one sentence
-- on where to paste it. The last reports are kept in the saved variables and
-- can be deleted.
--
-- What the report adds, and nothing else: addon version, game build,
-- language, class, race, level, active pack, current step ID, theme, open
-- tab and the last errors of this addon. Never the character's name, realm,
-- guild, account or any chat text. Nothing is sent anywhere: the player
-- copies the text. The window opens only when the player asks for it.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS, ALPHA = Style.SIZES, Style.SPACE, Style.COLORS, Style.ALPHA

local BugReport = {}
ns.BugReport = BugReport

local MAX_REPORTS = 10
local WINDOW_NAME = "DressedToTheX9sBugReport"
local SAVED_NAME = "bugReport"
local LABEL_HEIGHT = SIZES.lineHeight + SPACE.xxs
local GAP = SPACE.s

local window
local pages = {}
local modeButtons = {}
local wordsBox, infoText, reportBox, reportHint, savedBox, savedHint, savedNone
local rows = {}

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    ns.db.bugReports = ns.db.bugReports or {}
    ns.db.recentErrors = ns.db.recentErrors or {}
    ns.KeepErrorsIn(ns.db.recentErrors)
end)

--------------------------------------------------------------------------------
-- The report
--------------------------------------------------------------------------------

-- Calls a client function; its first two values, nil when it is missing,
-- fails or hides them.
local function Call(func, ...)
    if type(func) ~= "function" then
        return nil
    end
    local called, first, second = pcall(func, ...)
    if not called then
        return nil
    end
    if ns.IsSecret(first) then
        first = nil
    end
    if ns.IsSecret(second) then
        second = nil
    end
    return first, second
end

-- UNVERIFIED NEW: GetLocale() returns the client's language code ("enUS").
-- Class, race and faction are what the addon reads for pack matching
-- (ns.Packs.GetCharacter, UNVERIFIED ID01 to ID03: the language-neutral file
-- names). A missing value reads "unknown".
local function GetInfo()
    local info = {}
    local function Add(key, value)
        if value == nil or value == "" then
            value = L.BUG_UNKNOWN
        end
        table.insert(info, L.BUG_INFO_LINE:format(L.BUG_INFO[key], tostring(value)))
    end
    Add("version", ns.version)
    local version, build = Call(GetBuildInfo)
    Add("build", version and L.BUG_BUILD:format(tostring(version), tostring(build or L.BUG_UNKNOWN)))
    Add("language", (Call(GetLocale)))
    local class, race, faction = ns.Packs.GetCharacter()
    Add("class", class)
    Add("race", race)
    Add("faction", faction)
    Add("level", (Call(UnitLevel, "player")))
    local pack = ns.Packs.GetActive()
    Add("pack", pack and pack.id or L.BUG_NONE)
    local step = pack and ns.Route.GetCurrent()
    Add("step", step and step.id or L.BUG_NONE)
    if pack then
        local phase, strictLevel = ns.Route.GetPlayPhase()
        Add("phase", strictLevel and L.BUG_PHASE:format(L.BUG_PHASES[phase], strictLevel) or L.BUG_PHASES[phase])
    end
    Add("theme", Style.GetTheme())
    Add("tab", ns.charDB and Widgets.GetSaved("mainWindow").tab or L.BUG_NONE)
    return info
end

local function FormatTime(when)
    if type(when) ~= "number" or type(date) ~= "function" then
        return ""
    end
    return date(L.BUG_DATE, when)
end

local function GetErrorLines()
    local errors = ns.GetRecentErrors()
    if #errors == 0 then
        return { L.BUG_NO_ERRORS }
    end
    local lines = { L.BUG_ERRORS }
    for index, entry in ipairs(errors) do
        table.insert(lines, L.BUG_ERROR_LINE:format(index, FormatTime(entry.time), entry.text))
    end
    return lines
end

-- The lines the report adds to the player's words.
function BugReport.GetAddedLines()
    local lines = GetInfo()
    for _, line in ipairs(GetErrorLines()) do
        table.insert(lines, line)
    end
    return lines
end

local function Trim(text)
    return ((text or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- The whole report as plain text.
function BugReport.Build(words)
    words = Trim(words)
    local lines = { L.BUG_REPORT_HEADER, "", L.BUG_REPORT_WORDS, words ~= "" and words or L.BUG_NO_WORDS, "" }
    for _, line in ipairs(BugReport.GetAddedLines()) do
        table.insert(lines, line)
    end
    return table.concat(lines, "\n")
end

-- The sentence on where to paste a report. The addresses are in
-- UI\Feedback.lua; without one it names the place of the download.
function BugReport.GetPasteSentence()
    if #ns.Feedback.GetAddresses() > 0 then
        return L.BUG_PASTE_BELOW
    end
    return L.BUG_PASTE_DOWNLOAD
end

-- Keeps a report (newest first); only the last MAX_REPORTS stay.
local function Save(text, words)
    local reports = ns.db and ns.db.bugReports
    if not reports then
        return
    end
    local first = Trim(words):match("^[^\n]*") or ""
    table.insert(reports, 1, { time = time and time() or nil, words = first, text = text })
    while #reports > MAX_REPORTS do
        table.remove(reports)
    end
end

function BugReport.GetSaved()
    return ns.db and ns.db.bugReports or {}
end

function BugReport.Delete(index)
    local reports = BugReport.GetSaved()
    if reports[index] then
        table.remove(reports, index)
        print(L.BUG_DELETED)
    end
end

--------------------------------------------------------------------------------
-- The window
--------------------------------------------------------------------------------

-- A box of several lines in a scroll frame, with a dark background. A
-- read-only box puts its text back when typed in and selects it on focus.
-- (The same UNVERIFIED NEW edit and scroll frame methods as the export
-- window; the window opens only when the "edit" group is complete.)
local function CreateTextBox(parent, readOnly)
    local holder = CreateFrame("Frame", nil, parent)
    local background = holder:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", holder, "TOPLEFT", 0, 0)
    background:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", 0, 0)
    background:SetColorTexture(COLORS.black.r, COLORS.black.g, COLORS.black.b, ALPHA.inputBackground)

    local scroll = CreateFrame("ScrollFrame", nil, holder)
    scroll:SetPoint("TOPLEFT", holder, "TOPLEFT", SPACE.xs, -SPACE.xs)
    scroll:SetPoint("BOTTOMRIGHT", holder, "BOTTOMRIGHT", -SPACE.xs, SPACE.xs)
    local edit = CreateFrame("EditBox", nil, scroll)
    edit:SetAutoFocus(false)
    edit:SetMultiLine(true)
    edit:SetMaxLetters(readOnly and 0 or SIZES.bugMaxLetters)
    edit:SetFontObject(Style.FONTS.body)
    edit:SetWidth(1)
    scroll:SetScrollChild(edit)
    scroll:SetScript("OnSizeChanged", function(_, width)
        edit:SetWidth(width)
    end)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        local offset = scroll:GetVerticalScroll() - delta * SIZES.wheelStep
        offset = math.max(0, math.min(offset, scroll:GetVerticalScrollRange()))
        scroll:SetVerticalScroll(offset)
    end)
    scroll:SetScript("OnMouseDown", function()
        edit:SetFocus()
    end)
    holder:EnableMouse(true)
    holder:SetScript("OnMouseDown", function()
        edit:SetFocus()
    end)
    edit:SetScript("OnCursorChanged", function(_, _, y, _, height)
        local top = -y
        local offset = scroll:GetVerticalScroll()
        local visible = scroll:GetHeight()
        if top < offset then
            scroll:SetVerticalScroll(top)
        elseif top + height > offset + visible then
            scroll:SetVerticalScroll(math.min(top + height - visible, scroll:GetVerticalScrollRange()))
        end
    end)
    edit:SetScript("OnEscapePressed", function()
        edit:ClearFocus()
    end)

    edit.x9Text = ""
    function holder:SetBoxText(text)
        edit.x9Text = text
        edit:SetText(text)
    end
    function holder:GetBoxText()
        return edit:GetText()
    end
    -- Selects the whole text for Ctrl+C.
    function holder:SelectAll()
        edit:SetFocus()
        edit:HighlightText()
    end
    if readOnly then
        edit:SetScript("OnEditFocusGained", function()
            edit:HighlightText()
        end)
        edit:SetScript("OnTextChanged", function(_, userInput)
            if userInput then
                edit:SetText(edit.x9Text)
                edit:HighlightText()
            end
        end)
    end
    holder.Edit = edit
    return holder
end

local function Label(parent, font, role)
    local text = parent:CreateFontString(nil, "OVERLAY", font or Style.FONTS.small)
    text:SetJustifyH("LEFT")
    text:SetWordWrap(false)
    if role then
        Widgets.PaintText(text, role)
    end
    return text
end

local function SetShown(region, shown)
    if shown then
        region:Show()
    else
        region:Hide()
    end
end

local function RefreshInfo()
    if infoText then
        infoText:SetText(table.concat(BugReport.GetAddedLines(), "\n"))
    end
end

-- The saved reports' rows and the count on their button. Not in combat.
local function RefreshSaved()
    if not window then
        return
    end
    local reports = BugReport.GetSaved()
    modeButtons.saved:SetText(L.BUG_SAVED:format(#reports))
    for index, row in ipairs(rows) do
        local report = reports[index]
        SetShown(row, report ~= nil)
        if report then
            local words = report.words ~= "" and report.words or L.BUG_NO_WORDS
            row.Text:SetText(L.BUG_ROW:format(FormatTime(report.time), words))
        end
    end
    SetShown(savedNone, #reports == 0)
end

local function ShowPage(key)
    for name, page in pairs(pages) do
        SetShown(page, name == key)
    end
    Widgets.GetSaved(SAVED_NAME).page = key
end

-- Builds the "New report" page.
local function BuildNewPage(page, width)
    local y = 0
    local wordsLabel = Label(page, Style.FONTS.small, "title")
    wordsLabel:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    wordsLabel:SetText(L.BUG_WORDS_LABEL)
    y = y - LABEL_HEIGHT

    wordsBox = CreateTextBox(page, false)
    wordsBox:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    wordsBox:SetSize(width, SIZES.bugWordsHeight)
    y = y - SIZES.bugWordsHeight - GAP

    local infoLabel = Label(page, Style.FONTS.small, "title")
    infoLabel:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    infoLabel:SetText(L.BUG_INFO_LABEL)
    y = y - LABEL_HEIGHT

    -- One line each, cut at the edge; the report has them whole.
    infoText = Label(page, Style.FONTS.small, "body")
    infoText:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    infoText:SetSize(width, SIZES.bugInfoHeight)
    if infoText.SetJustifyV then
        infoText:SetJustifyV("TOP")
    end
    y = y - SIZES.bugInfoHeight - GAP

    local create = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    create:SetText(L.BUG_CREATE)
    Widgets.FitButton(create, { L.BUG_CREATE }, width / 2)
    create:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    create:SetScript("OnClick", function()
        local words = wordsBox:GetBoxText()
        local text = BugReport.Build(words)
        Save(text, words)
        reportHint:SetText(BugReport.GetPasteSentence())
        reportBox:SetBoxText(text)
        reportBox:SelectAll()
        modeButtons.saved:SetText(L.BUG_SAVED:format(#BugReport.GetSaved()))
        Widgets.AfterCombat("bugReportList", RefreshSaved)
    end)

    local clear = CreateFrame("Button", nil, page, "UIPanelButtonTemplate")
    clear:SetText(L.BUG_CLEAR_ERRORS)
    Widgets.FitButton(clear, { L.BUG_CLEAR_ERRORS }, width / 2)
    clear:SetPoint("LEFT", create, "RIGHT", GAP, 0)
    clear:SetScript("OnClick", function()
        ns.ClearRecentErrors()
        RefreshInfo()
    end)
    y = y - SIZES.buttonHeight - GAP

    local reportLabel = Label(page, Style.FONTS.small, "title")
    reportLabel:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    reportLabel:SetText(L.BUG_REPORT_LABEL)
    y = y - LABEL_HEIGHT

    reportHint = Label(page, Style.FONTS.body, "title")
    reportHint:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    reportHint:SetWidth(width)
    reportHint:SetText(L.BUG_NO_REPORT)
    y = y - LABEL_HEIGHT

    reportBox = CreateTextBox(page, true)
    reportBox:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    reportBox:SetSize(width, SIZES.bugReportHeight)
end

-- Builds the "Saved reports" page: a row per report with Show and Delete,
-- and the shown report under them, selected for copying.
local function BuildSavedPage(page, width)
    savedNone = Label(page, Style.FONTS.body, "quiet")
    savedNone:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
    savedNone:SetText(L.BUG_NO_SAVED)

    local buttonWidth = SIZES.bugRowButtonWidth
    for index = 1, MAX_REPORTS do
        local row = CreateFrame("Frame", nil, page)
        row:SetSize(width, SIZES.bugRowHeight)
        row:SetPoint("TOPLEFT", page, "TOPLEFT", 0, -(index - 1) * SIZES.bugRowHeight)

        row.DeleteButton = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        row.DeleteButton:SetSize(buttonWidth, SIZES.buttonHeight)
        row.DeleteButton:SetPoint("RIGHT", row, "RIGHT", 0, 0)
        row.DeleteButton:SetText(L.BUG_DELETE)
        row.DeleteButton:SetScript("OnClick", function()
            Widgets.AfterCombat("bugReportList", function()
                BugReport.Delete(index)
                savedBox:SetBoxText("")
                savedHint:SetText("")
                RefreshSaved()
            end)
        end)

        row.ShowButton = CreateFrame("Button", nil, row, "UIPanelButtonTemplate")
        row.ShowButton:SetSize(buttonWidth, SIZES.buttonHeight)
        row.ShowButton:SetPoint("RIGHT", row.DeleteButton, "LEFT", -SPACE.xs, 0)
        row.ShowButton:SetText(L.BUG_SHOW)
        row.ShowButton:SetScript("OnClick", function()
            local report = BugReport.GetSaved()[index]
            if report then
                savedHint:SetText(BugReport.GetPasteSentence())
                savedBox:SetBoxText(report.text)
                savedBox:SelectAll()
            end
        end)

        row.Text = Label(row, Style.FONTS.small, "body")
        row.Text:SetPoint("LEFT", row, "LEFT", 0, 0)
        row.Text:SetPoint("RIGHT", row.ShowButton, "LEFT", -GAP, 0)
        rows[index] = row
    end

    local y = -MAX_REPORTS * SIZES.bugRowHeight - GAP
    savedHint = Label(page, Style.FONTS.body, "title")
    savedHint:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    savedHint:SetWidth(width)
    y = y - LABEL_HEIGHT

    savedBox = CreateTextBox(page, true)
    savedBox:SetPoint("TOPLEFT", page, "TOPLEFT", 0, y)
    savedBox:SetSize(width, SIZES.bugSavedHeight)
end

local function GetWindow()
    if window then
        return window
    end
    window = Widgets.CreateWindow(WINDOW_NAME, SAVED_NAME, L.BUG_TITLE, SIZES.bugWindowWidth,
        SIZES.bugWindowHeight + ns.Feedback.GetHeight())
    local content = window.Content
    local width = SIZES.bugWindowWidth - 2 * SIZES.windowContentLeft

    modeButtons.new = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    modeButtons.new:SetText(L.BUG_NEW)
    Widgets.FitButton(modeButtons.new, { L.BUG_NEW }, width / 2)
    modeButtons.new:SetPoint("TOPLEFT", content, "TOPLEFT", SPACE.xs, -SPACE.xs)
    modeButtons.saved = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    -- Sized for the longest count, so the button never grows (not even in a fight).
    modeButtons.saved:SetText(L.BUG_SAVED:format(0))
    Widgets.FitButton(modeButtons.saved, { L.BUG_SAVED:format(MAX_REPORTS) }, width / 2)
    modeButtons.saved:SetPoint("LEFT", modeButtons.new, "RIGHT", GAP, 0)

    local top = -SPACE.xs - SIZES.buttonHeight - GAP
    for _, key in ipairs({ "new", "saved" }) do
        local page = CreateFrame("Frame", nil, content)
        page:SetPoint("TOPLEFT", content, "TOPLEFT", SPACE.xs, top)
        page:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -SPACE.xs, SPACE.xs + ns.Feedback.GetHeight())
        pages[key] = page
        modeButtons[key]:SetScript("OnClick", function()
            Widgets.AfterCombat("bugReportPage", function()
                ShowPage(key)
            end)
        end)
    end
    local pageWidth = width - 2 * SPACE.xs
    BuildNewPage(pages.new, pageWidth)
    BuildSavedPage(pages.saved, pageWidth)
    ns.Feedback.AddLines(content)

    Widgets.AddScript(window, "OnShow", function()
        RefreshInfo()
        RefreshSaved()
    end)
    ShowPage(Widgets.GetSaved(SAVED_NAME).page == "saved" and "saved" or "new")
    return window
end

-- Without edit boxes no text can be typed or selected: the report's lines go
-- to this player's own chat frame instead (printed, never sent).
local function PrintReport()
    print(L.BUG_NO_EDIT)
    for _, line in ipairs(BugReport.GetAddedLines()) do
        print(line)
    end
end

-- Opens the window (after the fight when in one). Only the player opens it.
function BugReport.Open()
    if not Widgets.IsSupported() then
        return
    end
    if not Widgets.IsSupported("edit") then
        PrintReport()
        return
    end
    Widgets.AfterCombat(WINDOW_NAME, function()
        GetWindow()
        RefreshInfo()
        RefreshSaved()
        window:Show()
    end)
end
