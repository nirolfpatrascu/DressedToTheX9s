# Changelog

## Unreleased

- Quartermaster: a character with a finished plan writes what it still needs from others (open craft steps of professions it does not have, open buy steps, short Prep supplies, empty bag slots) to the account's saved data. On your other characters a card lists it after a login, with what that character has for each line ("you have Engineering 150", "you carry 2"). `/x9 quartermaster` (or `/x9 qm`), `print`, `on|off`, `forget <name>`, and a Settings row. New optional pack list `materials` (no pack fills it yet). Character names stay in your saved variables and are never part of a bug report.
- Find: one box over the plan's steps, items and quests (by name or ID) and the addon's settings. `/x9 find`, `/x9 find <words>`, or the Find button in the main window's title bar. A result's Open button shows its tab; a setting names where it is and its command. Reads only.
- Where you left off: after a login (not a reload) a card says what your last session did to the plan (steps done, levels gained) and names the next three steps, with a button to open the route. Never shown or hidden in a fight. `/x9 last` shows it again, `/x9 last on|off` and a Settings row switch it at login. Kept per character.
- Undo: a skip, Done, restore, an applied What if plan and a change of sets or role after setup each leave a line "x9s: changed" with an Undo button for a few seconds (never in a fight, never beside the turn-in warning) and a chat line. `/x9 undo` takes the last change back, `/x9 undo list` shows the last 10; Settings has the same button. Kept per character. Skipping a step with dependents no longer asks for a second click, and What if applies without a hold. The turn-in warning's hold and the XP guard are unchanged: they are never undone and never skipped.
- Themes (Classic, Horde, Midnight), scale sliders, an animations switch and a compact strip in place of the guard display and the tracker.
- Reserve marks and an XP ghost on the guard's bar, and a border that turns amber and red near the level after the target.
- Route tab: a road of level milestones and What if (trial skips and restores, applied with a hold).
- Gear tab: a paper doll with set buttons and completion rings, and each slot's variants.
- Prep tab: a ready check with a "Battleground ready" seal; enchants ticked by hand.
- Toasts for a new piece, a finished phase and a complete set, once each, never in combat or over a warning.
- A twink card to screenshot (`/x9 card`).
- Pack items can name the sets they are the best pick for (`best`). The Hunter 19 (Horde) pack filled from research, with a profession route. `/x9 packcheck`.
- `/x9 theme`, `/x9 animations`, `/x9 compact`, `/x9 celebrations`, `/x9 card`, `/x9 packcheck`.
- Fixed: "the route did not change" repeating in chat. A setup answer that really changes the route prints one line naming what changed and plays one short sound.
- Route tab: the road is a trail of level stops, one row each, with a progress bar, "done/total", and a word and pin for done, now, open, locked and target. "Any level" for the steps without a level. The view button names the view it switches to. The selected level's next step is highlighted.
- Tracker: long lines wrap and the panel grows to fit (outside combat); hovering it shows the full text.
- A step's note no longer disappears once its name loads: it shows in the step's tooltip on the Route tab and under the step in the tracker.
- Training steps turn done by themselves once the spellbook has every ability they name (new step field `spells`), and the taming step once a pet is out. Done stays as a backup.
- XP guard: "rested" stands at the right end of the title line, no longer over "... to level 19".
- Steps that needed Done complete on evidence the game shows (new step field `doneWhen`): a profession learned, dropped or at a rank, a zone visited (with its flight map), a level reached, an item's tooltip read. Done stays as a backup.
- Step marks: the current step's place on the world map (smaller pins for the other available steps), on the minimap (an arrow at the edge when out of range) and as a movable on-screen arrow with direction, distance and step name, outside fights and instances. Quests in the log use the game's own mark first, then the pack's position; with neither, the zone name. `/x9 marks`, and a settings row for each kind. New step field `location`; the hunter pack's filled from the research file by `tools\pack_locations.py`.
- A map-pin switch on the guard display, the tracker and the compact strip: one click turns every step mark off, the next turns back on what was on. All three show the same state (pin filled and "on", or hollow and "off"); a click in a fight applies when it ends. Saved per character.
- Report a bug (`/x9 bug`, or the button in the main window's title bar): your own words plus, shown before you copy, the addon version, game build, language, class, race, level, pack, current step, theme, open tab and this addon's last errors (never names, realm, guild, account or chat). "Create report" gives one block selected for Ctrl+C and says where to paste it. The last 10 reports are kept and can be deleted. Nothing is sent.
- Hunter 19 (Horde) pack: one training step per even level from 2 to 18, each shown only from its level. No level 1 step (Auto Shot and Raptor Strike are known from the start). A step completes once the spellbook has the abilities new at that level; higher ranks are named in the step's text. Tame Beast stays on the taming step.
- Training steps track each ability: the tracker, the step's tooltip and the arrow show "Train 1/3" and one line per ability, `[x]` once known and `[ ]` until then, ticked as soon as it is learned. Ranks are listed as "not checked" (new step field `ranks`). Read from the spellbook on game events, outside combat. The profession step lists its professions the same way ("Learn 1/2").
- The arrow's lines wrap and the arrow grows to fit, so the whole step and the trainer line can be read.
- The route has two phases. Below the pack's strict level (new optional header field `strictFrom`; without it, the lowest level of a step that leads to gear) the tracker shows one goal, "Level to N any way you like", with your progress: no steps, no arrow, no pins. From that level the steps come in order, starting with one training step that lists every ability up to it. Setup, "10. Show a levelling route" (off by default), shows the quest steps below that level as before.
- Reaching the strict level shows one warning, on screen, in chat and with the alert sound: "Stop levelling freely. Train your abilities and follow the steps in order from here." It stays until you press Understood (also after a reload) and never shows in a fight; it waits for the end of it. A character already past that level when the addon loads goes straight to the steps, without it.
- Route tab: the road shows the free levels as one stop ("Levels 1-9"), now while you are in them and done once past them; its tooltip and list give the goal. The steps view puts the levelling route under one header.
- Pack selection: a pack names the class, the faction or factions and (optionally) the races it serves; at login the addon picks the matching pack (by target level when several match) and keeps the player's choice. With no matching pack it runs as the XP guard only and says so once in chat. `/x9 packs` and `/x9 bug` show the class, race and faction the addon reads.
- Steps can be limited to a faction (`needs.faction`), and items to a race or a faction (new item field `needs`), so one pack can hold Horde and Alliance rows side by side. A row without a limit is for everyone the pack serves.
- Roles: a pack can list the roles it offers (new header field `roles`), each with its sets. Setup asks for the role in row 8, before the set toggles, only when the pack offers more than one; choosing a role sets the sets you want. The Hunter 19 (Horde) pack offers no roles: its damage, flag and utility sets are chosen as before.
- A character no pack serves is asked once for its target level (19 suggested), so the turn-in warning can hold turn-ins from the start. `/x9 target <level>` changes it later.
- The common pack (`Packs\Common.lua`) holds what every class shares: level sizes, dungeons (with carry notes), the gear and dungeon quests, the Warsong Outriders items, enchants, consumables and profession caps. A class pack refers to these rows by ID, so a value corrected there is corrected in every pack. The Hunter 19 (Horde) pack now refers to them, with every value unchanged.
- `Packs\Template.lua`: an empty class pack to copy. As shipped it registers nothing; it is not packaged.
- Hunter 19 (Horde): the four hunter pet quests are steps for the Orc at level 10, in the order 6062, 6083, 6082, 6081 (REPORTED), before the tame. Their XP is 850, 850, 850 and 420 (reported, from the Alliance hunter research file), so the ledger is known past them.
- Warrior 19 (Horde and Alliance): a pack from research, for every race, with max damage, flag carrying and utility sets, the level 10 class quest by race, and training per faction. XP of shared quests comes from all research files; the class quests and a few others still have none, so its ledger does not say where the route ends. Not checked in game.
- The common pack gained dungeon entry levels, the Silverwing Sentinels items, the gear quests with their chains, and the gear, enchants and consumables several classes share.
- Hunter 19 (Horde): the pins come from the full location file (345 rows): most Barrens quests now have a giver, an objective and a turn-in.
- Gear tab: an optional item whose quest is not planned and can only be handed in at the target level says that its XP cost is unknown.
- Paladin 19 (Horde and Alliance): a pack from research for Human, Dwarf and Undead, the first with roles (Damage or Healer, with flag carrying as a set in both). The healer's gear, enchants and consumables, the Seal of Wrynn chain and The Stockade are in the common pack. The Alliance healer has no recommended main hand yet, and dropping Blacksmithing carries a warning. Not checked in game.
- Rogue 19 (Horde and Alliance): a pack from research for every rogue race, with max damage, utility and flag carrying sets. The level 10 class quests have no steps, because their reward is in no set. Not checked in game.
- Priest 19 (Horde and Alliance): a pack from research, for every race, with two roles: Healer (max healing, utility) and Damage (Shadow). The level 10 quest for the racial spell by race, training per faction, crafted cloth. The XP of the class quests is not known yet, so the ledger does not show it.
- Shaman 19 (Horde and Alliance): a pack from research with three roles, Damage (Elemental), Damage (Enhancement) and Healer (Restoration), and flag carrying in each. The totem quests by race, training per faction, crafted leather.
- Mage 19 (Horde and Alliance): a pack from research with three roles, Damage (Frost), Damage (Fire) and Damage (Arcane), each with its Utility set and Flag carrying. The route asks only for that school's crafted cloth. Crafted cloth for each school, training per faction.
- Warlock 19 (Horde and Alliance): a pack from research with two sets, Shadow damage and Utility. The Voidwalker quests by race, crafted Shadow cloth, and a warning that refilling Soul Shards at 19 is an XP risk.
- Druid 19 (Horde and Alliance): a pack from research with three roles, Healer (Restoration), Damage (Balance) and Damage (Bear), and flag carrying in each. Bear Form by race, Aquatic Form and its relic, crafted leather and cloth.
- Hunter 19 (Alliance) and Hunter 19 (Tauren and Troll): two packs from research, with the pet quests by race. The Alliance plan takes Cultist's Armguards (13,550 XP at 18) and lists the Night Watch quiver as optional without steps (6,000 XP and 64 kills). A Tauren or Troll is offered the new plan first and can still choose Hunter 19 (Horde).
- Hunter 19 (Horde): Letter to Jin'Zil, The Guns of Northwatch and Lost in Battle (4,250 XP) are held to protect level 18 if you are carried through dungeons. They are then off unless "Held quests (level 18)" is switched on in Setup row 8. A new step after the last level 18 quest says to cross into 19 with the smallest XP step, and lists them. Without a carry they are planned at 17 as before.

## 0.1.0

First version.

- XP guard display with headroom to the target level and two reserves.
- XP log with gain classification, measured XP tables and a text export.
- Turn-in preview and interlock: the Complete button waits for a hold-to-confirm when a turn-in would cross a reserve or level past the target.
- Alarms: unplanned XP at the target level, rested XP, dungeon without a helper, auto turn-in addon.
- Pack schema version 1 and pack registration with readable faults.
- Setup tab, route engine with step detection, skip and restore, and an XP ledger.
- Next-step tracker, Route, Gear and Prep tabs, item tooltip line, battleground queue reminder.
- Settings page in the game options and an addon compartment entry.
