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

--[[
  Crafted families that are not item sets in the game but share a look
  (Shadoweave, Turtle Scale, Ornate Mithril...), one piece per slot, plus
  more crafted item sets: Stormcloth Regalia (a set Forever added; 1972),
  Garb of Thero-shan and the five Zul'Gurub sets. Item IDs, names, slots
  and armor types were read from Wowhead's Forever database (2026-12-03);
  `name` stays on each piece so /mogtrail validate reports a wrong ID.
  The Zul'Gurub sets need materials from that raid, which Forever has not
  announced, so they are marked unannounced.
]]

--- One crafted outfit whose pieces carry names: `pieces` =
--- { { itemID, slot, name }, ... }, every piece made with `profession`.
local function craftedLook(profession)
  local source = crafted(profession)
  return function(outfit, pieces)
    outfit.category = "crafted"
    outfit.tags = outfit.tags or { profession }
    outfit.items = {}
    for index, piece in ipairs(pieces) do
      outfit.items[index] = { id = piece[1], slot = piece[2], name = piece[3], source = source }
    end
    return outfit
  end
end

local tailored = craftedLook("Tailoring")
local leatherworked = craftedLook("Leatherworking")
local smithed = craftedLook("Blacksmithing")

local ZUL_GURUB = "unannounced"

