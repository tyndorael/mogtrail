--[[
  Mogtrail - outfits from the dungeons new in Forever. Schema:
  Data/Catalogue.lua.

  No full set from these dungeons is published yet (Krol'dok Battlegear,
  Defias Enforcer's Garb, Violet Sorcerer's Vestments and Rotmender's
  Raiment each have only two known pieces). Until they are, each outfit
  here is a dungeon's drops of one armor type, one piece per slot, so the
  Places view has something to show for every new dungeon.

  Item IDs, names, slots and bosses come from mmonster.co's dungeon guides
  (read 2026-11-27, partly through summaries), so every piece keeps its
  `name`: /mogtrail validate reports a wrong ID, slot or name. Themes are
  guesses from the item names.
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local Source = Catalogue.Source
local boss, quest = Source.boss, Source.quest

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
local function alcaz(npc) return boss(npc, "ALCAZ_PRISON") end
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
  collection({ id = "kroldok-mail", name = "Krol'dok Warplate", armor = "MAIL", themes = { "tribal" } },
    "KROLDOK", {
      { 275006, "HEAD", "Krol'dok Warplate Helmet", kroldok("Nar'gurk") },
      { 274996, "SHOULDER", "Resistance Breaker Spaulder", kroldok("Slavecrusher Grox") },
      { 275005, "CHEST", "Krol'dok Warplate Chest", kroldok("Nar'gurk") },
      { 274997, "WAIST", "Chain of Binding", kroldok("Slavecrusher Grox") },
      { 275003, "FEET", "Worgbinder's Treads", kroldok("War Handler Ashka") },
    }),
  collection({ id = "kroldok-cloth", name = "Krol'dok Stronghold Cloth", armor = "CLOTH", themes = {} },
    "KROLDOK", {
      { 275010, "HEAD", "Strongly Scented Hood", kroldok("Overlord Mugg") },
      { 279860, "WRIST", "Convert's Bindings", quest("Tome of Twilight") },
      { 274999, "LEGS", "Shadecaster's Leggings", kroldok("Twilight Commander Zarmok") },
    }),

  -- Alcaz Prison (48-53)
  collection({ id = "alcaz-mail", name = "Alcaz Prison Mail", armor = "MAIL", themes = { "pirate" } },
    "ALCAZ_PRISON", {
      { 276739, "CHEST", "Cutthroat Chestguard", alcaz("Katerina the Cleaner") },
      { 276736, "WRIST", "Seascale Bracers", alcaz("Tidemistress Ca'zass") },
      { 276733, "HANDS", "Grips of Control", alcaz("Overseer Wrex") },
      { 276742, "WAIST", "Girdle of Extracted Answers", alcaz("The Questioner") },
    }),

  -- Blackmaw Hold (55-60)
  collection({ id = "blackmaw-mail", name = "Blackmaw Hold Mail", armor = "MAIL", themes = { "tribal" } },
    "BLACKMAW_HOLD", {
      { 280058, "HEAD", "Impish Chain Hood", blackmaw("Impaan the Imprisoner") },
      { 280075, "SHOULDER", "Bleak Eye Shoulderplates", blackmaw("Varrox Bleakhoof") },
      { 280073, "CHEST", "Burnished Pridescales", blackmaw("Unbound Spirit") },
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
      { 280010, "WRIST", "Gargantuan Wristguards", shapers("Titanosaur") },
      { 280024, "LEGS", "Legplates of Reinforced Crystal", shapers("Nanaya") },
      { 280017, "FEET", "Octoclaw Chain Boots", shapers("Venomridge") },
    }),
}
