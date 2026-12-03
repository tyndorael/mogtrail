--[[
  Mogtrail - suggested looks: outfits mixed from single pieces to fit a
  theme. Schema: Data/Catalogue.lua.

  Every item is a classic item whose ID, name and slot were read on
  warcraft.wiki.gg, and `name` is kept on each piece so /mogtrail validate
  reports any piece the client lacks or names differently. All pieces were
  confirmed in the Forever client on 2026-11-27 (the sash's name is the
  client's spelling).

  The second batch (2026-12-03) was read from Wowhead's Forever database
  (nether.wowhead.com/forever/tooltip/item/<id>: name, slot, armor type,
  "Dropped by"). A piece whose source we could not confirm has none: the
  addon learns it when you loot or buy it.
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local Source = Catalogue.Source
local boss, crafted, quest, world = Source.boss, Source.crafted, Source.quest, Source.world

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

-- Second batch. `mix(outfit, pieces)`: pieces = { { itemID, slot, name, source } }.
local TAILORING = crafted("Tailoring")
local LEATHERWORKING = crafted("Leatherworking")
local BLACKSMITHING = crafted("Blacksmithing")
local ENGINEERING = crafted("Engineering")
local WORLD_DROP = world()

local function mix(outfit, pieces)
  outfit.items = {}
  for index, piece in ipairs(pieces) do
    outfit.items[index] = { id = piece[1], slot = piece[2], name = piece[3], source = piece[4] }
  end
  return look(outfit)
end

Catalogue.Add {
  -- Beach and summer
  mix({ id = "look-sunny-day-out", name = "Sunny Day Out", themes = { "beach", "summer" } }, {
    { 10503, "HEAD",  "Rose Colored Goggles", ENGINEERING },
    { 4330,  "SHIRT", "Stylish Red Shirt", TAILORING },
    { 10047, "LEGS",  "Simple Kilt", TAILORING },
    { 1560,  "FEET",  "Bluegill Sandals", boss("Bluegill Puddlejumper") },
  }),
  mix({ id = "look-beach-bum", name = "Beach Bum", themes = { "beach", "summer", "commoner" } }, {
    { 7996,  "HEAD",  "Worn Fishing Hat" },
    { 10052, "SHIRT", "Orange Martial Shirt", TAILORING },
    { 10048, "LEGS",  "Colorful Kilt", TAILORING },
    { 10046, "FEET",  "Simple Linen Boots", TAILORING },
  }),
  mix({ id = "look-deep-sea-diver", name = "Deep Sea Diver", themes = { "beach", "tinker" } }, {
    { 10506, "HEAD",  "Deepdive Helmet", ENGINEERING },
    { 8346,  "HANDS", "Gauntlets of the Sea" },
    { 3563,  "LEGS",  "Seafarer's Pantaloons", boss("Large Loch Crocolisk") },
    { 18307, "FEET",  "Riptide Shoes", boss("Hydrospawn", "DIREMAUL") },
  }),
  mix({ id = "look-spring-picnic", name = "Spring Picnic", themes = { "summer", "romance" } }, {
    { 6787,  "CHEST", "White Woolen Dress", TAILORING },
    { 11190, "HANDS", "Viny Gloves" },
    { 10046, "FEET",  "Simple Linen Boots", TAILORING },
  }),

  -- Pirates
  mix({ id = "look-bloodsail-deckhand", name = "Bloodsail Deckhand", themes = { "pirate", "beach" } }, {
    { 19986, "HEAD",  "Pirate's Eye Patch" },
    { 22742, "CHEST", "Bloodsail Shirt" },
    { 22743, "WAIST", "Bloodsail Sash" },
    { 22745, "LEGS",  "Bloodsail Pants" },
    { 22744, "FEET",  "Bloodsail Boots" },
  }),
  mix({ id = "look-deadmines-corsair", name = "Deadmines Corsair", themes = { "pirate", "bandit" } }, {
    { 2955,  "HEAD",  "First Mate Hat" },
    { 5202,  "CHEST", "Corsair's Overshirt", boss("Edwin VanCleef", "DM") },
    { 4509,  "HANDS", "Seawolf Gloves" },
    { 3344,  "WAIST", "Captain Sander's Sash", quest("Captain Sanders' Hidden Treasure") },
    { 5310,  "LEGS",  "Sea Dog Britches" },
  }),

  -- Seasons
  mix({ id = "look-westfall-harvester", name = "Westfall Harvester", themes = { "autumn", "commoner" } }, {
    { 3889,  "HEAD",  "Russet Hat" },
    { 16059, "SHIRT", "Common Brown Shirt" },
    { 5606,  "HANDS", "Gardening Gloves" },
    { 3578,  "LEGS",  "Harvester's Pants" },
    { 796,   "FEET",  "Rough Leather Boots", LEATHERWORKING },
  }),
  mix({ id = "look-fallen-leaf", name = "Fallen Leaf", themes = { "autumn", "nature" } }, {
    { 1486,  "CHEST", "Tree Bark Jacket" },
    { 11187, "WRIST", "Stemleaf Bracers" },
    { 11190, "HANDS", "Viny Gloves" },
    { 6737,  "LEGS",  "Dryleaf Pants" },
    { 14196, "FEET",  "Thistlefur Sandals", WORLD_DROP },
  }),
  mix({ id = "look-snowbound-trapper", name = "Snowbound Trapper", themes = { "winter", "ranger" } }, {
    { 4543,  "HEAD",  "White Drakeskin Cap" },
    { 2108,  "CHEST", "Frostmane Leather Vest" },
    { 763,   "WRIST", "Ice-covered Bracers", boss("Hammerspine") },
    { 1965,  "HANDS", "White Wolf Gloves", boss("Timber") },
    { 6173,  "FEET",  "Snow Boots" },
  }),
  mix({ id = "look-northern-barbarian", name = "Northern Barbarian", themes = { "barbarian", "winter" } }, {
    { 1624,  "HEAD",     "Skullsplitter Helm" },
    { 7913,  "SHOULDER", "Barbaric Iron Shoulders", BLACKSMITHING },
    { 15064, "CHEST",    "Warbear Harness", LEATHERWORKING },
    { 1978,  "HANDS",    "Wolfclaw Gloves" },
    { 15065, "LEGS",     "Warbear Woolies", LEATHERWORKING },
  }),

  -- Romance
  mix({ id = "look-wedding-day", name = "Wedding Day", themes = { "romance", "noble" } }, {
    { 10219, "HEAD",  "Elegant Circlet", WORLD_DROP },
    { 10040, "CHEST", "White Wedding Dress", TAILORING },
    { 10214, "HANDS", "Elegant Gloves", WORLD_DROP },
    { 6836,  "FEET",  "Dress Shoes" },
  }),
  mix({ id = "look-wedding-groom", name = "Groom's Tuxedo", themes = { "romance", "noble" } }, {
    { 6833,  "SHIRT", "White Tuxedo Shirt" },
    { 10036, "CHEST", "Tuxedo Jacket", TAILORING },
    { 10035, "LEGS",  "Tuxedo Pants", TAILORING },
    { 6836,  "FEET",  "Dress Shoes" },
  }),
  mix({ id = "look-evening-out", name = "Evening Out", themes = { "romance", "shadow" } }, {
    { 10053, "CHEST", "Simple Black Dress", TAILORING },
    { 10003, "HANDS", "Black Mageweave Gloves", TAILORING },
    { 6836,  "FEET",  "Dress Shoes" },
  }),
  mix({ id = "look-sweetheart", name = "Sweetheart", themes = { "romance", "festive" } }, {
    { 10055, "SHIRT", "Pink Mageweave Shirt", TAILORING },
    { 7064,  "HANDS", "Crimson Silk Gloves", TAILORING },
    { 7055,  "WAIST", "Crimson Silk Belt", TAILORING },
    { 7062,  "LEGS",  "Crimson Silk Pantaloons", TAILORING },
    { 6836,  "FEET",  "Dress Shoes" },
  }),

  -- Explorers and tinkers
  mix({ id = "look-league-delver", name = "Explorers' League Delver", themes = { "explorer", "earth" } }, {
    { 9429,  "HEAD",  "Miner's Hat of the Deep" },
    { 14562, "CHEST", "Prospector's Chestpiece", WORLD_DROP },
    { 2036,  "HANDS", "Dusty Mining Gloves" },
    { 14565, "LEGS",  "Prospector's Woolies", WORLD_DROP },
    { 8294,  "FEET",  "Traveler's Boots", WORLD_DROP },
  }),
  mix({ id = "look-goggled-archaeologist", name = "Goggled Archaeologist", themes = { "explorer", "desert" } }, {
    { 4368,  "HEAD",  "Flying Tiger Goggles", ENGINEERING },
    { 10264, "CHEST", "Adventurer's Tunic", WORLD_DROP },
    { 9750,  "WAIST", "Nomad Sash" },
    { 9756,  "LEGS",  "Nomad Trousers" },
    { 9751,  "FEET",  "Nomad Sandals" },
  }),
  mix({ id = "look-barrens-nomad", name = "Barrens Nomad", themes = { "desert", "commoner" } }, {
    { 10111, "HEAD",  "Wanderer's Hat", WORLD_DROP },
    { 9757,  "CHEST", "Nomad Tunic" },
    { 9752,  "WRIST", "Nomad Bands" },
    { 9755,  "HANDS", "Nomad Gloves" },
    { 9750,  "WAIST", "Nomad Sash" },
    { 9756,  "LEGS",  "Nomad Trousers" },
    { 9751,  "FEET",  "Nomad Sandals" },
  }),
  mix({ id = "look-gnomish-tinker", name = "Gnomish Tinker", themes = { "tinker" } }, {
    { 10545, "HEAD",  "Gnomish Goggles", ENGINEERING },
    { 11840, "SHIRT", "Master Builder's Shirt" },
    { 6732,  "HANDS", "Gnomish Mechanic's Gloves" },
    { 10721, "WAIST", "Gnomish Harm Prevention Belt", ENGINEERING },
    { 10724, "FEET",  "Gnomish Rocket Boots", ENGINEERING },
  }),
  mix({ id = "look-goblin-sapper", name = "Goblin Sapper", themes = { "tinker", "fire" } }, {
    { 10543, "HEAD",  "Goblin Construction Helmet", ENGINEERING },
    { 9448,  "WRIST", "Spidertank Oilrag", boss("Electrocutioner 6000", "GNOMER") },
    { 1944,  "HANDS", "Metalworking Gloves", boss("Goblin Craftsman") },
    { 6726,  "WAIST", "Razzeric's Customized Seatbelt" },
    { 1943,  "LEGS",  "Goblin Mail Leggings" },
    { 7189,  "FEET",  "Goblin Rocket Boots", ENGINEERING },
  }),
  mix({ id = "look-racing-pilot", name = "Shimmering Flats Racer", themes = { "tinker", "explorer" } }, {
    { 9653,  "HEAD",  "Speedy Racer Goggles" },
    { 3426,  "SHIRT", "Bold Yellow Shirt" },
    { 9491,  "HANDS", "Hotshot Pilot's Gloves" },
    { 9645,  "FEET",  "Gnomish Inventor Boots" },
  }),

  -- Wizards
  mix({ id = "look-hedge-wizard", name = "Hedge Wizard", themes = { "wizard", "arcane" } }, {
    { 3345,  "HEAD",  "Silk Wizard Hat", boss("Syndicate Magus") },
    { 4324,  "CHEST", "Azure Silk Vest", TAILORING },
    { 4318,  "HANDS", "Gloves of Meditation", TAILORING },
    { 7046,  "LEGS",  "Azure Silk Pants", TAILORING },
    { 4321,  "FEET",  "Spider Silk Slippers", TAILORING },
  }),
  mix({ id = "look-fortune-teller", name = "Fortune Teller", themes = { "wizard", "desert" } }, {
    { 12904, "HEAD",  "Shawn's Super Special Swami Hat" },
    { 7066,  "CHEST", "Exotic Silk Dress" },
    { 7106,  "HANDS", "Zodiac Gloves" },
    { 15398, "FEET",  "Sandcomber Boots" },
  }),
  mix({ id = "look-sandfury-mystic", name = "Sandfury Mystic", themes = { "desert", "arcane" } }, {
    { 14421, "HEAD",     "Silksand Circlet", WORLD_DROP },
    { 15457, "SHOULDER", "Desert Shoulders" },
    { 14417, "CHEST",    "Silksand Tunic", WORLD_DROP },
    { 20717, "HANDS",    "Desert Bloom Gloves" },
    { 6659,  "LEGS",     "Scarab Trousers" },
    { 15398, "FEET",     "Sandcomber Boots" },
  }),

  -- Bandits
  mix({ id = "look-highwayman", name = "Westfall Highwayman", themes = { "bandit" } }, {
    { 7997,  "HEAD",  "Red Defias Mask" },
    { 2105,  "SHIRT", "Thug Shirt" },
    { 9782,  "CHEST", "Bandit Jerkin", WORLD_DROP },
    { 9777,  "WRIST", "Bandit Bracers", WORLD_DROP },
    { 9780,  "HANDS", "Bandit Gloves", WORLD_DROP },
    { 9775,  "WAIST", "Bandit Cinch", WORLD_DROP },
    { 9781,  "LEGS",  "Bandit Pants", WORLD_DROP },
    { 9776,  "FEET",  "Bandit Boots", WORLD_DROP },
  }),
  mix({ id = "look-masked-outlaw", name = "Masked Outlaw", themes = { "bandit", "assassin" } }, {
    { 10008, "HEAD",  "White Bandit Mask", TAILORING },
    { 4336,  "SHIRT", "Black Swashbuckler's Shirt", TAILORING },
    { 2317,  "CHEST", "Dark Leather Tunic", LEATHERWORKING },
    { 7358,  "HANDS", "Pilferer's Gloves" },
    { 5961,  "LEGS",  "Dark Leather Pants", LEATHERWORKING },
  }),

  -- Jungle
  mix({ id = "look-voodoo-witch-doctor", name = "Voodoo Witch Doctor", themes = { "jungle", "tribal", "spooky" } }, {
    { 9470,  "HEAD",     "Bad Mojo Mask", boss("Shadowpriest Sezz'ziz", "ZF") },
    { 6664,  "SHOULDER", "Voodoo Mantle" },
    { 8200,  "CHEST",    "Big Voodoo Robe", LEATHERWORKING },
    { 4463,  "WAIST",    "Beaded Raptor Collar", boss("Razormaw Matriarch") },
    { 4139,  "FEET",     "Junglewalker Sandals" },
  }),
  mix({ id = "look-raptor-hunter", name = "Stranglethorn Big Game Hunter", themes = { "jungle", "ranger" } }, {
    { 3011,  "HEAD",  "Feathered Headdress", boss("Skhowl") },
    { 4119,  "CHEST", "Raptor Hunter Tunic" },
    { 4107,  "HANDS", "Tiger Hunter Gloves" },
    { 4456,  "WAIST", "Raptor Hide Belt", LEATHERWORKING },
    { 4108,  "LEGS",  "Panther Hunter Leggings" },
    { 4942,  "FEET",  "Tiger Hide Boots" },
  }),

  -- Spooky
  mix({ id = "look-graveyard-ghost", name = "Graveyard Ghost", themes = { "spooky", "undead" } }, {
    { 3324,  "SHOULDER", "Ghostly Mantle" },
    { 3328,  "CHEST",    "Spider Web Robe", boss("Vicious Night Web Spider") },
    { 3323,  "WRIST",    "Ghostly Bracers" },
    { 14142, "HANDS",    "Ghostweave Gloves", TAILORING },
    { 14143, "WAIST",    "Ghostweave Belt", TAILORING },
  }),
  mix({ id = "look-cult-of-the-damned", name = "Cult of the Damned", themes = { "cultist", "undead" } }, {
    { 2621,  "HEAD",  "Cowl of Necromancy", boss("Shadowforge Darkweaver") },
    { 2292,  "CHEST", "Necrology Robes" },
    { 1351,  "WRIST", "Fingerbone Bracers", boss("Forsaken Dark Stalker") },
    { 3320,  "WAIST", "Bonecaster Sash" },
    { 2277,  "LEGS",  "Necromancer Leggings" },
  }),
  mix({ id = "look-plague-doctor", name = "Plague Doctor", themes = { "spooky", "scholar" } }, {
    { 14539, "HEAD",  "Bone Ring Helm", boss("Rattlegore", "SCHOLO") },
    { 14617, "SHIRT", "Sawbones Shirt", boss("Doctor Theolen Krastinov", "SCHOLO") },
    { 10919, "HANDS", "Apothecary Gloves" },
    { 18736, "LEGS",  "Plaguehound Leggings" },
  }),

  -- Commoners
  mix({ id = "look-tavern-brewer", name = "Tavern Brewer", themes = { "commoner" } }, {
    { 16060, "SHIRT", "Common White Shirt" },
    { 10637, "HANDS", "Brewer's Gloves" },
    { 7280,  "LEGS",  "Rugged Leather Pants", LEATHERWORKING },
    { 796,   "FEET",  "Rough Leather Boots", LEATHERWORKING },
  }),
}