Catalogue.Add {
  tailored({ id = "stormcloth-regalia", name = "Stormcloth Regalia", armor = "CLOTH", itemSet = 1972,
      themes = { "storm" } }, {
    { 10032, "HEAD", "Stormcloth Headband" },
    { 10038, "SHOULDER", "Stormcloth Shoulders" },
    { 10020, "CHEST", "Stormcloth Vest" },
    { 10011, "HANDS", "Stormcloth Gloves" },
    { 10010, "LEGS", "Stormcloth Pants" },
    { 10039, "FEET", "Stormcloth Boots" },
  }),
  leatherworked({ id = "garb-thero-shan", name = "Garb of Thero-shan", armor = "LEATHER", itemSet = 221,
      themes = { "assassin", "explorer" } }, {
    { 7953,  "HEAD", "Mask of Thero-shan" },
    { 7950,  "CHEST", "Armor of Thero-shan" },
    { 7951,  "HANDS", "Hands of Thero-shan" },
    { 7948,  "WAIST", "Girdle of Thero-shan" },
    { 7949,  "LEGS", "Leggings of Thero-shan" },
    { 7952,  "FEET", "Boots of Thero-shan" },
  }),

  -- Zul'Gurub crafted sets (materials from the raid)
  tailored({ id = "bloodvine-garb", name = "Bloodvine Garb", armor = "CLOTH", itemSet = 421,
      status = ZUL_GURUB, themes = { "jungle", "fire" }, tags = { "Tailoring", "Zul'Gurub" } }, {
    { 19682, "CHEST", "Bloodvine Vest" },
    { 19683, "LEGS", "Bloodvine Leggings" },
    { 19684, "FEET", "Bloodvine Boots" },
  }),
  leatherworked({ id = "primal-batskin", name = "Primal Batskin", armor = "LEATHER", itemSet = 441,
      status = ZUL_GURUB, themes = { "jungle", "assassin" }, tags = { "Leatherworking", "Zul'Gurub" } }, {
    { 19685, "CHEST", "Primal Batskin Jerkin" },
    { 19687, "WRIST", "Primal Batskin Bracers" },
    { 19686, "HANDS", "Primal Batskin Gloves" },
  }),
  leatherworked({ id = "blood-tiger-harness", name = "Blood Tiger Harness", armor = "LEATHER", itemSet = 442,
      status = ZUL_GURUB, themes = { "jungle", "tribal" }, tags = { "Leatherworking", "Zul'Gurub" } }, {
    { 19689, "SHOULDER", "Blood Tiger Shoulders" },
    { 19688, "CHEST", "Blood Tiger Breastplate" },
  }),
  smithed({ id = "bloodsoul-embrace", name = "Bloodsoul Embrace", armor = "MAIL", itemSet = 443,
      status = ZUL_GURUB, themes = { "jungle", "tribal" }, tags = { "Blacksmithing", "Zul'Gurub" } }, {
    { 19691, "SHOULDER", "Bloodsoul Shoulders" },
    { 19690, "CHEST", "Bloodsoul Breastplate" },
    { 19692, "HANDS", "Bloodsoul Gauntlets" },
  }),
  smithed({ id = "the-darksoul", name = "The Darksoul", armor = "PLATE", itemSet = 444,
      status = ZUL_GURUB, themes = { "jungle", "shadow" }, tags = { "Blacksmithing", "Zul'Gurub" } }, {
    { 19695, "SHOULDER", "Darksoul Shoulders" },
    { 19693, "CHEST", "Darksoul Breastplate" },
    { 19694, "LEGS", "Darksoul Leggings" },
  }),

  -- Tailoring
  tailored({ id = "tailored-shadoweave", name = "Shadoweave Attire", armor = "CLOTH",
      themes = { "shadow", "spooky" } }, {
    { 10025, "HEAD", "Shadoweave Mask" },
    { 10028, "SHOULDER", "Shadoweave Shoulders" },
    { 10004, "CHEST", "Shadoweave Robe" },
    { 10023, "HANDS", "Shadoweave Gloves" },
    { 10002, "LEGS", "Shadoweave Pants" },
    { 10031, "FEET", "Shadoweave Boots" },
  }),
  tailored({ id = "tailored-black-mageweave", name = "Black Mageweave Attire", armor = "CLOTH",
      themes = { "shadow", "wizard" } }, {
    { 10024, "HEAD", "Black Mageweave Headband" },
    { 10027, "SHOULDER", "Black Mageweave Shoulders" },
    { 9998,  "CHEST", "Black Mageweave Vest" },
    { 10003, "HANDS", "Black Mageweave Gloves" },
    { 9999,  "LEGS", "Black Mageweave Leggings" },
    { 10026, "FEET", "Black Mageweave Boots" },
  }),
  tailored({ id = "tailored-red-mageweave", name = "Red Mageweave Attire", armor = "CLOTH",
      themes = { "fire", "festive" } }, {
    { 10033, "HEAD", "Red Mageweave Headband" },
    { 10029, "SHOULDER", "Red Mageweave Shoulders" },
    { 10007, "CHEST", "Red Mageweave Vest" },
    { 10018, "HANDS", "Red Mageweave Gloves" },
    { 10009, "LEGS", "Red Mageweave Pants" },
  }),
  tailored({ id = "tailored-crimson-silk", name = "Crimson Silk Attire", armor = "CLOTH",
      themes = { "fire", "romance" } }, {
    { 7059,  "SHOULDER", "Crimson Silk Shoulders" },
    { 7058,  "CHEST", "Crimson Silk Vest" },
    { 7064,  "HANDS", "Crimson Silk Gloves" },
    { 7055,  "WAIST", "Crimson Silk Belt" },
    { 7062,  "LEGS", "Crimson Silk Pantaloons" },
  }),
  tailored({ id = "tailored-azure-silk", name = "Azure Silk Attire", armor = "CLOTH",
      themes = { "frost", "arcane" } }, {
    { 7048,  "HEAD", "Azure Silk Hood" },
    { 4324,  "CHEST", "Azure Silk Vest" },
    { 4319,  "HANDS", "Azure Silk Gloves" },
    { 7052,  "WAIST", "Azure Silk Belt" },
    { 7046,  "LEGS", "Azure Silk Pants" },
  }),
  tailored({ id = "tailored-dreamweave", name = "Dreamweave Attire", armor = "CLOTH",
      themes = { "nature", "arcane" } }, {
    { 10041, "HEAD", "Dreamweave Circlet" },
    { 10021, "CHEST", "Dreamweave Vest" },
    { 10019, "HANDS", "Dreamweave Gloves" },
  }),
  tailored({ id = "tailored-cindercloth", name = "Cindercloth Attire", armor = "CLOTH",
      themes = { "fire" } }, {
    { 14042, "CHEST", "Cindercloth Vest" },
    { 14043, "HANDS", "Cindercloth Gloves" },
    { 12256, "LEGS", "Cindercloth Leggings" },
    { 10044, "FEET", "Cindercloth Boots" },
  }),
  tailored({ id = "tailored-runecloth", name = "Runecloth Attire", armor = "CLOTH",
      themes = { "arcane", "scholar" } }, {
    { 13866, "HEAD", "Runecloth Headband" },
    { 13867, "SHOULDER", "Runecloth Shoulders" },
    { 13857, "CHEST", "Runecloth Tunic" },
    { 13863, "HANDS", "Runecloth Gloves" },
    { 13856, "WAIST", "Runecloth Belt" },
    { 13865, "LEGS", "Runecloth Pants" },
    { 13864, "FEET", "Runecloth Boots" },
  }),
  tailored({ id = "tailored-frostweave", name = "Frostweave Attire", armor = "CLOTH",
      themes = { "frost", "winter" } }, {
    { 13869, "CHEST", "Frostweave Tunic" },
    { 13870, "HANDS", "Frostweave Gloves" },
    { 13871, "LEGS", "Frostweave Pants" },
  }),
  tailored({ id = "tailored-felcloth", name = "Felcloth Attire", armor = "CLOTH",
      themes = { "fel", "shadow", "cultist" } }, {
    { 14111, "HEAD", "Felcloth Hood" },
    { 14112, "SHOULDER", "Felcloth Shoulders" },
    { 14106, "CHEST", "Felcloth Robe" },
    { 18407, "HANDS", "Felcloth Gloves" },
    { 14107, "LEGS", "Felcloth Pants" },
    { 14108, "FEET", "Felcloth Boots" },
  }),
  tailored({ id = "tailored-mooncloth", name = "Mooncloth Attire", armor = "CLOTH",
      themes = { "holy", "arcane" } }, {
    { 14140, "HEAD", "Mooncloth Circlet" },
    { 14139, "SHOULDER", "Mooncloth Shoulders" },
    { 14138, "CHEST", "Mooncloth Vest" },
    { 18409, "HANDS", "Mooncloth Gloves" },
    { 14137, "LEGS", "Mooncloth Leggings" },
    { 15802, "FEET", "Mooncloth Boots" },
  }),
  tailored({ id = "tailored-ghostweave", name = "Ghostweave Attire", armor = "CLOTH",
      themes = { "spooky", "undead" } }, {
    { 14141, "CHEST", "Ghostweave Vest" },
    { 14142, "HANDS", "Ghostweave Gloves" },
    { 14143, "WAIST", "Ghostweave Belt" },
    { 14144, "LEGS", "Ghostweave Pants" },
  }),
  tailored({ id = "tailored-wizardweave", name = "Wizardweave Attire", armor = "CLOTH",
      themes = { "wizard", "arcane" } }, {
    { 14130, "HEAD", "Wizardweave Turban" },
    { 14128, "CHEST", "Wizardweave Robe" },
    { 14132, "LEGS", "Wizardweave Leggings" },
  }),
  tailored({ id = "tailored-brightcloth", name = "Brightcloth Attire", armor = "CLOTH",
      themes = { "holy", "summer" } }, {
    { 14100, "CHEST", "Brightcloth Robe" },
    { 14101, "HANDS", "Brightcloth Gloves" },
    { 14104, "LEGS", "Brightcloth Pants" },
  }),

  -- Leatherworking
  leatherworked({ id = "lw-turtle-scale", name = "Turtle Scale Armor", armor = "MAIL",
      themes = { "beach", "nature" } }, {
    { 8191,  "HEAD", "Turtle Scale Helm" },
    { 8189,  "CHEST", "Turtle Scale Breastplate" },
    { 8198,  "WRIST", "Turtle Scale Bracers" },
    { 8187,  "HANDS", "Turtle Scale Gloves" },
    { 8185,  "LEGS", "Turtle Scale Leggings" },
  }),
  leatherworked({ id = "lw-murloc-scale", name = "Murloc Scale Armor", armor = "LEATHER",
      themes = { "beach" } }, {
    { 5781,  "CHEST", "Murloc Scale Breastplate" },
    { 5783,  "WRIST", "Murloc Scale Bracers" },
    { 5780,  "WAIST", "Murloc Scale Belt" },
  }),
  leatherworked({ id = "lw-frostsaber", name = "Frostsaber Armor", armor = "LEATHER",
      themes = { "winter", "frost" } }, {
    { 15068, "CHEST", "Frostsaber Tunic" },
    { 15070, "HANDS", "Frostsaber Gloves" },
    { 15069, "LEGS", "Frostsaber Leggings" },
    { 15071, "FEET", "Frostsaber Boots" },
  }),
  leatherworked({ id = "lw-chimeric", name = "Chimeric Armor", armor = "LEATHER",
      themes = { "ranger", "nature" } }, {
    { 15075, "CHEST", "Chimeric Vest" },
    { 15074, "HANDS", "Chimeric Gloves" },
    { 15072, "LEGS", "Chimeric Leggings" },
    { 15073, "FEET", "Chimeric Boots" },
  }),
  leatherworked({ id = "lw-heavy-scorpid", name = "Heavy Scorpid Armor", armor = "MAIL",
      themes = { "desert" } }, {
    { 15080, "HEAD", "Heavy Scorpid Helm" },
    { 15081, "SHOULDER", "Heavy Scorpid Shoulders" },
    { 15076, "CHEST", "Heavy Scorpid Vest" },
    { 15077, "WRIST", "Heavy Scorpid Bracers" },
    { 15078, "HANDS", "Heavy Scorpid Gauntlet" },
    { 15082, "WAIST", "Heavy Scorpid Belt" },
    { 15079, "LEGS", "Heavy Scorpid Leggings" },
  }),
  leatherworked({ id = "lw-tough-scorpid", name = "Tough Scorpid Armor", armor = "MAIL",
      themes = { "desert", "barbarian" } }, {
    { 8208,  "HEAD", "Tough Scorpid Helm" },
    { 8207,  "SHOULDER", "Tough Scorpid Shoulders" },
    { 8203,  "CHEST", "Tough Scorpid Breastplate" },
    { 8205,  "WRIST", "Tough Scorpid Bracers" },
    { 8204,  "HANDS", "Tough Scorpid Gloves" },
    { 8206,  "LEGS", "Tough Scorpid Leggings" },
    { 8209,  "FEET", "Tough Scorpid Boots" },
  }),
  leatherworked({ id = "lw-nightscape", name = "Nightscape Armor", armor = "LEATHER",
      themes = { "assassin", "shadow" } }, {
    { 8176,  "HEAD", "Nightscape Headband" },
    { 8192,  "SHOULDER", "Nightscape Shoulders" },
    { 8175,  "CHEST", "Nightscape Tunic" },
    { 8193,  "LEGS", "Nightscape Pants" },
    { 8197,  "FEET", "Nightscape Boots" },
  }),
  leatherworked({ id = "lw-wild-leather", name = "Wild Leather Armor", armor = "LEATHER",
      themes = { "nature", "tribal" } }, {
    { 8214,  "HEAD", "Wild Leather Helmet" },
    { 8210,  "SHOULDER", "Wild Leather Shoulders" },
    { 8211,  "CHEST", "Wild Leather Vest" },
    { 8212,  "LEGS", "Wild Leather Leggings" },
    { 8213,  "FEET", "Wild Leather Boots" },
  }),
  leatherworked({ id = "lw-wicked-leather", name = "Wicked Leather Armor", armor = "LEATHER",
      themes = { "shadow", "spooky" } }, {
    { 15086, "HEAD", "Wicked Leather Headband" },
    { 15085, "CHEST", "Wicked Leather Armor" },
    { 15084, "WRIST", "Wicked Leather Bracers" },
    { 15083, "HANDS", "Wicked Leather Gauntlets" },
    { 15088, "WAIST", "Wicked Leather Belt" },
    { 15087, "LEGS", "Wicked Leather Pants" },
  }),
  leatherworked({ id = "lw-runic-leather", name = "Runic Leather Armor", armor = "LEATHER",
      themes = { "arcane" } }, {
    { 15094, "HEAD", "Runic Leather Headband" },
    { 15096, "SHOULDER", "Runic Leather Shoulders" },
    { 15090, "CHEST", "Runic Leather Armor" },
    { 15092, "WRIST", "Runic Leather Bracers" },
    { 15091, "HANDS", "Runic Leather Gauntlets" },
    { 15093, "WAIST", "Runic Leather Belt" },
    { 15095, "LEGS", "Runic Leather Pants" },
  }),
  leatherworked({ id = "lw-living", name = "Living Armor", armor = "LEATHER",
      themes = { "nature" } }, {
    { 15061, "SHOULDER", "Living Shoulders" },
    { 15059, "CHEST", "Living Breastplate" },
    { 15060, "LEGS", "Living Leggings" },
  }),
  leatherworked({ id = "lw-warbear", name = "Warbear Armor", armor = "LEATHER",
      themes = { "barbarian", "winter" } }, {
    { 15064, "CHEST", "Warbear Harness" },
    { 15065, "LEGS", "Warbear Woolies" },
  }),
  leatherworked({ id = "lw-big-voodoo", name = "Big Voodoo Garb", armor = "LEATHER",
      themes = { "jungle", "tribal" } }, {
    { 8201,  "HEAD", "Big Voodoo Mask" },
    { 8200,  "CHEST", "Big Voodoo Robe" },
    { 8202,  "LEGS", "Big Voodoo Pants" },
  }),
  leatherworked({ id = "lw-barbaric", name = "Barbaric Leathers", armor = "LEATHER",
      themes = { "barbarian", "tribal" } }, {
    { 5964,  "SHOULDER", "Barbaric Shoulders" },
    { 5739,  "CHEST", "Barbaric Harness" },
    { 4254,  "HANDS", "Barbaric Gloves" },
    { 4264,  "WAIST", "Barbaric Belt" },
    { 5963,  "LEGS", "Barbaric Leggings" },
  }),
  leatherworked({ id = "lw-hillman", name = "Hillman's Leathers", armor = "LEATHER",
      themes = { "autumn", "commoner" } }, {
    { 4251,  "SHOULDER", "Hillman's Shoulders" },
    { 4244,  "CHEST", "Hillman's Leather Vest" },
    { 4247,  "HANDS", "Hillman's Leather Gloves" },
    { 4250,  "WAIST", "Hillman's Belt" },
  }),
  leatherworked({ id = "lw-dark-leather", name = "Dark Leather Armor", armor = "LEATHER",
      themes = { "assassin", "autumn" } }, {
    { 4252,  "SHOULDER", "Dark Leather Shoulders" },
    { 2317,  "CHEST", "Dark Leather Tunic" },
    { 4248,  "HANDS", "Dark Leather Gloves" },
    { 4249,  "WAIST", "Dark Leather Belt" },
    { 5961,  "LEGS", "Dark Leather Pants" },
  }),
  leatherworked({ id = "lw-guardian", name = "Guardian Leathers", armor = "LEATHER",
      themes = { "ranger", "autumn" } }, {
    { 4256,  "CHEST", "Guardian Armor" },
    { 4260,  "WRIST", "Guardian Leather Bracers" },
    { 5966,  "HANDS", "Guardian Gloves" },
    { 4258,  "WAIST", "Guardian Belt" },
    { 5962,  "LEGS", "Guardian Pants" },
  }),
  leatherworked({ id = "lw-dusky", name = "Dusky Leathers", armor = "LEATHER",
      themes = { "autumn", "shadow" } }, {
    { 7374,  "CHEST", "Dusky Leather Armor" },
    { 7378,  "WRIST", "Dusky Bracers" },
    { 7387,  "WAIST", "Dusky Belt" },
    { 7373,  "LEGS", "Dusky Leather Leggings" },
    { 7390,  "FEET", "Dusky Boots" },
  }),

  -- Blacksmithing
  smithed({ id = "bs-ornate-mithril", name = "Ornate Mithril Plate", armor = "PLATE",
      themes = { "knight", "noble" } }, {
    { 7937,  "HEAD", "Ornate Mithril Helm" },
    { 7928,  "SHOULDER", "Ornate Mithril Shoulders" },
    { 7935,  "CHEST", "Ornate Mithril Breastplate" },
    { 7927,  "HANDS", "Ornate Mithril Gloves" },
    { 7926,  "LEGS", "Ornate Mithril Pants" },
    { 7936,  "FEET", "Ornate Mithril Boots" },
  }),
  smithed({ id = "bs-heavy-mithril", name = "Heavy Mithril Plate", armor = "PLATE",
      themes = { "knight" } }, {
    { 7934,  "HEAD", "Heavy Mithril Helm" },
    { 7918,  "SHOULDER", "Heavy Mithril Shoulder" },
    { 7930,  "CHEST", "Heavy Mithril Breastplate" },
    { 7919,  "HANDS", "Heavy Mithril Gauntlet" },
    { 7921,  "LEGS", "Heavy Mithril Pants" },
    { 7933,  "FEET", "Heavy Mithril Boots" },
  }),
  smithed({ id = "bs-thorium", name = "Thorium Plate", armor = "PLATE",
      themes = { "knight", "earth" } }, {
    { 12410, "HEAD", "Thorium Helm" },
    { 12405, "CHEST", "Thorium Armor" },
    { 12408, "WRIST", "Thorium Bracers" },
    { 12406, "WAIST", "Thorium Belt" },
    { 12414, "LEGS", "Thorium Leggings" },
    { 12409, "FEET", "Thorium Boots" },
  }),
  smithed({ id = "bs-enchanted-thorium", name = "Enchanted Thorium Plate", armor = "PLATE",
      themes = { "arcane", "knight" } }, {
    { 12620, "HEAD", "Enchanted Thorium Helm" },
    { 12618, "CHEST", "Enchanted Thorium Breastplate" },
    { 12619, "LEGS", "Enchanted Thorium Leggings" },
  }),
  smithed({ id = "bs-radiant", name = "Radiant Mail", armor = "MAIL",
      themes = { "holy", "fire" } }, {
    { 12417, "HEAD", "Radiant Circlet" },
    { 12415, "CHEST", "Radiant Breastplate" },
    { 12418, "HANDS", "Radiant Gloves" },
    { 12416, "WAIST", "Radiant Belt" },
    { 12420, "LEGS", "Radiant Leggings" },
    { 12419, "FEET", "Radiant Boots" },
  }),
  smithed({ id = "bs-golden-scale", name = "Golden Scale Mail", armor = "MAIL",
      themes = { "noble", "desert" } }, {
    { 3837,  "HEAD", "Golden Scale Coif" },
    { 3841,  "SHOULDER", "Golden Scale Shoulders" },
    { 3845,  "CHEST", "Golden Scale Cuirass" },
    { 6040,  "WRIST", "Golden Scale Bracers" },
    { 9366,  "HANDS", "Golden Scale Gauntlets" },
    { 3843,  "LEGS", "Golden Scale Leggings" },
    { 3847,  "FEET", "Golden Scale Boots" },
  }),
  smithed({ id = "bs-green-iron", name = "Green Iron Mail", armor = "MAIL",
      themes = { "nature", "knight" } }, {
    { 3836,  "HEAD", "Green Iron Helm" },
    { 3840,  "SHOULDER", "Green Iron Shoulders" },
    { 3844,  "CHEST", "Green Iron Hauberk" },
    { 3835,  "WRIST", "Green Iron Bracers" },
    { 3485,  "HANDS", "Green Iron Gauntlets" },
    { 3842,  "LEGS", "Green Iron Leggings" },
    { 3484,  "FEET", "Green Iron Boots" },
  }),
  smithed({ id = "bs-barbaric-iron", name = "Barbaric Iron Mail", armor = "MAIL",
      themes = { "barbarian" } }, {
    { 7915,  "HEAD", "Barbaric Iron Helm" },
    { 7913,  "SHOULDER", "Barbaric Iron Shoulders" },
    { 7914,  "CHEST", "Barbaric Iron Breastplate" },
    { 7917,  "HANDS", "Barbaric Iron Gloves" },
    { 7916,  "FEET", "Barbaric Iron Boots" },
  }),
  smithed({ id = "bs-silvered-bronze", name = "Silvered Bronze Mail", armor = "MAIL",
      themes = { "knight" } }, {
    { 3481,  "SHOULDER", "Silvered Bronze Shoulders" },
    { 2869,  "CHEST", "Silvered Bronze Breastplate" },
    { 3483,  "HANDS", "Silvered Bronze Gauntlets" },
    { 10423, "LEGS", "Silvered Bronze Leggings" },
    { 3482,  "FEET", "Silvered Bronze Boots" },
  }),
}
