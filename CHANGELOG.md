# Changelog

## v0.10.3 (2027-01-01)

- Profession cooldowns: characters on your other WoW accounts are listed too, from the copy the EverlookDB App makes of each account's cooldowns. WoW lets an addon read only its own account's saved data.
- Each of them shows how old its copy is ("other account, saved 3 h ago"). The copy is made when that account logs out or reloads, so it is only as fresh as that. Their ready ones count on the bar ("2 ready") and get the chat line, once.
- A click still opens only this character's professions. The characters this account saved itself always use their own data.
- Restart the game after this update (it adds a file). Until you do, the list is as before.

## v0.10.2 (2027-01-01)

- Profession cooldowns: a recipe counts as yours only when you have crafted it or your profession window says it is learned. One saved without that proof and below the recipe's skill is taken off on that character's next login.
- A running cooldown stays when you open a profession window that doesn't list it, and no longer shows as ready early when the game reports no cooldown for it. A Mooncloth craft always shows: the game's time, or 95 hours when the game doesn't say.
- Another player's profession (opened from a chat link) and the first moment of the window after switching professions no longer change your cooldowns.

## v0.10.1 (2027-01-01)

- Profession cooldowns: Mooncloth now shows for every tailor who can make it. WoW Forever teaches it at Tailoring 230, but the list asked for 250, so a Mooncloth made at 230 to 249 was taken off again a second after the craft.
- A cooldown shows the moment you craft it or use the Salt Shaker, on any character. Once crafted or seen in the profession window, a skill number no longer takes it off.
- A Mooncloth cooldown that was taken off comes back on that character's next login while it is still running. If it doesn't, open Tailoring once on that character.
- New: WoW Forever's Dedicated Study and Essence of Innovation (23 hours each).
- Salt Shaker: 71 hours, as WoW Forever has it (was 72).

## v0.10.0 (2026-12-23)

- New plugin: Profession cooldowns. Mooncloth, Transmute: Arcanite and Legionite, and the Salt Shaker on all your characters, with the time each one is ready ("2d 4h (Tue 21:30)"). The bar shows how many are ready, else the next one. Each character adds its own when it logs in, crafts one, opens its profession or carries a Salt Shaker.
- A chat line and a sound when one is ready, on whichever character you play; on login, a line with everything that is ready. The elemental transmutes are a setting (off by default).
- The tooltip lists each character under its name in its class colour, with an icon per cooldown, "Ready now" in green or the time it is ready ("Thu 17:11 (in 3d 20h)").
- A recipe is listed only when the character can craft it: a recipe the profession window shows as not learned, or one above the character's skill (Arcanite needs Alchemy 275, Mooncloth Tailoring 250), is left out.
- Only cooldowns a character is known to have are listed: learned (the profession window or the spell book), the skill for it, crafted, or a Salt Shaker in the bags.
- The tooltip names characters whose cooldowns aren't checked yet ("Not checked yet: Bulbasaur"), so you know to log in on them once.
- Location: a click opens the world map through the game's own button (the zone text above the minimap), so the map keeps working in combat. Opened from the addon, its pins could be blocked in the next fight.
- Tracking: a newly learned tracking spell is picked up from the event this version of the game sends.

## v0.9.4 (2026-12-17)

- Calendar: fixed an error in its tooltip ("attempt to compare nil with number") that could stop the list of coming events.

## v0.9.3 (2026-12-13)

- The big minimap for dungeons is gone: M in a dungeon does nothing special again, and the minimap stays where you put it.

## v0.9.2 (2026-12-13)

- The tracking plugin on the bar now just says "Tracking"; click it to see and change what the minimap tracks. The old list is still a choice in /ebar.

## v0.9.1 (2026-12-12)
- Big map: your arrow and your group's dots stay their normal size; the map grows instead of everything on it. The map is bigger too.

