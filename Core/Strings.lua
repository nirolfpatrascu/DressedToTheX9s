-- Every user-facing string of the addon, in English.

local addonName, ns = ...

ns.L = {
    -- Shared words
    UNKNOWN = "unknown",
    SECRET = "secret",

    -- /x9
    INFO_ADDON = "Dressed to the x9s, version %s",
    INFO_CLIENT = "Game version %s, build %s, date %s, interface %s",
    INFO_CLIENT_MISSING = "GetBuildInfo is missing in this client.",
    INFO_PROJECT = "WOW_PROJECT_ID: %s",
    USAGE = "Commands: /x9, /x9 probe, /x9 probe missing",

    -- /x9 probe
    PROBE_IN_COMBAT = "The probe does not run in combat. Try again after the fight.",
    PROBE_EXISTS = "exists",
    PROBE_MISSING = "missing",
    PROBE_LINE = "%s: %s",
    PROBE_LINE_SAMPLE = "%s: %s [%s]",
    PROBE_CALL_FAILED = "call failed: %s",
    PROBE_TEMPLATE = "%s (%s)",
    PROBE_SUMMARY = "Probe: %d checked, %d exist, %d missing.",
}
