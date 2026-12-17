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
    USAGE = "Commands: /x9, /x9 info, /x9 probe, /x9 probe missing, /x9 ui",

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
