# Pack schema, version 1 (frozen)

A pack is a plan for one class, one or both factions and one target level, written as data. It is a Lua file in `Packs\` that calls `ns.RegisterPack` once with a table. The addon checks the table when it loads. A pack with any fault is refused, with one chat line per fault after login, and the guard keeps working without it.

What every class shares (level sizes, dungeons, shared quests, reputation items, enchants, consumables, profession caps) lives once in the common pack, `Packs\Common.lua`, and a class pack refers to those rows by ID. See "The common pack". At login the addon picks the pack that serves the character; with none, it runs as the XP guard only. See "Which pack a character gets".

Version 1 is frozen. A pack that needs something this schema cannot say raises `schema` to 2, and this version of the addon refuses it. Later versions of the addon keep reading version 1 packs. The additions of 25 December 2026 keep the number at 1, because no saved state changes meaning; but a pack that refers to the common pack, or names a list of factions, is refused by addon versions older than 25 December 2026 (see "Additions of 25 December 2026").

File names follow `Packs\<Faction>_<Class>_<Level>.lua`, or `Packs\<Class>_<Level>.lua` for a pack that serves both factions. `Packs\Common.lua` is the common pack, and `Packs\Template.lua` an empty pack to copy (see `briefs\PACK-CONVERSION.md`).

## Rules for values

- Never put an item ID, quest ID, area ID, spell ID or XP value into a pack from memory. Every one must be verified in Forever. Forever's quest IDs are not Classic's.
- Every number that can be wrong carries a `status`. A value whose status is not `measured` or `confirmed` is planned at `value`, its highest, and shown with its status tag.
- Text in a pack (`title`, set titles, `note`) is shown as it is.

### Status values

| Status | Meaning |
|---|---|
| `measured` | Seen by the addon in Forever |
| `confirmed` | Checked in Forever by hand |
| `reported` | From a source that says it is Forever data, not checked |
| `baseline` | From a general rule, such as the XP falloff |
| `conflicting` | Sources disagree. `value` is the highest, `low` the lowest |
| `unknown` | Not known. The addon plans nothing on it |

### XP field

Used by `quests[...].xp`, a step's `xp` and `xpPerLevel[...]`:

```lua
{ value = 8850, low = 3300, status = "conflicting" }
```

| Field | Type | Notes |
|---|---|---|
| `value` | number | The XP planned with. Without it the XP is unknown |
| `low` | number | The lowest reported value, for `conflicting` |
| `status` | text | A status value. Missing means `unknown` |

## The whole table

Fields marked required must be there. Every other field is optional.

```lua
ns.RegisterPack({
  id = "horde-hunter-19",          -- required, unique
  schema = 1,                      -- required. A higher number is refused
  title = "Hunter 19 (Horde)",     -- required
  class = "HUNTER", faction = "Horde", targetLevel = 19,   -- required
  -- or faction = { "Horde", "Alliance" }; races = { "Orc", "Troll" } limits it to those races
  specs = { "marksmanship" },
  dataBuild = 71427, dataDate = "2026-12-17",              -- required

  sets = { { id = "damage", title = "Max damage" }, { id = "flag", title = "Flag carrying" } },
  roles = { { id = "dps", title = "Damage", sets = { "damage" } },
            { id = "fc", title = "Flag carrier", sets = { "flag" } } },

  xpPerLevel = { [18] = { value = 19400, status = "reported" } },  -- or "common"

  items = {
    { id = 0, slot = "FINGER", sets = { "damage" }, tier = "must",
      source = { type = "quest", quest = 0 },
      enchant = { kind = "spell", id = 0, status = "reported" },
      count = 1, status = "confirmed" },
    { id = 0, common = true, sets = { "flag" }, enchant = { id = 0, common = true } },
    { id = 0, slot = "NECK", needs = { faction = "Alliance" }, source = { type = "reputation" } },
  },

  quests = {
    [0] = { level = 27, minLevel = 18, dungeon = "SFK",
            xp = { value = 8850, low = 3300, status = "conflicting" } },
    [1] = "common",
  },

  neverTurnIn = { },

  dungeons = {
    SFK = { enemyMaxLevel = 26, instanceID = 0, status = "reported" },
    BFD = "common",
  },

  steps = {
    { id = "explore-x", type = "explore", phase = 12, area = 0,
      xp = { value = 0, status = "unknown" } },
    { id = "quest-x", type = "quest", quest = 0, action = "turnin", phase = 18,
      needs = { carry = true }, after = { "explore-x" } },
    { id = "craft-x", type = "craft", item = 0, phase = 15 },
    { id = "train-x", type = "train", phase = 10, manual = true, note = "..." },
    { id = "leave-x", type = "note", phase = 19, atTarget = true },
    { id = "horde-x", type = "note", phase = 12, needs = { faction = "Horde" } },
  },

  prep = {
    professions = { { skillLine = 0, targets = { [10] = 75, [19] = 150 } } },
    consumables = { { item = 0, count = 5 }, { item = 1, count = 5, common = true } },
    ammo = { { item = 0, count = 1000 } },
    petFood = { { item = 0, count = 20 } },
    buffs = { { spell = 0 } },
    campBuffs = { { spell = 0 } },
  },
})
```

The IDs in this example are placeholders that show the format only.

## Header

| Field | Type | Required | Notes |
|---|---|---|---|
| `id` | text | yes | Unique among all packs. A second pack with the same `id` is refused |
| `schema` | number | yes | `1`. Higher is refused |
| `title` | text | yes | Shown in setup and `/x9 packs` |
| `class` | text | yes | The second value of `UnitClass("player")`, such as `"HUNTER"` |
| `faction` | text, or a list of text | yes | The first value of `UnitFactionGroup("player")`, such as `"Horde"`, or a list such as `{ "Horde", "Alliance" }` for a pack that serves both. Rows for one faction only carry `needs.faction` (addition of 25 December 2026) |
| `races` | list of text | | Addition of 25 December 2026. The second values of `UnitRace("player")` the pack serves. Without it, every race of its class and factions |
| `targetLevel` | number | yes | Choosing the pack in setup sets the guard's target level to it. Also picks among the packs that serve a character (see "Which pack a character gets") |
| `roles` | list | | Addition of 25 December 2026. The roles the pack offers, each with its sets. See "Roles" |
| `strictFrom` | number | | The level from which the route is played step by step; below it the character levels freely. 1 to `targetLevel`. Without it, it is computed. See "Additions to version 1" |
| `specs` | list of text | | The specs the pack plans for. Setup offers them. A step can require one (`needs.spec`) |
| `dataBuild` | number | yes | The client build the data was checked on |
| `dataDate` | text | yes | The date the data was checked, `YYYY-MM-DD` |

## `sets`

A list of `{ id = <text>, title = <text> }`, both required. Items name the sets they belong to, steps can require a set the player wants (`needs.set`), and setup offers every set. The core has no list of sets of its own. A pack's `roles` group its sets (see "Roles").

## `xpPerLevel`

`[level] = <XP field>`: the XP needed to go from the start of that level to the next. The addon uses it only when the client and its own measurements do not have the value. `xpPerLevel = "common"` takes the common pack's level sizes.

## `items`

A list. Each item:

| Field | Type | Notes |
|---|---|---|
| `id` | number | Required. The item ID |
| `slot` | text | Groups the Gear tab, shown as written. Items of one slot and set are variants of each other: the first one that is not skipped is the pick |
| `sets` | list of set IDs | Each must exist in `sets` |
| `best` | list of set IDs | Optional, see "Additions to version 1": the sets in which this item is the best pick for its slot |
| `tier` | text | `must`, `want` or `optional` |
| `source` | table | Where the item comes from, see below |
| `enchant` | table | The target enchant: `kind` (`spell` or `item`), `id` (number), `status` |
| `count` | number | How many are wanted, 1 when missing |
| `status` | text | A status value for the item data |
| `needs` | table | Addition of 25 December 2026. `race` and `faction` only (text, as in a step's `needs`): the item is for those characters. Without it, the item is for everyone the pack serves |
| `common` | `true` | Addition of 25 December 2026. The fields the item does not have come from the common pack's item with the same `id`. An `enchant` can also say `common = true` with its `id` |

`source`:

| Field | Type | Notes |
|---|---|---|
| `type` | text | `quest`, `dungeon`, `world`, `craft`, `vendor`, `reputation`, `pvp` or `event` |
| `quest` | number | For `quest`: the quest ID. The quest's turn-in step gives the item, and its XP is the item's XP cost. A quest without a step whose `minLevel` is the target level and whose XP is unknown shows as "not planned: XP cost at 19 unknown" |
| `dungeon` | text | For `dungeon`: a key of `dungeons` |
| `profession` | text | For `craft`: the profession name. Setup lists every name used here as a crafter the player can use (`needs.crafter`) |

## `quests`

`[questID] = { ... }`, or `[questID] = "common"` for the common pack's row (addition of 25 December 2026). Every quest step's `quest` must be a key here.

| Field | Type | Notes |
|---|---|---|
| `level` | number | The quest's level, for the XP falloff |
| `levelProposed` | true/false | Addition of 28 December 2026. `level` is a proposal. The ledger then plans the full XP at every character level, without the reduction for a low-level quest, and marks the row "proposed" |
| `minLevel` | number | The level needed to take it. A step waits for it |
| `dungeon` | text | A key of `dungeons`, shown as where the step happens |
| `xp` | XP field | The full XP at or below the quest's level |

## `neverTurnIn`

A list of quest IDs. When one of them opens a quest window, the turn-in warning shows its strongest wording, and the Complete button of the reward window stays disabled until a hold-to-confirm. These quests are not steps.

## `dungeons`

`[key] = { ... }`, or `[key] = "common"` for the common pack's row (addition of 25 December 2026). The key is short text, such as an abbreviation, and is shown as it is.

| Field | Type | Notes |
|---|---|---|
| `enemyMaxLevel` | number | The highest enemy level, for the carry rule |
| `instanceID` | number | The eighth value of `GetInstanceInfo()` inside it, for the dungeon alarm |
| `status` | text | A status value |
| `entryLevel` | number | Addition of 25 December 2026. The level to enter. Data only: nothing shows it yet |
| `carryNote` | text | Addition of 25 December 2026. A note on being carried there, such as the helper level that keeps kill XP at zero. Since 28 December 2026 it shows as "Carry: ..." under the tracker's note and in the Route tab's tooltip, for a dungeon step and for a quest step whose quest names the dungeon |

## `steps`

A list, in the pack's own order. The route orders steps by `phase`, then so that every step comes after its `after` steps, then by this order.

| Field | Type | Notes |
|---|---|---|
| `id` | text | Required, unique within the pack |
| `type` | text | Required, see the table below |
| `phase` | number | The level from which the step can be done. Missing means no level is needed |
| `after` | list of step IDs | Steps that must be done first. Each must exist |
| `needs` | table | Conditions from setup, see below. All must hold, or the step is not in the route |
| `manual` | boolean | The step is never detected: the player presses Done |
| `note` | text | Shown as what to do, as written |
| `atTarget` | boolean | The step is for the target level itself. It is listed under "Left for the target level" and never counted as a way to ding the target |
| `xp` | XP field | The XP of a step that is not a quest turn-in, such as a discovery |
| `dungeon` | text | A key of `dungeons`, shown as where the step happens |
| `spells` | list of text | `train` steps only: the abilities the step teaches, written exactly as the game's spellbook names them |
| `ranks` | list of text | `train` steps only: higher ranks the step teaches, listed but never checked. See "Additions to version 1" |
| `doneWhen` | table | Evidence the game can check for a step its type cannot detect. See "Additions to version 1" |
| `location` | list | Where the step happens: the giver, objective and turn-in of a quest, a trainer, a vendor. See "Additions to version 1" |

Step types and their own fields:

| Type | Fields | Done when |
|---|---|---|
| `quest` | `quest` (required, a key of `quests`), `action`: `turnin` (default), `accept` or `complete` | `turnin`: turned in. `accept`: in the log or turned in. `complete`: objectives complete or turned in |
| `item` | `item`, `count` | The item is in the bags (with `count`), equipped, or in the bank |
| `dungeon` | `item`, `count` | As `item`. Without `item`: Done |
| `craft` | `item`, `count` | As `item`. Without `item`: Done |
| `buy` | `item`, `count` | As `item`. Without `item`: Done |
| `explore` | `area` (an area ID for `C_Map.GetAreaInfo`) | The discovery message names the area. Areas discovered before the addon was installed need Done |
| `level` | `level` | The character's level reaches it |
| `skill` | `skillLine`, `skill` | The profession of that skill line reaches the rank |
| `reputation` | `faction` (faction ID), `standing` (the `reaction` number of `C_Reputation.GetFactionDataByID`) | The standing reaches it |
| `train` | `spells`, `ranks` | Every name in `spells` is in the spellbook. Until then, or without `spells`: Done. A name that differs from the game's never matches, so Done stays as a backup |
| `tame` | | The character has a pet out (`UnitExists("pet")`). Until then: Done |
| `note` | | Done, or its `doneWhen` |

A step with `doneWhen` is also done when every rule of its `doneWhen` holds, whatever its type (see "Additions to version 1"). `manual` still wins: a manual step is never detected.

Only a quest step with `action = "turnin"` gives the quest's XP. Any step can carry its own `xp`.

### `needs`

| Key | Value | Holds when |
|---|---|---|
| `carry` | boolean | The setup answer for being carried equals it |
| `gold` | `"some"` or `"plenty"` | The player has at least that much gold (none, some, plenty) |
| `materials` | boolean | The setup answer for having materials equals it |
| `crafter` | text | The player can use a crafter of that profession |
| `extraTalents` | boolean | The setup answer for extra talent points equals it |
| `set` | a set ID | The player wants that set |
| `race` | text | The second value of `UnitRace("player")` equals it. Race-specific steps are written this way. An unknown race never holds |
| `faction` | text | Addition of 25 December 2026. The first value of `UnitFactionGroup("player")` equals it, so one pack can hold Horde and Alliance steps side by side |
| `spec` | one of `specs` | The spec chosen in setup equals it |

Any other key is a fault.

## `prep`

| Field | Entries |
|---|---|
| `professions` | `{ skillLine = <number, required>, targets = { [level] = rank } }`. The Prep tab shows the target for the current level: the rank of the lowest level in `targets` that is not below the character's level |
| `consumables`, `ammo`, `petFood` | `{ item = <number, required>, count = <number> }` |
| `buffs`, `campBuffs` | `{ spell = <number, required> }` |

Every entry can also have `minLevel` (number, the level to use it), `status` (a status value) and `common = true` (the fields it does not have come from the common pack's entry with the same `item` or `spell`). Additions of 25 December 2026; `minLevel` and `status` are data only.

## Faults

A pack is refused, and the chat names the field, when any of these is found:

- a required field is missing
- a field has the wrong type
- an unknown step type, quest action, tier, source type, enchant kind, gold value or status
- an unknown key in `needs`
- a step ID used twice
- an `after` entry that names no step, or a set ID that names no set (in an item's `sets` or in `needs.set`)
- a `needs.spec` that is not in `specs`
- a quest step without `quest`, or whose `quest` is not in `quests`
- `schema` above 1
- an `id` already used by a registered pack
- a `best` entry that names no set, or a set that is not in the item's own `sets` (addition of 23 December 2026)
- an unknown key in `doneWhen`, a value of the wrong type in it, `rank` or `maxRank` without `profession`, or `flightMap` without `zone` (addition of 24 December 2026)
- in a `location` point: a `point` that is not one of the words below, no `zone`, an `x` or `y` that is not a number from 0 to 100, only one of `x` and `y`, or an unknown `status` (addition of 24 December 2026)
- an empty `faction` or `races` list, or an entry in them that is not text (addition of 25 December 2026)
- an unknown key in an item's `needs`, or a value in it that is not text (addition of 25 December 2026)
- in `roles`: a role without `id`, `title` or `sets`, an empty `sets`, a set ID that names no set, or a role ID used twice (addition of 25 December 2026)
- a reference to a common row that does not exist, or any reference while the common pack is not loaded (one fault for the pack) (addition of 25 December 2026)

Fields the schema does not name are ignored, except in `needs`.

## Additions to version 1

Added on 23 December 2026. The schema number stays 1: packs without these fields work exactly as before, and older versions of the addon ignore fields they do not know (see above), so a pack that uses them still loads there.

### `items[].best`

```lua
{ id = 0, slot = "CHEST", sets = { "damage", "utility" }, best = { "damage" }, ... }
```

A list of set IDs: the sets in which this item is the best pick for its slot. Optional. Each entry must be a set of the pack and must also be in the item's `sets`; otherwise the pack is refused with a fault naming the entry.

- The pick for a slot and set is the first item of that slot and set that is best for the set and not skipped. If there is none, it is the first item that is not skipped, as before. Skipping the best item's step therefore moves the pick to the next variant.
- The Gear tab writes the word "best" before the state and tier of an item that is best for a set being shown, and lists best items first within a slot.
- The item tooltip line reads "x9s: best for <set titles>, <slot>".
- Two items may be best for the same slot and set where a slot is worn twice (two rings, two trinkets). The first one in pack order is the pick.

### Slot names the doll knows

Added on 23 December 2026, with the Gear tab's paper doll. No schema change: an item's `slot` is still free text, shown as written. The doll places these words (compared without case) at its positions:

| Where | Words |
|---|---|
| Left column | `HEAD`, `NECK`, `SHOULDER`, `BACK`, `CHEST`, `WRIST` |
| Right column | `HANDS`, `WAIST`, `LEGS`, `FEET`, `FINGER`, `TRINKET` |
| Bottom row | `MAINHAND`, `OFFHAND`, `RANGED`, `AMMO` |

Any other word still works: the item lands in an "Other" row under the doll, in pack order, with its own word as the label (the hunter pack's `QUIVER`, for example). A slot worn twice (two rings, two trinkets) is one doll position; use `count` on the item, as the schema already allows.

### `steps[].doneWhen`

Added on 24 December 2026. Optional. Evidence the game can check, for steps their type cannot detect (notes, profession training, visits, reminders). Every key given must hold; then the step is done, as if the player pressed Done. Until then the step stays open and the Done button stays as the backup: a rule never says "not done", only "done" or "cannot tell yet".

```lua
{ id = "prof-lw-50", type = "note", phase = 10,
  doneWhen = { profession = "Leatherworking", rank = 50, maxRank = 150 }, note = "..." },
{ id = "first-city", type = "note", phase = 10,
  doneWhen = { zone = "Orgrimmar", flightMap = true }, note = "..." },
