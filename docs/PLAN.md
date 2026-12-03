# Plan: the full Forever catalogue, themes and source maps

Status: proposal, 2026-11-27. Nothing here is built yet.

## Goal

1. Ship every outfit a player can actually get in WoW Forever: dungeon sets,
   raid tiers, PvP, crafted and world sets, and notable non-set gear.
2. Let players browse by **set** (grouped by dungeon, raid, PvP...), by
   **theme** (beach, winter, summer...) and by **place** (one instance, one zone).
3. Show where a piece comes from on a **small map** inside the window.

## What we know about Forever (and how sure we are)

Research is from fan sites (mmonster.co, woweternity.com, wowforever.be,
mobalytics, wowhead guides). They disagree on details, so every data entry
gets checked in game before we trust it (see Phase 0 and the validator).

- Launched 2026-11-04, level 60 cap, content arrives in patches.
- **Transmog exists**: transmogrifiers in Stormwind, Orgrimmar and Dalaran;
  the client reportedly holds **133 class sets**. Unknown: account-wide or
  not, and whether there is a sets UI (`C_TransmogSets`).
- **9 new dungeons**: Hall of Thanes (13-18), Ruins of Lordaeron (15-20),
  Excavation Site: Wetlands (24-29), City of Dalaran (28-33), The Drowned
  City (35-40), Krol'dok Stronghold (40-45), Alcaz Prison (48-53), Blackmaw
  Hold (55-60), Shaper's Terrace (58-60). Level ranges vary between sites.
- **First raid tier opens 2026-12-09**: Hyjal Summit (20), The Barrow Deeps
  (10), Onyxia's Lair (40). Hyjal brings a **new Tier 1** (e.g. Manaflare
  Regalia, Demonheart Raiment, Battlegear/Battleplate of Glory, Justice
  Armor x3, Wildstalker, Grimstitch, Vestments/Raiments of Conviction,
  Spiritcaller's Rage/Storm), item-set IDs 2098-2111, item IDs around 280000+.
- **Classic sets are in the client but not announced**: Dungeon Set 1 and 2,
  Molten Core T1, BWL T2, ZG, AQ20, AQ40 T2.5, Naxx T3. Whether Molten Core
  etc. are reachable in Forever is unclear (one site lists them, others do not).
- Wowhead has a Forever database: `wowhead.com/forever/item=<id>` and
  `wowhead.com/forever/item-set=<id>`. That is our main source of item IDs.

## Phase 0 results (2026-11-27, client 1.60.1 build 71139)

- Interface 16001 confirmed; transmog collection API present.
- **`C_TransmogSets` has only 1 set** (a murloc romper). Class sets are
  *item sets*, not transmog sets → **static set data** (Phase 3 as written).
  Next idea: `GetItemInfo`'s set ID return and `GetItemSetInfo` may confirm
  set membership in `/mogtrail validate`.
- Map art API works → Phase 4 in-window map is feasible.
- Encounter journal present → try `C_EncounterJournal` for instance
  names and dungeon entrance coordinates (Phase 1 `Data/Instances.lua`).
- Validate: all 72 Dungeon Set 1 pieces OK.
- Second run (Phase 1 build): all 9 Dungeon Set 1 item set IDs (181-189)
  match the client. The encounter journal API exists but returned **0
  instances and 0 entrances** (character on Zephras Isle, map 2521). Not
  yet known whether the journal is empty in Forever or the probe walked
  the wrong map tree, so instance coordinates are still missing.
- Decision: **learn entrances in game** (`Services/Entrances.lua`): the
  last outdoor position before a loading screen into a dungeon or raid.
  The Map button already uses them; the Phase 4 mini map will too.

## Phase 0 — Probe the client (small, do first)

Several design choices depend on what the Forever client exposes. Add
`/mogtrail probe` that prints:

- `GetBuildInfo()` (also settles the interface-number assumption).
- `C_TransmogSets` present? `GetAllSets()` count, and for one set the item
  IDs via `GetSetPrimaryAppearances` / `GetSourcesForSlot`.
- `C_TransmogCollection` present (collection tracking).
- `C_Map.GetMapArtLayers` / `GetMapArtLayerTextures` / `GetMapArtID`
  present (needed for the mini map), and `C_Map.GetMapInfo` for a few
  known uiMapIDs.
- `C_EncounterJournal` present (would give boss and instance locations).

**Decision it drives:** if `C_TransmogSets` works, sets come from the client
at runtime (always complete, always correct IDs) and our data files only add
sources, themes and places. If not, we ship static set data (Phase 3).

