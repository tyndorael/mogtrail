--[[
  Mogtrail - raid sets. Schema: Data/Catalogue.lua.

  Tier 1, Hyjal Summit (new in Forever, opens 2026-12-09). Item IDs and
  item set IDs from Wowhead (wowhead.com/forever/item-set=2098..2111); the
  same IDs and the slot of each piece from mmonster.co's Tier 1 guide.
  No site maps pieces to bosses yet, so sources say "Boss drop · Hyjal
  Summit" until someone loots them (learned sources then take over).

  The druid sets come from the client's own tables (ItemSet and Item, build
  71139). Shoulders, hands, legs and feet also have crafted copies
  (item IDs 2739xx/2765xx, Guardians of Hyjal vendor); only the raid
  pieces are listed, as those are the ones in the item set.

  Zul'Gurub, Ahn'Qiraj and Naxxramas: sets found in game with /mogtrail scan
  (2026-12-03), classes and slots from Wowhead's Forever item tooltips. Only
  pieces that can be worn for transmog are listed (no rings or trinkets). In
  Classic they were quest rewards for what drops in the raid.
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local boss, quest = Catalogue.Source.boss, Catalogue.Source.quest

local T1_SLOTS = { "HEAD", "SHOULDER", "CHEST", "HANDS", "LEGS", "FEET" }

--- One Hyjal Tier 1 outfit; `pieces` lists item IDs in T1_SLOTS order.
local function hyjal(outfit, pieces)
  outfit.category = "raid"
  outfit.instance = "HYJAL"
  outfit.tags = { outfit.spec and ("Tier 1 (" .. outfit.spec .. ")") or "Tier 1", "T1", "Hyjal" }
  outfit.spec = nil
  outfit.items = {}
  for index, slot in ipairs(T1_SLOTS) do
    outfit.items[index] = { id = pieces[index], slot = slot, source = boss(nil, "HYJAL") }
  end
  return outfit
end

-- Pieces:                                    head    shoulder chest   hands   legs    feet
Catalogue.Add {
  hyjal({ id = "t1-manaflare", name = "Manaflare Regalia", class = "MAGE", armor = "CLOTH",
          itemSet = 2098, themes = { "arcane" } },
        { 280455, 280454, 280450, 280451, 280453, 280452 }),
  hyjal({ id = "t1-demonheart", name = "Demonheart Raiment", class = "WARLOCK", armor = "CLOTH",
          itemSet = 2100, themes = { "fel", "cultist" } },
        { 280887, 280882, 280883, 280888, 280886, 280889 }),
  hyjal({ id = "t1-conviction-vestments", name = "Vestments of Conviction", class = "PRIEST", armor = "CLOTH",
          itemSet = 2104, spec = "Holy", themes = { "holy" } },
        { 280918, 280917, 280912, 280913, 280915, 280914 }),
  hyjal({ id = "t1-conviction-raiments", name = "Raiments of Conviction", class = "PRIEST", armor = "CLOTH",
          itemSet = 2105, spec = "Shadow", themes = { "undead" } },
        { 280924, 280923, 280919, 280920, 280922, 280921 }),
  hyjal({ id = "t1-grimstitch", name = "Grimstitch Armor", class = "ROGUE", armor = "LEATHER",
          itemSet = 2099, themes = { "assassin" } },
        { 280877, 280876, 280879, 280875, 280872, 280878 }),
  hyjal({ id = "t1-wildstalker", name = "Wildstalker Armor", class = "HUNTER", armor = "MAIL",
          itemSet = 2101, themes = { "ranger", "nature" } },
        { 280898, 280897, 280896, 280893, 280895, 280894 }),
  hyjal({ id = "t1-spiritcaller", name = "The Spiritcaller", class = "SHAMAN", armor = "MAIL",
          itemSet = 2109, spec = "Restoration", themes = { "nature", "tribal" } },
        { 280951, 280944, 280950, 280949, 280947, 280945 }),
  hyjal({ id = "t1-spiritcaller-rage", name = "The Spiritcaller's Rage", class = "SHAMAN", armor = "MAIL",
          itemSet = 2110, spec = "Enhancement", themes = { "storm", "tribal" } },
        { 280957, 280956, 280955, 280952, 280954, 280953 }),
  hyjal({ id = "t1-spiritcaller-storm", name = "The Spiritcaller's Storm", class = "SHAMAN", armor = "MAIL",
          itemSet = 2111, spec = "Elemental", themes = { "storm" } },
        { 280963, 280962, 280961, 280958, 280960, 280959 }),
  hyjal({ id = "t1-grovekeeper-raiment", name = "Grovekeeper Raiment", class = "DRUID", armor = "LEATHER",
          itemSet = 2112, themes = { "nature" } },
        { 280977, 280976, 280974, 280965, 280971, 280967 }),
  hyjal({ id = "t1-grovekeeper-rage", name = "Grovekeeper Rage", class = "DRUID", armor = "LEATHER",
          itemSet = 2113, themes = { "nature" } },
        { 280986, 280987, 280988, 280991, 280989, 280990 }),
  hyjal({ id = "t1-grovekeeper-eclipse", name = "Grovekeeper Eclipse", class = "DRUID", armor = "LEATHER",
          itemSet = 2114, themes = { "nature" } },
        { 280998, 280999, 281000, 281003, 281001, 281002 }),
  hyjal({ id = "t1-grovekeeper-ferocity", name = "Grovekeeper Ferocity", class = "DRUID", armor = "LEATHER",
          itemSet = 2115, themes = { "nature" } },
        { 280992, 280993, 280994, 280997, 280995, 280996 }),
  hyjal({ id = "t1-glory", name = "Battlegear of Glory", class = "WARRIOR", armor = "PLATE",
          itemSet = 2102, spec = "Arms, Fury", themes = { "knight" } },
        { 280904, 280903, 280902, 280899, 280901, 280900 }),
  hyjal({ id = "t1-glory-plate", name = "Battleplate of Glory", class = "WARRIOR", armor = "PLATE",
          itemSet = 2103, spec = "Protection", themes = { "knight" } },
        { 280910, 280909, 280908, 280905, 280907, 280906 }),
  hyjal({ id = "t1-justice-battlegear", name = "Justice Battlegear", class = "PALADIN", armor = "PLATE",
          itemSet = 2106, spec = "Retribution", themes = { "knight", "holy" } },
        { 280930, 280929, 280928, 280925, 280927, 280926 }),
  hyjal({ id = "t1-justice-armor", name = "Justice Armor", class = "PALADIN", armor = "PLATE",
          itemSet = 2107, spec = "Holy", themes = { "holy" } },
        { 280936, 280935, 280934, 280931, 280933, 280932 }),
  hyjal({ id = "t1-justice-battleplate", name = "Justice Battleplate", class = "PALADIN", armor = "PLATE",
          itemSet = 2108, spec = "Protection", themes = { "knight", "holy" } },
        { 280937, 280942, 280941, 280938, 280940, 280939 }),
}

-- Slots in display order, for the sets below
local ORDER = { "HEAD", "SHOULDER", "BACK", "CHEST", "WRIST", "HANDS", "WAIST", "LEGS", "FEET", "MAINHAND" }

--- One classic raid outfit; `pieces` maps slots to item IDs.
local function exchange(place, outfit, pieces)
  outfit.category = "raid"
  outfit.instance = place
  outfit.tags = { ns.Data.Instances[place].name }
  outfit.items = {}
  for _, slot in ipairs(ORDER) do
    if pieces[slot] then
      outfit.items[#outfit.items + 1] = { id = pieces[slot], slot = slot, source = quest(nil, place) }
    end
  end
  return outfit
end

Catalogue.Add {
  -- Zul'Gurub
  exchange("ZG", { id = "zg-474", name = "Vindicator's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 474, themes = { "tribal" } },
    { CHEST = 19822, WRIST = 19824, WAIST = 19823 }),
  exchange("ZG", { id = "zg-475", name = "Freethinker's Armor", class = "PALADIN", armor = "PLATE",
      itemSet = 475, themes = { "tribal" } },
    { CHEST = 19825, WRIST = 19827, WAIST = 19826 }),
  exchange("ZG", { id = "zg-476", name = "Augur's Regalia", class = "SHAMAN", armor = "MAIL",
      itemSet = 476, themes = { "tribal" } },
    { CHEST = 19828, WRIST = 19830, WAIST = 19829 }),
  exchange("ZG", { id = "zg-477", name = "Predator's Armor", class = "HUNTER", armor = "MAIL",
      itemSet = 477, themes = { "tribal" } },
    { SHOULDER = 19831, WRIST = 19833, WAIST = 19832 }),
  exchange("ZG", { id = "zg-478", name = "Madcap's Outfit", class = "ROGUE", armor = "LEATHER",
      itemSet = 478, themes = { "tribal" } },
    { SHOULDER = 19835, CHEST = 19834, WRIST = 19836 }),
  exchange("ZG", { id = "zg-479", name = "Haruspex's Garb", class = "DRUID", armor = "LEATHER",
      itemSet = 479, themes = { "tribal" } },
    { CHEST = 19838, WRIST = 19840, WAIST = 19839 }),
  exchange("ZG", { id = "zg-480", name = "Confessor's Raiment", class = "PRIEST", armor = "CLOTH",
      itemSet = 480, themes = { "tribal" } },
    { SHOULDER = 19841, WRIST = 19843, WAIST = 19842 }),
  exchange("ZG", { id = "zg-481", name = "Demoniac's Threads", class = "WARLOCK", armor = "CLOTH",
      itemSet = 481, themes = { "tribal" } },
    { SHOULDER = 19849, CHEST = 20033, WRIST = 19848 }),
  exchange("ZG", { id = "zg-482", name = "Illusionist's Attire", class = "MAGE", armor = "CLOTH",
      itemSet = 482, themes = { "tribal" } },
    { SHOULDER = 19845, CHEST = 20034, WRIST = 19846 }),

  -- Ruins of Ahn'Qiraj
  exchange("AQ20", { id = "aq20-494", name = "Symbols of Unending Life", class = "DRUID",
      itemSet = 494, themes = {} },
    { BACK = 21409, MAINHAND = 21407 }),
  exchange("AQ20", { id = "aq20-495", name = "Battlegear of Unyielding Strength", class = "WARRIOR",
      itemSet = 495, themes = {} },
    { BACK = 21394, MAINHAND = 21392 }),
  exchange("AQ20", { id = "aq20-498", name = "Emblems of Veiled Shadows", class = "ROGUE",
      itemSet = 498, themes = {} },
    { BACK = 21406, MAINHAND = 21404 }),
  exchange("AQ20", { id = "aq20-500", name = "Implements of Unspoken Names", class = "WARLOCK",
      itemSet = 500, themes = {} },
    { BACK = 21418, MAINHAND = 21416 }),
  exchange("AQ20", { id = "aq20-502", name = "Gift of the Gathering Storm", class = "SHAMAN",
      itemSet = 502, themes = {} },
    { BACK = 21400, MAINHAND = 21398 }),
  exchange("AQ20", { id = "aq20-504", name = "Trappings of Vaulted Secrets", class = "MAGE",
      itemSet = 504, themes = {} },
    { BACK = 21415, MAINHAND = 21413 }),
  exchange("AQ20", { id = "aq20-506", name = "Battlegear of Eternal Justice", class = "PALADIN",
      itemSet = 506, themes = {} },
    { BACK = 21397, MAINHAND = 21395 }),
  exchange("AQ20", { id = "aq20-508", name = "Finery of Infinite Wisdom", class = "PRIEST",
      itemSet = 508, themes = {} },
    { BACK = 21412, MAINHAND = 21410 }),
  exchange("AQ20", { id = "aq20-510", name = "Trappings of the Unseen Path", class = "HUNTER",
      itemSet = 510, themes = {} },
    { BACK = 21403, MAINHAND = 21401 }),

  -- Temple of Ahn'Qiraj
  exchange("AQ40", { id = "aq40-493", name = "Genesis Raiment", class = "DRUID", armor = "LEATHER",
      itemSet = 493, themes = { "nature" } },
    { HEAD = 21353, SHOULDER = 21354, CHEST = 21357, LEGS = 21356, FEET = 21355 }),
  exchange("AQ40", { id = "aq40-496", name = "Conqueror's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 496, themes = { "knight" } },
    { HEAD = 21329, SHOULDER = 21330, CHEST = 21331, LEGS = 21332, FEET = 21333 }),
  exchange("AQ40", { id = "aq40-497", name = "Deathdealer's Embrace", class = "ROGUE", armor = "LEATHER",
      itemSet = 497, themes = { "assassin" } },
    { HEAD = 21360, SHOULDER = 21361, CHEST = 21364, LEGS = 21362, FEET = 21359 }),
  exchange("AQ40", { id = "aq40-499", name = "Doomcaller's Attire", class = "WARLOCK", armor = "CLOTH",
      itemSet = 499, themes = { "fel" } },
    { HEAD = 21337, SHOULDER = 21335, CHEST = 21334, LEGS = 21336, FEET = 21338 }),
  exchange("AQ40", { id = "aq40-501", name = "Stormcaller's Garb", class = "SHAMAN", armor = "MAIL",
      itemSet = 501, themes = { "storm" } },
    { HEAD = 21372, SHOULDER = 21376, CHEST = 21374, LEGS = 21375, FEET = 21373 }),
  exchange("AQ40", { id = "aq40-503", name = "Enigma Vestments", class = "MAGE", armor = "CLOTH",
      itemSet = 503, themes = { "arcane" } },
    { HEAD = 21347, SHOULDER = 21345, CHEST = 21343, LEGS = 21346, FEET = 21344 }),
  exchange("AQ40", { id = "aq40-505", name = "Avenger's Battlegear", class = "PALADIN", armor = "PLATE",
      itemSet = 505, themes = { "knight", "holy" } },
    { HEAD = 21387, SHOULDER = 21391, CHEST = 21389, LEGS = 21390, FEET = 21388 }),
  exchange("AQ40", { id = "aq40-507", name = "Garments of the Oracle", class = "PRIEST", armor = "CLOTH",
      itemSet = 507, themes = { "holy" } },
    { HEAD = 21348, SHOULDER = 21350, CHEST = 21351, LEGS = 21352, FEET = 21349 }),
  exchange("AQ40", { id = "aq40-509", name = "Striker's Garb", class = "HUNTER", armor = "MAIL",
      itemSet = 509, themes = { "ranger" } },
    { HEAD = 21366, SHOULDER = 21367, CHEST = 21370, LEGS = 21368, FEET = 21365 }),

  -- Naxxramas
  exchange("NAXX", { id = "naxx-521", name = "Dreamwalker Raiment", class = "DRUID", armor = "LEATHER",
      itemSet = 521, themes = { "nature" } },
    { HEAD = 22490, SHOULDER = 22491, CHEST = 22488, WRIST = 22495,
      HANDS = 22493, WAIST = 22494, LEGS = 22489, FEET = 22492 }),
  exchange("NAXX", { id = "naxx-523", name = "Dreadnaught's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 523, themes = { "knight" } },
    { HEAD = 22418, SHOULDER = 22419, CHEST = 22416, WRIST = 22423,
      HANDS = 22421, WAIST = 22422, LEGS = 22417, FEET = 22420 }),
  exchange("NAXX", { id = "naxx-524", name = "Bonescythe Armor", class = "ROGUE", armor = "LEATHER",
      itemSet = 524, themes = { "assassin", "undead" } },
    { HEAD = 22478, SHOULDER = 22479, CHEST = 22476, WRIST = 22483,
      HANDS = 22481, WAIST = 22482, LEGS = 22477, FEET = 22480 }),
  exchange("NAXX", { id = "naxx-525", name = "Vestments of Faith", class = "PRIEST", armor = "CLOTH",
      itemSet = 525, themes = { "holy" } },
    { HEAD = 22514, SHOULDER = 22515, CHEST = 22512, WRIST = 22519,
      HANDS = 22517, WAIST = 22518, LEGS = 22513, FEET = 22516 }),
  exchange("NAXX", { id = "naxx-526", name = "Frostfire Regalia", class = "MAGE", armor = "CLOTH",
      itemSet = 526, themes = { "frost", "arcane" } },
    { HEAD = 22498, SHOULDER = 22499, CHEST = 22496, WRIST = 22503,
      HANDS = 22501, WAIST = 22502, LEGS = 22497, FEET = 22500 }),
  exchange("NAXX", { id = "naxx-527", name = "The Earthshatterer", class = "SHAMAN", armor = "MAIL",
      itemSet = 527, themes = { "earth" } },
    { HEAD = 22466, SHOULDER = 22467, CHEST = 22464, WRIST = 22471,
      HANDS = 22469, WAIST = 22470, LEGS = 22465, FEET = 22468 }),
  exchange("NAXX", { id = "naxx-528", name = "Redemption Armor", class = "PALADIN", armor = "PLATE",
      itemSet = 528, themes = { "knight", "holy" } },
    { HEAD = 22428, SHOULDER = 22429, CHEST = 22425, WRIST = 22424,
      HANDS = 22426, WAIST = 22431, LEGS = 22427, FEET = 22430 }),
  exchange("NAXX", { id = "naxx-529", name = "Plagueheart Raiment", class = "WARLOCK", armor = "CLOTH",
      itemSet = 529, themes = { "fel", "undead" } },
    { HEAD = 22506, SHOULDER = 22507, CHEST = 22504, WRIST = 22511,
      HANDS = 22509, WAIST = 22510, LEGS = 22505, FEET = 22508 }),
  exchange("NAXX", { id = "naxx-530", name = "Cryptstalker Armor", class = "HUNTER", armor = "MAIL",
      itemSet = 530, themes = { "ranger", "undead" } },
    { HEAD = 22438, SHOULDER = 22439, CHEST = 22436, WRIST = 22443,
      HANDS = 22441, WAIST = 22442, LEGS = 22437, FEET = 22440 }),

  -- Not known where it comes from
  {
    id = "inquisition", name = "Inquisition Warplate", class = "PALADIN", armor = "PLATE",
    category = "raid", status = "unannounced", itemSet = 1940, copies = { 1941 },
    themes = { "knight", "holy" }, tags = {},
    items = {
      { id = 240027, slot = "HEAD" }, { id = 240025, slot = "SHOULDER" },
      { id = 240030, slot = "CHEST" }, { id = 240023, slot = "WRIST" },
      { id = 240028, slot = "HANDS" }, { id = 240024, slot = "WAIST" },
      { id = 240026, slot = "LEGS" }, { id = 240029, slot = "FEET" },
    },
  },
}
