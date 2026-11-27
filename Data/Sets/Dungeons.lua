--[[
  Mogtrail - dungeon sets. Schema: Data/Catalogue.lua.

  Dungeon Set 1 (Tier 0): item IDs and slots confirmed in the Forever
  client with /mogtrail validate (2026-11-27). Sources come from the
  original Classic loot tables (warcraft.wiki.gg); Forever reworked some
  dungeons, so the UI labels them "classic data" until you loot a piece.
  Item set IDs are Wowhead's (wowhead.com/forever/item-set=<id>).
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local boss, trash = Catalogue.Source.boss, Catalogue.Source.trash

local DUNGEON_SET_1 = { "Dungeon Set 1", "Tier 0", "D1" }

Catalogue.Add {
  {
    id = "d1-valor",
    name = "Battlegear of Valor",
    class = "WARRIOR",
    category = "dungeon",
    armor = "PLATE",
    itemSet = 189,
    themes = { "knight" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16731, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16733, slot = "SHOULDER", source = boss("Warchief Rend Blackhand", "UBRS") },
      { id = 16730, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16735, slot = "WRIST",    source = trash("LBRS") },
      { id = 16737, slot = "HANDS",    source = boss("Ramstein the Gorger", "STRAT") },
      { id = 16736, slot = "WAIST",    source = trash("STRAT", "LBRS") },
      { id = 16732, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16734, slot = "FEET",     source = boss("Kirtonos the Herald", "SCHOLO") },
    },
  },
  {
    id = "d1-lightforge",
    name = "Lightforge Armor",
    class = "PALADIN",
    category = "dungeon",
    armor = "PLATE",
    itemSet = 188,
    themes = { "knight", "holy" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16727, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16729, slot = "SHOULDER", source = boss("The Beast", "UBRS") },
      { id = 16726, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16722, slot = "WRIST",    source = trash("SCHOLO") },
      { id = 16724, slot = "HANDS",    source = boss("Timmy the Cruel", "STRAT") },
      { id = 16723, slot = "WAIST",    source = trash("STRAT") },
      { id = 16728, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16725, slot = "FEET",     source = boss("Balnazzar", "STRAT") },
    },
  },
  {
    id = "d1-elements",
    name = "The Elements",
    class = "SHAMAN",
    category = "dungeon",
    armor = "MAIL",
    itemSet = 187,
    themes = { "storm", "tribal" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16667, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16669, slot = "SHOULDER", source = boss("Gyth", "UBRS") },
      { id = 16666, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16671, slot = "WRIST",    source = trash("STRAT") },
      { id = 16672, slot = "HANDS",    source = boss("Pyroguard Emberseer", "UBRS") },
      { id = 16673, slot = "WAIST",    source = trash("LBRS", "UBRS") },
      { id = 16668, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16670, slot = "FEET",     source = boss("Highlord Omokk", "LBRS") },
    },
  },
  {
    id = "d1-beaststalker",
    name = "Beaststalker Armor",
    class = "HUNTER",
    category = "dungeon",
    armor = "MAIL",
    itemSet = 186,
    themes = { "ranger" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16677, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16679, slot = "SHOULDER", source = boss("Overlord Wyrmthalak", "LBRS") },
      { id = 16674, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16681, slot = "WRIST",    source = trash("LBRS", "UBRS", "STRAT") },
      { id = 16676, slot = "HANDS",    source = boss("War Master Voone", "LBRS") },
      { id = 16680, slot = "WAIST",    source = trash("LBRS", "UBRS") },
      { id = 16678, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16675, slot = "FEET",     source = boss("Nerub'enkan", "STRAT") },
    },
  },
  {
    id = "d1-shadowcraft",
    name = "Shadowcraft Armor",
    class = "ROGUE",
    category = "dungeon",
    armor = "LEATHER",
    itemSet = 184,
    themes = { "assassin" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16707, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16708, slot = "SHOULDER", source = boss("Cannon Master Willey", "STRAT") },
      { id = 16721, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16710, slot = "WRIST",    source = trash("SCHOLO") },
      { id = 16712, slot = "HANDS",    source = boss("Shadow Hunter Vosh'gajin", "LBRS") },
      { id = 16713, slot = "WAIST",    source = trash("LBRS", "UBRS") },
      { id = 16709, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16711, slot = "FEET",     source = boss("Rattlegore", "SCHOLO") },
    },
  },
  {
    id = "d1-wildheart",
    name = "Wildheart Raiment",
    class = "DRUID",
    category = "dungeon",
    armor = "LEATHER",
    itemSet = 185,
    themes = { "nature" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16720, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16718, slot = "SHOULDER", source = boss("Gizrul the Slavener", "LBRS") },
      { id = 16706, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16714, slot = "WRIST",    source = trash("STRAT", "SCHOLO") },
      { id = 16717, slot = "HANDS",    source = boss("The Unforgiven", "STRAT") },
      { id = 16716, slot = "WAIST",    source = boss("The Ravenian", "SCHOLO") },
      { id = 16719, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16715, slot = "FEET",     source = boss("Mother Smolderweb", "LBRS") },
    },
  },
  {
    id = "d1-magister",
    name = "Magister's Regalia",
    class = "MAGE",
    category = "dungeon",
    armor = "CLOTH",
    itemSet = 181,
    themes = { "arcane", "scholar" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16686, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16689, slot = "SHOULDER", source = boss("Ras Frostwhisper", "SCHOLO") },
      { id = 16688, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16683, slot = "WRIST",    source = trash("LBRS", "UBRS") },
      { id = 16684, slot = "HANDS",    source = boss("Doctor Theolen Krastinov", "SCHOLO") },
      { id = 16685, slot = "WAIST",    source = trash("SCHOLO", "STRAT", "LBRS", "UBRS") },
      { id = 16687, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16682, slot = "FEET",     source = boss("Hearthsinger Forresten", "STRAT") },
    },
  },
  {
    id = "d1-devout",
    name = "Vestments of the Devout",
    class = "PRIEST",
    category = "dungeon",
    armor = "CLOTH",
    itemSet = 182,
    themes = { "holy" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16693, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16695, slot = "SHOULDER", source = boss("Solakar Flamewreath", "UBRS") },
      { id = 16690, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16697, slot = "WRIST",    source = trash("STRAT") },
      { id = 16692, slot = "HANDS",    source = boss("Archivist Galford", "STRAT") },
      { id = 16696, slot = "WAIST",    source = trash("LBRS", "UBRS") },
      { id = 16694, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16691, slot = "FEET",     source = boss("Maleki the Pallid", "STRAT") },
    },
  },
  {
    id = "d1-dreadmist",
    name = "Dreadmist Raiment",
    class = "WARLOCK",
    category = "dungeon",
    armor = "CLOTH",
    itemSet = 183,
    themes = { "fel" },
    tags = DUNGEON_SET_1,
    items = {
      { id = 16698, slot = "HEAD",     source = boss("Darkmaster Gandling", "SCHOLO") },
      { id = 16701, slot = "SHOULDER", source = boss("Jandice Barov", "SCHOLO") },
      { id = 16700, slot = "CHEST",    source = boss("General Drakkisath", "UBRS") },
      { id = 16703, slot = "WRIST",    source = trash("LBRS", "UBRS") },
      { id = 16705, slot = "HANDS",    source = trash("SCHOLO") },
      { id = 16702, slot = "WAIST",    source = trash("SCHOLO", "STRAT") },
      { id = 16699, slot = "LEGS",     source = boss("Baron Rivendare", "STRAT") },
      { id = 16704, slot = "FEET",     source = boss("Baroness Anastari", "STRAT") },
    },
  },
}

