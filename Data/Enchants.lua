--[[
  Mogtrail - weapon enchants that glow, one entry per distinct glow.

  Schema
  ------
  { id = 1900,                          -- enchant ID (third part of an item link)
    icon = "Interface\\Icons\\...",
    temporary = true,                   -- poisons, oils, shaman weapons; nil: enchanting
    names = { "Crusader", ... },        -- every enchant with this glow, best known first
    twoHanded = { "Mighty Healing Power" } } -- the same, for two-handed weapons only

  Read 2026-12-03 from the client's own tables, build 1.60.1.71139
  (SpellItemEnchantment: enchants with the same ItemVisual glow alike; those
  with none are left out). Season of Discovery leftovers are left out too.
]]
local _, ns = ...

local function glow(id, icon, data)
  data.id, data.icon = id, "Interface\\Icons\\" .. icon
  return data
end

ns.Data.Enchants = {
  glow(1900, "Spell_Holy_BlessingOfStrength", {
    names = { "Crusader", "Healing Power" }, twoHanded = { "Mighty Healing Power" },
  }),
  glow(803, "Spell_Fire_Immolation", { names = { "Fiery Weapon", "Demonslaying" } }),
  glow(1898, "Spell_Shadow_LifeDrain02", {
    names = { "Lifestealing", "Spell Power" }, twoHanded = { "Mighty Spell Power" },
  }),
  glow(1899, "Spell_Shadow_RaiseDead", { names = { "Unholy Weapon", "Shadow Oil" } }),
  glow(1894, "Spell_Frost_FrostShock", { names = { "Icy Chill" } }),
  glow(2564, "Spell_Nature_Strength", { names = { "Agility", "Strength" }, twoHanded = { "Lesser Strength" } }),
  glow(2568, "Spell_Holy_MagicalSentry", {
    names = { "Mighty Intellect", "Mighty Spirit" }, twoHanded = { "Major Intellect", "Major Spirit" },
  }),
  glow(1896, "INV_Axe_09", { names = {}, twoHanded = { "Superior Impact" } }),
  glow(1897, "INV_Sword_04", {
    names = { "Superior Striking", "Greater Striking" },
    twoHanded = { "Greater Impact", "Impact", "Lesser Impact", "Minor Impact" },
  }),
  glow(943, "INV_Mace_01", { names = { "Striking" } }),
  glow(853, "Ability_Druid_FerociousBite", {
    names = { "Lesser Beastslayer", "Minor Beastslayer", "Lesser Elemental Slayer" },
  }),

  glow(1669, "Spell_Nature_Cyclone", { temporary = true, names = { "Windfury Weapon" } }),
  glow(1666, "Spell_Fire_FlameTounge", { temporary = true, names = { "Flametongue Weapon" } }),
  glow(1668, "Spell_Frost_FrostBrand", { temporary = true, names = { "Frostbrand Weapon" } }),
  glow(1664, "Spell_Nature_RockBiter", { temporary = true, names = { "Rockbiter Weapon" } }),
  glow(323, "Ability_Poisons", {
    temporary = true,
    names = { "Instant Poison", "Deadly Poison", "Crippling Poison", "Mind-numbing Poison", "Wound Poison" },
  }),
  glow(26, "INV_Potion_20", { temporary = true, names = { "Frost Oil" } }),
  glow(2506, "INV_Stone_SharpeningStone_01", {
    temporary = true,
    names = {
      "Elemental Sharpening Stone", "Heavy Sharpening Stone", "Coarse Sharpening Stone", "Rough Sharpening Stone",
    },
  }),
}

-- Weapons shown when the player has none of that kind on.
ns.Data.SampleWeapons = {
  oneHanded = 2244,  -- Krol Blade
  twoHanded = 12784, -- Arcanite Reaper
}
