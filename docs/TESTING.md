# Testing Mogtrail

There are two layers of testing:

1. **Automated checks:** luacheck and the smoke tests. They run the real addon
   files against a fake WoW API (`tests/mock_wow.lua`), so they catch
   typos, nil access, load-order and logic bugs, but they cannot prove the
   addon works in the game.
2. **In the WoW Forever client:** the only way to check the game APIs,
   the 3D preview and real loot data.

## Moving the project to Windows

The code is in the private GitHub repository `tyndorael/mogtrail`. Clone it
on Windows (Git for Windows asks you to sign in to GitHub the first time):

```bat
git clone https://github.com/tyndorael/mogtrail.git C:\dev\mogtrail
```

`tests/.lua51/` (the Lua 5.1 build) is git-ignored, so it is not cloned:
build it again under WSL (below).

Keep the project on the Windows drive (for example `C:\dev\mogtrail`), not
inside WSL's own filesystem: WoW cannot follow a link into WSL.

`.gitattributes` keeps shell scripts on LF line endings so they still run
under WSL after a Windows checkout.

## Link the addon into WoW (Windows)

1. Find the WoW Forever folder: in the Battle.net app select **WoW Forever**,
   click ⚙ next to *Play*, and choose **Show in Explorer**. The AddOns folder
   is inside the flavour folder, e.g.
   `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns`.
2. Create a directory junction so edits apply on `/reload`. Junctions need
   no special rights, but if Windows refuses to write in the WoW folder, run
   the prompt as administrator. In **Command Prompt**:

   ```bat
   mklink /J "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\Mogtrail" "C:\dev\mogtrail"
   ```

   or in **PowerShell**:

   ```powershell
   New-Item -ItemType Junction -Path "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\Mogtrail" -Target "C:\dev\mogtrail"
   ```

   Adjust both paths. The link must be named exactly `Mogtrail`.
3. Start the game. On the character screen, open **AddOns** and make sure
   **Mogtrail** is enabled. If it says *out of date*, see below.

## Automated checks on Windows (WSL)

The Lua 5.1 build script needs a Unix shell and a C compiler, so run the
automated checks in WSL (Ubuntu):

```bash
sudo apt install build-essential curl luarocks   # once
sudo luarocks install luacheck                    # once
cd /mnt/c/dev/mogtrail
sh tests/setup-lua51.sh                           # once: builds Lua 5.1.5 into tests/.lua51/
luacheck .
tests/.lua51/bin/lua tests/run.lua
```

All tests must pass and luacheck must report 0 warnings. The tests refuse to
run on any Lua other than 5.1, because the game uses 5.1.

## In-game checklist

First, turn on Lua errors (they are hidden by default) and keep them on
while testing:

```
/console scriptErrors 1
```

After updating the addon, `/reload` picks up changed files, but files newly
listed in `Mogtrail.toc` load only when the game starts. If an update adds
a file, quit and restart the game before testing.

### 1. Probe the client (do this first)

```
/mogtrail probe
/mogtrail validate
/reload
```

`probe` prints, with a yes/no for each line, what this client supports:
the build and interface number, the transmog collection and sets APIs, map
art for the source map, the encounter journal, the events Mogtrail uses and
which tooltip hook runs. When the client has transmog sets, it also saves
every set and its item IDs.

`validate` checks every catalogue piece: it exists, sits in the slot the
catalogue says, and has an appearance.

`/reload` writes both reports to
`_forever_\WTF\Account\<ACCOUNT>\SavedVariables\Mogtrail.lua` (under
`diagnostics`). Send that file back: it settles the open questions in
`CLAUDE.md` and gives the set data for the catalogue.

If the build line says the interface number differs, put the client's
number on line 1 of `Mogtrail.toc` (`## Interface: <number>`) and in
`Diagnostics.EXPECTED_INTERFACE`, then restart the game.

### 2. Checks, most important first

