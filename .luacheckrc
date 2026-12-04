-- luacheck configuration for Mogtrail (WoW addons run on Lua 5.1).
std = "lua51"
max_line_length = 120
self = false -- methods may ignore `self`
exclude_files = { ".release/", "Libs/" }

-- Globals this addon defines.
globals = {
  "Mogtrail",
  "MogtrailDB",
  "Mogtrail_OnAddonCompartmentClick",
  "SLASH_MOGTRAIL1",
  "SLASH_MOGTRAIL2",
  "BINDING_HEADER_MOGTRAIL",
  "BINDING_NAME_MOGTRAIL_TOGGLE",
  "SlashCmdList",
  "StaticPopupDialogs",
  "UISpecialFrames",
}

-- WoW API and FrameXML globals this addon reads.
read_globals = {
  -- Lua extensions provided by the WoW client
  "strsplit", "tinsert", "wipe", "time", "geterrorhandler", "issecretvalue",

  -- C_ namespaces
  "C_AddOns", "C_Container", "C_EncounterJournal", "C_EventUtils", "C_Item", "C_Map", "C_MerchantFrame", "C_SuperTrack",
  "C_Timer", "C_TransmogCollection", "C_TransmogSets",

  -- Frames, mixins and widgets
  "AddonCompartmentFrame", "BackdropTemplateMixin", "CreateFrame", "DEFAULT_CHAT_FRAME", "GameTooltip",
  "GameTooltip_Hide", "Item", "ItemRefTooltip", "Minimap", "Mixin", "OpenWorldMap", "ShowUIPanel", "WorldMapFrame",
  "TooltipDataProcessor", "UIParent", "UiMapPoint", "Enum",
  "HandleModifiedItemClick", "PlaySound", "SOUNDKIT",

  -- Functions
  "CreateColor", "InCombatLockdown",
  "date", "EJ_GetInstanceByIndex", "EJ_GetInstanceInfo", "EJ_GetNumTiers", "EJ_SelectTier",
  "GetAddOnMetadata", "GetContainerItemID", "GetContainerNumSlots", "GetInstanceInfo", "GetInventoryItemID",
  "GetInventorySlotInfo", "GetItemSetInfo", "GetLocale", "GetTime", "GetBuildInfo", "GetCoinTextureString", "GetCursorPosition",
  "GetItemCount", "GetItemInfo", "GetItemInfoInstant", "GetLootSlotLink",
  "GetLootSourceInfo", "GetMerchantItemInfo", "GetMerchantItemLink",
  "GetMerchantNumItems", "GetNumLootItems", "GetNumQuestChoices",
  "GetNumQuestRewards", "GetQuestItemLink", "GetRealZoneText", "GetTitleText",
  "IsAddOnLoaded", "IsControlKeyDown", "IsInInstance", "IsShiftKeyDown", "UnitClassification",
  "UnitClass", "UnitGUID", "UnitIsPlayer", "UnitName",

  -- Constants and global strings
  "ITEM_QUALITY_COLORS", "LOCALIZED_CLASS_NAMES_MALE", "RAID_CLASS_COLORS",
  "CANCEL", "CLOSE", "DELETE", "SAVE", "YES",
  "BACKSLOT", "CHESTSLOT", "FEETSLOT", "HANDSSLOT", "HEADSLOT", "LEGSSLOT",
  "MAINHANDSLOT", "RANGEDSLOT", "SECONDARYHANDSLOT", "SHIRTSLOT",
  "SHOULDERSLOT", "TABARDSLOT", "WAISTSLOT", "WRISTSLOT",

  -- Optional third-party addons
  "TomTom",
}

-- Long user-facing sentences are clearer unwrapped.
files["Locales/"] = { max_line_length = false }
-- One instance per line reads better than wrapped tables.
files["Data/Instances.lua"] = { max_line_length = false }
-- The test harness defines a fake WoW API.
files["tests/"] = { std = "lua51", globals = { "_G" }, allow_defined_top = true, ignore = { "11.", "12.", "21." } }