--[[
  Dungeon Set 2 (Tier 0.5): upgrades of Dungeon Set 1 through a quest
  chain, not drops. Item IDs and item set IDs from Wowhead
  (wowhead.com/forever/item-set=511..519); slots from the item names;
  quests from warcraft.wiki.gg (Dungeon_Set_2). Each step gives several
  pieces:
    wrist                  An Earnest Proposition (Deliana, Ironforge /
                           Mokvar, Orgrimmar)
    waist, hands           Just Compensation
    legs, shoulder, feet   Anthion's Parting Words (Anthion Harmon, ghost at
                           the Stratholme entrance)
    head, chest            Saving the Best for Last
  Not yet checked whether Forever kept this chain.
]]
local quest = Catalogue.Source.quest

local DUNGEON_SET_2 = { "Dungeon Set 2", "Tier 0.5", "D2" }

local D2_QUESTS = {
  WRIST = "An Earnest Proposition",
  WAIST = "Just Compensation", HANDS = "Just Compensation",
  HEAD = "Saving the Best for Last", CHEST = "Saving the Best for Last",
  LEGS = "Anthion's Parting Words", SHOULDER = "Anthion's Parting Words", FEET = "Anthion's Parting Words",
}

--- One Dungeon Set 2 outfit; `pieces` lists item IDs in this slot order.
local D2_SLOTS = { "HEAD", "SHOULDER", "CHEST", "WRIST", "HANDS", "WAIST", "LEGS", "FEET" }
local function d2(outfit, pieces)
  outfit.category = "dungeon"
  outfit.tags = DUNGEON_SET_2
  outfit.items = {}
  for index, slot in ipairs(D2_SLOTS) do
    outfit.items[index] = { id = pieces[index], slot = slot, source = quest(D2_QUESTS[slot]) }
  end
  return outfit
