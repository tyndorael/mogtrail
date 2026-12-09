# Mogtrail

A **World of Warcraft: Forever** addon for transmog hunters. Browse outfits, try them on your own character piece by piece, and see **which boss, vendor or quest gives each piece and where**.

<p align="center">
  <img src="docs/images/window.svg" alt="The Mogtrail window: browse tabs and collection ring at the top, the outfit list on the left, the preview on your character in the middle, the outfit's pieces with their sources and a map on the right" width="900">
</p>

<sub>An illustration of the window; screenshots from the game will replace it.</sub>

1. **Browse modes**: Sets, Themes, Events, Places, Pieces, Enchants and Mine (your favorites and saved looks).
2. **Collection**: how many of the pieces Mogtrail knows you have collected.
3. **Search and filters**: search by outfit, piece, class, boss or zone. The chips narrow the list: **My class**, **Missing pieces**, **Available now** and **Armor**.
4. **What the filters hide**: "· 3 hidden" means three outfits match the search but not the filters. Click it to turn the filters off.
5. **The outfits**, in groups you can fold: collected pieces (6/8) and a star to keep it as a favorite. The chosen one is marked in saffron.
6. **The preview** on your own character. Drag or use the arrows to turn it, scroll to zoom.
7. **Preview controls**: reset the view, preview over your gear or undressed, and **Mix & match** to keep what is on while you pick other outfits or pieces.
8. **The outfit's pieces**: whether you have each one (an icon and a word, not only a colour) and where it comes from. Tick or untick a piece to try it on or take it off. **Map** sets a waypoint.
9. **Where it comes from**: the zone map with a pin on the hovered piece's source, or on the dungeon's entrance. Click it for a waypoint.
10. **Save look**: keeps what the preview wears as your own outfit, under **Mine**.

## Features

- **Over 400 outfits built in**: dungeon and raid sets, PvP, crafted and world-drop families, holiday clothes and suggested looks (pirate, beach, wizard, knight...).
- **Seven ways to browse**: by set; by **theme** (beach, winter, knight, fire...); by **event** (holidays, the next one first, with their own clothes and outfits that go with them); by **place** (every dungeon and raid, and what drops there); **piece by piece** for one slot, to build your own look; by **weapon enchant** glow; or **Mine**, your favorites and saved looks.
- **Live preview on your character**: the whole outfit, or tick and untick single pieces. Preview over your current gear or undressed.
- **See a set before you click it**: hover an outfit to list every piece with its slot and whether you have it.
- **Filters that say what they hide**: the count reads "24 outfits · 12 hidden" while a filter is on, and theme or place tiles say "N hidden by filters". **Armor** never shows another armor type, and **My class** hides anything your class cannot transmog (cloaks, shirts, tabards and weapons suit everyone).
- **Mix & match**: keep the current look while you pick other outfits or pieces, then **Save look** as your own outfit.
- **Where to get it**: every piece shows its source (boss, trash, vendor and price, or quest) with zone and coordinates, and a small map shows where. **Map** sets a waypoint (TomTom arrow if you have it, otherwise the built-in map pin).
- **Learns from play**: when you loot a creature or chest, open a vendor, or read a quest that offers transmog gear, Mogtrail records who and where. It also learns item sets it does not know and dungeon entrances as you walk in. This is real WoW Forever data, and it replaces the shipped Classic tables.
- **Weapon enchants**: see each enchant's glow on your own weapons, one-handed or two-handed, before you buy it.
- **Collection tracking**: Collected, In your bags or Not collected, using Forever's account-wide transmog collection.
- **Tooltips everywhere**: any item tooltip (bags, loot, chat links, AH) gets a "Mogtrail" block with sources and the outfits it belongs to.
- A window you can move, resize (corner grip) and scale (**Options**); it remembers all three. **Options › Reset window** puts it back.
- Favorites, an Esc-to-close window, a draggable minimap button, a key binding, and the AddOn compartment menu. No libraries needed.

## Install

