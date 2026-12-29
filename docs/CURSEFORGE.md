# Draft of the CurseForge description

Listing title: **Dressed to the x9s: Twink Planner**. Summary line (one sentence): *Beta. Plan a twink and never level past your bracket by accident.*

Everything below the line is the description. Project logo: a 400 x 400 PNG. Add two or three real, unedited screenshots to the project's images.

---

## Dressed to the x9s

**Beta.** The XP guard has been tested in game. The class plans have not: read "How far to trust the numbers" before you trust one.

A twink planner for WoW Forever. Forever has no way to switch experience off, so every quest turn-in and every newly discovered area moves a twink towards the level that ends it. This addon keeps count for you.

### The XP guard (works for any class, with or without a plan)

- Shows your level, the XP in your bar and the headroom left at your target level.
- Previews what a quest turn-in will do to your bar when the reward window opens. If it would eat into your reserves or level you past your target, the Complete button stays disabled until you hold a confirm button.
- Raises an alarm for XP you did not plan at your target level, for rested XP there, and for a dungeon without a helper high enough to stop kill XP.
- Logs every XP gain with its source, and exports the measured values as text.

### Plans

A plan is a data pack for one class and bracket: sets, items, quests with their XP, dungeons, route steps and preparation. With a plan you get:

- **A route, step by step.** The XP guard box shows the next step and an arrow to it, marks steps done from what the game shows (quest turned in, item obtained, level reached, profession learned) and lets you skip and restore any step. A ledger simulates the XP of the whole route.
- **Gear.** A paper doll with one button per set, the best pick of each slot and every variant.
- **Preparation.** A ready check for consumables, buffs, enchants and professions before a battleground.
- **A first-run setup.** It asks what help you have (a carry, gold, materials, crafters) and which sets you want, and the route adapts.
- **Undo.** A skip, a Done press or a change of sets can be taken back.
- **Where you left off.** After a login, what your last session did and the next three steps.
- **Find.** One box over steps, items, quests and settings.
- **Quartermaster.** Your other characters see what the twink still needs from them.

Plans in this version, all for level 19: Hunter (Horde, Alliance), Warrior, Paladin, Rogue, Priest, Shaman, Mage, Warlock, Druid.

### What it does not do

- It never accepts, completes or turns in a quest for you, and it has no combat features.
- It warns; it cannot block XP. Kill XP and discovery XP arrive without asking.
- An addon that completes quests by itself does not press the Complete button, so the guard cannot stop it. The addon raises an alarm when a known one is loaded.
- Quests that complete from a pop-up never open the reward window: no preview there.

### How far to trust the numbers

- **Tested in game** on 28 and 29 December 2026 (game version 1.60.1, build 71619), on a low-level Orc hunter: the XP display, the turn-in preview, the lock on the Complete button, the alarm, the XP log, skip and undo, the login card and the map pins.
- **Not tested in game:** the class plans. Their items, quests and XP values come from research on community sources and on Classic Era data, and almost none has been measured in Forever.
- Check a quest's XP in its reward window before a turn-in that matters. The guard reads the real value from the game at that moment, whatever the plan says.

Forever is new and changes often. Every XP value and fact in a plan carries a label: measured, confirmed, reported, baseline, conflicting or unknown. Values that are not measured or confirmed are planned at their highest reported value. The addon measures real values as you play and can export them, so plans improve.

### Commands

`/x9` opens the main window. `/x9 target <level>` sets the target level. The README lists the rest.

### Feedback

1. **GitHub Issues**: https://github.com/nirolfpatrascu/DressedToTheX9s/issues
2. **The comments on this page**: for everything else, such as questions and ideas.

For a bug, type `/x9 bug` in the game, write what went wrong, press "Create report" and copy the text. For XP values, type `/x9 export` and copy the text. The addon sends nothing by itself.

A value in a pack changes only when two players report the same number.

### Privacy

Nothing is sent anywhere. The bug report is a text you copy yourself, without names, realm, guild, account or chat. The Quartermaster keeps your characters' names in your own saved variables.

Free, MIT licence, readable source.

<sub>The logo was made with an AI image generator. The screenshots are real and unedited.</sub>