end

-- Pieces:                                  head   shoulder chest  wrist  hands  waist  legs   feet
Catalogue.Add {
  d2({ id = "d2-heroism", name = "Battlegear of Heroism", class = "WARRIOR", armor = "PLATE",
       itemSet = 511, themes = { "knight" } },
     { 21999, 22001, 21997, 21996, 21998, 21994, 22000, 21995 }),
  d2({ id = "d2-soulforge", name = "Soulforge Armor", class = "PALADIN", armor = "PLATE",
       itemSet = 516, themes = { "knight", "holy" } },
     { 22091, 22093, 22089, 22088, 22090, 22086, 22092, 22087 }),
  d2({ id = "d2-five-thunders", name = "The Five Thunders", class = "SHAMAN", armor = "MAIL",
       itemSet = 519, themes = { "storm" } },
     { 22097, 22101, 22102, 22095, 22099, 22098, 22100, 22096 }),
  d2({ id = "d2-beastmaster", name = "Beastmaster Armor", class = "HUNTER", armor = "MAIL",
       itemSet = 515, themes = { "ranger", "tribal" } },
     { 22013, 22016, 22060, 22011, 22015, 22010, 22017, 22061 }),
  d2({ id = "d2-darkmantle", name = "Darkmantle Armor", class = "ROGUE", armor = "LEATHER",
       itemSet = 512, themes = { "assassin" } },
     { 22005, 22008, 22009, 22004, 22006, 22002, 22007, 22003 }),
  d2({ id = "d2-feralheart", name = "Feralheart Raiment", class = "DRUID", armor = "LEATHER",
       itemSet = 513, themes = { "nature", "tribal" } },
     { 22109, 22112, 22113, 22108, 22110, 22106, 22111, 22107 }),
  d2({ id = "d2-sorcerer", name = "Sorcerer's Regalia", class = "MAGE", armor = "CLOTH",
       itemSet = 517, themes = { "arcane", "noble" } },
     { 22065, 22068, 22069, 22063, 22066, 22062, 22067, 22064 }),
  d2({ id = "d2-virtuous", name = "Vestments of the Virtuous", class = "PRIEST", armor = "CLOTH",
       itemSet = 514, themes = { "holy", "noble" } },
     { 22080, 22082, 22083, 22079, 22081, 22078, 22085, 22084 }),
  d2({ id = "d2-deathmist", name = "Deathmist Raiment", class = "WARLOCK", armor = "CLOTH",
       itemSet = 518, themes = { "fel", "undead" } },
     { 22074, 22073, 22075, 22071, 22077, 22070, 22072, 22076 }),
}
