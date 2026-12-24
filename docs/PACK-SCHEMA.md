# Pack schema, version 1 (frozen)

A pack is a plan for one class, one faction and one target level, written as data. It is a Lua file in `Packs\` that calls `ns.RegisterPack` once with a table. The addon checks the table when it loads. A pack with any fault is refused, with one chat line per fault after login, and the guard keeps working without it.

Version 1 is frozen. A pack that needs something this schema cannot say raises `schema` to 2, and this version of the addon refuses it. Later versions of the addon keep reading version 1 packs.

File names follow `Packs\<Faction>_<Class>_<Level>.lua`.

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
  specs = { "marksmanship" },
  dataBuild = 71427, dataDate = "2026-12-17",              -- required

  sets = { { id = "damage", title = "Max damage" } },

  xpPerLevel = { [18] = { value = 19400, status = "reported" } },

  items = {
    { id = 0, slot = "FINGER", sets = { "damage" }, tier = "must",
      source = { type = "quest", quest = 0 },
      enchant = { kind = "spell", id = 0, status = "reported" },
      count = 1, status = "confirmed" },
  },

  quests = {
    [0] = { level = 27, minLevel = 18, dungeon = "SFK",
            xp = { value = 8850, low = 3300, status = "conflicting" } },
  },

  neverTurnIn = { },

  dungeons = {
    SFK = { enemyMaxLevel = 26, instanceID = 0, status = "reported" },
  },

  steps = {
    { id = "explore-x", type = "explore", phase = 12, area = 0,
      xp = { value = 0, status = "unknown" } },
    { id = "quest-x", type = "quest", quest = 0, action = "turnin", phase = 18,
      needs = { carry = true }, after = { "explore-x" } },
    { id = "craft-x", type = "craft", item = 0, phase = 15 },
    { id = "train-x", type = "train", phase = 10, manual = true, note = "..." },
    { id = "leave-x", type = "note", phase = 19, atTarget = true },
  },

  prep = {
    professions = { { skillLine = 0, targets = { [10] = 75, [19] = 150 } } },
    consumables = { { item = 0, count = 5 } },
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
| `faction` | text | yes | The first value of `UnitFactionGroup("player")`, such as `"Horde"`. A pack names one faction: steps shared by both factions are written in both packs |
| `targetLevel` | number | yes | Choosing the pack in setup sets the guard's target level to it |
| `strictFrom` | number | | The level from which the route is played step by step; below it the character levels freely. 1 to `targetLevel`. Without it, it is computed. See "Additions to version 1" |
| `specs` | list of text | | The specs the pack plans for. Setup offers them. A step can require one (`needs.spec`) |
| `dataBuild` | number | yes | The client build the data was checked on |
| `dataDate` | text | yes | The date the data was checked, `YYYY-MM-DD` |

## `sets`

A list of `{ id = <text>, title = <text> }`, both required. Items name the sets they belong to, steps can require a set the player wants (`needs.set`), and setup offers every set. The core has no list of sets of its own.

## `xpPerLevel`

`[level] = <XP field>`: the XP needed to go from the start of that level to the next. The addon uses it only when the client and its own measurements do not have the value.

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

`source`:

| Field | Type | Notes |
|---|---|---|
| `type` | text | `quest`, `dungeon`, `world`, `craft`, `vendor`, `reputation`, `pvp` or `event` |
| `quest` | number | For `quest`: the quest ID. The quest's turn-in step gives the item, and its XP is the item's XP cost |
| `dungeon` | text | For `dungeon`: a key of `dungeons` |
| `profession` | text | For `craft`: the profession name. Setup lists every name used here as a crafter the player can use (`needs.crafter`) |

## `quests`

`[questID] = { ... }`. Every quest step's `quest` must be a key here.

| Field | Type | Notes |
|---|---|---|
| `level` | number | The quest's level, for the XP falloff |
| `minLevel` | number | The level needed to take it. A step waits for it |
| `dungeon` | text | A key of `dungeons`, shown as where the step happens |
| `xp` | XP field | The full XP at or below the quest's level |

## `neverTurnIn`

A list of quest IDs. When one of them opens a quest window, the turn-in warning shows its strongest wording, and the Complete button of the reward window stays disabled until a hold-to-confirm. These quests are not steps.

## `dungeons`

`[key] = { ... }`. The key is short text, such as an abbreviation, and is shown as it is.

| Field | Type | Notes |
|---|---|---|
| `enemyMaxLevel` | number | The highest enemy level, for the carry rule |
| `instanceID` | number | The eighth value of `GetInstanceInfo()` inside it, for the dungeon alarm |
| `status` | text | A status value |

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
| `race` | text | The second value of `UnitRace("player")` equals it. Race-specific steps are written this way, in one pack per faction |
| `spec` | one of `specs` | The spec chosen in setup equals it |

Any other key is a fault.

## `prep`

| Field | Entries |
|---|---|
| `professions` | `{ skillLine = <number, required>, targets = { [level] = rank } }`. The Prep tab shows the target for the current level: the rank of the lowest level in `targets` that is not below the character's level |
| `consumables`, `ammo`, `petFood` | `{ item = <number, required>, count = <number> }` |
| `buffs`, `campBuffs` | `{ spell = <number, required> }` |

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
| `rank`, `maxRank` | number | Only with `profession` |
| `zone` | text | The character is in the zone (the zone name the game shows), or has been since the pack named it |
| `flightMap` | `true` | Only with `zone`: the flight master's map was also opened in that zone |
| `level` | number | The character's level is at least this |
| `tooltip` | item ID | The item's tooltip was shown while the character owned the item |

Names are compared exactly, as the game writes them: a localised client does not match English names, and those steps keep the Done button. What the checks remember (professions seen, pack zones visited, flight maps opened in pack zones, pack tooltip items seen) is saved per character.

### `steps[].location`

Added on 24 December 2026. Optional. A list of points: where the step sends the player. The addon marks the current step's point on the world map, on the minimap and with an on-screen arrow, and names its zone in the tracker's "Where" line.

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
| `npc` | text | The person or object there, shown as written |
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
