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
        .. "/x9 reserve target <xp>, /x9 guard, /x9 lock, /x9 log clear, /x9 alarm clear, "
        .. "/x9 hold <seconds>, /x9 sound on|off, /x9 export, /x9 packs, /x9 info, /x9 probe, "
        .. "/x9 probe missing, /x9 ui",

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
    HOLD_SET = "Hold to confirm: %d seconds.",
    HOLD_OUT_OF_RANGE = "The hold time must be between %d and %d seconds.",
    SOUND_ON = "The alarm sound is on.",
    SOUND_OFF = "The alarm sound is off.",
    ALARMS_CLEARED = "The alarms are cleared.",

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
    GUARD_XP_LEFT_TOTAL = "%d XP left in this level, %d to level %d",
    GUARD_ALARM_MORE = "%s (+%d more)",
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
        "/x9 alarm clear, /x9 hold <seconds>, /x9 sound on|off",
    },

    -- Alarms
    ALARM_CHAT = "x9s alarm: %s",
    ALARM_UNPLANNED = "Unplanned XP at the target level: %d XP from %s.",
    ALARM_RESTED = "Rested XP at the target level (%d XP). Kills give extra XP while it lasts.",
    ALARM_DUNGEON = "In %s without a helper of level %d or higher: kills give XP.",
    ALARM_DUNGEON_UNKNOWN = "In a dungeon with nobody of a higher level. The enemy level is unknown, "
        .. "so kills may give XP.",
    ALARM_AUTO_TURN_IN = "%s is loaded. The guard cannot stop another addon from turning a quest in.",

    -- Turn-in warning
    TURNIN_TITLE_PREVIEW = "Turn-in preview",
    TURNIN_TITLE_DING = "This turn-in dings level %d",
    TURNIN_TITLE_HOLD = "Careful: this cuts into the hard reserve",
    TURNIN_TITLE_HOLD_UNKNOWN = "Careful: the XP cannot be read here",
    TURNIN_TITLE_BLOCK = "STOP: this levels you past your target",
    TURNIN_TITLE_NEVER = "STOP: never turn this quest in",
    TURNIN_XP = "This turn-in: %d XP",
    TURNIN_XP_UNKNOWN = "This turn-in: XP unknown",
    TURNIN_AFTER = "In the bar afterwards: level %d, %d / %d",
    TURNIN_AFTER_NO_MAX = "In the bar afterwards: level %d, %d XP",
    TURNIN_AFTER_UNKNOWN = "In the bar afterwards: unknown",
    TURNIN_HEADROOM = "Headroom afterwards: %d XP: %s",
    TURNIN_PAST = "Afterwards: past the target level",
    TURNIN_PREVIEW = "The guard has nothing against this turn-in.",
    TURNIN_PREVIEW_NO_TARGET = "No target level is set, so this is a preview only.",
    TURNIN_PREVIEW_PAST = "You are already past the target level.",
    TURNIN_DING = "This dings %d with %d XP into the bar.",
    TURNIN_DING_SUGGESTION = "Smaller: %s would put %d XP into the bar.",
    TURNIN_HOLD = "Complete is locked. Hold the button for %d seconds to unlock it.",
    TURNIN_HOLD_UNKNOWN = "The game hides the XP, so the guard cannot check this turn-in. "
        .. "Hold the button for %d seconds to unlock Complete.",
    TURNIN_BLOCK = "Your character would be past its target level for good. "
        .. "Hold the button for %d seconds only if you mean it.",
    TURNIN_NEVER = "The plan says never to turn this quest in. "
        .. "Hold the button for %d seconds only if you mean it.",
    TURNIN_NEVER_OFFER = "The plan says never to turn this quest in.",
    TURNIN_NOT_LOCKED = "The Complete button could not be locked, so do not click it unless you are sure.",
    TURNIN_CONFIRMED = "Unlocked. Click Complete yourself if you are sure.",
    TURNIN_HOLD_BUTTON = "Hold to unlock Complete",
    TURNIN_CHAT = "x9s: %s. %s",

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

    -- Export window
    EXPORT_TITLE = "Export",
    EXPORT_BUTTON = "Export",
    EXPORT_HINT = "Click the text, then press Ctrl+C to copy all of it. Escape closes.",
    EXPORT_HEADER_TITLE = "# Dressed to the x9s: measured values",
    EXPORT_HEADER_ADDON = "# addon",
    EXPORT_HEADER_CLIENT = "# client",
    EXPORT_HEADER_DATE = "# exported",
    EXPORT_HEADER_FORMAT = {
        "# One value per line, fields separated by one tab, empty when not known.",
        "# client: version, build, build date, interface",
        "# xpmax: level, xp, build, date",
        "# quest: questID, level, xp, reportedXP, previewXP, build, date",
        "# area: zone, area, level, xp, build, date",
        "# unknown: time, level, amount, zone, subZone, inInstance, groupSize, uncertain",
        "# The level is the character's level before the gain.",
    },
    -- Export format keys: part of the fixed format, do not translate.
    EXPORT_KIND_XPMAX = "xpmax",
    EXPORT_KIND_QUEST = "quest",
    EXPORT_KIND_AREA = "area",
    EXPORT_KIND_UNKNOWN = "unknown",

    -- Packs
    PACKS_HEADER = "Registered packs: %d.",
    PACKS_NONE = "No pack is registered.",
    PACKS_LINE = "  %s: %s%s%s",
    PACKS_MATCHING = ", matches this character",
    PACKS_ACTIVE = ", active",
    PACKS_ACTIVE_LINE = "Active pack: %s.",
    PACKS_NO_ACTIVE = "No active pack. The guard works on its own.",
    PACKS_REFUSED = "Packs refused at load: %d. Their faults were printed after login.",
    PACK_REFUSED = "x9s: pack %s refused: %s",
    PACK_NO_ID = "without an id",
    PACK_FAULT = "%s %s",
    PACK_PATH_PACK = "the pack",
    PACK_FAULT_MISSING = "is missing",
    PACK_FAULT_TYPE = "should be %s",
    PACK_FAULT_UNKNOWN = "has the unknown value '%s'",
    PACK_FAULT_UNKNOWN_KEY = "has the unknown key '%s'",
    PACK_FAULT_DUPLICATE = "repeats the step ID '%s'",
    PACK_FAULT_NO_STEP = "names the step '%s', which does not exist",
    PACK_FAULT_NO_SET = "names the set '%s', which does not exist",
    PACK_FAULT_NO_QUEST = "names quest %d, which is not in quests",
    PACK_FAULT_NO_SPEC = "names the spec '%s', which is not in specs",
    PACK_FAULT_SCHEMA = "is %d, newer than this version of the addon reads (%d)",
    PACK_FAULT_DUPLICATE_PACK = "uses the id '%s' of a pack that is already registered",
    PACK_FAULT_BROKEN = "could not be read at all",
    PACK_TYPE_NUMBER = "a number",
    PACK_TYPE_STRING = "text",
    PACK_TYPE_TABLE = "a table",
    PACK_TYPE_BOOLEAN = "true or false",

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
