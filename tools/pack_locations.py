"""Fill the hunter pack's step locations from the research CSV.

Usage: py tools/pack_locations.py [repo root]

Reads briefs/resources/pack-data/hunter-19-step-locations.csv and rewrites the
block between "-- BEGIN LOCATIONS" and "-- END LOCATIONS" in
Packs/Horde_Hunter_19.lua. Every value comes from the CSV as written: no
coordinate is added, rounded or guessed. Rows without x and y keep their zone
(the addon shows the zone name and no pin). Rows without a zone, and rows that
match no step, are listed and left out. If the CSV is missing, the block is
written empty and the pack still loads.

How a row finds its steps (see briefs/U-notes.md):
  * a quest ID: every quest step of that quest, and every item step whose
    item's source is that quest
  * a step ID: that step
  * the named links in LINKS below (the CSV's own words for what they are)
  * dungeon-<key>: the dungeon steps of that dungeon key (point "entrance"),
    and, as their objective, the quest steps of a quest in that dungeon when
    the CSV has no objective row for the quest
"""
import csv, os, re, sys

ROOT = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_PATH = os.path.join(ROOT, "briefs", "resources", "pack-data", "hunter-19-step-locations.csv")
PACK_PATH = os.path.join(ROOT, "Packs", "Horde_Hunter_19.lua")
COMMON_PATH = os.path.join(ROOT, "Packs", "Common.lua")
BEGIN, END = "-- BEGIN LOCATIONS", "-- END LOCATIONS"

POINTS = {"giver": "giver", "objective": "objective", "turnin": "turnin", "trainer": "trainer",
          "vendor": "vendor", "flightmaster": "flightmaster", "dungeon_entrance": "entrance"}
STATUSES = {"reported", "baseline", "unknown", "measured", "confirmed", "conflicting"}
# The CSV's dungeon refs -> the pack's dungeon keys
DUNGEONS = {"WC": "WC", "DM": "DM", "SFK": "SFK", "BFD": "BFD", "RFC": "RFC",
            "HoT": "Hall of Thanes", "RoL": "Ruins of Lordaeron"}


def read_pack(text):
    """Steps (id, type, quest, item, dungeon, phase), quest dungeons, item sources."""
    steps_start = text.index("    steps = {")
    steps_text = text[steps_start:text.index("\n    prep = {", steps_start)]
    steps = []
    for chunk in re.split(r"\n\s*\{ id = ", steps_text)[1:]:
        chunk = chunk.split("\n        {")[0]
        sid = re.match(r'"([^"]+)"', chunk).group(1)
        head = chunk.split("note =")[0]

        def field(name, kind):
            m = re.search(r"\b%s = %s" % (name, r'"([^"]+)"' if kind == "s" else r"(\d+)"), head)
            return (m.group(1) if kind == "s" else int(m.group(1))) if m else None
        steps.append({"id": sid, "type": field("type", "s"), "quest": field("quest", "n"),
                      "item": field("item", "n"), "dungeon": field("dungeon", "s"),
                      "phase": field("phase", "n")})
    quest_dungeon = {int(q): d for q, d in re.findall(r'\[(\d+)\] = \{[^}]*?dungeon = "([^"]+)"', text)}
    # A quest the pack takes from the common pack ([id] = "common") has its dungeon there.
    if os.path.exists(COMMON_PATH):
        common_text = open(COMMON_PATH, encoding="utf-8").read()
        common_dungeon = {int(q): d for q, d in
                          re.findall(r'\[(\d+)\] = \{[^}]*?dungeon = "([^"]+)"', common_text)}
        for q in re.findall(r'\[(\d+)\] = "common"', text):
            if int(q) in common_dungeon:
                quest_dungeon[int(q)] = common_dungeon[int(q)]
    items_text = text[text.index("    items = {"):text.index("\n    quests = {")]
    item_quest = {}
    for chunk in re.split(r"\n\s*\{ id = ", items_text)[1:]:
        m = re.match(r"(\d+),", chunk)
        q = re.search(r'source = \{ type = "\w+", quest = (\d+) \}', chunk)
        if m and q:
            item_quest[int(m.group(1))] = int(q.group(1))
    return steps, quest_dungeon, item_quest


# Named links: CSV ref -> function(step) -> bool, from the CSV row's own words
def links(steps):
    by_item = lambda ids: (lambda s: s["item"] in ids)
    return {
        "orc-learn-lw": lambda s: s["id"] == "prof-learn-lw-skinning",  # "Leatherworking and Skinning trainers"
        "pvp-insignia": by_item({274444}),                               # Brave Stonehide, the Insignia
        "wsg-entrance": lambda s: s["id"] == "orc-warsong-gulch",
        "svc-flight-orgrimmar": lambda s: s["id"] == "orc-orgrimmar",    # the step is the flight path
        # Orc file, section 5: training at 2 and 4 in the Valley of Trials, 6 to 12 in Razor
        # Hill. No file says where to train at 14, 16 and 18 (the Barrens levels): no location.
        "svc-hunter-trainer-valley": lambda s: s["type"] == "train" and s["id"].startswith("train-")
        and (s["phase"] or 0) <= 4,
        "svc-hunter-trainer-razorhill": lambda s: s["type"] == "train" and s["id"].startswith("train-")
        and 6 <= (s["phase"] or 0) <= 12,
    }


