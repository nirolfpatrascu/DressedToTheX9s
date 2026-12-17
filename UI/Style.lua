-- The look of the addon, in one place: fonts, colours, guard states and data
-- status labels. Everything comes from the client where the client has it.

local addonName, ns = ...
local L = ns.L

-- Copies a colour constant of the client. The fixed values are used when the
-- client does not have that constant.
local function ClientColor(name, r, g, b)
    local color = _G[name]
    if type(color) == "table" and color.r and color.g and color.b then
        return { r = color.r, g = color.g, b = color.b }
    end
    return { r = r, g = g, b = b }
end

local COLORS = {
    title = ClientColor("NORMAL_FONT_COLOR", 1, 0.82, 0),
    body = ClientColor("HIGHLIGHT_FONT_COLOR", 1, 1, 1),
    disabled = ClientColor("DISABLED_FONT_COLOR", 0.5, 0.5, 0.5),
    quiet = ClientColor("LIGHTGRAY_FONT_COLOR", 0.75, 0.75, 0.75),
    good = ClientColor("GREEN_FONT_COLOR", 0.1, 1, 0.1),
    caution = ClientColor("ORANGE_FONT_COLOR", 1, 0.5, 0.25),
    danger = ClientColor("RED_FONT_COLOR", 1, 0.1, 0.1),
}

ns.Style = {
    -- Names of Blizzard font objects, by role
    FONTS = {
        title = "GameFontNormal",
        body = "GameFontHighlight",
        small = "GameFontNormalSmall",
        disabled = "GameFontDisable",
    },

    COLORS = COLORS,

    -- Each guard state has a word as well, so it never depends on colour alone.
    GUARD_STATES = {
        safe = { word = L.GUARD_SAFE, color = COLORS.good },
        targetReserve = { word = L.GUARD_TARGET_RESERVE, color = COLORS.caution },
        hardReserve = { word = L.GUARD_HARD_RESERVE, color = COLORS.danger },
    },

    -- How much a number can be trusted
    STATUSES = {
        measured = { word = L.STATUS_MEASURED, color = COLORS.good },
        confirmed = { word = L.STATUS_CONFIRMED, color = COLORS.body },
        reported = { word = L.STATUS_REPORTED, color = COLORS.title },
        baseline = { word = L.STATUS_BASELINE, color = COLORS.quiet },
        conflicting = { word = L.STATUS_CONFLICTING, color = COLORS.caution },
        unknown = { word = L.STATUS_UNKNOWN, color = COLORS.disabled },
    },
}