## v0.9.0 (2026-12-12)
- Big map for dungeons: inside a dungeon the world map has nothing, but the minimap shows you and your group. Press M there and the minimap opens big in the middle of the screen, zoomed out. M, Escape or Close puts it back as it was. Also on a key (Key Bindings > EverlookDB Bar) and /ebar bigmap, anywhere. Switch under Minimap: "M in a dungeon opens a big minimap".

## v0.8.4 (2026-12-08)
- Windows no longer jump when you drag them: the settings window, the guide and the Done box follow your mouse and stay where you put them.

## v0.8.3 (2026-12-08)
- Unlock to move: the Done box says "Esc: done", the same words as in every EverlookDB addon.

## v0.8.2 (2026-12-08)
- Unlock to move: ending it (Done, Escape or combat) while you still hold a bar or a plugin with the mouse lets go of it and leaves it where it was.
- Minimap page: an addon button you set to "Leave alone" stays in the list with "Collect again", so you can take it back.

## v0.8.1 (2026-12-08)
- A picture at the top of the Bars page and of its page in the EverlookDB window (/edb): a watchtower with its beacon lit.

## v0.8.0 (2026-12-08)

- Every window has the same slim title bar: drag it to move the window; close sits on the right. The plugin guide window is a little shorter.

## v0.7.0 (2026-12-08)

- Has its own page in the EverlookDB window (/edb): how many bars and plugins you have, every settings page and Unlock to move in one click.

## v0.6.0 (2026-12-06)