```

| Key | Value | Holds when |
|---|---|---|
| `learned` | list of text | The game lists every one of these professions (names as the game writes them) |
| `dropped` | text | The game listed this profession on this character before, and now lists other professions but not this one. An empty list is never taken as evidence |
| `profession` | text | The game lists the profession, and with `rank` its rank is at least `rank`, with `maxRank` its highest rank (the training taken) is at least `maxRank` |
| `rank`, `maxRank` | number, or a profession cap ID | Only with `profession`. A text value names a cap of the common pack (`"journeyman"`) and is replaced by its `maxRank` when the pack registers (addition of 25 December 2026) |
| `zone` | text | The character is in the zone (the zone name the game shows), or has been since the pack named it |
| `flightMap` | `true` | Only with `zone`: the flight master's map was also opened in that zone |
| `level` | number | The character's level is at least this |
| `tooltip` | item ID | The item's tooltip was shown while the character owned the item |

Names are compared exactly, as the game writes them: a localised client does not match English names, and those steps keep the Done button. What the checks remember (professions seen, pack zones visited, flight maps opened in pack zones, pack tooltip items seen) is saved per character.

### `steps[].location`

Added on 24 December 2026. Optional. A list of points: where the step sends the player. The addon marks the current step's point on the world map, on the minimap and with the arrow of the box's "Where to go" section, and names its zone once in the box. ("The tracker" in this file is the box's "Next step" section.)

```lua
{ id = "orc-788", type = "quest", quest = 788, phase = 2, location = {
    { point = "giver", zone = "Durotar", x = 42.1, y = 68.3, status = "reported",
      place = "Valley of Trials (the Den)", npc = "Gornek" },
    { point = "objective", zone = "Durotar", x = 42.0, y = 62.9, status = "reported" },
    { point = "turnin", zone = "Durotar", x = 42.1, y = 68.3, status = "reported" },
} },
```

| Key | Value | Meaning |
|---|---|---|
| `point` | text, required | `giver`, `objective`, `turnin`, `trainer`, `vendor`, `flightmaster` or `entrance` |
| `zone` | text, required | The zone, as the game names its map. The addon finds the map by this name at runtime; when it cannot, it shows the name and no pin |
| `x`, `y` | number, 0 to 100 | The position on the zone's map, as the game's coordinates read. Both or neither: without them the point has a zone and no pin |
| `place` | text | The subzone or a landmark, shown as written |
| `npc` | text | The person, mob or object there, shown as written. The marker key matches a target by this name, so for one person or mob write it exactly as the game does |
| `npcID` | number | Addition of 29 December 2026. That NPC's ID, as in the unit's GUID. When it is there, the marker key also needs the same ID. Only measured IDs |
| `status` | status value | How far the position can be trusted (see "Status values"), shown in the pin's tooltip |

Which point a step shows:

- A quest step: the `giver` until the quest is in the log (always the giver for an `accept` step), the `objective` while it is open, the `turnin` once it is complete. While the quest is in the log, the game's own mark for it comes first; the pack's point is the fallback. A quest in the log without an `objective` point shows its zone when all its points share one.
- Any other step: its first point with `x` and `y`, else its first point.
- No `location`: no mark, and the tracker shows the dungeon as before, or nothing.

### `strictFrom`: free levelling, then the steps

Added on 24 December 2026. Optional header field, a level from 1 to `targetLevel`. The route has two phases:

- **Free levelling**, below that level: the tracker shows one goal, "Level to <N> any way you like", with the character's progress. No step is current: no arrow, no pins, nothing that holds the player back (the turn-in guard stays active at every level). The pack's quest steps below that level are a levelling route the player can switch on in Setup ("Show a levelling route", off by default).
- **Strict**, from that level: the route is played in order as before. Its first step is one training step with every ability of the pack's training steps up to that level (their `spells` and `ranks`), ticked one by one; it is done when every one of those training steps is done, or by Done. Training steps above that level stay at their own levels. Steps below that level that are neither quests nor training (a profession to learn, say) move to that level, after the training step.

Reaching that level shows one warning, on screen and in chat, with the guard's alert sound, until the player acknowledges it (after the fight, never in one). A character already above that level when the addon loads goes straight to strict, without the warning.

Without `strictFrom`, the level is the lowest phase of any step that leads to a gear item: a quest step whose quest is the `source` of a pack item, a `dungeon` or `craft` step with an `item`, a `tame` step (the pet), or any step whose `item` comes from a quest, a dungeon or a craft. Steps of "any level" (no phase) do not count. A pack with none of these has no free phase: the whole route is strict, as before.

### `steps[].ranks`, and a step's list of things to get

Added on 24 December 2026. Optional, `train` steps only: a list of text naming the higher ranks the step teaches, such as `"Raptor Strike rank 2"`. A higher rank has the same spellbook name as rank 1, and the addon has no verified way to tell ranks apart, so ranks are listed but never checked and never hold a step back.

```lua
{ id = "train-8", type = "train", phase = 8, spells = { "Concussive Shot" },
  ranks = { "Raptor Strike rank 2" } },
