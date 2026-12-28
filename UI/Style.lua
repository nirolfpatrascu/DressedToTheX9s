-- The look of the addon, in one place: fonts, colours, themes, spacing, sizes
-- and animation times. Everything comes from the client where the client has
-- it. The values are those of briefs\ui-mockups.html (sprint U0).
--
-- A theme changes backgrounds, borders, the accent and the title colour only.
-- The guard state colours and the status colours never change.

local addonName, ns = ...
local L = ns.L

-- Copies a colour constant of the client. The fixed values are used when the
-- client does not have that constant.
local function ClientColor(name, r, g, b)
    local color = _G[name]
    if type(color) == "table" and color.r and color.g and color.b then
        return { r = color.r, g = color.g, b = color.b, a = 1 }
    end
    return { r = r, g = g, b = b, a = 1 }
end

local function Color(r, g, b, a)
    return { r = r, g = g, b = b, a = a or 1 }
end

local COLORS = {
    -- Fixed
    body = ClientColor("HIGHLIGHT_FONT_COLOR", 1, 1, 1),
    disabled = ClientColor("DISABLED_FONT_COLOR", 0.5, 0.5, 0.5),
    quiet = ClientColor("LIGHTGRAY_FONT_COLOR", 0.75, 0.75, 0.75),
    good = ClientColor("GREEN_FONT_COLOR", 0.1, 1, 0.1),
    caution = ClientColor("ORANGE_FONT_COLOR", 1, 0.5, 0.25),
    danger = ClientColor("RED_FONT_COLOR", 1, 0.1, 0.1),
    gold = ClientColor("NORMAL_FONT_COLOR", 1, 0.82, 0), -- the "reported" status, never themed
    black = Color(0, 0, 0),

    -- Themed: Style.SetTheme writes new values into these same tables
    title = ClientColor("NORMAL_FONT_COLOR", 1, 0.82, 0),
    accent = ClientColor("NORMAL_FONT_COLOR", 1, 0.82, 0),
    panelBackground = Color(0, 0, 0, 0.8),
    panelBorder = Color(0.5, 0.5, 0.5),
    headerBackground = Color(1, 1, 1, 0.06),
    rowStripe = Color(1, 1, 1, 0.04),
    contentBackground = Color(0, 0, 0, 0),
}

-- Alpha values of textures that are drawn with a fixed colour
local ALPHA = {
    barBackground = 0.6,
    barFill = 0.7,
    inputBackground = 0.5,
    iconPlaceholder = 0.4,
    holdFill = 0.4,
    scrollTrack = 0.4,
    scrollThumb = 0.8,
    pulseLow = 0.35,
    ghost = 0.35,
    dim = 0.4, -- a missing or skipped item's icon
    rowHighlight = 0.2, -- the band behind the next step's row
    dimOverlay = 0.6, -- the grey veil over an icon when the client cannot desaturate
    cardBackground = 0.92, -- the twink card's screen-wide background
}

local THEME_ROLES = { "title", "accent", "panelBackground", "panelBorder", "headerBackground", "rowStripe",
    "contentBackground" }

local THEMES = {
    -- classic is today's look; its title and accent are the client's own gold
    classic = {
        title = Color(COLORS.title.r, COLORS.title.g, COLORS.title.b),
        accent = Color(COLORS.title.r, COLORS.title.g, COLORS.title.b),
        panelBackground = Color(0, 0, 0, 0.8),
        panelBorder = Color(0.5, 0.5, 0.5),
        headerBackground = Color(1, 1, 1, 0.06),
        rowStripe = Color(1, 1, 1, 0.04),
        contentBackground = Color(0, 0, 0, 0),
    },
    horde = {
        title = Color(0.95, 0.76, 0.48),
        accent = Color(0.75, 0.16, 0.11),
        panelBackground = Color(0.12, 0.03, 0.02, 0.88),
        panelBorder = Color(0.55, 0.14, 0.09),
        headerBackground = Color(0.55, 0.14, 0.09, 0.25),
        rowStripe = Color(1, 1, 1, 0.04),
        contentBackground = Color(0.12, 0.03, 0.02, 0.5),
    },
    midnight = {
        title = Color(0.77, 0.8, 1),
        accent = Color(0.55, 0.45, 0.95),
        panelBackground = Color(0.04, 0.05, 0.12, 0.9),
        panelBorder = Color(0.3, 0.35, 0.75),
        headerBackground = Color(0.3, 0.35, 0.75, 0.25),
        rowStripe = Color(1, 1, 1, 0.04),
        contentBackground = Color(0.04, 0.05, 0.12, 0.5),
    },
}

