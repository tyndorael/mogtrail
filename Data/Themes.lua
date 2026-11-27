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

  -- Styles
  theme("noble", "style", "INV_Crown_01"),
  theme("knight", "style", "INV_Shield_06"),
  theme("pirate", "style", "INV_Misc_Bandana_03"),
  theme("tribal", "style", "Spell_Nature_BloodLust"),
  theme("assassin", "style", "Ability_Stealth"),
  theme("ranger", "style", "Ability_Marksmanship"),
  theme("scholar", "style", "INV_Misc_Book_09"),
  theme("commoner", "style", "INV_Shirt_Grey_01"),

  -- Elements and powers
  theme("fire", "element", "Spell_Fire_FlameBolt"),
  theme("nature", "element", "Spell_Nature_Regeneration"),
  theme("storm", "element", "Spell_Nature_Lightning"),
  theme("arcane", "element", "Spell_Holy_MagicalSentry"),
  theme("holy", "element", "Spell_Holy_HolyBolt"),
  theme("fel", "element", "Spell_Shadow_SummonImp"),
  theme("undead", "element", "Spell_Shadow_RaiseDead"),
}

-- [key] = theme, for lookups.
ns.Data.ThemesByKey = {}
for _, entry in ipairs(ns.Data.Themes) do
  ns.Data.ThemesByKey[entry.key] = entry
end