Once Mogtrail is published, an addon manager (the CurseForge or Wago app) can install and update it: pick WoW Forever and search for **Mogtrail**. By hand:

1. Find your WoW Forever folder. In the Battle.net app, select **WoW Forever**, click the ⚙ next to *Play*, then choose **Show in Finder** (macOS) or **Show in Explorer** (Windows). Inside it is a flavour folder (e.g. `_forever_`), and inside that is `Interface/AddOns`.
2. Unzip a [release](https://github.com/tyndorael/mogtrail/releases) there, so the files are in a folder named **`Mogtrail`**. For development, link this repository instead, so edits apply on `/reload`:

   ```bash
   ln -s "$HOME/Documents/development/mogtrail" "/Applications/World of Warcraft/_forever_/Interface/AddOns/Mogtrail"
   ```

   Adjust the right-hand path to the folder from step 1.
3. Launch the game. On the character screen, open **AddOns** and check that **Mogtrail** is enabled.

### "Out of date" warning?

`Mogtrail.toc` lists interface `16001`, the number other WoW Forever addons use. If the game still says the addon is out of date, a client patch has probably changed it. In game, run:

```
/dump (select(4, GetBuildInfo()))
```

Put the printed number in the first line of `Mogtrail.toc` (`## Interface: <number>`), or tick **Load out of date AddOns** in the AddOns list.

## How to use

| You want to… | Do this |
|---|---|
| Open Mogtrail | Click the minimap button, type `/mogtrail` (or `/mtrail`), or bind a key in *Options › Key Bindings › AddOns* |
| Browse | Pick a mode in the tabs at the top: **Sets** (grouped by dungeon, raid...; click a group title to fold it), **Themes** (beach, winter, knight...), **Events** (holidays, the next one first, with their clothes and outfits that go with them), **Places** (every dungeon and raid; open one to see what drops there), **Pieces** (pick a slot to see every known piece for it; your own gear comes off and a click shows that piece alone, or adds it to the others with **Mix & match**), **Enchants** (weapon enchants that glow; click one to see it on your weapon, or on any weapon in your collection) or **Mine** (favorites and saved looks) |
| Find an outfit | Type in the search box. Turn the **My class** chip off to see every class; turn **Available now** on to hide raids that are not open; click **Armor** to pick cloth, leather, mail or plate |
| See it on you | Click an outfit; it is tried on automatically. Click **Try on all** to reset it |
| Try one piece | Click the piece's row or its checkbox |
| Know where a piece drops | Read the row's second line, or hover the row for every known source |
| See where | The small map under the pieces shows where the hovered piece (or the outfit's first known one) comes from, with a pin; for dungeon drops it is the entrance, once you have walked in (a few are known from the start) |
| Go there | Click the small map, or **Map** on a row (visible once Mogtrail knows coordinates), to set a waypoint |
| Combine outfits | Tick **Mix & match**, click several outfits or pieces, then **Save look** |
| Link / dress-up a piece | Shift-click a row to link it in chat; Ctrl-click it to open the Blizzard dressing room |
| See why something is missing from the list | Read the count at the top right ("· 12 hidden"); hover it for the filters that are on, click it to turn them off |
| Resize or scale the window | Drag the grip in the bottom-right corner; **Options** (top right) **› Window scale** −/+; **Options › Reset window** to start over |
| Mark a favorite | Click the ★ on an outfit row (favorites are listed first, and under **Mine**) |
| Find sets nobody has published | Just play: when you hover, loot, carry, wear or see at a vendor a piece of a set Mogtrail does not know, it adds the set under **Sets › Discovered** with the pieces seen so far. Or click **Options › Find every item set in the game** (or type `/mogtrail scan`) once to look through every item in the game and add all the sets at once |
| Close | Esc |

### Source labels

- **seen** (teal): Mogtrail recorded this while you played. It is trustworthy for WoW Forever.
- **classic data** (grey-mauve): from the original 2004–2006 loot tables. Forever reworked several dungeons, so this may be wrong. Loot the item once and it becomes *seen*.
- *Source unknown*: nobody has recorded it yet. Go get it and Mogtrail will remember where.

Bosses inside dungeons have no world coordinates. Once you have walked into that dungeon, Mogtrail knows where its entrance is and the **Map** button points there instead.

### Slash commands

```
/mogtrail           open or close the window
/mogtrail minimap   show or hide the minimap button
/mogtrail learn     turn source and set learning on or off
/mogtrail tooltip   turn tooltip source lines on or off
/mogtrail forget    forget learned sources, sets and entrances, and saved reports (asks first)
/mogtrail probe     check what this game client supports
/mogtrail validate  check the outfit catalogue against the game's items
/mogtrail scan      learn every item set in the game at once (scan stop ends it)
```

## Adding outfits

Outfits live in `Data/Sets/` (one file per kind: dungeons, raids, PvP, crafted, world drops, holidays, suggested looks). The schema is documented in `Data/Catalogue.lua`; places are keys in `Data/Instances.lua`, themes in `Data/Themes.lua` and events in `Data/Events.lua`:

```lua
Catalogue.Add {
  {
    id = "d1-valor",                   -- stable, unique
    name = "Battlegear of Valor",
    class = "WARRIOR",                 -- nil = any class
    category = "dungeon",              -- dungeon, raid, pvp, crafted, world, holiday, look
    armor = "PLATE",
    itemSet = 189,                     -- wowhead.com/forever/item-set=189
    themes = { "knight" },
    tags = { "Dungeon Set 1", "Tier 0" },
    items = {
      { id = 16731, slot = "HEAD", source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16736, slot = "WAIST", source = trash("STRAT", "LBRS") },
    },
  },
}
```

Item IDs are the numbers in a Wowhead item URL, or you can get one in game with `/dump C_Item.GetItemInfoInstant("[shift-click item]")`. Run `/mogtrail validate` in game after adding outfits: it reports IDs that don't exist, wrong slots and pieces outside the item set.

## Development

```bash
brew install luacheck               # once
sh tests/setup-lua51.sh             # once: builds Lua 5.1, the Lua WoW runs, into tests/.lua51/
luacheck .                          # lint (WoW globals are declared in .luacheckrc)
tests/.lua51/bin/lua tests/run.lua  # smoke tests against a fake WoW API
```

GitHub Actions runs the same lint and tests on every push and pull request (`.github/workflows/ci.yml`).

For the in-game test checklist and setting up on Windows (junction into AddOns, running the tests in WSL), see [docs/TESTING.md](docs/TESTING.md).

`tests/mock_wow.lua` is a small fake client. It loads the real files in `.toc` order, fires `ADDON_LOADED` and `PLAYER_LOGIN`, and then drives the services and the UI: search, filters, looting, vendors, waypoints, tooltips, saving and deleting outfits, and slash commands. It catches load-order mistakes, nil access and logic bugs. The tests refuse to run on Lua newer than 5.1, because newer versions behave differently from the game (no `unpack` or `math.atan2`, stricter number formatting). It does **not** replace testing in the real client.

To publish a version, see [Releasing](#releasing). `.pkgmeta` leaves the tests and tooling out of the zip.

### Project layout

```
Mogtrail.toc         load order + metadata
Bindings.xml         key binding
Core/
  Init.lua           namespace, modules, event + message bus, SavedVariables (with migrations)
  Compat.lua         one place for client API differences (C_Item vs globals, etc.)
  Util.lua           pure helpers
  Commands.lua       slash commands
Locales/enUS.lua     every user-facing string (copy to translate)
Data/                slots, instances, themes, events, enchants, catalogue schema, Sets/ (outfits; data only)
Services/            game logic, no UI: Items, Collection, ItemSets, Weapons, Outfits, GameEvents, Sources, Entrances,
                     Waypoints, Diagnostics (/mogtrail probe and validate)
UI/                  Widgets (design tokens), ScrollList, Preview, OutfitRows, BrowseModes, OutfitList,
                     ItemList, SourceMap, Options, MainFrame, MinimapButton, Tooltip
Media/               Fonts/ (Outfit, Nunito; SIL Open Font License), Textures/ (shapes, status icons, arrows)
tests/               fake WoW API, smoke tests, Lua 5.1 build script
docs/TESTING.md      in-game test checklist, Windows setup
docs/STORE.md        texts and steps for the CurseForge and Wago pages
docs/PLAN.md         roadmap
docs/images/         the window illustration in this README
CLAUDE.md            project notes for Claude (architecture, rules, status)
```

### Design choices

- **One global** (`Mogtrail`) plus the saved variable, slash, binding and frame names WoW requires (the main window and minimap button need frame names). Everything else lives in the private addon namespace.
- **Services fire messages, the UI listens** (`OUTFIT_SELECTED`, `PREVIEW_CHANGED`, `SOURCES_CHANGED`, …), so logic never touches frames.
- **Lazy UI**: the window is built the first time it opens.
- **Defensive APIs**: unknown events are skipped (`C_EventUtils.IsEventValid`), and missing features such as collection tracking or map pins degrade with an explanation instead of an error.
- **No library dependencies**: the minimap button and the virtualized list are a few dozen lines each.

UX decisions:

- Status uses **icon + text + colour**, never colour alone.
- Sources sit on the row itself, so you never have to hover to learn where something drops.
- Each "nothing here" state says what to do next and gives a button for it.
- Filters are visible chips, not hidden menus; a chip that is on shows a tick and a saffron edge, not only a colour.
- Window behaviour is predictable: Esc closes, the first Esc in the search box clears it, and actions that can't be undone (delete, forget) ask first.
- Modifier clicks follow WoW conventions: Shift links, Ctrl opens the dressing room.

## Known limitations

- Forever hides who creatures are inside dungeons, so boss loot is only named when the outfit catalogue knows that boss drops it there.
- Dungeon Set 1 and 2 sources are Classic-era data, and Hyjal Tier 1 bosses are unknown until the raid opens. If a row's name doesn't match the outfit, fix the ID in `Data/Sets/Dungeons.lua`; `/mogtrail validate` lists wrong IDs.
- Raids Forever has not announced (Zul'Gurub, Ahn'Qiraj, Naxxramas) are in the catalogue and marked **Not announced**; turn on **Available now** to hide them.
- Data for Forever's new zones and dungeons is incomplete. Mogtrail fills it in as you loot, vendor and quest.

## Bug reports

Open an issue on [GitHub](https://github.com/tyndorael/mogtrail/issues) with what you did, what happened and your client language. If you can, run `/mogtrail probe`, then `/reload`, and attach `_forever_\WTF\Account\<your account>\SavedVariables\Mogtrail.lua`: it holds what your client supports and what Mogtrail learned, and no other player's data. Sources, prices and entrances you have learned help fill in the catalogue for everyone.

## Releasing

1. Set `## Version` in `Mogtrail.toc` and describe the changes in `CHANGELOG.md`.
2. Push a tag with that version: `git tag -a v0.1.0 -m v0.1.0`, then `git push origin v0.1.0`.

GitHub Actions runs the checks, packages the addon and creates the GitHub release. To publish on CurseForge and Wago too, add `## X-Curse-Project-ID` and `## X-Wago-ID` to `Mogtrail.toc`, and the secrets `CF_API_TOKEN` and `WAGO_API_TOKEN` to the repository.

The packager reads interface `16001` as WoW Forever and uploads the zip (`Mogtrail-v<version>-forever.zip`) for game version 1.60.1 on CurseForge and Wago. WoWInterface has no WoW Forever category, so the packager skips it. [docs/STORE.md](docs/STORE.md) has the text for the project pages and the steps to create them.

## License

MIT. See [LICENSE](LICENSE).

The fonts in `Media/Fonts` are Outfit and Nunito, under the SIL Open Font License 1.1 (`Outfit-OFL.txt`, `Nunito-OFL.txt` next to them).