Also add `/mogtrail validate`: for every item in the catalogue, check
`C_Item.DoesItemExistByID` and that `GetItemInfoInstant`'s equip location
matches the declared slot. Prints mismatches. This is how we keep fan-site
data honest.

## Phase 1 — Data model

**Done (branch `phase1-data-model`):** `Data/Instances.lua` (all 19 classic
dungeons, 9 Forever dungeons, Forever's first raid tier, classic raids as
unannounced; no coordinates yet), `Data/Themes.lua` (22 themes; Winter and
Frost merged), `Data/Catalogue.lua` (schema, vocabulary, helpers),
`Data/Sets/Dungeons.lua` (D1 with category, armor, item set, themes).
Query filters for category, armor, theme, place and availability.
`/mogtrail validate` now checks item set membership; `/mogtrail probe`
saves the journal's instances and entrances (to fill coordinates). Not
done: `Looks.lua` and the other set files arrive with their content in
Phase 3; no saved-variable change was needed.

The original proposal:

Split `Data/Outfits.lua` and extend the schema. `Data/` stays data only.

```
Data/
  Slots.lua
  Instances.lua      -- places: dungeons, raids, zones, cities
  Themes.lua         -- theme registry
  Sets/Dungeons.lua  -- D1, D2, new Forever dungeon sets
  Sets/Raids.lua     -- Hyjal T1, Barrow Deeps, Onyxia, classic raids
  Sets/PvP.lua
  Sets/Crafted.lua   -- tailoring/leather/blacksmith sets
  Sets/World.lua     -- world-drop and quest sets
  Looks.lua          -- curated themed outfits mixing pieces
```

Outfit fields (new ones marked +):

```lua
{
  id = "t1-hyjal-manaflare", name = "Manaflare Regalia",
  class = "MAGE",
  + category = "raid",            -- dungeon|raid|pvp|crafted|world|holiday|look
  + instance = "HYJAL",           -- key into Data/Instances.lua (optional)
  + armor = "CLOTH",              -- for the armor-type filter
  + themes = { "arcane", "noble" },
  + status = "upcoming",          -- live|upcoming|unannounced (default live)
  tags = { "Tier 1", "T1" },
  items = { { id = 280455, slot = "HEAD", source = boss("…", "HYJAL") }, ... },
}
```

`Data/Instances.lua`, one entry per place:

```lua
HYJAL = { name = "Hyjal Summit", kind = "raid", size = 20, levels = "60",
          zoneMapID = <uiMapID of the zone with the entrance>, x = 0.xx, y = 0.yy,
          opens = "2026-12-09" },
```

Source helpers take an instance key instead of a free zone string, so a
declared source knows its map and entrance coordinates. Learned sources
already store `mapID, x, y` outside instances; inside an instance the map
falls back to the instance entrance.

`Data/Themes.lua`: `{ key, name, icon, description }`. Proposed starting list:

| Seasons / places | Styles | Elements |
|---|---|---|
| Beach / tropical | Noble / royal | Fire / molten |
| Summer | Knight / crusader | Frost / winter |
| Winter | Pirate / sailor | Nature / druidic |
| Autumn / harvest | Tribal | Arcane |
| Spooky (Hallow's End) | Assassin / shadow | Holy / light |
| Festive (Winter Veil) | Ranger / explorer | Fel / demonic |
| Desert | Scholar | Undead / necromancer |
| | Commoner / peasant | Storm |

Themes attach in two ways: a `themes` list on any set, and **Looks** —
curated outfits built from single pieces (e.g. a Beach look: light shirt,
shorts-style legs, sandals, straw hat). Looks are `category = "look"` and
are proposed by us, then checked in game with Ctrl-click before shipping.

`Services/Outfits.lua` gains indexes by category, instance and theme, and
`Query` takes the new filters. Saved variables: only new keys in
`db.ui` (browse mode, collapsed groups, new filters), filled by defaults,
so no migration is needed. If any stored shape changes, bump `DB_VERSION`.

**Tests:** a data-integrity test over the whole catalogue: unique outfit
ids, known slots, one item per slot, known source kinds, every `instance`
and `themes` key exists, every class token valid, `status` valid. Plus
query tests for each new filter and grouping.

## Phase 2 — Browse UI

**Done (branch `phase2-browse-ui`):** Sets / Themes / Places / Mine tabs,
foldable group headers, theme and place tiles with counts and status
badges, a Map button on places with a learned entrance, the "Available
now" filter and an Armor cycle button (a dropdown was avoided: menu APIs
differ between clients). Pieces from other places are dimmed rather than
hidden. Window size unchanged (the filters fit in two rows). Header rows
use the same 44 px height as outfits because the list is fixed-height.

