-- Where players send feedback, and the lines that say so at the bottom of the
-- bug report (/x9 bug) and export (/x9 export) windows. The addon sends
-- nothing: the player copies the text and the address.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS, ALPHA = Style.SIZES, Style.SPACE, Style.COLORS, Style.ALPHA

local Feedback = {}
ns.Feedback = Feedback

-- THE TWO ADDRESSES. Type each between its quotes, starting with https://
-- An empty one is not shown; while both are empty the windows look as if this
-- file did not exist. The same addresses also stand in README.md,
-- docs/CURSEFORGE.md and .github/ISSUE_TEMPLATE/config.yml: search those for
-- FORM_ADDRESS and ISSUES_ADDRESS.
Feedback.FORM_URL = "" -- the web form
Feedback.ISSUES_URL = "https://github.com/nirolfpatrascu/DressedToTheX9s/issues" -- the GitHub issues page

local LABEL_HEIGHT = SIZES.lineHeight + SPACE.xxs
local ROW_HEIGHT = SIZES.lineHeight + SPACE.s

-- The addresses that are set: the form first, then the issues.
function Feedback.GetAddresses()
    local addresses = {}
    for _, address in ipairs({ Feedback.FORM_URL, Feedback.ISSUES_URL }) do
        if address ~= "" then
            table.insert(addresses, address)
        end
    end
    return addresses
end

-- The height the lines need at the bottom of a window, 0 without an address.
function Feedback.GetHeight()
    local count = #Feedback.GetAddresses()
    return count > 0 and SPACE.s + LABEL_HEIGHT + count * ROW_HEIGHT or 0
end

-- One address in a line of its own. A click selects it for Ctrl+C, typing puts
-- it back. (The same UNVERIFIED NEW edit box methods as the export window; both
-- windows open only when the "edit" group is complete.)
local function CreateAddress(parent, address)
    local edit = CreateFrame("EditBox", nil, parent)
    edit:SetAutoFocus(false)
    edit:SetMaxLetters(0)
    edit:SetFontObject(Style.FONTS.body)
    edit:SetHeight(ROW_HEIGHT - SPACE.xxs)
    local background = edit:CreateTexture(nil, "BACKGROUND")
    background:SetPoint("TOPLEFT", edit, "TOPLEFT", 0, 0)
    background:SetPoint("BOTTOMRIGHT", edit, "BOTTOMRIGHT", 0, 0)
    background:SetColorTexture(COLORS.black.r, COLORS.black.g, COLORS.black.b, ALPHA.inputBackground)

    edit:SetText(address)
    edit:SetScript("OnEditFocusGained", function()
        edit:HighlightText()
    end)
    edit:SetScript("OnTextChanged", function(_, userInput)
        if userInput then
            edit:SetText(address)
            edit:HighlightText()
        end
    end)
    edit:SetScript("OnEscapePressed", function()
        edit:ClearFocus()
    end)
    return edit
end

-- Puts "Paste this at:" and the addresses at the bottom of a window's content.
-- Does nothing without an address.
function Feedback.AddLines(content)
    local addresses = Feedback.GetAddresses()
    if #addresses == 0 then
        return
    end
    local label = content:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
    label:SetPoint("BOTTOMLEFT", content, "BOTTOMLEFT", SPACE.xs, #addresses * ROW_HEIGHT + SPACE.xxs)
    label:SetText(L.FEEDBACK_PASTE_AT)
    Widgets.PaintText(label, "title")
    local hint = content:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    hint:SetPoint("LEFT", label, "RIGHT", SPACE.s, 0)
    hint:SetText(L.FEEDBACK_COPY)
    Widgets.PaintText(hint, "quiet")

    for index, address in ipairs(addresses) do
        local edit = CreateAddress(content, address)
        local y = (#addresses - index) * ROW_HEIGHT + SPACE.xxs
        edit:SetPoint("BOTTOMLEFT", content, "BOTTOMLEFT", SPACE.xs, y)
        edit:SetPoint("BOTTOMRIGHT", content, "BOTTOMRIGHT", -SPACE.xs, y)
    end
end
