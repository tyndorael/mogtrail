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
    events = { "winterveil" },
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
    { 10187, "HEAD",  "Swashbuckler's Eyepatch", WORLD_DROP },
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
  mix({ id = "look-gnomeregan-survivor", name = "Gnomeregan Survivor", themes = { "tinker" } }, {
    { 9492,  "HEAD",  "Electromagnetic Gigaflux Reactivator", boss("Mekgineer Thermaplugg", "GNOMER") },
    { 9508,  "CHEST", "Mechbuilder's Overalls" },
    { 9448,  "WRIST", "Spidertank Oilrag", boss("Electrocutioner 6000", "GNOMER") },
    { 9491,  "HANDS", "Hotshot Pilot's Gloves" },
    { 9454,  "FEET",  "Acidic Walkers", boss("Viscous Fallout", "GNOMER") },
  }),
  mix({ id = "look-grease-monkey", name = "Grease Monkey", themes = { "tinker" } }, {
    { 9534,  "HEAD",  "Engineer's Guild Headpiece" },
    { 6727,  "HANDS", "Razzeric's Racing Grips" },
    { 10721, "WAIST", "Gnomish Harm Prevention Belt", ENGINEERING },
    { 9509,  "LEGS",  "Petrolspill Leggings" },
    { 9450,  "FEET",  "Gnomebot Operating Boots", boss("Crowd Pummeler 9-60", "GNOMER") },
  }),
  mix({ id = "look-dark-iron-architect", name = "Dark Iron Architect", themes = { "tinker", "earth" } }, {
    { 11839, "HEAD",     "Chief Architect's Monocle", boss("Fineous Darkvire", "BRD") },
    { 11842, "SHOULDER", "Lead Surveyor's Mantle", boss("Fineous Darkvire", "BRD") },
    { 11840, "SHIRT",    "Master Builder's Shirt" },
    { 2274,  "HANDS",    "Sapper's Gloves", boss("Dark Iron Sapper") },
    { 11841, "LEGS",     "Senior Designer's Pantaloons", boss("Fineous Darkvire", "BRD") },
  }),
  mix({ id = "look-shredder-pilot", name = "Shredder Pilot", themes = { "tinker" } }, {
    { 10542, "HEAD",  "Goblin Mining Helmet", ENGINEERING },
    { 5755,  "CHEST", "Onyx Shredder Plate", boss("Venture Co. Shredder") },
    { 9535,  "WRIST", "Fire-welded Bracers" },
    { 9445,  "HANDS", "Grubbis Paws", boss("Grubbis", "GNOMER") },
    { 9510,  "FEET",  "Caverndeep Trudgers" },
  }),
  mix({ id = "look-mine-foreman", name = "Mine Foreman", themes = { "tinker", "commoner" } }, {
    { 4393,  "HEAD",  "Craftsman's Monocle", ENGINEERING },
    { 10553, "CHEST", "Foreman Vest", boss("Gibblewilt") },
    { 1659,  "HANDS", "Engineering Gloves", boss("Venture Co. Tinkerer") },
    { 6726,  "WAIST", "Razzeric's Customized Seatbelt" },
    { 10554, "LEGS",  "Foreman Pants", boss("Gibblewilt") },
  }),
  mix({ id = "look-goblin-rocketeer", name = "Goblin Rocketeer", themes = { "tinker", "fire" } }, {
    { 10588, "HEAD",  "Goblin Rocket Helmet", ENGINEERING },
    { 1945,  "HANDS", "Woodworking Gloves", boss("Goblin Woodcarver") },
    { 5327,  "LEGS",  "Greasy Tinker's Pants" },
    { 7189,  "FEET",  "Goblin Rocket Boots", ENGINEERING },
  }),
  mix({ id = "look-steamworks-welder", name = "Steamworks Welder", themes = { "tinker", "fire" } }, {
    { 10500, "HEAD",  "Fire Goggles", ENGINEERING },
    { 3428,  "SHIRT", "Common Gray Shirt" },
    { 1944,  "HANDS", "Metalworking Gloves", boss("Goblin Craftsman") },
    { 2166,  "LEGS",  "Foreman's Leggings", boss("Foreman Thistlenettle") },
    { 2168,  "FEET",  "Foreman's Boots", boss("Foreman Thistlenettle") },
  }),
  mix({ id = "look-spellpower-engineer", name = "Spellpower Engineer", themes = { "tinker", "arcane" } }, {
    { 10502, "HEAD",     "Spellpower Goggles Xtreme", ENGINEERING },
    { 9536,  "SHOULDER", "Fairywing Mantle" },
    { 9515,  "CHEST",    "Nether-lace Tunic" },
    { 9484,  "LEGS",     "Spellshock Leggings" },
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
    { 14128, "CHEST", "Wizardweave Robe", TAILORING },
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
  mix({ id = "look-doomsayer", name = "Doomsayer", themes = { "cultist", "shadow" } }, {
    { 3556,  "HEAD",  "Dread Mage Hat" },
    { 4746,  "CHEST", "Doomsayer's Robe" },
    { 7047,  "HANDS", "Hands of Darkness", TAILORING },
    { 4828,  "WAIST", "Nightwind Belt" },
    { 7027,  "FEET",  "Boots of Darkness", TAILORING },
  }),
  mix({ id = "look-scarlet-inquisitor", name = "Scarlet Inquisitor", themes = { "cultist", "holy" } }, {
    { 7720,  "HEAD",     "Whitemane's Chapeau", boss("High Inquisitor Whitemane", "SM") },
    { 19507, "SHOULDER", "Inquisitor's Shawl", boss("High Inquisitor Fairbanks", "SM") },
    { 3260,  "CHEST",    "Scarlet Initiate Robes", boss("Scarlet Initiate") },
    { 19508, "WRIST",    "Branded Leather Bracers", boss("High Inquisitor Fairbanks", "SM") },
    { 23192, "TABARD",   "Tabard of the Scarlet Crusade", boss("Scarlet Trainee") },
  }),
  mix({ id = "look-twilight-acolyte", name = "Twilight Acolyte", themes = { "cultist", "shadow" } }, {
    { 7432,  "HEAD",  "Twilight Cowl" },
    { 1297,  "CHEST", "Robes of the Shadowcaster" },
    { 10461, "WRIST", "Shadowy Bracers" },
    { 10462, "WAIST", "Shadowy Belt" },
    { 6903,  "LEGS",  "Gaze Dreamer Pants", boss("Twilight Lord Kelris", "BFD") },
  }),
  mix({ id = "look-burning-blade-invoker", name = "Burning Blade Invoker", themes = { "cultist", "fire", "fel" } }, {
    { 4323,  "HEAD",  "Shadow Hood", TAILORING },
    { 14150, "CHEST", "Robe of Evocation", boss("Jergosh the Invoker", "RFC") },
    { 14148, "WRIST", "Crystalline Cuffs", boss("Taragaman the Hungerer", "RFC") },
    { 18306, "HANDS", "Gloves of Shadowy Mist", boss("Zevrim Thornhoof", "DIREMAUL") },
    { 10771, "WAIST", "Deathmage Sash", boss("Mordresh Fire Eye", "RFD") },
  }),
  mix({ id = "look-hoodoo-cultist", name = "Hoodoo Cultist", themes = { "cultist", "jungle" } }, {
    { 9470,  "HEAD",     "Bad Mojo Mask", boss("Shadowpriest Sezz'ziz", "ZF") },
    { 13257, "SHOULDER", "Demonic Runed Spaulders", boss("Shadow Hunter Vosh'gajin", "LBRS") },
    { 9473,  "CHEST",    "Jinxed Hoodoo Skin", boss("Shadowpriest Sezz'ziz", "ZF") },
    { 12626, "WRIST",    "Funeral Cuffs", boss("Shadow Hunter Vosh'gajin", "LBRS") },
    { 9474,  "LEGS",     "Jinxed Hoodoo Kilt", boss("Shadowpriest Sezz'ziz", "ZF") },
  }),
  mix({ id = "look-scourge-necrolyte", name = "Scourge Necrolyte", themes = { "cultist", "undead" } }, {
    { 10574, "HEAD",     "Corpseshroud" },
    { 7750,  "SHOULDER", "Mantle of Woe" },
    { 10581, "CHEST",    "Death's Head Vestment" },
    { 13525, "HANDS",    "Darkbind Fingers", boss("Maleki the Pallid", "STRAT") },
    { 14577, "LEGS",     "Skullsmoke Pants", boss("Vectus", "SCHOLO") },
  }),
  mix({ id = "look-blood-ritualist", name = "Blood Ritualist", themes = { "cultist", "fire" } }, {
    { 2620,  "HEAD",     "Augural Shroud", boss("Nether Sorceress") },
    { 7684,  "SHOULDER", "Bloodmage Mantle", boss("Bloodmage Thalnos", "SM") },
    { 2566,  "CHEST",    "Sacrificial Robes", boss("Morganth") },
    { 18730, "HANDS",    "Shadowy Laced Handwraps", boss("Baroness Anastari", "STRAT") },
  }),
  mix({ id = "look-plague-doctor", name = "Plague Doctor", themes = { "spooky", "scholar" } }, {
    { 14539, "HEAD",  "Bone Ring Helm", boss("Rattlegore", "SCHOLO") },
    { 14617, "SHIRT", "Sawbones Shirt", boss("Doctor Theolen Krastinov", "SCHOLO") },
    { 10919, "HANDS", "Apothecary Gloves" },
    { 18736, "LEGS",  "Plaguehound Leggings" },
  }),

  -- Frost
  mix({ id = "look-frostwhisper-disciple", name = "Frostwhisper's Disciple", themes = { "frost", "scholar" } }, {
    { 16689, "SHOULDER", "Magister's Mantle", boss("Ras Frostwhisper", "SCHOLO") },
    { 14340, "CHEST",    "Freezing Lich Robes", boss("Ras Frostwhisper", "SCHOLO") },
    { 18693, "HANDS",    "Shivery Handwraps", boss("Ras Frostwhisper", "SCHOLO") },
    { 18697, "FEET",     "Coldstone Slippers" },
  }),
  mix({ id = "look-coldbringer", name = "Coldbringer's Court", themes = { "frost", "undead" } }, {
    { 10763, "HEAD",  "Icemetal Barbute", boss("Amnennar the Coldbringer", "RFD") },
    { 10762, "CHEST", "Robes of the Lich", boss("Amnennar the Coldbringer", "RFD") },
    { 13537, "WRIST", "Chillhide Bracers", boss("Baroness Anastari", "STRAT") },
    { 10765, "HANDS", "Bonefingers", boss("Amnennar the Coldbringer", "RFD") },
  }),
  mix({ id = "look-icebound-warden", name = "Icebound Warden", themes = { "frost", "knight" } }, {
    { 13127, "HEAD",     "Frostreaver Crown" },
    { 4123,  "SHOULDER", "Frost Metal Pauldrons" },
    { 10764, "CHEST",    "Deathchill Armor", boss("Amnennar the Coldbringer", "RFD") },
    { 7606,  "HANDS",    "Polar Gauntlets" },
    { 11783, "WAIST",    "Chillsteel Girdle", boss("Warder Stilgiss", "BRD") },
    { 14522, "LEGS",     "Maelstrom Leggings", boss("Ras Frostwhisper", "SCHOLO") },
    { 18694, "FEET",     "Shadowy Mail Greaves", boss("Ras Frostwhisper", "SCHOLO") },
  }),
  mix({ id = "look-winterfall-stalker", name = "Winterfall Stalker", themes = { "frost", "ranger" } }, {
    { 18699, "SHOULDER", "Icy Tomb Spaulders" },
    { 15068, "CHEST",    "Frostsaber Tunic", LEATHERWORKING },
    { 13184, "HANDS",    "Fallbrush Handgrips", boss("Crystal Fang", "STRAT") },
    { 14502, "WAIST",    "Frostbite Girdle", boss("Ras Frostwhisper", "SCHOLO") },
    { 15458, "FEET",     "Tundra Boots" },
  }),
  mix({ id = "look-cold-steel-vanguard", name = "Cold Steel Vanguard", themes = { "frost", "knight" } }, {
    { 10763, "HEAD",  "Icemetal Barbute", boss("Amnennar the Coldbringer", "RFD") },
    { 13394, "CHEST", "Skul's Cold Embrace", boss("Skul", "STRAT") },
    { 14525, "HANDS", "Boneclenched Gauntlets", boss("Ras Frostwhisper", "SCHOLO") },
    { 20710, "FEET",  "Crystal Encrusted Greaves" },
  }),
  mix({ id = "look-frostmane-trollkin", name = "Frostmane Trollkin", themes = { "frost", "tribal" } }, {
    { 2109,  "CHEST", "Frostmane Chain Vest", boss("Grik'nir the Cold") },
    { 763,   "WRIST", "Ice-covered Bracers", boss("Hammerspine") },
    { 6063,  "HANDS", "Cold Steel Gauntlets" },
    { 2546,  "WAIST", "Royal Frostmane Girdle", boss("Great Father Arctikus") },
  }),
  mix({ id = "look-snowy-hermit", name = "Snowy Hermit", themes = { "frost", "winter", "commoner" } }, {
    { 2114,  "CHEST", "Snowy Robe", boss("Starving Winter Wolf") },
    { 2899,  "WAIST", "Wendigo Collar", boss("Old Icebeard") },
    { 6173,  "FEET",  "Snow Boots" },
  }),

  -- Fel
  mix({ id = "look-demon-binder", name = "Demon Binder", themes = { "fel", "shadow" } }, {
    { 10630, "HEAD",     "Soulcatcher Halo" },
    { 18757, "SHOULDER", "Diabolic Mantle", boss("Lord Hel'nurath", "DIREMAUL") },
    { 18385, "CHEST",    "Robe of Everlasting Night", boss("Immol'thar", "DIREMAUL") },
    { 13181, "HANDS",    "Demonskin Gloves", boss("Burning Felguard") },
    { 14108, "FEET",     "Felcloth Boots", TAILORING },
  }),
  mix({ id = "look-felhunter", name = "Felhunter", themes = { "fel", "assassin" } }, {
    { 18325, "HEAD",     "Felhide Cap", boss("Lethtendris", "DIREMAUL") },
    { 18374, "SHOULDER", "Flamescarred Shoulders", boss("Magister Kalendris", "DIREMAUL") },
    { 15390, "CHEST",    "Jadefire Chestguard", WORLD_DROP },
    { 18377, "HANDS",    "Quickdraw Gloves", boss("Immol'thar", "DIREMAUL") },
    { 18391, "WAIST",    "Eyestalk Cord", boss("Immol'thar", "DIREMAUL") },
    { 13210, "FEET",     "Pads of the Dread Wolf", boss("Halycon", "LBRS") },
  }),
  mix({ id = "look-demonforged-knight", name = "Demonforged Knight", themes = { "fel", "knight" } }, {
    { 18313, "HEAD",     "Helm of Awareness", boss("Zevrim Thornhoof", "DIREMAUL") },
    { 18384, "SHOULDER", "Bile-etched Spaulders", boss("Immol'thar", "DIREMAUL") },
    { 12628, "CHEST",    "Demon Forged Breastplate" },
    { 18754, "WRIST",    "Fel Hardened Bracers", boss("Lord Hel'nurath", "DIREMAUL") },
    { 13259, "FEET",     "Ribsteel Footguards", boss("Urok Doomhowl", "UBRS") },
  }),
  mix({ id = "look-felmail-ravager", name = "Felmail Ravager", themes = { "fel", "barbarian" } }, {
    { 18319, "HEAD",     "Fervent Helm", boss("Zevrim Thornhoof", "DIREMAUL") },
    { 18320, "SHOULDER", "Demondash Spaulders", boss("Pusillin", "DIREMAUL") },
    { 18304, "CHEST",    "Greenroot Mail", boss("Pusillin", "DIREMAUL") },
    { 18394, "WRIST",    "Demon Howl Wristguards", boss("Immol'thar", "DIREMAUL") },
    { 18379, "FEET",     "Odious Greaves", boss("Immol'thar", "DIREMAUL") },
  }),
  mix({ id = "look-shadowfang-summoner", name = "Shadowfang Summoner", themes = { "fel", "spooky" } }, {
    { 3556,  "HEAD",  "Dread Mage Hat" },
    { 6324,  "CHEST", "Robes of Arugal", boss("Archmage Arugal", "SFK") },
    { 5943,  "WRIST", "Rift Bracers", boss("Arugal's Voidwalker", "SFK") },
    { 6392,  "WAIST", "Belt of Arugal", boss("Archmage Arugal", "SFK") },
  }),

  -- Pirates and the sea
  mix({ id = "look-blackwater-raider", name = "Blackwater Raider", themes = { "pirate", "bandit" } }, {
    { 11735, "HEAD",  "Ragefury Eyepatch", boss("Hurley Blackbreath", "BRD") },
    { 4336,  "SHIRT", "Black Swashbuckler's Shirt", TAILORING },
    { 10186, "HANDS", "Swashbuckler's Gloves", WORLD_DROP },
    { 9636,  "WAIST", "Swashbuckler Sash" },
    { 10188, "LEGS",  "Swashbuckler's Leggings", WORLD_DROP },
    { 10183, "FEET",  "Swashbuckler's Boots", WORLD_DROP },
  }),
  mix({ id = "look-southsea-freebooter", name = "Southsea Freebooter", themes = { "pirate", "beach" } }, {
    { 10261, "HEAD",  "Adventurer's Bandana", WORLD_DROP },
    { 5107,  "SHIRT", "Deckhand's Shirt" },
    { 3563,  "LEGS",  "Seafarer's Pantaloons", boss("Large Loch Crocolisk") },
    { 13111, "FEET",  "Sandals of the Insurgent" },
  }),
  mix({ id = "look-privateer-captain", name = "Privateer Captain", themes = { "pirate", "noble" } }, {
    { 7491,  "SHOULDER", "Captain's Shoulderguards", WORLD_DROP },
    { 6795,  "SHIRT",    "White Swashbuckler's Shirt", TAILORING },
    { 3330,  "CHEST",    "Dargol's Hauberk", boss("Captain Dargol") },
    { 7489,  "HANDS",    "Captain's Gauntlets", WORLD_DROP },
    { 7487,  "LEGS",     "Captain's Leggings", WORLD_DROP },
    { 7490,  "FEET",     "Captain's Boots", WORLD_DROP },
  }),
  mix({ id = "look-shipwright", name = "Shipwright", themes = { "pirate", "commoner" } }, {
    { 3342,  "SHIRT", "Captain Sander's Shirt" },
    { 1945,  "HANDS", "Woodworking Gloves", boss("Goblin Woodcarver") },
    { 1943,  "LEGS",  "Goblin Mail Leggings", boss("Goblin Shipbuilder") },
    { 2949,  "FEET",  "Mariner Boots" },
  }),
  mix({ id = "look-tidewater-smuggler", name = "Tidewater Smuggler", themes = { "pirate", "bandit" } }, {
    { 15167, "HEAD",  "Imposing Bandana", WORLD_DROP },
    { 10182, "CHEST", "Swashbuckler's Breastplate", WORLD_DROP },
    { 4509,  "HANDS", "Seawolf Gloves" },
    { 10403, "WAIST", "Blackened Defias Belt", boss("Captain Greenskin", "DM") },
    { 5310,  "LEGS",  "Sea Dog Britches" },
  }),
  mix({ id = "look-tidecaller", name = "Tidecaller", themes = { "beach", "storm" } }, {
    { 13131, "SHOULDER", "Sparkleshell Mantle" },
    { 8346,  "HANDS",    "Gauntlets of the Sea" },
    { 4976,  "LEGS",     "Mistspray Kilt" },
    { 2949,  "FEET",     "Mariner Boots" },
  }),
  mix({ id = "look-island-shaman", name = "Island Shaman", themes = { "beach", "summer", "tribal" } }, {
    { 5819,  "HEAD",  "Sunblaze Coif" },
    { 15400, "WRIST", "Clamshell Bracers" },
    { 4832,  "LEGS",  "Mystic Sarong" },
    { 4139,  "FEET",  "Junglewalker Sandals" },
  }),
  mix({ id = "look-sarong-sunset", name = "Sarong Sunset", themes = { "beach", "summer", "romance" } }, {
    { 10056, "SHIRT", "Orange Mageweave Shirt", TAILORING },
    { 14324, "LEGS",  "Resplendent Sarong" },
    { 14374, "FEET",  "Sanguine Sandals" },
  }),

  -- Summer
  mix({ id = "look-sunlit-farmhand", name = "Sunlit Farmhand", themes = { "summer", "commoner" } }, {
    { 1561,  "CHEST", "Harvester's Robe" },
    { 5606,  "HANDS", "Gardening Gloves" },
    { 4261,  "LEGS",  "Solliden's Trousers", boss("Farmer Solliden") },
    { 2569,  "FEET",  "Linen Boots", TAILORING },
  }),
  mix({ id = "look-bright-summer", name = "Bright Summer Robes", themes = { "summer", "arcane" } }, {
    { 4661,  "SHOULDER", "Bright Mantle" },
    { 3069,  "CHEST",    "Bright Robe" },
    { 3066,  "HANDS",    "Bright Gloves" },
    { 4708,  "WAIST",    "Bright Belt" },
    { 3065,  "FEET",     "Bright Boots" },
  }),
  mix({ id = "look-rose-garden", name = "Rose Garden", themes = { "summer", "romance" } }, {
    { 5274,  "SHOULDER", "Rose Mantle" },
    { 10055, "SHIRT",    "Pink Mageweave Shirt", TAILORING },
    { 6241,  "CHEST",    "White Linen Robe", TAILORING },
    { 983,   "WAIST",    "Red Linen Sash" },
  }),

  -- Autumn
  mix({ id = "look-westfall-harvest", name = "Westfall Harvest", themes = { "autumn", "commoner" } }, {
    { 2575,  "SHIRT", "Red Linen Shirt", TAILORING },
    { 2041,  "CHEST", "Tunic of Westfall" },
    { 9704,  "HANDS", "Rustler Gloves" },
    { 3578,  "LEGS",  "Harvester's Pants" },
  }),
  mix({ id = "look-scarecrow", name = "Scarecrow", themes = { "autumn", "spooky" } }, {
    { 4344,  "SHIRT", "Brown Linen Shirt", TAILORING },
    { 1486,  "CHEST", "Tree Bark Jacket" },
    { 4767,  "HANDS", "Coppercloth Gloves", boss("Dalaran Miner") },
    { 4434,  "LEGS",  "Scarecrow Trousers", boss("Foe Reaper 4000") },
  }),

  -- Storm
  mix({ id = "look-windrunner-skirmisher", name = "Windrunner Skirmisher", themes = { "storm", "ranger" } }, {
    { 13538, "SHOULDER", "Windshrieker Pauldrons", boss("Baroness Anastari", "STRAT") },
    { 12632, "HANDS",    "Storm Gauntlets", BLACKSMITHING },
    { 12978, "WAIST",    "Stormbringer Belt" },
    { 13130, "LEGS",     "Windrunner Legguards" },
    { 13967, "FEET",     "Windreaver Greaves", boss("Kirtonos the Herald", "SCHOLO") },
  }),
  mix({ id = "look-gale-dancer", name = "Gale Dancer", themes = { "storm", "wizard" } }, {
    { 10032, "HEAD",  "Stormcloth Headband", TAILORING },
    { 12462, "CHEST", "Embrace of the Wind Serpent", boss("Shade of Hakkar", "ST") },
    { 11875, "WRIST", "Breezecloud Bracers" },
    { 13170, "LEGS",  "Skyshroud Leggings", boss("Highlord Omokk", "LBRS") },
    { 14428, "FEET",  "Windchaser Footpads", WORLD_DROP },
  }),
  mix({ id = "look-sky-rider", name = "Sky Rider", themes = { "storm", "explorer" } }, {
    { 11874, "SHOULDER", "Clouddrift Mantle" },
    { 9406,  "CHEST",    "Spirewind Fetter" },
    { 5630,  "HANDS",    "Windfelt Gloves" },
    { 13252, "WAIST",    "Cloudrunner Girdle", boss("Quartermaster Zigris", "LBRS") },
    { 9652,  "LEGS",     "Gryphon Rider's Leggings" },
  }),
  mix({ id = "look-thunder-brave", name = "Thunder Brave", themes = { "storm", "tribal" } }, {
    { 6688,  "HEAD",  "Whisperwind Headdress", boss("Earthcaller Halmgar", "RFK") },
    { 6794,  "HANDS", "Stormfire Gauntlets" },
    { 6719,  "WAIST", "Windborne Belt" },
    { 10842, "LEGS",  "Windscale Sarong" },
  }),

  -- Earth
  mix({ id = "look-mountain-guard", name = "Mountain Guard", themes = { "earth", "knight" } }, {
    { 17734, "HEAD",     "Helm of the Mountain", boss("Landslide", "MARA") },
    { 11632, "SHOULDER", "Earthslag Shoulders", boss("Lord Roccor", "BRD") },
    { 9410,  "HANDS",    "Cragfists", boss("Ancient Stone Keeper", "ULDA") },
    { 11703, "WAIST",    "Stonewall Girdle", boss("Grizzle", "BRD") },
    { 17711, "LEGS",     "Elemental Rockridge Leggings", boss("Princess Theradras", "MARA") },
  }),
  mix({ id = "look-rockshard-sentinel", name = "Rockshard Sentinel", themes = { "earth", "tribal" } }, {
    { 9411,  "SHOULDER", "Rockshard Pauldrons", boss("Ancient Stone Keeper", "ULDA") },
    { 7688,  "CHEST",    "Ironspine's Ribcage", boss("Ironspine", "SM") },
    { 17714, "WRIST",    "Bracers of the Stone Princess", boss("Princess Theradras", "MARA") },
    { 17736, "HANDS",    "Rockgrip Gauntlets", boss("Landslide", "MARA") },
  }),
  mix({ id = "look-stoneweaver", name = "Stoneweaver", themes = { "earth", "scholar" } }, {
    { 2624,  "HEAD",     "Thinking Cap", boss("Dustbelcher Shaman") },
    { 13185, "SHOULDER", "Sunderseer Mantle", boss("Crystal Fang", "STRAT") },
    { 4785,  "WAIST",    "Brimstone Belt", boss("Digger Flameforge") },
    { 9407,  "LEGS",     "Stoneweaver Leggings", boss("Ironaya", "ULDA") },
  }),
  mix({ id = "look-deepmine-prospector", name = "Deepmine Prospector", themes = { "earth", "explorer" } }, {
    { 9375,  "HEAD",  "Expert Goldminer's Helmet", boss("Digmaster Shovelphlange") },
    { 2167,  "HANDS", "Foreman's Gloves", boss("Foreman Thistlenettle") },
    { 1934,  "LEGS",  "Stonemason Trousers", boss("Defias Blackguard") },
    { 9382,  "FEET",  "Tromping Miner's Boots", boss("Digmaster Shovelphlange") },
  }),

  -- Commoners
  mix({ id = "look-tavern-brewer", name = "Tavern Brewer", themes = { "commoner" } }, {
    { 16060, "SHIRT", "Common White Shirt" },
    { 10637, "HANDS", "Brewer's Gloves" },
    { 7280,  "LEGS",  "Rugged Leather Pants", LEATHERWORKING },
    { 796,   "FEET",  "Rough Leather Boots", LEATHERWORKING },
  }),

  -- A Forever item set; bosses from Wowhead's Forever tooltips
  mix({ id = "rider-of-the-plaguelands", name = "Rider of the Plaguelands", itemSet = 2130, themes = { "undead" } }, {
    { 284100, "BACK",     "Horseman's Unyielding Shroud", boss("Baron Bloodbane") },
    { 284101, "MAINHAND", "Blade of Senseless Slaughter", boss("Duke Ragereaver") },
  }),
}