The original proposal:

Left pane gets a **Browse by** selector above the search box:

- **Sets**: grouped by category, then instance (Raids › Hyjal Summit ›
  Manaflare Regalia). Collapsible group headers.
- **Themes**: theme tiles (icon + name + count); picking one lists its
  sets and Looks.
- **Places**: instances by continent and level; picking one lists every
  set with pieces there, and the piece list shows only what drops there.
- **Mine**: favorites and custom outfits (today's filters).

Changes:
- `UI/ScrollList.lua` supports header rows (data items with `isHeader`),
  needed for grouped lists. Still virtualized.
- Filters become a compact row: my class, armor type, collected/missing,
  hide unavailable (`upcoming`/`unannounced`). Status badges on rows use
  icon + text + colour ("Opens Dec 9", "Not announced").
- Window may need to grow (980 → ~1060 wide) or the filters fold into a
  dropdown; decide while building.
- Every empty state says what to do next (existing convention).

## Phase 3 — Content

**Batch 1 (branch `phase3-content`):** Dungeon Set 2 (9 sets, item sets
511-519, quest sources from the classic upgrade chain) and Hyjal Tier 1 (14
sets, item sets 2098-2111, source "Boss drop · Hyjal Summit" until looted).
IDs: Wowhead set pages and mmonster.co agree. Missing: the druid Tier 1
(Grovekeeper Eclipse, set 2114, no IDs published) and three Tier 1 sets
the guide counts but does not name. Wowhead item pages for new Forever
items return 404, so slots come from item names; `/mogtrail validate`
checks them. Themes are guesses from set names until previewed in game.

**Batch 2 (branch `phase3-batch2`):** classic dungeon sets (Defias
Leather, Embrace of the Viper, Chain of the Scarlet Crusade, The Gladiator,
Ironweave Battlesuit, Cadaverous Garb, Necropile Raiment, Bloodmail
Regalia, Deathbone Guardian), classic crafted sets (Imperial Plate,
Devilsaur, Ironfeather, Stormshroud, Volcanic, Green/Blue/Black Dragon
Mail) and five looks (Booty Bay Angler, Bloodsail Captain, Admiral's Gala,
Winter Veil Cheer, Goldshire Farmhand). New source kinds: crafted
(profession, skill) and world drops with a note. Validate checks look
piece names.

**Batch 3 (branch `phase3-batch3`):** one outfit per armor type from the
drops of five new dungeons (10 outfits, armor types from the client), and
zones for the new dungeons. Ruins of Lordaeron, City of Dalaran and The
Drowned City are still empty: their guides give too few pieces per armor
type. Searches found no verifiable classic items for autumn, spooky or
desert looks.

Still to do: full Forever dungeon sets (Krol'dok Battlegear, Defias
Enforcer's Garb, Violet Sorcerer's Vestments, Rotmender's Raiment: two
pieces known each), Barrow Deeps and Onyxia's Lair gear, and PvP sets.

**Batch 4 (2026-12-03):** many more outfits per theme, from a scan of
Wowhead's Forever item data (IDs 1-24500): 97 classic world-drop families
(`Data/Sets/World.lua`), 41 crafted families and 7 more crafted item sets,
9 holiday outfits (`Data/Sets/Holidays.lua`), 31 mixed looks and The
Postmaster. 11 new themes: jungle, romance, wizard, bandit, barbarian,
explorer, tinker, cultist, shadow, frost, earth. Every theme has outfits
now; tinker, cultist and frost have the fewest (4-5). Needs an in-game
`/mogtrail validate`.

**Learned item sets (branch `learn-item-sets`):** Mogtrail now learns
sets in game from each item's set ID (tooltips, loot, bags, worn gear,
vendors). Sets missing from the catalogue appear under Sets › Discovered
with the pieces seen so far, so the four half-known Forever dungeon sets
fill in as people play. Promising learned sets can later be copied into
the data files with sources and themes.

In this order, each batch run through `/mogtrail validate` in game:

1. **Dungeon Set 2** (9 sets, one per class; Druid's Feralheart was not
   on the fan page we read, so confirm it on Wowhead).
2. **Hyjal Tier 1** (12 sets, set IDs 2098-2111). Status `upcoming` until
   2026-12-09.
