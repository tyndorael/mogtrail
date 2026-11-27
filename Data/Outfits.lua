--[[
  Mogtrail - built-in outfit catalogue.

  Schema
  ------
  {
    id    = "unique-string",          -- stable: favorites are saved by id
    name  = "Display name",
    class = "WARRIOR",                -- class token, or nil for "any class"
    tags  = { "Dungeon Set 1" },      -- searchable labels
    items = {
      { id = 16731, slot = "HEAD", source = boss("Boss", "Instance") },
      ...
    },
  }

  Source helpers (all fields are optional except `kind`):
    boss(npc, zone)       creature/boss drop
    trash(zone)           bind-on-equip drop from regular mobs
    vendor(npc, zone)     bought from a vendor
    quest(name, zone)     quest reward
    world()               world drop

  Data notes
  ----------
  The Dungeon Set 1 (Tier 0) sources below come from the original Classic
  loot tables (warcraft.wiki.gg). WoW Forever reworked several dungeons,
  so the UI labels these "classic data" until you loot the piece yourself;
  sources recorded in game always win over this table.
]]
local _, ns = ...

local function boss(npc, zone) return { kind = "boss", npc = npc, zone = zone } end
local function trash(zone) return { kind = "trash", zone = zone } end
-- luacheck: push ignore 211 (available for new entries)
local function vendor(npc, zone) return { kind = "vendor", npc = npc, zone = zone } end
local function quest(name, zone) return { kind = "quest", quest = name, zone = zone } end
local function world() return { kind = "world" } end
-- luacheck: pop

local SCHOLO = "Scholomance"
local STRAT = "Stratholme"
local UBRS = "Upper Blackrock Spire"
local LBRS = "Lower Blackrock Spire"
local BRS = "Blackrock Spire"

local DUNGEON_SET_1 = { "Dungeon Set 1", "Tier 0", "D1" }