local Style = {
    -- Names of Blizzard font objects, by role
    FONTS = {
        title = "GameFontNormal",
        body = "GameFontHighlight",
        small = "GameFontNormalSmall",
        disabled = "GameFontDisable",
    },

    COLORS = COLORS,
    ALPHA = ALPHA,
    THEMES = THEMES,
    THEME_ORDER = { "classic", "horde", "midnight" },
    -- The display names of the themes: the one exception to the rule that all
    -- text sits in Core\Strings.lua is that they are also the themes' ids.
    THEME_NAMES = L.THEME_NAMES,

    -- Each guard state has a word as well, so it never depends on colour alone.
    GUARD_STATES = {
        safe = { word = L.GUARD_SAFE, color = COLORS.good },
        targetReserve = { word = L.GUARD_TARGET_RESERVE, color = COLORS.caution },
        hardReserve = { word = L.GUARD_HARD_RESERVE, color = COLORS.danger },
    },

    -- How much a number can be trusted. Never themed.
    STATUSES = {
        measured = { word = L.STATUS_MEASURED, color = COLORS.good },
        confirmed = { word = L.STATUS_CONFIRMED, color = COLORS.body },
        reported = { word = L.STATUS_REPORTED, color = COLORS.gold },
        baseline = { word = L.STATUS_BASELINE, color = COLORS.quiet },
        conflicting = { word = L.STATUS_CONFLICTING, color = COLORS.caution },
        unknown = { word = L.STATUS_UNKNOWN, color = COLORS.disabled },
    },

    -- The scale sliders of the settings page, in percent (full = 100 percent)
    SCALE_PERCENT = { min = 50, max = 200, step = 10, full = 100 },

    -- The spacing scale. Same relation, same gap: xs between controls on a
    -- line, m inside a panel, l between groups, xxl for empty-state insets.
    SPACE = { xxs = 2, xs = 4, s = 6, m = 8, l = 12, xl = 16, xxl = 24 },

    SIZES = {
        borderWidth = 1,
        rowHeight = 18,
        buttonHeight = 22,
        barHeight = 16,
        markWidth = 2,
        lineHeight = 14,
        smallLineHeight = 12,
        panelTitleHeight = 14,
        panelSettingsIcon = 12,
        panelSettingsBar = 2, -- the drawn settings icon: the height of a bar and of a gap
        tagWidth = 64,
        tagHeight = 14,
        rowButtonWidth = 64,
        iconSmall = 16,
        iconSlot = 30,
        iconLarge = 36,

        panelDefaultWidth = 200,
        panelDefaultHeight = 50,
        guardWidth = 250,
        guardDefaultY = -120, -- under the top edge of the screen
        trackerDefaultY = -200, -- under the guard display's default place
        trackerWidth = 280,
        trackerMaxLines = 4, -- wrapped lines per tracker line; hover shows the rest
        stepListMaxLines = 12, -- lines of a step's list of things to get (tracker and arrow): the
                               -- first strict step lists every ability up to its level
        compactWidth = 476,
        compactHeight = 26,
        compactBarWidth = 110,
        compactLevelWidth = 64,
        compactMiddleWidth = 150,
        turnInWidth = 300,
        turnInHeight = 168,
        turnInLine = 16,
        reminderWidth = 260,
        reminderMaxLines = 8,

        holdButtonWidth = 160,
        holdFillInset = 3,
        choiceButtonWidth = 160,
        smallChoiceWidth = 100,
        tabChoiceWidth = 120,
        viewButtonWidth = 90,
        viewButtonMaxWidth = 130,
        exportButtonWidth = 80,
        closeButtonWidth = 70,
        numberFieldWidth = 120,
        numberStepWidth = 22,
        numberBoxWidth = 60,
        numberBoxHeight = 20,
        numberMaxLetters = 7,
        sliderWidth = 160,
        sliderHeight = 16,
        sliderValueWidth = 40,
        buttonTextPadding = 12,
        buttonTextPaddingY = 5,
        fallbackCharWidth = 8,

        scrollBarWidth = 4,
        scrollBarSpace = 10,
        scrollMinThumb = 16,
        scrollBoxBarSpace = 18,
        wheelStep = 40,

        windowCloseWidth = 60,
        windowTitleInset = 5,
        windowContentLeft = 12,
        windowContentTop = 32,
        mainWindowWidth = 480,
        mainWindowHeight = 440,
        tabFallbackWidth = 80,
        tabFallbackHeight = 32,
        tabMarkerWidth = 40,
        tabMarkerHeight = 2,
        tabFirstX = 11,
        tabFirstY = 2,
        tabGap = 3,
        tabTopHeight = 26,
        routeRowHeight = 20,
        labelTop = 5,

        setupLabelWidth = 180,
        setupInputWidth = 260,
        setupMinInputWidth = 100,
        setupRowHeight = 26,
        settingsLabelWidth = 200,
        settingsRowHeight = 28,

        widgetPageWidth = 460,
        widgetPageHeight = 600,
        widgetPageRowWidth = 330,
        widgetPageBarWidth = 400,
        widgetPagePanelWidth = 220,
        widgetPageSampleSize = 24,
        widgetPageStatePanelWidth = 130,
        widgetPageStatePanelHeight = 30,
        widgetPageListItems = 50,

        checkSize = 18,
        roadEdge = 2, -- the border of a doll slot or a ready-check cell
        roadRowHeight = 20, -- one stop of the road
        roadTrailWidth = 24, -- the pin column, where the trail runs
        roadTrail = 2,
        roadPin = 12,
        roadPinSmall = 8, -- a locked stop's plain pin
        roadPinArt = 16,
        roadPinHole = 2, -- the edge of a hollow pin
        roadPinDot = 4, -- the dot inside the target's plain pin
        roadBarHeight = 4,
        roadBarMin = 24, -- narrower than this, the bars are left out
        roadVisibleRows = 7,
        roadHeaderHeight = 18,
        whatIfResultHeight = 70,
        ringSize = 30,
        ringDot = 4,
        ringDotsMax = 16,
        ringBarHeight = 2,
        setButtonHeight = 36,
        dollModelWidth = 120,
        dollModelHeight = 200,
        dollColumnRows = 6,
        dollRightWidth = 252,
        readyCellWidth = 64,
        readyCellHeight = 58,
        readyHeaderHeight = 18,
        readyBottomHeight = 40,
        sealWidth = 240,
        sealHeight = 36,
        toastWidth = 280,
        toastHeight = 52,
        toastIcon = 32,
        toastDefaultY = -60, -- above the guard display's default place
        undoWidth = 280, -- the Undo toast
        undoDefaultY = -320, -- under the tracker's default place
        findWindowWidth = 620, -- the Find window
        findWindowHeight = 420,
        findTopHeight = 48, -- the box and the count line above the results
        findMaxLetters = 60,
        findButtonMaxWidth = 80,
        quartermasterWidth = 340, -- the Quartermaster card
        quartermasterDefaultX = 340, -- right of the guard display
        quartermasterMaxRows = 14, -- lines of the lists on the card; the tooltip and chat have all
        quartermasterMaxLines = 22, -- wrapped lines
        sessionWidth = 320, -- the where you left off card
        -- Left of the guard display and of the compact strip (460 wide), which stand in the
        -- middle, and under the strip's row. The quartermaster card opens at the same height.
        sessionDefaultX = -410,
        sessionDefaultY = -160,
        sessionMaxLines = 12,
        sessionStepBytes = 90, -- of a step's words on the card
        undoMaxLines = 3, -- wrapped lines of its text; the tooltip has it whole
        phaseWarningWidth = 320, -- the warning at the strict level
        phaseWarningDefaultY = 140, -- above the middle of the screen, where the turn-in warning opens
        phaseWarningMaxLines = 4, -- wrapped lines of its warning line and of its text
        targetPromptWidth = 320, -- the target question of a character without a pack
        targetPromptDefaultY = 140, -- where the strict level's warning opens; only one of them can show
        targetPromptMaxLines = 8, -- wrapped lines of its text
        cardWidth = 680,
        cardHeight = 460,
        cardModelWidth = 220,
        cardModelHeight = 330,
        cardMaxPicks = 12,
        cardSetButtonWidth = 140,

        markPinCurrent = 20, -- the current step's pin on the world map
        markPinOther = 12, -- another available step's pin
        markPinHole = 3, -- the edge of a hollow pin
        minimapPin = 14,
        minimapEdge = 8, -- an out-of-range pin stays this far inside the minimap's edge
        markArriveYards = 10, -- closer than this, the arrow says you are there
        arrowWidth = 240,
        arrowArt = 36,
        arrowMaxLines = 3, -- wrapped lines per arrow line (way, step, where)
        arrowDefaultY = 160, -- above the middle of the screen
        markSwitchIcon = 12, -- the pin of the switch for all marks
        markSwitchHeight = 14, -- as high as a panel's title line

        bugWindowWidth = 560,
        bugWindowHeight = 600,
        bugWordsHeight = 80, -- the box for the player's own words
        bugInfoHeight = 196, -- what the report adds: about 16 lines
        bugReportHeight = 110, -- the report, selected for copying
        bugSavedHeight = 240, -- the saved reports' copy box
        bugRowHeight = 22,
        bugRowButtonWidth = 64,
        bugButtonHeight = 18, -- "Report a bug" in the main window's title bar
        bugButtonMaxWidth = 120,
        bugMaxLetters = 2000, -- of the player's own words
    },

    -- Frame levels above the frame a layer sits on: the world map's pins
    -- must stand over Blizzard's own map pins.
    LEVELS = {
        markMap = 2500,
        markMinimap = 5,
    },

    -- Every animation duration and the pulse period, in seconds. None above 1,
    -- the pulse period excepted. toastStay, undoStay, holds and the refresh
    -- are display, hold and refresh times, not animations.
    TIMING = {
        fadeIn = 0.2,
        fadeOut = 0.25,
        crossFade = 0.25,
        select = 0.15,
        seal = 0.4,
        pulsePeriod = 1.6,
        toastStay = 4,
        undoStay = 8, -- how long the Undo toast stays
        clearLogHold = 2,
        widgetPageHold = 1.5,
        prepRefresh = 30,
        packcheckWait = 3, -- /x9 packcheck's one wait for the requested names
        toastRetry = 1, -- how often a waiting toast looks again
        cardFade = 0.3,
        toastAfterWarning = 1, -- a toast never follows a turn-in warning within this
        markUpdate = 0.1, -- how often the arrow and the minimap pin follow the character
        mapCheck = 0.25, -- how often an open world map is checked for a new map or zoom
    },
}
ns.Style = Style