3. **Barrow Deeps and Onyxia's Lair** notable gear and any sets.
4. **New Forever dungeons**: notable blues per dungeon as Looks or
   "dungeon collections" (one outfit per armor type per dungeon).
5. **PvP** sets (mmonster lists "Premier" PvP sets) and **crafted** sets.
6. **Classic raid sets** (MC, BWL, ZG, AQ20, AQ40, Naxx) as `unannounced`,
   hidden by default behind the "hide unavailable" filter.
7. **Looks** for each theme: 2-4 per theme to start.

How we get the data: Wowhead Forever item-set pages for IDs and sources;
fill gaps by learning in game. If Phase 0 shows `C_TransmogSets`, steps
1-6 shrink to adding sources and themes on top of client data.

Size: ~133 sets × ~8 pieces ≈ 1,100 item entries. Item info stays lazy
(loaded only for visible rows); search over item names only checks what is
already cached, as today.

## Phase 4 — Source mini map

**Done (branch `phase4-source-map`):** `UI/SourceMap.lua` under the pieces
list, full pane width and 132 px of map. It shows the hovered piece, or
the outfit's first piece with a position; one pin (the best source)
rather than several; click sets the waypoint and opens the world map.
Positions are learned ones or learned dungeon entrances, since Forever's
journal is empty. Not done: several pins, and the map in Places view.

The original proposal:

A small map (about 180×120) under the piece list, shown when a piece is
selected:

- Draws the zone's map art from `C_Map.GetMapArtLayerTextures` tiles,
  cropped and scaled, with a pin at the source (learned coords, or the
  instance entrance for declared sources). Several sources → several pins,
  best one highlighted.
- Label: "Hyjal Summit entrance · Mount Hyjal 63.2, 42.8".
- Click: opens the world map at that map (`WorldMapFrame:SetMapID`) and
  sets the waypoint (existing TomTom > map pin > chat chain).
- Fallback when the art API is missing: hide the map, keep the text and the
  "Show on world map" button.
- Places view reuses the same widget to show where the instance is.

All map API calls go through `Core/Compat.lua`.

## Risks

- **Fan data is unreliable** → the validator, `status` field, and "classic
  data" labelling stay; learned sources always win.
- **Forever reworked dungeons** → classic boss names may be wrong; mark
  declared sources by origin (`classic`, `forever-db`).
- **Map art API may not exist** on Forever → Phase 4 has a text fallback.
- **Window space** → Browse modes may need a wider window; check at 1080p
  with UI scale 1.0.
- **Item name search across 1,100 items** → keep the cached-only check;
  measure with the mock.

## Order and size

| Phase | Depends on | Size |
|---|---|---|
| 0 Probe + validate commands | — | small, needs one in-game run |
| 1 Data model + integrity tests | 0 (set data source) | medium |
| 2 Browse UI | 1 | large |
| 3 Content batches | 1 (and 0 for IDs) | large, ongoing |
| 4 Mini map | 1 (instance coords), 0 (map API) | medium |

Phases 2, 3 and 4 can run in parallel once Phase 1 lands.

## Open questions for you

1. Show `unannounced` classic raid sets (MC, BWL, Naxx...) at all, or wait
   until they are announced?
2. Is the theme list above right? Add or drop any?
3. Mini map inside the window (Phase 4 as written), or just a "Show on
   world map" button to start?

## UX references (2026-11-28)

Looked at the transmog addons players already know, and at published
Claude skills for game and WoW UI (none is WoW-specific and worth
installing: FenUI's skill is about its own widget library, the game UX
skills are generic). Done from this pass: a window that remembers where
and how big it is (and a scale), an outfit tooltip with every piece and
its status, a count that says how many results the filters hide (click
clears them), and rotate buttons.

Ideas not done yet, from the same addons:

- **Right-click menu on rows** (MogIt, BetterWardrobe): try on, add to the
  preview, favorite, link, delete. Needs `MenuUtil` on Forever; check
  with `/mogtrail probe` first.
- **Hide an outfit or piece** with right-click, reversible from a
  "show hidden" toggle (BetterWardrobe).
- **Sort** outfits by name, completion or level (BetterWardrobe sorts by
  name, source, colour, item level...).
- **Set progress on items in bags, vendors and loot** (Can I Mog It's
  overlays): an icon on item buttons, not only tooltip lines.
- **Right-click a slot on the preview to clear it**, and an
  "incomplete sets: at most N missing" filter (BetterWardrobe).
- **Share a look as a chat link** (MogIt).
