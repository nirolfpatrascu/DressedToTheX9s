# Dressed to the x9s

A WoW Forever addon for anyone levelling a twink: it shows how much XP you can still take before you level past your target bracket, warns before a quest turn-in that would push you over, and plans the route, gear and preparation of a twink from data packs. It never accepts, completes or turns in a quest for you.

## What it does

- **XP guard.** A small display shows your level, the XP in your bar and the headroom left at your target level, with a colour and a word for its state (below target, safe, target reserve, hard reserve, past target).
- **Turn-in warning.** When a quest's reward window opens, it previews the XP and what it does to your bar. If the turn-in would eat into your reserves or level you past your target, the Complete button is disabled until you hold a confirm button. Quests a pack lists as never to turn in get the strongest wording.
- **Alarms.** XP gained at the target level that you did not plan, rested XP at the target level, a dungeon without a helper high enough to stop kill XP, and an addon loaded that may turn quests in by itself.
- **XP log and export.** Every gain with its source (quest, discovery, kill, unknown), level and zone. `/x9 export` gives tab-separated text of the measured values to copy out.
- **Living XP bar.** At the target level the bar shows where your reserves begin, and a translucent "ghost" shows what a turn-in or a hovered step would add before you commit. The guard's border turns amber in the target reserve and red, with a slow pulse, in the hard reserve.
- **Packs.** A pack describes one twink plan: target level, sets, items (with the best pick of each slot), quests, dungeons, route steps and preparation. With a pack for your class and faction you get the Setup, Route, Gear and Prep tabs, the next step and an arrow to it in the guard's box, and a ledger that simulates the route's XP. Without one, the guard, the log, the turn-in warning and the alarms still work.
- **Route tab.** Three views, one button each: the step list, What if and the ledger. What if: tick steps off and on and see the final headroom change, with nothing saved until you press Apply.
- **Undo.** A skip, Done, a restore, an applied What if plan and a change of sets after setup can each be taken back: the Undo button in the next step section of the box, `/x9 undo`, and the last 10 changes per character. Nothing about the XP guard or a turn-in is ever undone or skipped.
- **Where you left off.** After a login a card shows what your last session did to the plan and the next three steps. `/x9 last` shows it again.
- **Find.** One box searches the plan's steps, items and quests by name or ID, and the settings. `/x9 find <words>` or the Find button in the main window.
- **Quartermaster.** Your other characters see what the twink still needs from them: crafts, things to buy, supplies that are short, empty bag slots. `/x9 quartermaster`. The lists are kept in your account's saved variables on your computer.
- **Gear tab.** A paper doll with your character and the plan's slots around it, one button per set with a completion ring, and each slot's variants on a click. The list views by slot and by source stay.
- **Prep tab.** A ready check with large icons that light up when ready, ending in a "Battleground ready" seal. Enchants are ticked by hand. Unknown is never shown as ready.
- **Looks.** Three themes (Classic, Horde, Midnight), scale sliders, one switch for all animations, a compact strip in place of the guard's box, short toasts for a new piece, a finished phase or a complete set, and a twink card to screenshot.

## Commands

| Command | What it does |
|---|---|
| `/x9` | Open or close the main window |
| `/x9 target <level>`, `/x9 target off` | Set or clear the target level |
| `/x9 reserve hard <xp>`, `/x9 reserve target <xp>` | Set the two reserves at the target level |
| `/x9 guard`, `/x9 lock` | Show or hide, lock or unlock the guard display |
| `/x9 tracker` | Add or remove the next step in the guard display (also: "Next step" in its title line, and Setup) |
| `/x9 hold <seconds>` | How long the confirm button must be held |
| `/x9 release`, then `/x9 release confirm` | Unlock a turn-in the guard has locked, without the hold button (for when the warning window cannot be shown) |
| `/x9 sound on`, `/x9 sound off` | The alarm sound |
| `/x9 alarm clear` | Clear the alarms on the guard display |
| `/x9 log clear` | Empty the XP log (type it twice within ten seconds) |
| `/x9 export` | Open the export window |
| `/x9 packs` | List the registered packs, the matching ones and the active one |
| `/x9 packcheck` | Ask the game for the name of every ID in the active pack and list the ones it does not know |
| `/x9 theme <classic\|horde\|midnight>` | Change the theme |
| `/x9 animations on`, `/x9 animations off` | All fades, pulses and cross-fades |
| `/x9 compact` | Switch between the compact strip and the guard display |
| `/x9 marks targets on`, `/x9 marks targets off` | Switch the marker key. Set the key in the game's options, Keybindings, "Dressed to the x9s": it puts the diamond on a target of the current step, outside fights |
| `/x9 marks`, `/x9 marks map on`, `/x9 marks minimap off`, `/x9 marks arrow on` | Show which step marks are on; switch the pins on the map, the pin on the minimap or "Where to go", the arrow in the guard display |
| `/x9 celebrations on`, `/x9 celebrations off` | The toasts |
| `/x9 undo`, `/x9 undo list` | Take the last change back; list the last 10 |
| `/x9 last`, `/x9 last on`, `/x9 last off` | Show the where you left off card; switch it at login |
| `/x9 find`, `/x9 find <words>` | Search steps, items, quests and settings |
| `/x9 quartermaster`, `/x9 qm`, `print`, `on`, `off`, `forget <name>` | What your other characters still need from this one |
| `/x9 card` | Open the twink card (Escape closes it) |
| `/x9 info`, `/x9 probe`, `/x9 probe missing` | Version, client build, and which parts of the game's API exist |
| `/x9 ui` | A test page with every widget |

The same settings are on the addon's page under Options, AddOns.

## Limits

- **It warns. It cannot block XP.** Kill XP, discovery XP and anything else the game gives you arrive without asking. The guard tells you how close you are; it cannot stop the gain.
- **Another addon can turn a quest in without the button.** The interlock disables the quest window's Complete button. An addon that completes quests by itself does not press that button, and the guard cannot stop it. The addon raises an alarm when a known one is loaded.
- **Pop-up turn-ins are not covered.** Quests that complete from a pop-up instead of the quest window never open the reward window, so there is no preview and no interlock.
- **Pack data carries verification labels.** Every XP value and fact in a pack has a status: measured, confirmed, reported, baseline, conflicting or unknown. Values that are not measured or confirmed are planned at their highest and shown with their label. Trust them accordingly.
- **Some client functions are not verified yet.** Where the addon cannot read a fact, it says so (unknown, or a Done button) instead of guessing.

## Packs

The pack schema is in `docs/PACK-SCHEMA.md`. A pack is one Lua file under `Packs\` that calls `ns.RegisterPack`. A faulty pack is refused at load with one chat line per fault, and the guard keeps working. The Hunter 19 (Horde) pack and the Warrior 19, Paladin 19, Rogue 19, Priest 19, Shaman 19, Mage 19, Warlock 19, Druid 19, Hunter 19 (Alliance) and Hunter 19 (Tauren and Troll) packs (Horde and Alliance) are research data that has not been checked in game yet: run `/x9 packcheck` before trusting it.

## Feedback

1. **The web form** (no account needed): FORM_ADDRESS
2. **GitHub Issues**: ISSUES_ADDRESS
3. **The comments on CurseForge**: for everything else, such as questions and ideas.

For a bug, type `/x9 bug` in the game, write what went wrong, press "Create report" and copy the text. For XP values, type `/x9 export` and copy the text. The addon sends nothing by itself.

A value in a pack changes only when two players report the same number.

## Licence

MIT, see `LICENSE`.
