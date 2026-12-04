--[[
  Mogtrail - holiday outfits. Schema: Data/Catalogue.lua.

  Clothes from the yearly festivals, mixed with a few everyday pieces so
  each makes a whole look. Item IDs, names and slots were read from
  Wowhead's Forever database (2026-12-03); `name` stays on each piece so
  /mogtrail validate reports a wrong ID. The festival dresses and suits
  have no armor type, so any class wears them. A piece whose source we
  could not confirm has none: the addon learns it when you loot or buy it.
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local Source = Catalogue.Source
local crafted, world = Source.crafted, Source.world

local LUNAR = world("Lunar Festival")
local WINTER_VEIL = world("Feast of Winter Veil")

local function holiday(outfit)
  outfit.category = "holiday"
  return outfit
end

Catalogue.Add {
  holiday {
    id = "holiday-lunar-dress",
    name = "Lantern Night Dress",
    themes = { "festive", "romance" },
    events = { "lunar" },
    tags = { "Lunar Festival" },
    items = {
      { id = 21154, slot = "CHEST", name = "Festival Dress", source = LUNAR },
      { id = 6836,  slot = "FEET",  name = "Dress Shoes" },
    },
  },
  holiday {
    id = "holiday-lunar-suit",
    name = "Elder's Festival Suit",
    themes = { "festive", "noble" },
    events = { "lunar" },
    tags = { "Lunar Festival" },
    items = {
      { id = 21542, slot = "CHEST", name = "Festival Suit", source = LUNAR },
      { id = 6836,  slot = "FEET",  name = "Dress Shoes" },
    },
  },
  holiday {
    id = "holiday-lunar-pink",
    name = "Blossom Festival Dress",
    themes = { "festive", "romance" },
    events = { "lunar" },
    tags = { "Lunar Festival" },
    items = {
      { id = 10219, slot = "HEAD",  name = "Elegant Circlet", source = world() },
      { id = 21538, slot = "CHEST", name = "Festive Pink Dress", source = LUNAR },
      { id = 10214, slot = "HANDS", name = "Elegant Gloves", source = world() },
      { id = 6836,  slot = "FEET",  name = "Dress Shoes" },
    },
  },
  holiday {
    id = "holiday-lunar-purple",
    name = "Moonglade Evening Dress",
    themes = { "festive", "arcane" },
    events = { "lunar" },
    tags = { "Lunar Festival" },
    items = {
      { id = 21539, slot = "CHEST", name = "Festive Purple Dress", source = LUNAR },
      { id = 6836,  slot = "FEET",  name = "Dress Shoes" },
    },
  },
  holiday {
    id = "holiday-lunar-teal",
    name = "Teal Festival Suit",
    themes = { "festive", "noble" },
    events = { "lunar" },
    tags = { "Lunar Festival" },
    items = {
      { id = 21543, slot = "CHEST", name = "Festive Teal Pant Suit", source = LUNAR },
      { id = 6836,  slot = "FEET",  name = "Dress Shoes" },
    },
  },
  holiday {
    id = "holiday-lunar-black",
    name = "Midnight Festival Suit",
    themes = { "festive", "shadow" },
    events = { "lunar" },
    tags = { "Lunar Festival" },
    items = {
      { id = 21541, slot = "CHEST", name = "Festive Black Pant Suit", source = LUNAR },
      { id = 6836,  slot = "FEET",  name = "Dress Shoes" },
    },
  },
  holiday {
    id = "holiday-evergreen",
    name = "Evergreen Holiday Dress",
    themes = { "festive", "winter" },
    events = { "lunar", "winterveil" },
    tags = { "Lunar Festival", "Feast of Winter Veil" },
    items = {
      { id = 21525, slot = "HEAD",  name = "Green Winter Hat", source = WINTER_VEIL },
      { id = 21157, slot = "CHEST", name = "Festive Green Dress", source = LUNAR },
      { id = 6173,  slot = "FEET",  name = "Snow Boots" },
    },
  },
  holiday {
    id = "holiday-greatfather-helper",
    name = "Greatfather's Helper",
    themes = { "festive", "winter" },
    events = { "winterveil" },
    tags = { "Feast of Winter Veil" },
    items = {
      { id = 21525, slot = "HEAD",  name = "Green Winter Hat", source = WINTER_VEIL },
      { id = 17723, slot = "SHIRT", name = "Green Holiday Shirt", source = crafted("Tailoring", 190) },
      { id = 17721, slot = "HANDS", name = "Gloves of the Greatfather", source = crafted("Leatherworking") },
      { id = 10009, slot = "LEGS",  name = "Red Mageweave Pants", source = crafted("Tailoring") },
      { id = 6173,  slot = "FEET",  name = "Snow Boots" },
    },
  },
  holiday {
    id = "holiday-winter-veil-red",
    name = "Winter Veil Reds",
    themes = { "festive", "winter" },
    events = { "winterveil" },
    tags = { "Feast of Winter Veil" },
    items = {
      { id = 21524, slot = "HEAD",     name = "Red Winter Hat", source = WINTER_VEIL },
      { id = 10029, slot = "SHOULDER", name = "Red Mageweave Shoulders", source = crafted("Tailoring") },
      { id = 10007, slot = "CHEST",    name = "Red Mageweave Vest", source = crafted("Tailoring") },
      { id = 17721, slot = "HANDS",    name = "Gloves of the Greatfather", source = crafted("Leatherworking") },
      { id = 10009, slot = "LEGS",     name = "Red Mageweave Pants", source = crafted("Tailoring") },
      { id = 6173,  slot = "FEET",     name = "Snow Boots" },
    },
  },
}
