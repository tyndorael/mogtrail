--[[
  Mogtrail - outfits from the dungeons new in Forever. Schema:
  Data/Catalogue.lua.

  Four dungeons have a real item set: two pieces from bosses, three from
  trash (bosses from Wowhead's Forever tooltips, trash from
  conquestcapped.com and warcraft.wiki.gg, 2026-12-04). Every other outfit
  here is a dungeon's drops of one armor type, one piece per slot, so the
  Places view has something to show for every new dungeon.

  Item IDs, names, slots and bosses come from mmonster.co's dungeon guides
  (read 2026-11-27, partly through summaries), so every piece keeps its
  `name`: /mogtrail validate reports a wrong ID, slot or name. Themes are
  guesses from the item names.

  Armor types are the client's: the guides listed several plate pieces as
  mail, and validate caught them (2026-11-27). An outfit needs at least
  three pieces, so Alcaz Prison (two mail, two plate) has none yet, and a
  few plate pieces are left out: Bleak Eye Shoulderplates and Burnished
  Pridescales (Blackmaw Hold), Gargantuan Wristguards and Legplates of
  Reinforced Crystal (Shaper's Terrace), Grips of Control and Girdle of
  Extracted Answers (Alcaz Prison).
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local Source = Catalogue.Source
local boss, quest, trash = Source.boss, Source.quest, Source.trash

--- One dungeon collection. `pieces` = { { itemID, slot, name, source } }.
local function collection(outfit, place, pieces)
  outfit.category = "dungeon"
  outfit.tags = { ns.Data.Instances[place].name, "Forever dungeon" }
  outfit.items = {}
  for index, piece in ipairs(pieces) do
    outfit.items[index] = { id = piece[1], slot = piece[2], name = piece[3], source = piece[4] }
  end
  return outfit
end

local function thanes(npc) return boss(npc, "HALL_OF_THANES") end
local function excavation(npc) return boss(npc, "EXCAVATION_SITE") end
local function kroldok(npc) return boss(npc, "KROLDOK") end
local function blackmaw(npc) return boss(npc, "BLACKMAW_HOLD") end
local function shapers(npc) return boss(npc, "SHAPERS_TERRACE") end

Catalogue.Add {
  -- Hall of Thanes (13-18)
  collection({ id = "thanes-mail", name = "Hall of Thanes Mail", armor = "MAIL", themes = {} },
    "HALL_OF_THANES", {
      { 271098, "CHEST", "Golemguard Chest", thanes("Plunder") },
      { 280095, "WRIST", "Cryptwalker Bracers", quest("The Restless Dead") },
      { 270230, "WAIST", "Kindlegem Girdle", thanes("Magmatus") },
      { 270229, "FEET", "Treads of the Protector Golem", thanes("Plunder") },
    }),
  collection({ id = "thanes-leather", name = "Hall of Thanes Leather", armor = "LEATHER", themes = {} },
    "HALL_OF_THANES", {
      { 270231, "HANDS", "Flamefist Grips", thanes("Magmatus") },
      { 279897, "WAIST", "Dusty Belt", quest("The Restless Dead") },
      { 270260, "LEGS", "Direhammer Leggings", thanes("Durgen Dirgehammer") },
    }),
  collection({ id = "thanes-cloth", name = "Hall of Thanes Cloth", armor = "CLOTH", themes = { "undead" } },
    "HALL_OF_THANES", {
      { 270261, "CHEST", "Robes of the Disgraced Thane", thanes("Durgen Dirgehammer") },
      { 271096, "WRIST", "Aetherwisp Bracers", thanes("Faldrim Anvilmar") },
      { 280096, "HANDS", "Tomb Robber's Gloves", quest("Important Heirlooms") },
    }),

  -- Excavation Site: Wetlands (24-29)
  collection({ id = "excavation-mail", name = "Excavation Site Mail", armor = "MAIL", themes = {} },
    "EXCAVATION_SITE", {
      { 273028, "SHOULDER", "Reliquary Mantle", excavation("Relic Guardian") },
      { 273023, "WAIST", "Saltscale Girdle", excavation("Saltspine") },
      { 273025, "FEET", "Raptorclaw Greaves", excavation("Shadetooth") },
    }),

  -- Krol'dok Stronghold (40-45)
  -- The helmet and chest are also in Krol'dok Battlegear (below).
  collection({ id = "kroldok-plate", name = "Krol'dok Warplate", armor = "PLATE", themes = { "tribal" } },
    "KROLDOK", {
      { 275006, "HEAD", "Krol'dok Warplate Helmet", kroldok("Nar'gurk") },
      { 275005, "CHEST", "Krol'dok Warplate Chest", kroldok("Nar'gurk") },
      { 275003, "FEET", "Worgbinder's Treads", kroldok("War Handler Ashka") },
    }),
  collection({ id = "kroldok-cloth", name = "Krol'dok Stronghold Cloth", armor = "CLOTH", themes = {} },
    "KROLDOK", {
      { 275010, "HEAD", "Strongly Scented Hood", kroldok("Overlord Mugg") },
      { 279860, "WRIST", "Convert's Bindings", quest("Tome of Twilight") },
      { 274999, "LEGS", "Shadecaster's Leggings", kroldok("Twilight Commander Zarmok") },
    }),

  -- Blackmaw Hold (55-60)
  collection({ id = "blackmaw-mail", name = "Blackmaw Hold Mail", armor = "MAIL", themes = { "tribal" } },
    "BLACKMAW_HOLD", {
      { 280058, "HEAD", "Impish Chain Hood", blackmaw("Impaan the Imprisoner") },
      { 280069, "WRIST", "Shamanic Wristguards", blackmaw("Elder Shaman Bloodmane") },
      { 280067, "WAIST", "Blackmaw Chain Belt", blackmaw("Blackmaw Behemoth") },
    }),
  collection({ id = "blackmaw-leather", name = "Blackmaw Hold Leather", armor = "LEATHER", themes = { "tribal" } },
    "BLACKMAW_HOLD", {
      { 280076, "HEAD", "Horns of Varrox", blackmaw("Varrox Bleakhoof") },
      { 280064, "HANDS", "Withering Grips", blackmaw("Withermaw") },
      { 280070, "WAIST", "Veilpiercer Girdle", blackmaw("Elder Shaman Bloodmane") },
    }),
  collection({ id = "blackmaw-cloth", name = "Blackmaw Hold Cloth", armor = "CLOTH", themes = { "fel" } },
    "BLACKMAW_HOLD", {
      { 280072, "HEAD", "Cowl of Dark Ambition", blackmaw("Unbound Spirit") },
      { 280057, "CHEST", "Robes of Dark Summons", blackmaw("Impaan the Imprisoner") },
      { 280066, "LEGS", "Trousers of the Ebon Giant", blackmaw("Blackmaw Behemoth") },
    }),

  -- Shaper's Terrace (58-60)
  collection({ id = "shapers-mail", name = "Shaper's Terrace Mail", armor = "MAIL", themes = { "tribal", "nature" } },
    "SHAPERS_TERRACE", {
      { 280019, "HEAD", "Dinofrill Casque", shapers("Thunderhoof") },
      { 279904, "SHOULDER", "Crystalline Pauldrons", quest("Crystalline Elements") },
      { 280017, "FEET", "Octoclaw Chain Boots", shapers("Venomridge") },
    }),
}

-- Item sets
Catalogue.Add {
  collection({ id = "rotmender", name = "Rotmender's Raiment", armor = "CLOTH",
      itemSet = 2133, themes = { "undead" } },
    "RUINS_LORDAERON", {
      { 286978, "CHEST", "Rotmender's Garb", trash("RUINS_LORDAERON") },
      { 286979, "HANDS", "Rotmender's Gloves", trash("RUINS_LORDAERON") },
      { 286980, "WAIST", "Rotmender's Sash", trash("RUINS_LORDAERON") },
      { 271207, "LEGS", "Rotmender's Leggings", boss("The Abandoned", "RUINS_LORDAERON") },
      { 271214, "FEET", "Rotmender's Treads", boss("Rath'mael", "RUINS_LORDAERON") },
    }),
  collection({ id = "violet-sorcerer", name = "Violet Sorcerer's Vestments", armor = "CLOTH",
      itemSet = 2134, themes = { "arcane" } },
    "DALARAN", {
      { 273051, "SHOULDER", "Violet Sorcerer's Mantle", boss("Shade of the Archmage", "DALARAN") },
      { 273044, "CHEST", "Violet Sorcerer's Robes", boss("Arcanic Enigma", "DALARAN") },
      { 286989, "HANDS", "Violet Sorcerer's Wraps", trash("DALARAN") },
      { 286988, "LEGS", "Violet Sorcerer's Leggings", trash("DALARAN") },
      { 286987, "FEET", "Violet Sorcerer's Sandals", trash("DALARAN") },
    }),
  collection({ id = "kroldok-battlegear", name = "Krol'dok Battlegear", armor = "PLATE",
      itemSet = 2135, themes = { "tribal" } },
    "KROLDOK", {
      { 275006, "HEAD", "Krol'dok Warplate Helmet", boss("Nar'gurk", "KROLDOK") },
      { 287014, "SHOULDER", "Krol'dok Warplate Pauldrons", trash("KROLDOK") },
      { 275005, "CHEST", "Krol'dok Warplate Chest", boss("Nar'gurk", "KROLDOK") },
      { 287012, "HANDS", "Krol'dok Warplate Gauntlets", trash("KROLDOK") },
      { 287013, "LEGS", "Krol'dok Warplate Legplates", trash("KROLDOK") },
    }),
  collection({ id = "defias-enforcer", name = "Defias Enforcer's Garb", armor = "LEATHER",
      itemSet = 2136, themes = { "bandit" } },
    "ALCAZ_PRISON", {
      { 287019, "HEAD", "Defias Enforcer's Mask", trash("ALCAZ_PRISON") },
      { 276741, "SHOULDER", "Defias Enforcer's Shoulderpads", boss("The Questioner", "ALCAZ_PRISON") },
      { 287020, "CHEST", "Defias Enforcer's Chest", trash("ALCAZ_PRISON") },
      { 276746, "LEGS", "Defias Enforcer's Legguards", boss("Blazeroar", "ALCAZ_PRISON") },
      { 287021, "FEET", "Defias Enforcer's Prowlers", trash("ALCAZ_PRISON") },
    }),
}
