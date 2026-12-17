-- Every user-facing string of the addon, in English.

local addonName, ns = ...

ns.L = {
    -- Shared words
    UNKNOWN = "unknown",
    SECRET = "secret",

    -- Commands
    ADDON_TITLE = "Dressed to the x9s",
    INFO_ADDON = "Dressed to the x9s, version %s",
    INFO_CLIENT = "Game version %s, build %s, date %s, interface %s",
    INFO_CLIENT_MISSING = "GetBuildInfo is missing in this client.",
    INFO_PROJECT = "WOW_PROJECT_ID: %s",
    USAGE = "Commands: /x9, /x9 target <level>, /x9 target off, /x9 reserve hard <xp>, "
        .. "/x9 reserve target <xp>, /x9 guard, /x9 lock, /x9 log clear, /x9 info, "
        .. "/x9 probe, /x9 probe missing, /x9 ui",

    -- Answers to the guard and log commands
    TARGET_SET = "Target level: %d.",
    TARGET_OFF = "No target level.",
    TARGET_TOO_LOW = "The target level %d is below your level %d.",
    TARGET_LEVEL_HIDDEN = "The game hides your level right now, so the target cannot be checked. Try again later.",
    RESERVE_HARD_SET = "Hard reserve: %d XP.",
    RESERVE_TARGET_SET = "Target reserve: %d XP.",
    RESERVE_WRONG_ORDER = "The hard reserve (%d) cannot be above the target reserve (%d).",
    GUARD_SHOWN = "The guard display is on.",
    GUARD_HIDDEN = "The guard display is off.",
    GUARD_LOCKED = "The guard display is locked in place.",
    GUARD_UNLOCKED = "The guard display can be dragged.",
    LOG_CLEAR_ASK = "Type /x9 log clear again within %d seconds to empty the XP log.",
    LOG_CLEARED = "The XP log is empty.",

    -- /x9 probe
    PROBE_IN_COMBAT = "The probe does not run in combat. Try again after the fight.",
    PROBE_EXISTS = "exists",
    PROBE_MISSING = "missing",
    PROBE_LINE = "%s: %s",
    PROBE_LINE_SAMPLE = "%s: %s [%s]",
    PROBE_CALL_FAILED = "call failed: %s",
    PROBE_TEMPLATE = "%s (%s)",
    PROBE_PART = "%s.%s",
    PROBE_SUMMARY = "Probe: %d checked, %d exist, %d missing.",

    -- Guard states
    GUARD_SAFE = "Safe",
    GUARD_TARGET_RESERVE = "Target reserve",
    GUARD_HARD_RESERVE = "Hard reserve",

    -- Guard display
    GUARD_LEVEL = "Level %d",
    GUARD_LEVEL_XP = "Level %d: %d / %d",
    GUARD_LEVEL_XP_TARGET = "Level %d (target %d): %d / %d",
    GUARD_NO_TARGET = "Set a target: /x9 target <level>",
    GUARD_XP_LEFT = "%d XP left in this level",
    GUARD_HEADROOM = "Headroom %d XP: %s",
    GUARD_PAST_TARGET = "Past the target level",
    GUARD_XP_HIDDEN = "XP hidden here",
    GUARD_RESTED = "rested",

    -- Guard display tooltip
    TIP_TARGET = "Target level: %d",
    TIP_NO_TARGET = "Target level: none",
    TIP_HARD_RESERVE = "Hard reserve: %d XP",
    TIP_TARGET_RESERVE = "Target reserve: %d XP",
    TIP_COMMANDS = {
        "/x9 target <level>, /x9 target off",
        "/x9 reserve hard <xp>, /x9 reserve target <xp>",
        "/x9 guard, /x9 lock",
    },

    -- XP log tab
    LOG_TOTAL = "%d entries. XP from quests %d, discoveries %d, kills %d, unknown %d.",
    LOG_ROW = "%s  %s  %s",
    LOG_AMOUNT = "%d XP, level %d",
    LOG_AMOUNT_UNCERTAIN = "%d? XP, level %d",
    LOG_TIME_FORMAT = "%m-%d %H:%M",
    LOG_SOURCES = {
        quest = "quest",
        discovery = "discovery",
        kill = "kill",
        unknown = "unknown",
    },

    -- Data status labels
    STATUS_MEASURED = "measured",
    STATUS_CONFIRMED = "confirmed",
    STATUS_REPORTED = "reported",
    STATUS_BASELINE = "baseline",
    STATUS_CONFLICTING = "conflict",
    STATUS_UNKNOWN = "unknown",

    -- Windows
    UI_IN_COMBAT = "You are in combat. This happens when the fight is over.",
    UI_UNSUPPORTED = "The windows cannot open in this client. Missing: %s",
    UI_CLOSE = "Close",
    LIST_CUT = "The list is cut: %d of %d rows are shown.",

    -- Main window tabs
    TAB_ROUTE = "Route",
    TAB_GEAR = "Gear",
    TAB_PREP = "Prep",
    TAB_LOG = "XP log",
    TAB_SETUP = "Setup",
    TAB_EMPTY = "This tab is not built yet.",

    -- Widget page
    PAGE_TITLE = "Widgets",
    PAGE_PANEL = "Panel: drag me",
    PAGE_ROW = "Row %d",
    PAGE_HOLD = "Hold to confirm",
    PAGE_CONFIRMED = "The hold button was confirmed.",
}