ns.Data.Outfits = {
  {
    id = "d1-valor",
    name = "Battlegear of Valor",
    class = "WARRIOR",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16731, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16733, slot = "SHOULDER", source = boss("Warchief Rend Blackhand", UBRS) },
      { id = 16730, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16735, slot = "WRIST",    source = trash(LBRS) },
      { id = 16737, slot = "HANDS",    source = boss("Ramstein the Gorger", STRAT) },
      { id = 16736, slot = "WAIST",    source = trash(STRAT .. ", " .. LBRS) },
      { id = 16732, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16734, slot = "FEET",     source = boss("Kirtonos the Herald", SCHOLO) },
    },
  },
  {
    id = "d1-lightforge",
    name = "Lightforge Armor",
    class = "PALADIN",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16727, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16729, slot = "SHOULDER", source = boss("The Beast", UBRS) },
      { id = 16726, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16722, slot = "WRIST",    source = trash(SCHOLO) },
      { id = 16724, slot = "HANDS",    source = boss("Timmy the Cruel", STRAT) },
      { id = 16723, slot = "WAIST",    source = trash(STRAT) },
      { id = 16728, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16725, slot = "FEET",     source = boss("Balnazzar", STRAT) },
    },
  },
  {
    id = "d1-elements",
    name = "The Elements",
    class = "SHAMAN",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16667, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16669, slot = "SHOULDER", source = boss("Gyth", UBRS) },
      { id = 16666, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16671, slot = "WRIST",    source = trash(STRAT) },
      { id = 16672, slot = "HANDS",    source = boss("Pyroguard Emberseer", UBRS) },
      { id = 16673, slot = "WAIST",    source = trash(BRS) },
      { id = 16668, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16670, slot = "FEET",     source = boss("Highlord Omokk", LBRS) },
    },
  },
  {
    id = "d1-beaststalker",
    name = "Beaststalker Armor",
    class = "HUNTER",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16677, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16679, slot = "SHOULDER", source = boss("Overlord Wyrmthalak", LBRS) },
      { id = 16674, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16681, slot = "WRIST",    source = trash(BRS .. ", " .. STRAT) },
      { id = 16676, slot = "HANDS",    source = boss("War Master Voone", LBRS) },
      { id = 16680, slot = "WAIST",    source = trash(BRS) },
      { id = 16678, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16675, slot = "FEET",     source = boss("Nerub'enkan", STRAT) },
    },
  },
  {
    id = "d1-shadowcraft",
    name = "Shadowcraft Armor",
    class = "ROGUE",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16707, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16708, slot = "SHOULDER", source = boss("Cannon Master Willey", STRAT) },
      { id = 16721, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16710, slot = "WRIST",    source = trash(SCHOLO) },
      { id = 16712, slot = "HANDS",    source = boss("Shadow Hunter Vosh'gajin", LBRS) },
      { id = 16713, slot = "WAIST",    source = trash(BRS) },
      { id = 16709, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16711, slot = "FEET",     source = boss("Rattlegore", SCHOLO) },
    },
  },
  {
    id = "d1-wildheart",
    name = "Wildheart Raiment",
    class = "DRUID",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16720, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16718, slot = "SHOULDER", source = boss("Gizrul the Slavener", LBRS) },
      { id = 16706, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16714, slot = "WRIST",    source = trash(STRAT .. ", " .. SCHOLO) },
      { id = 16717, slot = "HANDS",    source = boss("The Unforgiven", STRAT) },
      { id = 16716, slot = "WAIST",    source = boss("The Ravenian", SCHOLO) },
      { id = 16719, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16715, slot = "FEET",     source = boss("Mother Smolderweb", LBRS) },
    },
  },
  {
    id = "d1-magister",
    name = "Magister's Regalia",
    class = "MAGE",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16686, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16689, slot = "SHOULDER", source = boss("Ras Frostwhisper", SCHOLO) },
      { id = 16688, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16683, slot = "WRIST",    source = trash(BRS) },
      { id = 16684, slot = "HANDS",    source = boss("Doctor Theolen Krastinov", SCHOLO) },
      { id = 16685, slot = "WAIST",    source = trash(SCHOLO .. ", " .. STRAT .. ", " .. BRS) },
      { id = 16687, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16682, slot = "FEET",     source = boss("Hearthsinger Forresten", STRAT) },
    },
  },
  {
    id = "d1-devout",
    name = "Vestments of the Devout",
    class = "PRIEST",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16693, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16695, slot = "SHOULDER", source = boss("Solakar Flamewreath", UBRS) },
      { id = 16690, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16697, slot = "WRIST",    source = trash(STRAT) },
      { id = 16692, slot = "HANDS",    source = boss("Archivist Galford", STRAT) },
      { id = 16696, slot = "WAIST",    source = trash(BRS) },
      { id = 16694, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16691, slot = "FEET",     source = boss("Maleki the Pallid", STRAT) },
    },
  },
  {
    id = "d1-dreadmist",
    name = "Dreadmist Raiment",
    class = "WARLOCK",
    tags = DUNGEON_SET_1,
    items = {
      { id = 16698, slot = "HEAD",     source = boss("Darkmaster Gandling", SCHOLO) },
      { id = 16701, slot = "SHOULDER", source = boss("Jandice Barov", SCHOLO) },
      { id = 16700, slot = "CHEST",    source = boss("General Drakkisath", UBRS) },
      { id = 16703, slot = "WRIST",    source = trash(BRS) },
      { id = 16705, slot = "HANDS",    source = trash(SCHOLO) },
      { id = 16702, slot = "WAIST",    source = trash(SCHOLO .. ", " .. STRAT) },
      { id = 16699, slot = "LEGS",     source = boss("Baron Rivendare", STRAT) },
      { id = 16704, slot = "FEET",     source = boss("Baroness Anastari", STRAT) },
    },
  },
}