| # | Check | How | Expected |
|---|---|---|---|
| 1 | Loads | Log in, type `/mogtrail` | Window opens, no error popup |
| 2 | Collection API | `/dump C_TransmogCollection ~= nil` | `true`. If `false`, the pieces pane says tracking is unavailable (not an error) |
| 3 | Preview | Click several outfits quickly; close and reopen the window | Pieces always appear on your character, no flicker, nothing missing after reopening |
| 4 | Undress / Mix & match | Toggle **Undress**; tick **Mix & match** and click two outfits | Undress removes your gear; mix keeps pieces from both |
| 4a | Look | Open the window | Dark brown panels with gold edges, gold serif headings (title, pane headings, preview title); header with the logo, title and a **Collection** bar with "N / M pieces"; every sidebar icon shows (no green squares); buttons are flat with gold text and light up on hover |
| 4b | Sidebar | Click **Sets**, **Themes**, **Events**, **Places**, **Pieces**, **Enchants**, **Mine** in the sidebar, then **Options** at its bottom; fold a group; open a theme and a place, then go back; cycle **Armor**, right-click it | The open mode has a gold edge and gold label, and the list heading names it; Options opens above its button; theme, event and place rows show counts; the first event is the one on now or next, with its date; in a place, pieces from elsewhere are dimmed; empty views say what to do |
| 4c | Pieces | **Pieces** › Chest; click two chests, then tick **Mix & match** and click a helm and a chest; leave Pieces | Your own gear comes off on entering; each click shows that piece alone; with Mix & match pieces add up; **Undress** is greyed out here; leaving Pieces puts your gear back |
| 4d | Window | Drag the window, resize it with the bottom-right grip, change **Options › Window scale**, `/reload`, then **Reset window** | Position, size and scale survive the reload; the panes and lists fill the new size; reset centers it at 1110×640, 100% |
| 4e | Rotate buttons | Click, then hold, the two arrows right of **Undress** | A click turns a little, holding keeps turning; the left arrow turns the character's front to the left (if they are swapped, flip `direction` in `UI/Preview.lua`) |
| 4f | Outfit tooltip and hidden count | Hover an outfit; with **My class** on, hover and click the count top right | Tooltip lists each piece with slot and Collected / Not collected, names fill in after loading; the count says "· N hidden", its tooltip names the filters, the click turns them off and keeps the search |
| 5 | Tooltips | Hover armour in your bags and in chat links | One "Mogtrail" block, not two |
| 6 | Trash loot | In a dungeon, loot armour from a normal mob | Row shows "Trash drop · <zone>" with a green "seen" |
| 7 | Boss loot | Kill a boss and loot armour **without targeting the corpse** | "Drops from <boss name>" |
| 7a | Weapon glows | Open **Enchants**, click Crusader, Fiery Weapon and Windfury Weapon; click **Weapon: One-handed** to switch; wear two one-handed weapons and try again; then open **Sets** | The glow stays on the main-hand weapon, on your own weapon when it is of the chosen type, else on a sample; the off hand does not change; leaving Enchants takes the glow off |
| 7b | Choose a weapon | In **Enchants**, click the first row (the weapon shown), wait for the list, click a few weapons, search one, switch the weapon type, then click the chosen weapon again | The list has the main-hand weapons you collected or carry, also ones not seen this session; the glow stays as you change weapon; the last click goes back to the weapon you wear |
| 8 | Encounter events | `/etrace`, then pull a boss | `ENCOUNTER_START`, `INSTANCE_ENCOUNTER_ENGAGE_UNIT`, `ENCOUNTER_END` appear |
| 9 | Vendors | Open a vendor that sells armour; search Mogtrail for the item | Source with price; **Map** sets a waypoint (TomTom if installed) |
| 9b | Entrances | Walk into a dungeon, leave, then pick an outfit with a piece from that dungeon | **Map** appears on its row and sets a waypoint to the entrance |
| 9c | Source map | Pick an outfit with a known position; hover its pieces; click the map | The zone map with a pin under the pieces; it follows the hovered piece; a click sets a waypoint and opens the world map; a piece with no position says how to get one |
| 10 | Quests | Open a quest offering armour | Source "Quest reward: <quest>" |
| 10b | Learned sets | Hover or loot a piece of a set that is not in Mogtrail (e.g. from a new Forever dungeon) | **Sets** gets a **Discovered** group with that set and the piece; `/mogtrail probe` shows whether set names work |
| 10c | Set scan | `/mogtrail scan`, keep playing until it says "Scan done", then `/reload` | Chat reports wearable items found, progress every 10% and new sets; **Sets › Discovered** lists them; `diagnostics.scan` in SavedVariables has the counts. Note how long it took and whether the game stuttered or disconnected |
| 10d | Scan button | **Options › Find every item set in the game**, watch it, click it again | The button reads "Stop finding sets (N%)" and the number climbs; the second click stops the scan and the label goes back; `/mogtrail scan` also changes the button |
| 11 | Save look | Mix pieces, **Save look**, `/reload`, then **Delete** it | Outfit survives reload; delete asks first |
| 11b | Dialogs | **Save look**: type a name, press Enter; **Delete**: press Esc, then **Delete** again and confirm; `/mogtrail forget` with the window closed, **Cancel** | Brown and gold dialog over the window (centre of the screen when the window is closed), not the game's grey popup; Enter saves; Esc closes the dialog but not the window; delete and forget show a warning icon; while it is open you can still move with the keyboard |
| 12 | Minimap | Drag the button; `/reload` | Position remembered |
| 13 | Commands | `/mtrail`, `/mogtrail minimap`, `/mogtrail learn`, `/mogtrail tooltip`, `/mogtrail forget`, `/mogtrail probe`, `/mogtrail validate`, `/mogtrail scan stop` | Each does what `/mogtrail help` says |
| 14 | Key binding | Esc → Options → Key Bindings → AddOns → Mogtrail | Binding toggles the window |
| 15 | Data | Open each class set | Item names match the set; fix wrong IDs in `Data/Sets/` (or run `/mogtrail validate`) |

### 3. What to send back when something fails

- The full text of the Lua error popup (it includes file and line).
- The saved data, if the problem is about sources or saved outfits:
  `_forever_\WTF\Account\<ACCOUNT>\SavedVariables\Mogtrail.lua`
  (written when you log out or `/reload`).
- The `diagnostics` part of that file (from step 1), and results of checks
  2 and 8: they decide which fallbacks are in use.

## Useful in-game tools

| Command | Use |
|---|---|
| `/reload` | Reload UI and addons after editing files |
| `/etrace` | Live list of game events |
| `/fstack` | Name of the frame under the mouse |
| `/dump <expression>` | Print any value, e.g. `/dump MogtrailDB.settings` |
| `/console scriptErrors 1` | Show Lua errors |