```

A step that lists things to get shows them one by one in the tracker, the step's tooltip on the Route tab and the arrow: a header such as "Train 1/3", then one line per thing with a mark, `[x]` known, `[ ]` still to get, `[?]` the game cannot tell, `[-]` a rank (not checked). The count leaves the ranks out. Each thing is ticked when the game shows it, without a reload; the step is done when the last one is. The lists are:

- a `train` step's `spells`, checked in the spellbook (never the action bars), then its `ranks` (header "Train");
- a `doneWhen`'s `learned` professions, checked in the profession list (header "Learn").

The spellbook and the profession list are read on game events and outside combat; a check in a fight uses the last read and runs again when the fight ends. A `train` step without a `note` is named by its `spells` and `ranks`: "Train: Concussive Shot, Raptor Strike rank 2."

### Generated locations

The hunter pack's locations are generated by `tools\pack_locations.py` from the research file `hunter-19-step-locations.csv`, between the `-- BEGIN LOCATIONS` and `-- END LOCATIONS` lines. Run it again after the file changes; do not edit that block by hand. The file's status words are kept as they are, and a row without coordinates keeps its zone and gets no pin.

## Additions of 25 December 2026

The schema number stays 1. Saved state written by older versions still loads unchanged, and the new saved fields (`profile.role`, `noPackNoticed`, `targetAsked`) are additions that older versions ignore, so no migration is needed. Packs without the new fields work exactly as before. The other direction is not true for two of them: an older addon refuses a pack whose `faction` is a list, or that refers to the common pack (it sees text where it expects a table). Ship packs that use them only with this version or later.

### Which pack a character gets

The addon reads the character with three calls (each in `/x9 probe`, and the result in `/x9 packs` and `/x9 bug`):

| Value | Read with | Compared with |
|---|---|---|
| class | second value of `UnitClass("player")` | `class` |
| race | second value of `UnitRace("player")` | `races`, `needs.race` |
| faction | first value of `UnitFactionGroup("player")` | `faction`, `needs.faction` |

These are language-neutral tokens. A value the game does not give (or gives as a secret) is unknown: an unknown class or faction matches no pack, an unknown race matches only packs without `races`, and a row limited to a race never applies.

A pack serves the character when its `class` equals the class, the faction is one of its `faction`, and, when it has `races`, the race is one of them. Among the packs that serve the character, the addon picks:

1. the pack whose `targetLevel` equals the guard's target level, when the guard has one;
2. else the pack with the lowest `targetLevel` at or above the character's level;
3. else, when the level cannot be read, the first one registered.

At every login and reload, when no pack is chosen yet, or the chosen pack no longer serves the character (removed, or another character), the addon chooses that pack, keeping the guard's target level when it has one. "Guard only", chosen in setup, stays. When no pack serves the character, the addon says so once in chat, in plain words, and runs as the XP guard only: the turn-in warning and the alarms work as usual. It says it again only after a pack has served the character in between. Setup still lists only the packs that serve the character.

A pack brings its target level. A character no pack serves and without a target level is asked for one in a small panel at login (19 suggested; past 19, the next level that ends in 9), because without a target the turn-in warning only previews. The panel stays, also after a reload, until the player sets a target or chooses "No target"; then it does not come back (`targetAsked`, saved per character).

### Faction and race on rows

A step's `needs.faction` and `needs.race`, and an item's `needs` (`race` and `faction` only), limit a row to those characters. A row without them is for everyone the pack serves. So one pack for both factions holds its Horde and Alliance rows side by side.

The rest of the addon reads the character's copy of the pack: the pack itself when every item applies, or the same pack with only the items that apply. Steps that do not apply are left out of the route, as any step whose `needs` do not hold.

### Roles

```lua
roles = {
  { id = "damage", title = "Damage", sets = { "damage", "flag" } },
  { id = "healer", title = "Healer", sets = { "healing" } },
},
```

Optional. Each role needs an `id` (unique in the pack), a `title` (shown as written) and `sets`, a list of the pack's set IDs. Choosing the pack brings its first role and that role's sets; a pack without roles brings every set, as before. Setup row 8 then reads "8. Role, then sets you want" and leads with a role button that cycles through the roles; choosing a role sets the sets you want to that role's sets, and the set toggles after it still change one set at a time. With one role or none, setup does not ask: row 8 is the set toggles alone. The role chosen is saved per character (`profile.role`).

Decision of 28 December 2026 (Florin): roles are only for classes that play differently, such as healer or damage, or tank or damage. Gear variants of one way to play are sets, not roles. So the Hunter 19 (Horde) pack offers no roles: max damage, flag carrying and utility stay sets chosen in setup.

### The common pack

`Packs\Common.lua` loads before the class packs and calls `ns.RegisterCommon` once:

```lua
ns.RegisterCommon({
  schema = 1, dataBuild = 71427, dataDate = "2026-12-23",           -- required
  xpPerLevel = { [1] = { value = 400, status = "baseline" } },
  dungeons = { RFC = { enemyMaxLevel = 16, status = "reported", carryNote = "..." } },
  quests = { [0] = { level = 27, minLevel = 18, xp = { value = 0, status = "reported" } } },
  items = { { id = 0, slot = "NECK", source = { type = "reputation" }, needs = { faction = "Horde" },
              status = "reported" } },
  enchants = { [0] = { kind = "spell", id = 0, status = "reported" } },  -- keyed by id
  prep = { consumables = { { item = 0, minLevel = 12, status = "reported" } }, buffs = {}, campBuffs = {} },
  professionCaps = { journeyman = { maxRank = 150, minLevel = 10, minSkill = 50, status = "reported" } },
})
```

Its tables follow the same rules as a pack's, plus `enchants` (`[id] = { kind, id, status }`) and `professionCaps` (`[id] = { maxRank = <number, required>, minLevel, minSkill, status }`). A faulty common pack is refused like a pack, and every class pack that refers to it is then refused too. Only class-neutral data belongs here: a row that differs by class stays in the class pack.

A class pack refers to a common row by its ID:

| Where | Reference | Result |
|---|---|---|
| `xpPerLevel` | `"common"` | The common level sizes |
| `quests[id]`, `dungeons[key]` | `"common"` | The common row with that key |
| an item | `common = true` | The fields the item does not have come from the common item with the same `id`. The class pack adds its own `sets`, `best`, `tier`, `count` |
| an item's `enchant` | `{ id = <id>, common = true }` | The common enchant with that `id` |
| a `prep` entry | `common = true` | The fields it does not have come from the common entry with the same `item` (or `spell`) |
| a step's `doneWhen.rank` or `maxRank` | a cap ID, such as `"journeyman"` | That cap's `maxRank` |

The rows are copied into the class pack when it registers, before it is checked, so everything else reads one complete pack and a value corrected in the common pack is corrected in every pack that refers to it. The class pack's own fields always win over the common row's.

## Additions of 28 December 2026

All optional. A pack without them behaves as before.

### `materials`

A list at the top of the pack: what the character should hold for its crafts. Only the Quartermaster reads it: a row that is short (bags and bank) shows on the player's other characters as "Send: N x item".

| Field | Type | Meaning |
|---|---|---|
| `item` | number | Required. The item ID |
| `count` | number | How many to hold. 1 when left out |
| `note` | text | For the pack's author; not shown |
| `status` | text | A status label, as elsewhere |

`/x9 packcheck` asks the game for these IDs too. No pack has the list yet: the research files name three materials without counts (P-missing, part 2).

### `items[].enchantFor`

A table from set ID to an enchant (the same fields as `enchant`, `{ id = <id>, common = true }` included). For an item that two roles use with different enchants: `enchant` stays the default, `enchantFor` names another for some sets.

The enchant shown (Gear tab, ready check) is the one of the first set the player chose that the item belongs to, the role's sets first, then pack order: that set's `enchantFor` entry, or `enchant` when it has none. A tick in the ready check is kept for the enchant it was made for.

```lua
{ id = 253913, common = true, sets = { "healing", "utility", "shadow" },
    enchant = { id = 25079, common = true },
    enchantFor = { shadow = { kind = "spell", id = 25073, status = "confirmed" } } },