- New: boats and zeppelins. Near a dock, the bar shows when the next boat or zeppelin leaves (Theramore 0:45, green while it's at the dock), and its tooltip lists every ship from there: at the dock and leaving in..., or on its way and arriving in..., plus the trip time. Ships keep a fixed timetable, so one ride times them: stand still on board as it leaves or docks. What you time is shared with your guild and group, and theirs with you. Hidden away from docks.

## v0.5.3 (2026-12-06)

- Fixed: flight times on routes with stops along the way. The timer could take the first stop for the landing and remember only the first leg, so a long flight like Stormwind to Light's Hope Chapel showed about half its real time. Routes that remembered a wrong time are corrected or learned again.

## v0.5.2 (2026-12-06)

- Fixed: an open window could sometimes stop movement and key bindings from working.

## v0.5.1 (2026-11-30)
- Flight map: hover a destination and the tooltip says how long the flight takes. That's your own time if you've flown it before, otherwise an estimate (~4:12).

## v0.5.0 (2026-11-26)
- New plugin: **Flight timer**. On a flight path the bar shows where you're going and the time left (» Ironforge 1:42). It learns each route from your own flights; on a route you haven't flown yet it counts down from an estimate (~1:42). Hover it for the route, the time left, how often you've flown it and your recent routes. Hidden on the ground; switch it off on the Built-in page of `/ebar`. An optional chat line when you land ("Landed in Ironforge after 2:31") is off by default.
- Minimap drawer: LFG Forever's minimap button is collected too.

## v0.4.3 (2026-11-26)
- Minimap: when you switch on the zone name and your minimap is still in its starting corner, the minimap moves down a little so the zone name isn't hidden under the top bar.
- Settings search: the sidebar lights the page of the top result while you search.

## v0.4.2 (2026-11-23)
- New installs put the minimap in the top-right corner instead of where the game left it. A minimap you already moved stays put.

## v0.4.1 (2026-11-22)
- The taskbar and Start menu are gone again for now; your bars work as before.

## v0.4.0 (2026-11-22)
- New, and off until you switch it on: a **taskbar with a Start menu**, like on a PC. Turn it on on the new Taskbar page of `/ebar` (or `/ebar taskbar on`); put it at the bottom, top, left or right.
- **Start** lists every window you can open: EverlookDB windows and their pages, the game's panels (character, spellbook, talents, quest log, map, friends, guild, bags, macros, key bindings, settings...), your professions and other addons' buttons. Type to search, Enter opens the first. Pin favourites; the ones you used lately are at the top. A key for it is under Key Bindings > AddOns.
- Every open window gets a button: click to bring it to the front, click again to minimize it, click a minimized one to bring it back as it was.
- Right-click a window's button to maximize it or snap it to a half, quarter or third of the screen, then restore its size. **Tile all** puts your open windows side by side.
- Drag an EverlookDB window to the top edge of the screen to maximize it, to a side for half the screen, or into a corner for a quarter.
- The game's own windows open and close from the taskbar and keep the place the game gives them. In combat, windows the game protects change when combat ends.

## v0.3.0 (2026-11-21)
- Pieces around the minimap (zone name, tracking, mail, calendar, day/night, clock, coordinates, zoom, addon menu): one on/off switch each, with a Reset button, on the Minimap page.
- Pieces now sit on the minimap's edge and move and grow with it; they follow when you change shape, size or border.
- One **Unlock to move** button (or `/ebar unlock`) moves bars, plugins, the minimap and its pieces together. Pieces snap along the edge; hold Shift to place freely.
- While moving, a small control on the minimap has Done and Reset positions; the mouse wheel changes the minimap's size.
- The minimap keeps clear of your bars.
- New players get a square minimap; your existing shape stays.
- New plugin: Tracking. Shows what your minimap tracks; click for a menu of everything you can track. Add it with `/ebar place tracking 1 right` if you already had a layout.
- Your settings carry over. From chat it's now `/ebar minimap.mail on` or `off`.
- Renamed to EverlookDB Bar; settings, commands and folder stay the same.

## v0.2.2 (2026-11-21)
- Bags, Calendar and Clock open through the game's own buttons, so bag clicks in combat are never blocked.
- Plugins that open a game panel now also work when you mouse over them during combat.
- Reputation bar: click again to close the panel.
- Fixed a possible Lua error in combat from the bag cooldown fix.
- Gold: the session change no longer counts your whole purse as a gain at login.
- XP bar hides at once at the top level.
- A few settings that were chat-only are now in the window and the settings search.
- Professions without a cap show just the number; multi-line plugin text stays on one line; the "Build your own" window can be moved.

## v0.2.1 (2026-11-21)
- New addon icon in the EverlookDB style.

## v0.2.0 (2026-11-20)
- Softer, cleaner look for switches, buttons and sliders in the settings window.
- Quest log: a click opens your quest log again.
- The bag counter includes your reagent bag.
- Minimap drawer: a button you are dragging is no longer pulled back into the drawer.
- Performance: addon memory is measured only while you hover the plugin, so no small hitches.
- Quieter chat: notices are said once instead of on every login.
- Professions: left-click opens a profession again; right-click shows the list.
- Fixed Lua errors on your player frame after opening panels from the bar.
- Fixed a Lua error that could show up while plugins updated.
- Bag items no longer all spin with the global cooldown; real item cooldowns still show (setting: Hide the global cooldown spin on bag items).

## v0.1.0 (2026-11-19)

- Professions: the bar shows only your two main professions; a click (left or right) folds out every profession, and picking one opens it. Cooking, First Aid and Fishing can still go on the bar in the settings.
- A plugin whose name and text are the same word shows it once ("ForeverAuras" instead of "ForeverAuras ForeverAuras").
- Settings: an AI help button copies a description of every setting for an AI assistant, and `/ebar apply` runs the commands it gives back.
- New plugin: Reputation bar. A thin bar like the XP bar for one faction, coloured by your standing with the game's own colours: red when hostile, orange unfriendly, yellow neutral, green friendly and up. It follows the faction you watch in the reputation panel, or pick any faction in `/ebar` (Built-in, Reputation bar) or with a right-click on the bar. Text: faction name, standing, value/max and percent, in the bar or beside it; your own width. The tooltip shows how much you need for the next standing; a click opens the reputation panel. It sits next to the XP bar and stays when the XP bar hides at max level.
- New plugin: Professions. Your skill in each profession on the bar (Mining 187, Herb 150, Cook 225) with its icon; click one to open that profession's window, right-click for a list of them all. A skill at its cap is coloured (time for the next rank at a trainer); in settings: which professions to show (primary, Cooking, First Aid, Fishing, Riding), the cap too (187/225), short or full names, icons and the cap colour. The tooltip lists every profession with its skill and cap. Herbalism, Skinning, Fishing and Riding have no window to open.
- Both new plugins are placed on your bar once when you update; take them off on the Plugins page if you don't want them.
- Calendar: players who had the old default (today's next event) now get the new one, "23:59, Wednesday, 26-nov-2026". A text you picked yourself stays.
- New plugin: Quest log. Shows how many quests you have out of how many the game lets you have (38/45), yellow when only a few slots are left and red when the log is full, so a quest giver never surprises you. Click opens the quest log; the tooltip says how much room is left and how many quests you track. In settings: show slots left instead, and when it turns yellow.
- Right-click the bar to open its settings: anywhere between plugins, or on a plugin that has no clicks of its own.
- Chat commands now follow one pattern across all EverlookDB addons: `/ebar help` (or `?`) lists them; `get` and `set <setting> <value>`; `search <words>`; `status` and `version`; `/ebar reset bars`, `reset all` and `minimap reset` ask first (type it again within 10 seconds; `reset all confirm` still works); a mistyped command suggests the nearest one. `/everlookbar` also works.
- Plugins page in `/ebar`: drag and drop. Drag a plugin's row (a grip on its left) to reorder it in its group, move
  it to another group or another bar, or drop it in "Not on a bar" to take it off; drag from there onto a bar to add
  it at that spot. A ghost of the row follows the cursor, a thin blue line shows where it lands, the group lights up
  and the page scrolls near its edges; right-click or Escape cancels. The bar changes at once, in combat too. With
  more than one bar, each bar's groups show under its name. The < and > buttons still move one step.
- "Build your own" page in `/ebar`: build your own plugin for Everlook Bar. Its button shows the address of the full
  guide on EverlookDB (everlookdb.com/ebar/plugins) to copy, and a line to paste into an AI assistant so it writes the
  plugin with you. The settings search finds it ("plugin", "module", "develop", "API", "guide").
- Minimap: "Unlock minimap" is the first setting on its page (or `/ebar minimap unlock`): drag the minimap itself with
  the left mouse button, mouse wheel to resize, right-click or Lock to lock; snaps to screen edges, `/ebar minimap
  reset` puts it back. Fixed the round shape showing black, the drawer showing empty grey circles instead of the
  addon icons (and opening away from the minimap), Blizzard's coordinates under the minimap staying visible, and a
  Lua error from Blizzard's mail icon after hiding it. New: border thickness, a zone line
  showing the subzone, and `/ebar minimap scan` naming any other text around the minimap.
- First version. Info bars for LibDataBroker plugins: any number of bars on any edge or anywhere, one or more rows,
  your own length, colour, opacity, font and spacing; plugins in left, centre and right groups, placed from the
  settings window or by dragging in unlock mode.
- Built-in plugins: XP bar, Performance, Location, Durability, Mail, Bags, Gold, Calendar (with invite answers) and a
  Clock (off by default).
- Clean minimap: move, size, square or round, thin border; hide or move the zone text, day/night indicator, clock,
  coordinates and the tracking, calendar and mail pieces; addon minimap buttons in one drawer or hidden. Steps aside
  when another minimap addon manages the minimap.
- `/ebar` opens the settings window; every setting also works from chat. `/ebar unlock` to move things, `/ebar perf`
  for Everlook Bar's own memory and CPU.
- `EverlookBar.API` (version 1) for plugin authors: custom widgets, settings, the shared ticker, placement. See API.md.