def lua_text(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'


def spot_for(row):
    zone, place = row["zone"].strip(), row["subzone"].strip()
    m = re.search(r"coordinates are on the (.+?) map", row["note"])
    if m:  # the row's zone names the place; the numbers belong to another map
        place, zone = zone if not place else place, m.group(1)
    spot = {"point": POINTS[row["point"]], "zone": zone}
    if row["x"].strip() and row["y"].strip():
        spot["x"], spot["y"] = row["x"].strip(), row["y"].strip()
    if place:
        spot["place"] = place
    if row["npc_or_object"].strip():
        spot["npc"] = row["npc_or_object"].strip()
    status = row["status"].strip()
    spot["status"] = status if status in STATUSES else "unknown"
    return spot


def spot_lua(spot):
    parts = ['point = %s' % lua_text(spot["point"]), 'zone = %s' % lua_text(spot["zone"])]
    if "x" in spot:
        parts += ["x = %s" % spot["x"], "y = %s" % spot["y"]]
    parts.append("status = %s" % lua_text(spot["status"]))
    extra = []
    if "place" in spot:
        extra.append("place = %s" % lua_text(spot["place"]))
    if "npc" in spot:
        extra.append("npc = %s" % lua_text(spot["npc"]))
    line = "        { " + ", ".join(parts) + ","
    if extra:
        line += "\n            " + ", ".join(extra) + ","
    return line + " },"


def main():
    text = open(PACK_PATH, encoding="utf-8", newline="").read()
    crlf = "\r\n" in text
    text = text.replace("\r\n", "\n")
    steps, quest_dungeon, item_quest = read_pack(text)
    located = {}  # step id -> list of spots
    report = {"rows": 0, "with_xy": 0, "unmatched": [], "no_zone": [], "dungeon_objectives": 0}

    if not os.path.exists(CSV_PATH):
        print("CSV not found:", CSV_PATH, "- the block is written empty")
        rows = []
    else:
        rows = list(csv.DictReader(open(CSV_PATH, encoding="utf-8")))
    named = links(steps)
    objective_quests = {int(r["ref"]) for r in rows if r["ref"].isdigit() and r["point"] == "objective"}
    for row in rows:
        report["rows"] += 1
        ref = row["ref"].strip()
        if row["point"] not in POINTS:
            report["unmatched"].append("%s (%s)" % (ref, row["point"]))
            continue
        if not row["zone"].strip():
            report["no_zone"].append(ref)
            continue
        spot = spot_for(row)
        targets = []
        if ref.isdigit():
            quest = int(ref)
            targets = [s for s in steps if s["type"] == "quest" and s["quest"] == quest]
            targets += [s for s in steps if s["item"] and item_quest.get(s["item"]) == quest and s["type"] != "quest"]
        elif any(s["id"] == ref for s in steps):
            targets = [s for s in steps if s["id"] == ref]
        elif ref in named:
            targets = [s for s in steps if named[ref](s)]
        elif ref == "rep-medallion":  # "Warsong Outriders items 20442, 20437"
            ids = {int(n) for n in re.findall(r"\d{4,}", row["note"])}
            targets = [s for s in steps if s["item"] in ids]
        elif ref.startswith("dungeon-") and ref[len("dungeon-"):] in DUNGEONS:
            key = DUNGEONS[ref[len("dungeon-"):]]
            targets = [s for s in steps if s["type"] == "dungeon" and s["dungeon"] == key]
            for s in steps:
                if s["type"] == "quest" and quest_dungeon.get(s["quest"]) == key \
                        and s["quest"] not in objective_quests:
                    located.setdefault(s["id"], []).append(dict(spot, point="objective"))
                    report["dungeon_objectives"] += 1
        if not targets and not ref.startswith("dungeon-"):
            report["unmatched"].append(ref)
            continue
        for s in targets:
            located.setdefault(s["id"], []).append(spot)
        if "x" in spot:
            report["with_xy"] += 1

    order = [s["id"] for s in steps if s["id"] in located]
    lines = [BEGIN + " (generated by tools\\pack_locations.py from hunter-19-step-locations.csv,",
             "-- 23 December 2026; do not edit by hand. x and y are 0 to 100 on the zone's map.)",
             "local LOCATIONS = {"]
    for sid in order:
        lines.append("    [%s] = {" % lua_text(sid))
        lines += [spot_lua(spot) for spot in located[sid]]
        lines.append("    },")
    lines += ["}", END]
    block = "\n".join(lines)
    start, stop = text.index(BEGIN), text.index(END) + len(END)
    text = text[:start] + block + text[stop:]
    if crlf:
        text = text.replace("\n", "\r\n")
    open(PACK_PATH, "w", encoding="utf-8", newline="").write(text)

    pins = sum(1 for sid in order for spot in located[sid] if "x" in spot)
    print("rows read: %d; steps with a location: %d of %d; spots: %d (%d with x and y, %d zone only)" % (
        report["rows"], len(order), len(steps), sum(len(v) for v in located.values()), pins,
        sum(len(v) for v in located.values()) - pins))
    print("dungeon entrances added as a quest's objective: %d" % report["dungeon_objectives"])
    print("rows without a zone (left out): %s" % (", ".join(report["no_zone"]) or "none"))
    print("rows matching no step (left out): %d: %s" % (len(report["unmatched"]), ", ".join(report["unmatched"])))
    print("steps without a location: %s" % ", ".join(s["id"] for s in steps if s["id"] not in located))


if __name__ == "__main__":
    main()
