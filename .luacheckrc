-- luacheck configuration for Outfity (WoW addons run on Lua 5.1).
std = "lua51"
max_line_length = 120
self = false -- methods may ignore `self`
exclude_files = { ".release/", "Libs/" }

-- Globals this addon defines.
globals = {
  "Outfity",
  "OutfityDB",
  "Outfity_OnAddonCompartmentClick",
  "SLASH_OUTFITY1",
  "SLASH_OUTFITY2",
  "BINDING_HEADER_OUTFITY",
  "BINDING_NAME_OUTFITY_TOGGLE",
  "SlashCmdList",
  "StaticPopupDialogs",
  "UISpecialFrames",
}

-- WoW API and FrameXML globals this addon reads.
read_globals = {
  -- Lua extensions provided by the WoW client
  "strsplit", "tinsert", "wipe", "time", "geterrorhandler",

  -- C_ namespaces
  "C_AddOns", "C_EventUtils", "C_Item", "C_Map", "C_SuperTrack",
  "C_Timer", "C_TransmogCollection",

  -- Frames, mixins and widgets
  "BackdropTemplateMixin", "CreateFrame", "DEFAULT_CHAT_FRAME", "GameTooltip",
  "GameTooltip_Hide", "Item", "ItemRefTooltip", "Minimap", "Mixin",
  "TooltipDataProcessor", "UIParent", "UiMapPoint", "Enum",
  "StaticPopup_Show", "HandleModifiedItemClick", "PlaySound", "SOUNDKIT",

  -- Functions
  "GetAddOnMetadata", "GetCoinTextureString", "GetCursorPosition",
  "GetItemCount", "GetItemInfo", "GetItemInfoInstant", "GetLootSlotLink",
  "GetLootSourceInfo", "GetMerchantItemInfo", "GetMerchantItemLink",
  "GetMerchantNumItems", "GetNumLootItems", "GetNumQuestChoices",
  "GetNumQuestRewards", "GetQuestItemLink", "GetRealZoneText", "GetTitleText",
  "IsAddOnLoaded", "IsControlKeyDown", "IsInInstance", "IsShiftKeyDown",
  "UnitClass", "UnitGUID", "UnitName",

  -- Constants and global strings
  "ITEM_QUALITY_COLORS", "LOCALIZED_CLASS_NAMES_MALE", "RAID_CLASS_COLORS",
  "CANCEL", "DELETE", "SAVE", "YES",
  "BACKSLOT", "CHESTSLOT", "FEETSLOT", "HANDSSLOT", "HEADSLOT", "LEGSSLOT",
  "MAINHANDSLOT", "RANGEDSLOT", "SECONDARYHANDSLOT", "SHIRTSLOT",
  "SHOULDERSLOT", "TABARDSLOT", "WAISTSLOT", "WRISTSLOT",

  -- Optional third-party addons
  "TomTom",
}

-- Long user-facing sentences are clearer unwrapped.
files["Locales/"] = { max_line_length = false }
-- The test harness defines a fake WoW API.
files["tests/"] = { std = "+lua54", globals = { "_G" }, allow_defined_top = true, ignore = { "11.", "12.", "21." } }