--------------------------------------------------------------------------------
-- Themes
--------------------------------------------------------------------------------

-- Larger fonts the client may have (UI04), each with the role it falls back to.
local LARGER_FONTS = {
    large = { name = "GameFontNormalLarge", fallback = "title" },
    largeBody = { name = "GameFontHighlightLarge", fallback = "body" },
    huge = { name = "GameFontNormalHuge", fallback = "title" },
}

-- UNVERIFIED UI04: the font objects GameFontNormalLarge, GameFontHighlightLarge
-- and GameFontNormalHuge exist in Forever. Returns the name of the font object
-- for a role: one of Style.FONTS, or "large", "largeBody", "huge", which fall
-- back to the title or body font when the client lacks them.
function Style.GetFont(role)
    local larger = LARGER_FONTS[role]
    if not larger then
        return Style.FONTS[role] or Style.FONTS.body
    end
    if _G[larger.name] ~= nil then
        return larger.name
    end
    return Style.FONTS[larger.fallback]
end

local themeHandlers = {}
local currentTheme = "classic"

local function CopyInto(target, source)
    target.r, target.g, target.b, target.a = source.r, source.g, source.b, source.a or 1
end

-- Calls handler(themeID) after every theme change.
function Style.OnThemeChange(handler)
    table.insert(themeHandlers, handler)
