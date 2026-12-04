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
    themes = { "arcane", "scholar", "frost" },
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
    themes = { "fel", "cultist" },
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
       itemSet = 511, copies = { 1778 }, themes = { "knight" } },
     { 21999, 22001, 21997, 21996, 21998, 21994, 22000, 21995 }),
  d2({ id = "d2-soulforge", name = "Soulforge Armor", class = "PALADIN", armor = "PLATE",
       itemSet = 516, themes = { "knight", "holy" } },
     { 22091, 22093, 22089, 22088, 22090, 22086, 22092, 22087 }),
  d2({ id = "d2-five-thunders", name = "The Five Thunders", class = "SHAMAN", armor = "MAIL",
       itemSet = 519, themes = { "storm" } },
     { 22097, 22101, 22102, 22095, 22099, 22098, 22100, 22096 }),
  d2({ id = "d2-beastmaster", name = "Beastmaster Armor", class = "HUNTER", armor = "MAIL",
       itemSet = 515, copies = { 1669 }, themes = { "ranger", "tribal" } },
     { 22013, 22016, 22060, 22011, 22015, 22010, 22017, 22061 }),
  d2({ id = "d2-darkmantle", name = "Darkmantle Armor", class = "ROGUE", armor = "LEATHER",
       itemSet = 512, copies = { 1676 }, themes = { "assassin" } },
     { 22005, 22008, 22009, 22004, 22006, 22002, 22007, 22003 }),
  d2({ id = "d2-feralheart", name = "Feralheart Raiment", class = "DRUID", armor = "LEATHER",
       itemSet = 513, copies = { 1667 }, themes = { "nature", "tribal" } },
     { 22109, 22112, 22113, 22108, 22110, 22106, 22111, 22107 }),
  d2({ id = "d2-sorcerer", name = "Sorcerer's Regalia", class = "MAGE", armor = "CLOTH",
       itemSet = 517, copies = { 1671 }, themes = { "arcane", "noble" } },
     { 22065, 22068, 22069, 22063, 22066, 22062, 22067, 22064 }),
  d2({ id = "d2-virtuous", name = "Vestments of the Virtuous", class = "PRIEST", armor = "CLOTH",
       itemSet = 514, themes = { "holy", "noble" } },
     { 22080, 22082, 22083, 22079, 22081, 22078, 22085, 22084 }),
  d2({ id = "d2-deathmist", name = "Deathmist Raiment", class = "WARLOCK", armor = "CLOTH",
       itemSet = 518, copies = { 1681 }, themes = { "fel", "undead", "cultist" } },
     { 22074, 22073, 22075, 22071, 22077, 22070, 22072, 22076 }),
}

-- The client has a second version of every Dungeon Set 2, and nobody has said
-- how to get it. Six look the same but for a piece or two (`copies` above);
-- these three have a look of their own.
local function d2SecondLook(outfit, pieces)
  outfit = d2(outfit, pieces)
  outfit.status = "unannounced"
  for _, item in ipairs(outfit.items) do item.source = nil end
  return outfit
end

Catalogue.Add {
  d2SecondLook({ id = "d2-soulforge-2", name = "Soulforge Armor (second look)", class = "PALADIN", armor = "PLATE",
       itemSet = 1673, themes = { "knight", "holy" } },
     { 226976, 226969, 226973, 226970, 226975, 226971, 226972, 226974 }),
  d2SecondLook({ id = "d2-virtuous-2", name = "Vestments of the Virtuous (second look)", class = "PRIEST",
       armor = "CLOTH", itemSet = 1675, themes = { "holy", "noble" } },
     { 226947, 226955, 226945, 226949, 226950, 226948, 226946, 226952 }),
  d2SecondLook({ id = "d2-five-thunders-2", name = "The Five Thunders (second look)", class = "SHAMAN",
       armor = "MAIL", itemSet = 1679, themes = { "storm" } },
     { 227002, 227003, 227004, 227001, 227006, 227008, 227005, 227007 }),
}

