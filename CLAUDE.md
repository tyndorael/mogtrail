# Mogtrail: notes for Claude

Mogtrail is a World of Warcraft: **Forever** addon (a modern Classic client)
for transmog hunters. It browses outfits, previews them on the player's own
character, tracks collection, and shows where each piece comes from (boss,
trash, vendor, quest), learning sources in game as the player loots.

The project was called **Outfity** until the rename commit (`ba86dd3`). No
`Outfity`/`OutfityDB` names remain, and nothing migrates old saved data
because the addon had never run in a live client.

`README.md` covers features, install and layout for people. This file is the
working knowledge behind it. `docs/TESTING.md` is the in-game test checklist
and the Windows setup.

## Commands

```bash
luacheck .                          # lint; WoW globals are declared in .luacheckrc
sh tests/setup-lua51.sh             # once per machine: builds Lua 5.1.5 into tests/.lua51/
tests/.lua51/bin/lua tests/run.lua  # smoke tests against the fake WoW API
```

- The tests **must** run on Lua 5.1 (WoW's Lua). `tests/run.lua` exits with
  instructions on any other version. Do not add 5.2+ shims to the mock.
- `tests/.lua51/` is git-ignored and platform specific: rebuild it on each
  machine (on Windows, from WSL; see `docs/TESTING.md`).
- Before every commit: luacheck clean and all tests passing.
- `.gitattributes` keeps `*.sh` on LF so the setup script runs under WSL
  after a Windows checkout. Release zips leave out `tests`, `docs`,
  `CLAUDE.md` and tooling (`.pkgmeta`).

## Architecture

Load order is the `.toc`: Core → Locales → Data → Services → UI → `Core/Commands.lua` (last).

- **Namespace:** every file starts `local addonName, ns = ...`. Shared state
  lives on `ns`, never in globals.
- **Modules** (`Core/Init.lua`): `ns:NewModule(name)` returns a table that may
  define `OnInitialize` (saved variables ready, on `ADDON_LOADED`) and
  `OnEnable` (on `PLAYER_LOGIN`). Services, `MinimapButton` and
  `Tooltip` are modules; the window panes are plain tables on `ns.UI`.
- **Events:** `ns:RegisterEvent(event, handler)` returns false instead of
  erroring when the client does not know the event (`C_EventUtils.IsEventValid`).
  Use it for anything that may not exist on Forever.
- **Errors:** event handlers, message listeners and modules run through
  `safeCall` (`Core/Init.lua`): an error goes to the game's error handler and
  the rest still run. In tests it lands in `Mock.errors`, which fails the test.
- **Messages:** services never touch frames. They `ns:Fire` / `ns:FireDebounced`
  and the UI listens with `ns:On`: `OUTFIT_SELECTED`, `PREVIEW_CHANGED`,
  `OUTFITS_CHANGED`, `COLLECTION_CHANGED`, `SOURCES_CHANGED`, `SCAN_CHANGED`.
- **API differences** go in `Core/Compat.lua` only (C_Item vs globals,
  transmog collection, map position, AddOns API).
- **Strings:** every user-facing string is in `Locales/enUS.lua` as `L.KEY`.
  Missing keys return the key itself, never nil.
- **Saved variables:** `MogtrailDB`, `DB_VERSION = 2` in `Core/Init.lua`.
  Defaults are filled on load; add a `MIGRATIONS[n]` function and bump
  `DB_VERSION` for any schema change.
- **Lazy UI:** the main window is built on first open (`UI/MainFrame.lua`).

| Folder | Contents |
|---|---|
| `Core/` | Init (namespace, modules, events, messages, saved vars), Compat, Util, Commands |
| `Data/` | `Slots.lua` (slot keys, equipLoc map), `Instances.lua` (dungeons and raids by key), `Themes.lua` (theme registry), `Events.lua` (yearly events and their dates), `Enchants.lua` (weapon glows), `Catalogue.lua` (schema, vocabulary, `Catalogue.Add`, source helpers), `Sets/*.lua` (outfits, data only: Dungeons, ForeverDungeons, Raids, PvP, Crafted, World, Holidays, Looks) |
| `Services/` | Items (async item cache), Collection, ItemSets (learned item sets), Weapons (the player's own main-hand weapons), Outfits (catalogue, search, favorites, custom outfits), GameEvents (event dates, which outfits belong to each), Sources (learned + declared sources), Entrances (learned dungeon entrances), Waypoints (TomTom > map pin > chat), Diagnostics (`/mogtrail probe`, `/mogtrail validate`) |
| `UI/` | Widgets (design tokens, factories), ScrollList (virtualized list), Preview, OutfitRows, BrowseModes, OutfitList, ItemList, SourceMap, Options, MainFrame, MinimapButton, Tooltip |
| `Media/` | `Fonts/` (Outfit, Nunito, OFL licences), `Textures/` (`Circle.tga` for rounded shapes and dots, `Weave.tga` for the header band, `Status*.tga` status icons, `Rotate.tga` the preview arrow, `Back.tga` the back row) |
| `tests/` | `mock_wow.lua` (fake client), `run.lua` (smoke tests), `setup-lua51.sh` |

## Architecture decisions

Made in the architecture and security review of 2026-12-04. Keep to them, or
change them here with the reason.

- **One failure stays one failure.** Everything the addon calls back goes
  through `safeCall`. Before, an error in ItemSets on looting kept Sources from
  learning anything.
- **The client is read through `Compat`**, including anything that exists under
  two names. Vendor prices were never recorded because Sources called
  `GetMerchantItemInfo` itself; on Forever `C_MerchantFrame` has them.
  Diagnostics is the exception.
- **Anything the client says about units, links, places or positions may be a
  secret:** pass it through `Compat.Plain` before comparing, joining or storing.
- **No other player's data is stored.** `npc` can be a player (shared quests):
  check `UnitIsPlayer` before keeping a name or position. The user may send the
  saved file to others.
- **Store what was seen, interpret it on reading.** Learned entries stay raw and
  `Sources:Get` improves them (`withBoss`), so old entries get better as the
  catalogue grows, with no migration.
- **Saved data is never trusted.** Wrong types get defaults, damaged looks are
  repaired rather than deleted, and a newer `version` is never lowered.
- **Left pane: tables, not if-chains.** A new browse mode is one table in
  `UI/BrowseModes.lua`; a new row kind is one function in `UPDATE`
  (`UI/OutfitRows.lua`) and one in `ACTIVATE` (`UI/OutfitList.lua`).
- **Place names are compared with `Util.SamePlace`**, never `==`.
- **Collection answers are not cached.** The client says "not collected" until
  an item has loaded, and it is not confirmed that the transmog events fire, so
  a cache could stay wrong. Count with `Collection:IsCollected` (no bag lookup),
  and only when the answer can change: the header bar asks about some 2000
  pieces. Measured in game 2026-12-04: 2316 client lookups take 4.4 ms, so
  there is nothing to optimize.
- **Waiting for items ends.** Refresh a list for late names only when some
  arrived: the client lists thousands of items the server never answers for.
- **No game panels in combat** (`Compat.InCombat`).
- **Releases:** GitHub Actions are pinned by commit and have the least
  permissions that work; only the release job can write.

## Rules this project keeps

- **Globals:** only `Mogtrail`, `MogtrailDB`, `Mogtrail_OnAddonCompartmentClick`,
  `SLASH_MOGTRAIL1/2`, `BINDING_HEADER_MOGTRAIL`, `BINDING_NAME_MOGTRAIL_TOGGLE`,
  and the frames `MogtrailMainFrame` (needed for Esc-to-close) and
  `MogtrailMinimapButton`. The last test in `tests/run.lua` diffs `_G`
  against this list; update it and `.luacheckrc` together. Questions use
  `UI.Dialog`, never `StaticPopup` (if one is ever added, name it
  `MOGTRAIL_*`; the test still checks).
- **Lua 5.1 only** (no `goto`, `//`, `table.unpack`, `utf8`). luacheck lints
  with `std = "lua51"`, tests included.
- **No library dependencies** (no Ace, LibDBIcon...).
- **UX conventions:** status is icon + text + colour, never colour alone;
  every empty state says what to do next; delete and forget ask first; Shift-click
  links, Ctrl-click opens the dressing room; Esc closes.
- **Data vs logic:** `Data/` holds data only. Item IDs come from Wowhead URLs
  or `/dump C_Item.GetItemInfoInstant("[item]")` in game (Forever has no
  global `GetItemInfo`/`GetItemInfoInstant`; only `C_Item`, which Compat uses).
- New behaviour gets a smoke test. The mock accepts any widget method
  silently, so assert on state, not on "it didn't crash". For the same
  reason, a field on a frame that is unset reads as a function in the
  mock: state kept on frames uses `false` for "none", never `nil`.

## How key features work

**Catalogue** (`Data/`, `Services/Outfits.lua`). Outfits carry `category`
(dungeon, raid, pvp, crafted, world, holiday, look), `armor`, `themes`
(keys in `Data/Themes.lua`), optional `events` (keys in `Data/Events.lua`: clothes
from that event), optional `itemSet` (game item set ID, checked
by `/mogtrail validate`), `instance` and `status`. Source helpers take
instance keys (`boss("Baron Rivendare", "STRAT")`, `trash("LBRS", "UBRS")`)
and fill `instance`, `instances` and the readable `zone`. `Outfits:Query`
filters by category, armor, theme, instance (any piece from there) and
`hideUnavailable`; `Outfits:GetStatus` is live, upcoming (instance `opens`
later than `Util.Today()`) or unannounced. A test checks every key in the
catalogue resolves. The mock fixes "today" at 2026-11-27 (`Mock.today`).

**Browse UI**. `UI/BrowseModes.lua` has one table per mode (what it lists, its
query filters, its empty states: a new mode goes there), `UI/OutfitRows.lua`
how each kind of row looks, `UI/OutfitList.lua` the pane: search, filters,
clicks. Seven modes in `db.ui.browse.mode`:
sets (built-ins grouped by category, crafted and world also by armor type;
suggested looks only show there in a search), themes (tiles, then one theme's
outfits), events (tiles, then one event's outfits), places (instances by kind and level, then outfits with a piece
there), pieces (slot tiles, then every unique piece for that slot from
`Outfits:Pieces`; the preview goes solo (`Preview:SetSolo`: own gear off) and a click shows that piece alone, or adds it with Mix & match; hover feeds the source
map), enchants (see Enchants below), mine (favorites and saved looks). The list holds entries of kinds
header / outfit / theme / event / place / slot / piece / enchant / back on fixed 44 px rows;
`self.results` is only the outfits, `self.pieces` the pieces. Folded groups
are `db.ui.collapsed[key]`; the opened theme/event/place/slot is `browse.theme` /
`browse.event` / `browse.place` / `browse.slot`. In pieces the `missing` filter applies per
piece, not per outfit. Filters: my class, missing,
available now (`hideUnavailable`), armor (cycle button, right-click resets).
My class also hides armor the class cannot transmog (`Slots.CLASS_ARMOR`:
one type per class, as on the modern client; seen in game 2026-12-03, a
mage was shown leather and plate): an outfit with `armor` needs that type,
a mixed look may have no piece of another type (strict since 2026-12-06,
asked by the user; before, one piece of the class's type was enough), and in pieces mode
each piece is checked by `Compat.GetArmorType` (cloaks, shirts, tabards pass).
Not yet confirmed that Forever restricts transmog by armor type this way.
The Armor chip is strict (2026-12-06, the user asked that choosing one type
never shows another): an outfit with `armor` needs that type, a mixed look
needs a piece of it and none of another (`matchesArmor`), and in pieces mode
it applies per piece (`pieceArmor`: cloaks, shirts, tabards and weapons pass
any type; an item the client does not know takes its outfit's type). The
client files cloaks as cloth, so `Compat.GetArmorType` returns nil for
`INVTYPE_CLOAK` (before, a cloak made a plate look a mage's).
**The selection follows the list** (2026-12-06): when a filter, search or
mode leaves the selected outfit out of `self.results`, `DropUnlistedSelection`
lets it go and empties the pieces pane and the preview (Mix & match keeps
the pieces on); a folded group still counts as listed. Tile views, Pieces
and Enchants list no outfits, so nothing is selected there. Leaving Pieces
takes its pieces off, as entering does. Opening the window with nothing
selected selects the first listed outfit; `SelectInitial` no longer falls
back to one that is not listed. Saving a look the filters would hide in
Mine turns them off (`Reveal`).
In places mode `ItemList:SetPlaceFocus` dims pieces not from that place
(`Sources:ComesFrom`). Saving a look switches to Mine (`Reveal`).
The count top right adds "· N hidden" in lists (not tiles): the same query
without class/missing/availability/armor (`withoutFilters`) minus the
shown ones; clicking it is `ClearFilters(true)` (keeps the search).
Theme, place and slot tiles count the same way: each entry has `count`
(with filters) and `hidden` (the rest), so a tile the filters empty
reads "N hidden by filters", never "No outfits yet" (seen in game
2026-12-03: Beach and Winter looked empty under My class + Armor).
Hovering an outfit row lists every piece with slot and status
(`showOutfitTooltip`; repaints once when names load).

**Events** (`Data/Events.lua`, `Services/GameEvents.lua`, 2026-12-03). Seven
holidays sorted by `GameEvents:List`: on now, then next to start, then no
known date. `yearly` dates repeat; `dates` lists single years for holidays
that move (Lunar Festival, Noblegarden, Harvest Festival: only 2027 is known,
add later years). Dates come from the Forever client's holiday table via
foreverdb.net/events and endgametools.com. `GameEvents:GetMatch` is "own"
(outfit's `events`) or "fits" (shares one of the event's `themes`); clothes
from one event never fit another. Only Winter Veil and Lunar Festival have
own clothes so far. Children's Week and Darkmoon Faire are left out (no
clothes known). Not yet seen in game.

**Enchants** (`Data/Enchants.lua`, 2026-12-03). One row per distinct weapon
glow, listing every enchant that has it. IDs come from the client's
`SpellItemEnchantment` table (`https://wago.tools/db2/<table>/csv?build=<build>`;
same `ItemVisual` = same glow, 0 = none). The filters give way to one
button, one-handed or two-handed (`browse.twoHanded`). `Preview:SetWeapon`
puts the glow on `Preview:GlowWeapon()`: the chosen weapon, else the
previewed one, else the worn one, else a sample, always of the chosen type;
it is not part of `Preview.slots`, so it is never saved, and leaving the
mode turns it off. The first row opens the player's own weapons
(`OutfitList.choosing`); the choice is `db.ui.glowWeapon[kind]`.
`Services/Weapons.lua` finds them: the first time in a session it walks every
item ID for main-hand weapons (about 4 s), then asks Collection which the
player has. Not yet confirmed that the client answers for items it has not
loaded (`PlayerHasTransmog` by ID is the second try).
The enchant goes in the link, `TryOn("item:<id>:<enchant>")`: in game
2026-12-03 that glow stayed, while `TryOn`'s third argument lost it.
The view itself has not been seen in game.

**Window** (`UI/MainFrame.lua`). Position, size and scale live in
`db.ui.window` (empty = 1110×640, centered, 100%), saved on drag stop and
resize-grip release; min 1090×550 (narrower squeezes the preview toolbar),
scale 70-130% in 5% steps from Options, which also has Reset window.
Resize bounds go through `Compat.SetResizeBounds`. Layout: a header
(logo, title, one pill tab per browse mode on a recessed track
(`OutfitList:CreateNav`, called before `OutfitList:Create`;
`self.tabs[mode]`), a ring of dots for collection over every available
built-in and discovered piece (`MainFrame:UpdateProgress`; `header.bar`
answers SetValue/GetValue), Options and close), a woven band, then the
three panes (list 330 on the left, preview in the middle, pieces 350 on the
right, 12 px apart). No sidebar since 2026-12-05. The README shows the window
as `docs/images/window.svg` (2026-12-09), a hand-made SVG in the Telar
colours with numbered callouts the README lists: keep it in step with the
layout until real screenshots replace it. An ASCII drawing did not work, as
GitHub draws symbols such as ✓ ★ ◔ at other widths and the lines break.

**Look "Telar"** (`UI/Widgets.lua`, 2026-12-05). Chosen by the user from
four mockups (canvas "Mogtrail: nuevas direcciones de UI") so the addon no
longer looks like other addons; it replaced a brown-and-gold look modelled
on the Mastercraft addon. Plum panels, saffron (`accent`) for selection
and actions, teal (`success`) for collected, rose (`warning`) for in bags;
the tokens are `UI.COLORS`. Fonts: Outfit (headings) and Nunito (text),
static TTFs in `Media/Fonts` with their OFL licences, set with
`UI.SetFont(fs, role, size)`; `UI.CreateText` reads the game font object
names callers pass as a type scale (`TEXT_STYLES`). Korean, Chinese and
Russian clients keep the game fonts (`UI.OWN_FONTS`), as Outfit has no
glyphs for them. Nunito Sans (in the mockup) has no static files, and WoW
does not load variable fonts. In game, text set once in these fonts can
stay blank (2026-12-05, after `/reload`: most button labels), so
`UI.SetFont` keeps every font string it styles, the fonts are used once
at load, and the window, Options and the dialog set all that text again
when they show (`UI.RepaintOnShow` → `UI.RepaintText`). Rounded shapes: `UI.CreateShape` draws
seven textures from `Media/Textures/Circle.tga` (quarters as corners,
bands between); with `edge`, an opaque fill over an edge layer. TGAs are
made by a Node script (64×64 disc, 64×4 weave, 32×32 icons); keep
power-of-two sizes.
Controls: `UI.CreateButton` (pill, `"primary"` style saffron, width
`"auto"` follows the label), `UI.CreateTab` / `UI.SetTabSelected`,
`UI.CreateChip` (filter toggle answering like a checkbox, wraps
`SetChecked` to repaint) and `UI.CreateChipButton`, `UI.CreateCheckButton`
/ `CreateCheckbox` (rounded box, the game's tick), `UI.CreateInput`,
`UI.CreateCloseButton` (round, X from two rotated lines, `UI.DrawCross`),
`UI.CreateRing`, `UI.CreateIcon(parent, size, round)` (masked to a
disc). Status icons are our own (`UI.ICONS.collected` teal disc with a
tick, `owned` rose ring with a dot, `missing` empty ring, `upcoming`
saffron clock, `unannounced` ring with a dash): colours are baked in,
as they also show inline (`|T...|t`), and shape differs as well as colour.
The rotate buttons are round with `Rotate.tga` (white, tinted; mirrored
for right). The back row's icon is `Back.tga` (saffron arrow). Tooltips and Diagnostics' chat icons stay the game's. Not yet seen in game;
new media files load only after a game restart, not `/reload`.

**Dialog** (`UI.Dialog` in `UI/Widgets.lua`). One modal for save look,
delete look and `/mogtrail forget`: `Dialog:Show{ key, text, accept,
editBox, maxLetters, alert, onAccept(text) }`, centred over the window
(or the screen when it is closed), strata `FULLSCREEN_DIALOG`. Enter in
the field accepts, Esc cancels: the frame takes keyboard input and holds
back only Esc via `SetPropagateKeyboardInput`, which is restricted in
combat, so in combat it does not take keys and only its buttons work.
Tests read `Dialog:OpenKey()` and click `frame.accept` / `frame.cancel`.
Seen in game 2026-12-03 (save and delete). The warning icon was missing
because its path had lost its backslashes; the mock's `SetTexture` now
errors on an `Interface...` path without them.

**Sources** (`Services/Sources.lua`). Two kinds are merged; learned ones sort first.
- *Declared:* shipped in `Data/Sets/*.lua` from the original Classic loot
  tables, labelled "classic data" in the UI.
- *Learned:* recorded in game, labelled "seen", stored in
  `MogtrailDB.learned[itemID][key]`. Up to 6 entries per item; the oldest is evicted.
  Triggers: `LOOT_READY` (creatures and containers), `MERCHANT_SHOW`
  (with price), `QUEST_DETAIL` / `QUEST_COMPLETE` (for a quest shared by a
  player, `npc` is that player: no name or position is stored). Only items with a
  transmog slot are recorded. No coordinates are stored inside instances.
- *Boss vs trash* for creature loot (commit `8890da7`): a corpse counts as
  a boss when its GUID was a `boss1`-`boss5` unit (captured on
  `INSTANCE_ENCOUNTER_ENGAGE_UNIT` / `ENCOUNTER_START`), its visible name
  matches a killed encounter (`ENCOUNTER_END`) or a declared boss for that
  item, or its classification is worldboss/rare/rareelite. Everything else
  is trash, stored without npcID so all trash in a zone is one entry.
- *Boss loot in dungeons* (saved data, 2026-12-04): 49 drops inside dungeons,
  none recorded as a boss, six of them declared boss loot. The client hides the
  units, so `Sources:Get` shows such a trash entry as the declared boss's
  (`withBoss`); what is stored stays as recorded.
- *Secret values* (seen in a Forever dungeon 2026-11-28): `UnitGUID`,
  `UnitName` and friends can return secrets in instances and combat.
  Addon code may not compare, concatenate or index with them ("attempt to
  compare a secret string value (execution tainted by 'Mogtrail')").
  Every unit read in Sources goes through `Compat.Plain` (nil for a
  secret, via `issecretvalue`), so an unreadable creature is trash and an
  unreadable vendor or quest giver is stored without its name. The mock
  makes them with `Mock.Secret()`. Lua errors are kept in
  `_forever_\WTF\SavedVariables\Blizzard_Console.lua`, not in `Logs\`.

**Preview** (`UI/Preview.lua`, commit `8677fad`). State is `Preview.slots`
(`{ [slot] = itemID }`). `SetUnit("player")` loads asynchronously and
`TryOn` before it finishes is dropped, so:
the model loads once per show (`OnShow` → `LoadModel`), the outfit is
applied on `OnModelLoaded`, and later changes call `ApplyOutfit`
(`Undress`, then `Dress` unless undressed, then `TryOn` each piece) without
reloading. If `OnModelLoaded` never fires, a 0.5 s fallback marks it ready.
On Forever, `Dress()` reloads the model and fires `OnModelLoaded` before it
returns (seen in game 2026-11-27: C stack overflow). `ApplyOutfit` sets
`Preview.applying` so the nested `OnModelLoaded` only marks the model ready.
`OnHide` invalidates the model so it reloads with current gear.
Rotate buttons (toolbar right) turn `SPIN_STEP` on press and keep turning
while held (`Preview.spin`, read in the model's `OnUpdate`); left is
negative facing, as in Blizzard's `Model_RotateLeft` (not yet seen in game).

**Source map** (`UI/SourceMap.lua`, in the pieces pane). Draws the first
map art layer of a zone (`Compat.GetMapArt`: tiles in rows, fitted and
centered) with a pin at `Sources:GetLocatable(item)`: a learned position
or a learned dungeon entrance. It follows the hovered piece
(`ItemList:ShowSource`), else the entrance of the place open in Places, else
the outfit's first piece with a position.
Click: waypoint + `Compat.OpenWorldMap`. Says how to get a position when
there is none, and keeps the line and click when the client has no art.

**Learned item sets** (`Services/ItemSets.lua`). The client gives each
item's set ID (`Compat.GetItemSetID`, GetItemInfo's 16th return). Pieces
seen in tooltips, loot, bags, worn gear and vendors whose set is not in
the catalogue are stored in `MogtrailDB.learnedSets[setID]` (name from
`Compat.GetItemSetName`, armor from the item's subclass, one item per
slot, first wins). `Outfits:All()` appends them as `category = "discovered"`
outfits with id `set-<setID>`; `Outfits:Rebuild()` refreshes the indexes.
Follows the "learn sources" option; `/mogtrail forget` clears them too.
Learned sets an update has added to the catalogue are dropped on load.
`/mogtrail scan` (`ItemSets:StartScan`, `scan stop` ends it) learns every
set at once: it walks item IDs 1 to max(300000, highest catalogue ID +
20000) with `GetItemInfoInstant` (local data, 4000 IDs per 0.1 s step) to
find wearable items, then asks `GetItemInfo` for them with at most 30
waiting on the server (5 s timeout each) and records their sets. It runs
even with learning off (it was asked for), rebuilds the outfits at each
10% and at the end, and saves a report in `MogtrailDB.diagnostics.scan`.
Options has the same as a button ("Find every item set in the game",
"Stop finding sets (N%)" while it runs); ItemSets fires `SCAN_CHANGED`
on start, each percent, finish, stop and forget so the label follows.
First run in game (2026-12-03): 16310 wearable items, 1243 in item sets,
159 new sets, 4302 items did not load within 5 s. A second run gave the
same 4302 (and 0 new sets), so they are items the client lists but the
server does not have, not timeouts; the chat line says so. Those dead
items hold load slots for 5 s each, which is most of the scan's time.
`GetItemInfoInstant` does answer for items the client never cached.
ItemSets loads before Outfits so its outfits exist when indexes build.
Confirmed in game 2026-11-27: the client names sets (set 189 "Battlegear of
Valor") and learned set 2135 "Krol'dok Battlegear" (plate) from a helmet link.

**Entrances** (`Services/Entrances.lua`). Forever's encounter journal is
empty, so entrances are learned (a few known ones ship as `entrance` in
`Data/Instances.lua`, used until the player has walked in): outdoors, the player's position is sampled
every second (`C_Timer.NewTicker`); on `PLAYER_ENTERING_WORLD` into a
party/raid instance, a sample under 5 s old becomes an entrance of
`GetInstanceInfo()`'s name ("Deadmines", while the zone is "The Deadmines":
compare places with `Util.SamePlace`), in `MogtrailDB.entrances[name][spotKey]`
(2% grid, count, running average, 4 spots max). Logins and reloads record
nothing; the most-used spot wins, so a summon does not stick.
`Sources:GetLocatable` falls back to the entrance of a declared source's
instance keys, or of a learned in-instance source's zone, returning an
entry with `entrance` set; Waypoints and the Map tooltip say "entrance".

**Collection** uses `C_TransmogCollection.PlayerHasTransmogByItemInfo` (or
`PlayerHasTransmog`) when present, else falls back to bags/bank and the UI
says tracking is unavailable.

**Tooltips** use `TooltipDataProcessor.AddTooltipPostCall` when available,
else hook `OnTooltipSetItem` on GameTooltip and ItemRefTooltip.

**Diagnostics** (`Services/Diagnostics.lua`). `/mogtrail probe` reports
which client APIs exist (build vs `EXPECTED_INTERFACE`, transmog collection
and sets, map art, encounter journal, events, tooltip path) and, when
`C_TransmogSets` works, saves every set with its item IDs.
`/mogtrail validate` checks each built-in catalogue item exists, matches its
declared slot, has an appearance, matches the outfit's armor type (not for
cloaks) and item set, and has its declared English name. Both save to `MogtrailDB.diagnostics`
(`probe`, `sets`, `validate`), so the user can send the SavedVariables file
instead of screenshots. This module may read `C_*` namespaces directly;
feature code still goes through Compat. `docs/PLAN.md` is the roadmap these
results feed (catalogue, themes, browse modes, source map).

## Status (2026-12-04)

Version `0.1.0`, all work on `main`, pushed to the GitHub repo
`tyndorael/mogtrail` (`origin`). No tags yet. GitHub Actions
(`.github/workflows/ci.yml`, Ubuntu 24.04) runs luacheck (apt `lua-check`
1.1.2; local brew has 1.2.0) and the smoke tests on Lua 5.1 built by
`tests/setup-lua51.sh` on every push and pull request.
Pushing a tag `v<version>` releases through `release.yml` (BigWigs packager,
`.pkgmeta`, `CHANGELOG.md`); see Releasing in `README.md`. Actions are pinned by commit.

Done: outfit browser and filters, preview with mix & match and saved
custom outfits, collection tracking, source learning, waypoints, tooltips,
minimap button, options, key binding, slash commands (`/mogtrail`, `/mtrail`).
Catalogue: Dungeon Set 1 (9 sets) and Dungeon Set 2 (9, quest upgrades) in `Data/Sets/Dungeons.lua`; Hyjal Tier 1 (18 sets, bosses unknown until the raid opens 2026-12-09) in `Data/Sets/Raids.lua`. Validate (2026-11-27): all 144 D1 and D2 pieces match IDs, slots and item sets; all 84 Hyjal pieces are not in the client yet (raid opens 2026-12-09; Wowhead item pages 404 too), so validate counts them as `notReleased` and the pieces pane says "Not in the game yet". Re-run validate after the raid opens.
Batch 2 (validated in game 2026-11-27: every piece exists; Black Dragonscale Boots dropped as not in their item set; the sash name fixed to the client spelling): 9 classic dungeon sets for any class of an armor type (Deadmines, Wailing Caverns, Scarlet Monastery, BRD, Ironweave, four Scholomance sets), 8 classic crafted sets in `Data/Sets/Crafted.lua`, and 5 suggested looks in `Data/Sets/Looks.lua` (beach, pirate, noble, Winter Veil, commoner). Look pieces carry `name`; validate compares it with the client's name on English clients. Themes with no outfit yet: autumn, spooky, desert.
Batch 3 (validated in game 2026-11-27, no problems): `Data/Sets/ForeverDungeons.lua` groups each new Forever dungeon's drops into one outfit per armor type (Hall of Thanes, Excavation Site, Krol'dok, Blackmaw Hold, Shaper's Terrace; 10 outfits, every piece named for validate). The guides listed some plate as mail; validate's armor check found 9 such pieces and the outfits were regrouped by the client's armor types (Alcaz Prison has no outfit with 3 pieces of one type). No verified classic items found for autumn, spooky or desert looks.
Batch 4 (2026-12-03, validated in game the same day with batch 5): 11 new themes (jungle, romance, wizard, bandit, barbarian, explorer, tinker, cultist, shadow, frost, earth; every theme now has outfits, so the tests add an unused `emptytest` theme for empty states). `Data/Sets/World.lua`: 97 classic world-drop green families ("Silksand", "Bonecaster's"...; one piece per slot, `category = "world"`) plus Twilight Trappings (set 492). `Data/Sets/Crafted.lua`: 41 crafted families (Shadoweave, Turtle Scale, Ornate Mithril...), Stormcloth Regalia (set 1972, new in Forever), Garb of Thero-shan (221) and the five Zul'Gurub crafted sets (`status = "unannounced"`). `Data/Sets/Holidays.lua`: Lunar Festival dresses and suits, Winter Veil looks. `Looks.lua`: 31 more mixed looks. `Dungeons.lua`: The Postmaster (81). Every piece's ID, name, slot and armor type came from Wowhead's Forever tooltip endpoint (`https://nether.wowhead.com/forever/tooltip/item/<id>`, JSON with `name` and tooltip HTML holding slot, armor type, item set and "Dropped by"); a scan of IDs 1-24500 found 16715 items. Sources not confirmed were left out (the addon learns them). The endpoint for `classic` works too; Wowhead's search pages answer 403 to scripts.
Batch 5 (2026-12-03, same source): 21 more looks in `Looks.lua` for the thinnest themes (7 tinker, mostly Gnomeregan and Fineous Darkvire; 7 cultist; 7 frost, mostly Ras Frostwhisper and Amnennar), and theme tags on existing sets: Dreadmist, Deathmist, Demonheart and Felcloth are also cultist, Magister's Regalia also frost. Now tinker 11, cultist 16, frost 13 outfits. Validate (2026-12-03, 272 outfits, 1634 pieces): only two pieces had no transmog appearance (Pirate's Eye Patch 19986, a fishing prize; Exotic Silk Dress 7066, common quality); they were swapped for Swashbuckler's Eyepatch and Wizardweave Robe. Wowhead's tooltip does not say whether an item has an appearance, so only validate catches this.
Batch 6 (2026-12-03, same source; validate the same day: 299 outfits, 1757 pieces, no problems): 27 more looks in `Looks.lua` so every theme has at least 12 outfits: fel (Dire Maul demons, Arugal), pirate, beach, summer, storm, earth (Maraudon, Uldaman, BRD), autumn and one more tinker; Burning Blade Invoker is also fel.
Batch 7 (2026-12-04; validate the same day: 426 outfits, 2424 pieces, no problems, 108 Hyjal pieces not in the game yet, 115 not loaded so their item set was not checked): the sets one player had learned with `/mogtrail scan`, so nobody has to scan for them. 127 new outfits: PvP (`Data/Sets/PvP.lua`, 76), Zul'Gurub, Ahn'Qiraj and Naxxramas (36, "unannounced"), the druid Hyjal sets, the four item sets of the new dungeons and a few others. `copies` lists item sets that look the same and cannot be got (as far as anyone has said), so they are neither listed nor learned. Six sets with one transmog piece each were left out (65, 533-536, 2132). The client's own tables answer most questions: `https://wago.tools/db2/<table>/csv?build=1.60.1.71139` with `ItemSet` (members), `Item` (slot, armor), `ItemModifiedAppearance` + `ItemAppearance` (whether a piece has a look, and which pieces share it).

**First live run (2026-11-27, `/mogtrail probe` + `validate`)** on client
1.60.1 build 71139:
- Interface **16001** confirmed.
- `C_TransmogCollection` exists with `PlayerHasTransmogByItemInfo`,
  `PlayerHasTransmog`, `GetItemInfo`, `GetSourceInfo`.
- `C_TransmogSets.GetAllSets()` returns **1 set** (a murloc romper,
  `classMask` 0, `hiddenUntilCollected`). The "133 class sets" fan sites
  mention are *item sets* (Wowhead `item-set=<id>`, set bonuses), not
  transmog sets, so class sets need static data (PLAN.md Phase 3 path).
- Map art works (Zephras Isle, map 2521: 1 layer, 12 tiles), so the
  in-window source map is feasible.
- `C_EncounterJournal` and the `EJ_*` functions exist, but a second run
  found 0 journal instances and 0 dungeon entrances (from Zephras Isle), so
  coordinates have to be learned by walking in.
- All 9 Dungeon Set 1 item set IDs (181-189) match the client.
- All 9 events Mogtrail registers exist; tooltips use
  `TooltipDataProcessor` post-calls.
- Validate: all 72 Dungeon Set 1 pieces exist, match their slots and have
  appearances.
- Source learning already recorded a vendor and a trash drop on Zephras Isle.

Still unverified, most important first:
1. **Preview:** does the model fire `OnModelLoaded`? Do pieces appear reliably?
2. **Boss loot** the catalogue does not declare is still shown as trash inside
   dungeons (see Sources). Do the encounter events fire there at all?
3. **Tooltips:** the post-call path runs; are lines added once (not twice)?
4. **Data:** Dungeon Set 1 item IDs are confirmed; the declared sources are
   still Classic-era and Forever reworked some dungeons.
5. **Release workflow:** never run yet.

Seen working in game 2026-12-04: vendor prices, the clean-up of saved data
(version 2), and the entrance on the map when a dungeon is opened in Places.

The author is published as **Tyndorael** (`.toc`, `LICENSE`, store pages):
the user's real name and email must not appear in any shipped or public file
(decided 2026-12-06). Before making the repo public (2026-12-09) the whole
history was rewritten, as in the user's Pantomime repo: every commit's author
and committer is `Tyndorael <3949003+tyndorael@users.noreply.github.com>`,
also set in this clone's local git config. Commit with that identity only;
on a new clone, set it again before the first commit. The `.toc` has
`## X-Website` and the README a Bug reports section (GitHub issues, attach
`Mogtrail.lua` after `/mogtrail probe`).

Release prep (2026-12-06): BigWigs packager v2.7.0 maps interface `16xxx` to
WoW Forever and uploads to CurseForge (game type 88568) and Wago (patch
1.60.1, checked against `addons.wago.io/api/data/game`); WoWInterface has no
Forever category and is skipped. The zip is `Mogtrail-v<version>-forever.zip`.
`CHANGELOG.md` has one `0.1.0` section (nothing was released before). The
texts and steps for the project pages are in `docs/STORE.md`.

Waiting on the user, before a public release: CurseForge and Wago projects (IDs
in the `.toc`, tokens in the repository's secrets), screenshots for both pages,
and `/mogtrail validate` once Hyjal opens
(2026-12-09; 108 pieces are not in the client yet). The Telar look, Events and
Enchants views have not been fully seen in game: check them after a game
restart before tagging.

Smaller known issues, not fixed:
- The trash label is now "Trash drop"; the declared Tier 0 bracers/belts lost
  the "(BoE)" hint that used to be in the label.

## Debugging in game

- `/console scriptErrors 1` shows Lua errors (off by default).
- `/reload` reloads changed files, but a file newly added to `Mogtrail.toc`
  loads only after a game restart.
- `/reload` reloads the addon after edits; `/etrace` shows events as they fire;
  `/fstack` names the frame under the mouse; `/dump <expr>` prints a value.
- Saved data: `<WoW>\_forever_\WTF\Account\<ACCOUNT>\SavedVariables\Mogtrail.lua`,
  written on logout or `/reload`. Reading it shows what was learned.
- When the user pastes an in-game error, find the file and line in the
  stack, reproduce it in `tests/run.lua` with the mock if possible, then fix.