```

### `steps[].needs.set` as a list

`needs.set` may be a list of set IDs: the step is in the route when any one of them is chosen. A single text works as before.

### `sets[].switch` and `sets[].needs`

A set with `switch = true` is only an answer in Setup row 8 (for steps that name it in `needs.set`): it holds no gear, so the Gear tab's set buttons, the twink card and the set celebrations leave it out, and a pack without roles starts with it off. Its optional `needs` (`carry`, `materials`, `extraTalents`, each true or false) say when Setup shows it; while they fail the button is hidden.

```lua
{ id = "held", title = "Held quests (level 18)", switch = true, needs = { carry = true } },
```

## Additions of 28 December 2026 (second)

### `steps[].needs.notRace`

A list of race words: the step is for every race the pack serves except these. For a race whose word is not known yet (Skyborne): the step names the pack's other races instead. A character whose race cannot be read gets no such step.

```lua
{ id = "skyborne-94006", type = "quest", quest = 94006, phase = 10,
    needs = { notRace = { "NightElf", "Tauren" } } },
```

### `items[].source.chain`

For a quest reward: the quest IDs that must be done before the source quest, in order. Each should be a key of `quests`. Only the Gear tab reads it: when no step of the pack plans the reward, its line ends with what the chain and the quest give together at the pack's planned values, "not planned: its quests give 17385 XP (reported)", with "at level 19" when the quest can only be turned in at the target level. Nothing is shown when one of the values is unknown, or when a step of the pack has the quest or the item (the route then shows the cost).