end

function Style.GetTheme()
    return currentTheme
end

-- Applies a theme: copies its values into the existing colour tables (the
-- same table objects), saves it and tells every handler. Returns true, or
-- false and the reason.
function Style.SetTheme(id)
    local theme = THEMES[id]
    if not theme then
        return false, L.THEME_UNKNOWN:format(tostring(id))
    end
    for _, role in ipairs(THEME_ROLES) do
        CopyInto(COLORS[role], theme[role])
    end
    currentTheme = id
    if ns.db then
        ns.db.ui = ns.db.ui or {}
        ns.db.ui.theme = id
    end
    for _, handler in ipairs(themeHandlers) do
        handler(id)
    end
    return true
end

--------------------------------------------------------------------------------
-- Animations
--------------------------------------------------------------------------------

local animationHandlers = {}

-- Whether animations may run now: the setting is on and no fight is going on.
function Style.AnimationsOn()
    local ui = ns.db and ns.db.ui
    return (ui == nil or ui.animations ~= false) and not InCombatLockdown()
end

-- Calls handler(on) when the animations setting changes.
function Style.OnAnimationsChange(handler)
    table.insert(animationHandlers, handler)
end

function Style.SetAnimations(on)
    if ns.db then
        ns.db.ui = ns.db.ui or {}
        ns.db.ui.animations = on and true or false
    end
    for _, handler in ipairs(animationHandlers) do
        handler(on)
    end
end

-- The saved theme is applied before any frame is built (frames are built at
-- PLAYER_ENTERING_WORLD or later). Core\DB.lua has set ns.db by now.
ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    ns.db.ui = ns.db.ui or {}
    if ns.db.ui.animations == nil then
        ns.db.ui.animations = true
    end
    if ns.db.ui.celebrations == nil then
        ns.db.ui.celebrations = true
    end
    if not THEMES[ns.db.ui.theme or ""] then
        ns.db.ui.theme = "classic"
    end
    Style.SetTheme(ns.db.ui.theme)
end)
