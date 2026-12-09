# Publishing on CurseForge and Wago

## Creating the projects (once)

1. **CurseForge** (`https://authors.curseforge.com`): Create project › World of Warcraft.
   - Name `Mogtrail`, author `Tyndorael`, licence MIT, category *Transmogrification*
     (also *Map & Minimap* if a second one is wanted).
   - Game version: **WoW Forever**. Paste the summary and the description below.
   - Links: Source `https://github.com/tyndorael/mogtrail`, Issues
     `https://github.com/tyndorael/mogtrail/issues` (the repository must be public).
   - Copy the **Project ID** (right column of the project page) into `Mogtrail.toc`
     as `## X-Curse-Project-ID: <id>`.
   - Account › API tokens: create one, save it in GitHub as the secret `CF_API_TOKEN`
     (repository › Settings › Secrets and variables › Actions).
2. **Wago** (`https://addons.wago.io`, sign in with Patreon/Discord/Battle.net):
   Developer dashboard › Create addon, same texts.
   - Copy the project ID into `Mogtrail.toc` as `## X-Wago-ID: <id>`.
   - Developer settings › API key: save it as the secret `WAGO_API_TOKEN`.
3. Screenshots: both sites want at least one. Good ones: the window in Sets with an
   outfit tried on, Pieces with the source map, Enchants with a glow, an item tooltip
   with the Mogtrail block.
4. Commit the `.toc`, then tag and push (`README.md` › Releasing). The first upload
   may wait for moderation (CurseForge usually within a day).

Both sites show the owner's username as the author, so use **Tyndorael** there
too. The zip contains no names: the changelog is `CHANGELOG.md`, not the
commit log.

## Summary (one line)

Browse transmog outfits, try them on your own character, and see which boss, vendor or quest gives each piece, and where.

## Description

**Mogtrail** is a transmog companion for **World of Warcraft: Forever**. Browse outfits, try them on your own character piece by piece, and find out exactly where each missing piece comes from.

### Features

- **Over 400 outfits built in**: dungeon and raid sets, PvP, crafted and world-drop families, holiday clothes and hand-picked looks (pirate, beach, wizard, knight...).
- **Seven ways to browse**: by set, by theme, by holiday (the next one first), by dungeon or raid, piece by piece for one slot, by weapon enchant glow, or your own favorites and saved looks.
- **Live preview on your character**: the whole outfit or single pieces, over your gear or undressed. Mix pieces from several outfits and save the result as your own look.
- **Where to get it**: every piece shows its source (boss, trash, vendor with price, or quest) and a small map. Click it for a waypoint (TomTom if you have it, otherwise the map pin).
- **Learns as you play**: loot, vendors and quests teach Mogtrail real WoW Forever sources, prices, item sets and dungeon entrances, replacing the old Classic loot tables.
- **Collection tracking** with Forever's account-wide transmog collection: collected, in your bags, or missing, shown with icons as well as colours.
- **Weapon enchants**: see each enchant's glow on your own weapons before you buy it.
- **Item tooltips** everywhere get a Mogtrail block with sources and the outfits the piece belongs to.
- Filters that tell you what they hide, a resizable and scalable window, a minimap button, a key binding and the AddOn compartment menu. No libraries needed.

### Commands

- `/mogtrail` (or `/mtrail`): open or close the window
- `/mogtrail minimap`: show or hide the minimap button
- `/mogtrail scan`: find every item set in the game at once
- `/mogtrail forget`: forget everything learned (asks first)

### Good to know

- Inside dungeons Forever hides who a creature is, so boss loot is named only when Mogtrail already knows that boss drops it.
- Raids Forever has not announced (Zul'Gurub, Ahn'Qiraj, Naxxramas) are listed as *Not announced*; turn on **Available now** to hide them.
- English only for now.

### Bug reports and ideas

Open an issue on [GitHub](https://github.com/tyndorael/mogtrail/issues). For a bug, say what you did and what happened, and attach your `Mogtrail.lua` from `WTF\Account\<your account>\SavedVariables` after running `/mogtrail probe` and `/reload`: it has no other player's data.

Fonts: Outfit and Nunito, SIL Open Font License 1.1.
