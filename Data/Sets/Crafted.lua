--[[
  Mogtrail - crafted sets. Schema: Data/Catalogue.lua.

  Classic crafted item sets that need no raid materials to start. Item and
  item set IDs from Wowhead Classic set pages; slots from warcraft.wiki.gg.
  Skill levels are not listed yet. Black Dragon Mail uses Fiery and Lava
  Cores, which come from Molten Core in Classic (not announced in Forever).
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local crafted = Catalogue.Source.crafted

local BLACKSMITHING = crafted("Blacksmithing")
local LEATHERWORKING = crafted("Leatherworking")

--- One crafted outfit: every piece comes from `source`.
--- `pieces` = { { itemID, slot }, ... }.
local function craftedSet(outfit, source, pieces)
  outfit.category = "crafted"
  outfit.items = {}
  for index, piece in ipairs(pieces) do
    outfit.items[index] = { id = piece[1], slot = piece[2], source = source }
  end
  return outfit
end

Catalogue.Add {
  craftedSet({ id = "imperial-plate", name = "Imperial Plate", armor = "PLATE", itemSet = 321,
               themes = { "knight", "noble" }, tags = { "Blacksmithing" } }, BLACKSMITHING, {
    { 12427, "HEAD" }, { 12428, "SHOULDER" }, { 12422, "CHEST" }, { 12425, "WRIST" },
    { 12424, "WAIST" }, { 12429, "LEGS" }, { 12426, "FEET" },
  }),
  craftedSet({ id = "devilsaur-armor", name = "Devilsaur Armor", armor = "LEATHER", itemSet = 143,
               themes = { "tribal" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    { 15063, "HANDS" }, { 15062, "LEGS" },
  }),
  craftedSet({ id = "ironfeather-armor", name = "Ironfeather Armor", armor = "LEATHER", itemSet = 144,
               themes = { "tribal", "nature" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    { 15067, "SHOULDER" }, { 15066, "CHEST" },
  }),
  craftedSet({ id = "stormshroud-armor", name = "Stormshroud Armor", armor = "LEATHER", itemSet = 142,
               themes = { "storm" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    { 15058, "SHOULDER" }, { 15056, "CHEST" }, { 21278, "HANDS" }, { 15057, "LEGS" },
  }),
  craftedSet({ id = "volcanic-armor", name = "Volcanic Armor", armor = "LEATHER", itemSet = 141,
               themes = { "fire" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    { 15055, "SHOULDER" }, { 15053, "CHEST" }, { 15054, "LEGS" },
  }),
  craftedSet({ id = "green-dragon-mail", name = "Green Dragon Mail", armor = "MAIL", itemSet = 490,
               themes = { "nature" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    { 15045, "CHEST" }, { 20296, "HANDS" }, { 15046, "LEGS" },
  }),
  craftedSet({ id = "blue-dragon-mail", name = "Blue Dragon Mail", armor = "MAIL", itemSet = 491,
               themes = { "arcane" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    { 15049, "SHOULDER" }, { 15048, "CHEST" }, { 20295, "LEGS" },
  }),
  craftedSet({ id = "black-dragon-mail", name = "Black Dragon Mail", armor = "MAIL", itemSet = 489,
               themes = { "fire" }, tags = { "Leatherworking" } }, LEATHERWORKING, {
    -- Black Dragonscale Boots (16984) look the part but are not in this
    -- item set in the client (checked in game 2026-11-27).
    { 15051, "SHOULDER" }, { 15050, "CHEST" }, { 15052, "LEGS" },
  }),
}