Catalogue.Add {
  {
    id = "dalrends-arms", name = "Dal'Rend's Arms", category = "dungeon", instance = "UBRS", itemSet = 41,
    themes = {}, tags = { "Swords" },
    items = {
      { id = 12940, slot = "MAINHAND", source = boss("Warchief Rend Blackhand", "UBRS") },
      { id = 12939, slot = "OFFHAND", source = boss("Warchief Rend Blackhand", "UBRS") },
    },
  },
}

--[[
  Classic dungeon sets that any class of the armor type can wear. Item
  and item set IDs from Wowhead Classic set pages; bosses from
  warcraft.wiki.gg. The four Scholomance sets drop from any of the six
  bosses before Darkmaster Gandling, so their source names no boss. Some
  Ironweave bosses are summoned through the Dungeon Set 2 quest chain.
]]
local SCHOLO_BOSS = boss(nil, "SCHOLO")

Catalogue.Add {
  {
    id = "defias-leather",
    name = "Defias Leather",
    category = "dungeon",
    armor = "LEATHER",
    itemSet = 161,
    themes = { "assassin" },
    tags = { "The Deadmines" },
    items = {
      { id = 10399, slot = "CHEST", source = boss("Edwin VanCleef", "DM") },
      { id = 10401, slot = "HANDS", source = trash("DM") },
      { id = 10403, slot = "WAIST", source = boss("Captain Greenskin", "DM") },
      { id = 10400, slot = "LEGS",  source = trash("DM") },
      { id = 10402, slot = "FEET",  source = trash("DM") },
    },
  },
  {
    id = "embrace-viper",
    name = "Embrace of the Viper",
    category = "dungeon",
    armor = "LEATHER",
    itemSet = 162,
    themes = { "nature" },
    tags = { "Wailing Caverns" },
    items = {
      { id = 6473,  slot = "CHEST", source = boss("Lord Pythas", "WC") },
      { id = 10413, slot = "HANDS", source = trash("WC") },
      { id = 10412, slot = "WAIST", source = boss("Lady Anacondra", "WC") },
      { id = 10410, slot = "LEGS",  source = boss("Lord Cobrahn", "WC") },
      { id = 10411, slot = "FEET",  source = boss("Lord Serpentis", "WC") },
    },
  },
  {
    id = "scarlet-crusade",
    name = "Chain of the Scarlet Crusade",
    category = "dungeon",
    armor = "MAIL",
    itemSet = 163,
    themes = { "knight", "holy" },
    tags = { "Scarlet Monastery" },
    items = {
      { id = 10328, slot = "CHEST", source = trash("SM") },
      { id = 10333, slot = "WRIST", source = trash("SM") },
      { id = 10331, slot = "HANDS", source = trash("SM") },
      { id = 10329, slot = "WAIST", source = trash("SM") },
      { id = 10330, slot = "LEGS",  source = boss("Herod", "SM") },
      { id = 10332, slot = "FEET",  source = trash("SM") },
    },
  },
  {
    id = "the-gladiator",
    name = "The Gladiator",
    category = "dungeon",
    armor = "MAIL",
    itemSet = 1,
    themes = { "tribal" },
    tags = { "Blackrock Depths" },
    items = {
      { id = 11729, slot = "HEAD",  source = boss("Hedrum the Creeper", "BRD") },
      { id = 11726, slot = "CHEST", source = boss("Gorosh the Dervish", "BRD") },
      { id = 11730, slot = "HANDS", source = boss("Eviscerator", "BRD") },
      { id = 11728, slot = "LEGS",  source = boss("Ok'thor the Breaker", "BRD") },
      { id = 11731, slot = "FEET",  source = boss("Anub'shiah", "BRD") },
    },
  },
  {
    id = "ironweave",
    name = "Ironweave Battlesuit",
    category = "dungeon",
    armor = "CLOTH",
    itemSet = 520,
    themes = { "scholar" },
    tags = { "Ironweave" },
    items = {
      { id = 22302, slot = "HEAD",     source = boss("Lord Valthalak", "UBRS") },
      { id = 22305, slot = "SHOULDER", source = boss("Theldren", "BRD") },
      { id = 22301, slot = "CHEST",    source = boss("Jarien and Sothos", "STRAT") },
      { id = 22313, slot = "WRIST",    source = boss("Halycon", "LBRS") },
      { id = 22304, slot = "HANDS",    source = boss("Isalien", "DIREMAUL") },
      { id = 22306, slot = "WAIST",    source = boss("Mor Grayhoof", "UBRS") },
      { id = 22303, slot = "LEGS",     source = boss("Kormok", "SCHOLO") },
      { id = 22311, slot = "FEET",     source = boss("The Beast", "UBRS") },
    },
  },
  {
    id = "the-postmaster",
    name = "The Postmaster",
    category = "dungeon",
    armor = "CLOTH",
    itemSet = 81,
    themes = { "commoner", "scholar" },
    tags = { "Stratholme" },
    items = {
      { id = 13390, slot = "HEAD",  source = boss("Postmaster Malown", "STRAT") },
      { id = 13388, slot = "CHEST", source = boss("Postmaster Malown", "STRAT") },
      { id = 13389, slot = "LEGS",  source = boss("Postmaster Malown", "STRAT") },
      { id = 13391, slot = "FEET",  source = boss("Postmaster Malown", "STRAT") },
    },
  },
  {
    id = "cadaverous-garb",
    name = "Cadaverous Garb",
    category = "dungeon",
    armor = "LEATHER",
    itemSet = 121,
    themes = { "undead" },
    tags = { "Scholomance" },
    items = {
      { id = 14637, slot = "CHEST", source = SCHOLO_BOSS },
      { id = 14640, slot = "HANDS", source = SCHOLO_BOSS },
      { id = 14636, slot = "WAIST", source = SCHOLO_BOSS },
      { id = 14638, slot = "LEGS",  source = SCHOLO_BOSS },
      { id = 14641, slot = "FEET",  source = SCHOLO_BOSS },
    },
  },
  {
    id = "necropile-raiment",
    name = "Necropile Raiment",
    category = "dungeon",
    armor = "CLOTH",
    itemSet = 122,
    themes = { "undead" },
    tags = { "Scholomance" },
    items = {
      { id = 14633, slot = "SHOULDER", source = SCHOLO_BOSS },
      { id = 14626, slot = "CHEST",    source = SCHOLO_BOSS },
      { id = 14629, slot = "WRIST",    source = SCHOLO_BOSS },
      { id = 14632, slot = "LEGS",     source = SCHOLO_BOSS },
      { id = 14631, slot = "FEET",     source = SCHOLO_BOSS },
    },
  },
  {
    id = "bloodmail-regalia",
    name = "Bloodmail Regalia",
    category = "dungeon",
    armor = "MAIL",
    itemSet = 123,
    themes = { "undead" },
    tags = { "Scholomance" },
    items = {
      { id = 14611, slot = "CHEST", source = SCHOLO_BOSS },
      { id = 14615, slot = "HANDS", source = SCHOLO_BOSS },
      { id = 14614, slot = "WAIST", source = SCHOLO_BOSS },
      { id = 14612, slot = "LEGS",  source = SCHOLO_BOSS },
      { id = 14616, slot = "FEET",  source = SCHOLO_BOSS },
    },
  },
  {
    id = "deathbone-guardian",
    name = "Deathbone Guardian",
    category = "dungeon",
    armor = "PLATE",
    itemSet = 124,
    themes = { "undead", "knight" },
    tags = { "Scholomance" },
    items = {
      { id = 14624, slot = "CHEST", source = SCHOLO_BOSS },
      { id = 14622, slot = "HANDS", source = SCHOLO_BOSS },
      { id = 14620, slot = "WAIST", source = SCHOLO_BOSS },
      { id = 14623, slot = "LEGS",  source = SCHOLO_BOSS },
      { id = 14621, slot = "FEET",  source = SCHOLO_BOSS },
    },
  },
}
