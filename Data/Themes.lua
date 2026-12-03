--[[
  Mogtrail - themes: ways to browse outfits by look rather than by source.

  Schema
  ------
  { key = "beach", group = "season" | "style" | "element",
    name = L.THEME_BEACH, icon = "Interface\\Icons\\..." }

  Outfits opt in with `themes = { "beach", "summer" }`. Order here is the
  display order. Icons are unverified in the Forever client; a missing one
  shows the question mark, nothing breaks.
]]
local _, ns = ...

local L = ns.L

local function theme(key, group, icon)
  return { key = key, group = group, name = L["THEME_" .. key:upper()], icon = "Interface\\Icons\\" .. icon }
end

ns.Data.Themes = {
  -- Seasons and places
  theme("beach", "season", "INV_Misc_Fish_02"),
  theme("summer", "season", "Spell_Fire_SunKey"),
  theme("autumn", "season", "INV_Misc_Herb_19"),
  theme("winter", "season", "Spell_Frost_FrostNova"),
  theme("spooky", "season", "INV_Misc_Bag_28_Halloween"),
  theme("festive", "season", "INV_Holiday_Christmas_Present_01"),
  theme("desert", "season", "INV_Misc_Dust_02"),
  theme("jungle", "season", "Ability_Hunter_Pet_Raptor"),
  theme("romance", "season", "INV_Chest_Cloth_04"),

  -- Styles
  theme("noble", "style", "INV_Crown_01"),
  theme("knight", "style", "INV_Shield_06"),
  theme("pirate", "style", "INV_Misc_Bandana_03"),
  theme("tribal", "style", "Spell_Nature_BloodLust"),
  theme("assassin", "style", "Ability_Stealth"),
  theme("ranger", "style", "Ability_Marksmanship"),
  theme("scholar", "style", "INV_Misc_Book_09"),
  theme("commoner", "style", "INV_Shirt_Grey_01"),
  theme("wizard", "style", "INV_Helmet_15"),
  theme("bandit", "style", "INV_Helmet_30"),
  theme("barbarian", "style", "INV_Helmet_03"),
  theme("explorer", "style", "INV_Helmet_50"),
  theme("tinker", "style", "INV_Helmet_47"),
  theme("cultist", "style", "INV_Helmet_27"),

  -- Elements and powers
  theme("fire", "element", "Spell_Fire_FlameBolt"),
  theme("nature", "element", "Spell_Nature_Regeneration"),
  theme("storm", "element", "Spell_Nature_Lightning"),
  theme("arcane", "element", "Spell_Holy_MagicalSentry"),
  theme("holy", "element", "Spell_Holy_HolyBolt"),
  theme("fel", "element", "Spell_Shadow_SummonImp"),
  theme("undead", "element", "Spell_Shadow_RaiseDead"),
  theme("shadow", "element", "Spell_Shadow_ShadowBolt"),
  theme("frost", "element", "Spell_Frost_FrostBolt02"),
  theme("earth", "element", "Spell_Nature_StoneSkinTotem"),
}

-- [key] = theme, for lookups.
ns.Data.ThemesByKey = {}
for _, entry in ipairs(ns.Data.Themes) do
  ns.Data.ThemesByKey[entry.key] = entry
end
