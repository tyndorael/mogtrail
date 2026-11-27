--[[
  Mogtrail - suggested looks: outfits mixed from single pieces to fit a
  theme. Schema: Data/Catalogue.lua.

  Every item is a classic item whose ID, name and slot were read on
  warcraft.wiki.gg, and `name` is kept on each piece so /mogtrail validate
  reports any piece the client lacks or names differently. All pieces were
  confirmed in the Forever client on 2026-11-27 (the sash's name is the
  client's spelling).
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local Source = Catalogue.Source
local crafted, quest, world = Source.crafted, Source.quest, Source.world

local TAGS = { "Suggested look" }

local function look(outfit)
  outfit.category = "look"
  outfit.tags = TAGS
  return outfit
end

Catalogue.Add {
  look {
    id = "look-booty-bay-angler",
    name = "Booty Bay Angler",
    themes = { "beach", "summer" },
    items = {
      { id = 19972, slot = "HEAD",  name = "Lucky Fishing Hat",
        source = quest("Rare Fish - Keefer's Angelfish") },
      { id = 4332,  slot = "SHIRT", name = "Bright Yellow Shirt", source = crafted("Tailoring", 135) },
      { id = 10045, slot = "LEGS",  name = "Simple Linen Pants", source = crafted("Tailoring", 1) },
      { id = 19969, slot = "FEET",  name = "Nat Pagle's Extreme Anglin' Boots",
        source = quest("Rare Fish - Brownell's Blue Striped Racer") },
    },
  },
  look {
    id = "look-bloodsail-captain",
    name = "Bloodsail Captain",
    themes = { "pirate", "beach" },
    items = {
      { id = 12185, slot = "HEAD",  name = "Bloodsail Admiral's Hat", source = quest("Avast Ye, Admiral!") },
      { id = 6796,  slot = "SHIRT", name = "Red Swashbuckler's Shirt", source = crafted("Tailoring", 175) },
      { id = 3344,  slot = "WAIST", name = "Captain Sander's Sash",
        source = quest("Captain Sanders' Hidden Treasure") },
      { id = 14171, slot = "LEGS",  name = "Buccaneer's Pants", source = world() },
      { id = 14174, slot = "FEET",  name = "Buccaneer's Boots", source = world() },
    },
  },
  look {
    id = "look-admirals-gala",
    name = "Admiral's Gala",
    themes = { "noble" },
    items = {
      { id = 10030, slot = "HEAD",  name = "Admiral's Hat", source = crafted("Tailoring", 240) },
      { id = 10034, slot = "SHIRT", name = "Tuxedo Shirt", source = crafted("Tailoring", 240) },
      { id = 10036, slot = "CHEST", name = "Tuxedo Jacket", source = crafted("Tailoring", 250) },
      { id = 10035, slot = "LEGS",  name = "Tuxedo Pants", source = crafted("Tailoring", 245) },
    },
  },
  look {
    id = "look-winter-veil-cheer",
    name = "Winter Veil Cheer",
    themes = { "festive", "winter" },
    items = {
      { id = 21524, slot = "HEAD",  name = "Red Winter Hat", source = world("Feast of Winter Veil") },
      { id = 17723, slot = "SHIRT", name = "Green Holiday Shirt", source = crafted("Tailoring", 190) },
      { id = 10045, slot = "LEGS",  name = "Simple Linen Pants", source = crafted("Tailoring", 1) },
      { id = 2569,  slot = "FEET",  name = "Linen Boots", source = crafted("Tailoring", 65) },
    },
  },
  look {
    id = "look-goldshire-farmhand",
    name = "Goldshire Farmhand",
    themes = { "commoner" },
    items = {
      { id = 4344,  slot = "SHIRT", name = "Brown Linen Shirt", source = crafted("Tailoring", 1) },
      { id = 10045, slot = "LEGS",  name = "Simple Linen Pants", source = crafted("Tailoring", 1) },
      { id = 2569,  slot = "FEET",  name = "Linen Boots", source = crafted("Tailoring", 65) },
    },
  },
}
