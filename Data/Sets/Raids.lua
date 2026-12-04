--[[
  Mogtrail - raid sets. Schema: Data/Catalogue.lua.

  Tier 1, Hyjal Summit (new in Forever, opens 2026-12-09). Item IDs and
  item set IDs from Wowhead (wowhead.com/forever/item-set=2098..2111); the
  same IDs and the slot of each piece from mmonster.co's Tier 1 guide.
  No site maps pieces to bosses yet, so sources say "Boss drop · Hyjal
  Summit" until someone loots them (learned sources then take over).

  Not included yet: the druid sets (Grovekeeper Eclipse, set 2114, has no
  item IDs published) and three more Tier 1 sets the guide counts but does
  not name. Shoulders, hands, legs and feet also have crafted copies
  (item IDs 2739xx/2765xx, Guardians of Hyjal vendor); only the raid
  pieces are listed, as those are the ones in the item set.
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local boss = Catalogue.Source.boss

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
