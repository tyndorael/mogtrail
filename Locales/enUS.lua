--[[
  Mogtrail - English strings (base locale).

  To translate: copy this file to e.g. Locales/esES.lua, wrap the body in
  `if GetLocale() ~= "esES" then return end`, override keys, and list the
  file after this one in Mogtrail.toc. Missing keys fall back to English.
]]
local _, ns = ...

local L = setmetatable({}, {
  __index = function(_, key) return key end, -- never show nil text
})
ns.L = L

-- Window
L.TITLE = "Mogtrail"
L.SUBTITLE = "Transmog outfits for WoW Forever"
L.OUTFITS = "Outfits"
L.PIECES = "Pieces"
L.SEARCH_PLACEHOLDER = "Search outfits, bosses, zones"
L.CLEAR_SEARCH = "Clear search"

-- Filters
L.FILTER_MY_CLASS = "My class"
L.FILTER_MISSING = "Missing pieces"
L.FILTER_MISSING_UNAVAILABLE = "This client does not report transmog collection data, so missing pieces cannot be detected."
L.FILTER_HIDE_UNAVAILABLE = "Available now"
L.FILTER_HIDE_UNAVAILABLE_HINT = "Hide outfits and places from raids that are not open yet or not announced."
L.FILTER_ARMOR = "Armor: %s"
L.FILTER_ARMOR_TITLE = "Armor type"
L.FILTER_ARMOR_HINT = "Click for the next armor type, right-click for any."
L.ARMOR_ANY = "Any"
L.OUTFIT_COUNT = "%d outfits"
L.OUTFIT_COUNT_ONE = "1 outfit"
L.NO_OUTFITS_YET = "No outfits yet"
L.THEME_COUNT = "%d themes"
L.PLACE_COUNT = "%d places"

-- Browse modes
L.MODE_SETS = "Sets"
L.MODE_SETS_HINT = "Every set, grouped by where it comes from: dungeons, raids, PvP, crafting..."
L.MODE_THEMES = "Themes"
L.MODE_THEMES_HINT = "Outfits by look: beach, winter, knight, fire..."
L.MODE_PLACES = "Places"
L.MODE_PLACES_HINT = "Dungeons and raids, and the outfits with pieces from each."
L.MODE_MINE = "Mine"
L.MODE_MINE_HINT = "Your favorites and the looks you saved."
L.SEARCH_THEMES = "Search themes"
L.SEARCH_PLACES = "Search dungeons, raids, zones"
L.GROUP_SEASONS = "Seasons & places"
L.GROUP_STYLES = "Styles"
L.GROUP_ELEMENTS = "Elements & powers"
L.PLACES_DUNGEONS = "Dungeons"
L.PLACES_RAIDS = "Raids"
L.BACK_TO_THEMES = "All themes"
L.BACK_TO_PLACES = "All places"
L.LEVELS = "Level %s"
L.STATUS_OPENS = "Opens %s"
L.MAP_HINT_PLACE = "Set a map waypoint to the entrance, where Mogtrail saw you walk in."
L.BROWSE_SETS = "Browse sets"

-- Catalogue vocabulary
L.CATEGORY_DUNGEON = "Dungeon"
L.CATEGORY_RAID = "Raid"
L.CATEGORY_PVP = "PvP"
L.CATEGORY_CRAFTED = "Crafted"
L.CATEGORY_WORLD = "World"
L.CATEGORY_HOLIDAY = "Holiday"
L.CATEGORY_LOOK = "Look"
L.CATEGORY_DISCOVERED = "Discovered"
L.DISCOVERED_TAG = "Seen in game"
L.UNKNOWN_SET = "Item set %d"
L.ARMOR_CLOTH = "Cloth"
L.ARMOR_LEATHER = "Leather"
L.ARMOR_MAIL = "Mail"
L.ARMOR_PLATE = "Plate"
L.STATUS_LIVE = "Available"
L.STATUS_UPCOMING = "Not open yet"
L.STATUS_UNANNOUNCED = "Not announced"

-- Themes (Data/Themes.lua)
L.THEME_BEACH = "Beach"
L.THEME_SUMMER = "Summer"
L.THEME_AUTUMN = "Autumn"
L.THEME_WINTER = "Winter"
L.THEME_SPOOKY = "Spooky"
L.THEME_FESTIVE = "Festive"
L.THEME_DESERT = "Desert"
L.THEME_NOBLE = "Noble"
L.THEME_KNIGHT = "Knight"
L.THEME_PIRATE = "Pirate"
L.THEME_TRIBAL = "Tribal"
L.THEME_ASSASSIN = "Assassin"
L.THEME_RANGER = "Ranger"
L.THEME_SCHOLAR = "Scholar"
L.THEME_COMMONER = "Commoner"
L.THEME_FIRE = "Fire"
L.THEME_NATURE = "Nature"
L.THEME_STORM = "Storm"
L.THEME_ARCANE = "Arcane"
L.THEME_HOLY = "Holy"
L.THEME_FEL = "Fel"
L.THEME_UNDEAD = "Undead"

-- Empty states
L.EMPTY_RESULTS = "No outfits match your search and filters."
L.EMPTY_RESULTS_ACTION = "Clear search and filters"
L.EMPTY_SELECTION = "Pick an outfit on the left to see its pieces and where each one drops."
L.EMPTY_CUSTOM = "Outfit has no pieces."
L.EMPTY_THEME = "No outfits with this theme match your filters yet. Try another theme, or clear the filters."
L.EMPTY_PLACE = "No outfits with pieces from here match your filters yet. Try another place."
L.EMPTY_THEMES_SEARCH = "No theme matches your search."
L.EMPTY_PLACES_SEARCH = "No dungeon, raid or zone matches your search and filters."
L.EMPTY_MINE = "No favorites or saved looks yet. Star an outfit, or try pieces on and use Save look."

-- Outfit list
L.MY_OUTFIT = "My outfit"
L.FAVORITE_ADD = "Add to favorites"
L.FAVORITE_REMOVE = "Remove from favorites"
L.PIECES_COUNT = "%d pieces"
L.PROGRESS = "%d/%d"
L.PROGRESS_LONG = "%d of %d collected"
L.PROGRESS_UNAVAILABLE = "Collection tracking unavailable"

-- Item rows
L.STATUS_COLLECTED = "Collected"
L.STATUS_OWNED = "In your bags"
L.STATUS_MISSING = "Not collected"
L.STATUS_UNKNOWN = ""
L.LOADING = "Loading..."
L.UNKNOWN_ITEM = "Unknown item #%d"
L.ITEM_NOT_RELEASED = "Not in the game yet"
L.SHOW_ON_MODEL = "Show on character"
L.SHOW_ON_MODEL_HINT = "Tick to add this piece to the preview, untick to remove it."
L.HINT_CLICK = "Click: show or hide on character"
L.HINT_SHIFT = "Shift-click: link in chat"
L.HINT_CTRL = "Ctrl-click: open in dressing room"
L.MAP = "Map"
L.MAP_HINT = "Set a map waypoint to where you got this item."
L.MAP_HINT_ENTRANCE = "Set a map waypoint to the entrance of %s, where Mogtrail saw you walk in."
L.ENTRANCE_OF = "%s entrance"
L.NO_SOURCE = "Source unknown. Loot it once and Mogtrail will remember where."
L.SOURCE_SEEN = "seen"
L.SOURCE_SEEN_HINT = "Recorded by Mogtrail when you looted, bought or were offered this item."
L.SOURCE_CLASSIC = "classic data"
L.SOURCE_CLASSIC_HINT = "From original Classic loot tables. WoW Forever may have changed it; loot the item once to confirm."

-- Source descriptions
L.SOURCE_BOSS = "Drops from %s"
L.SOURCE_BOSS_UNKNOWN = "Boss drop"
L.SOURCE_TRASH = "Trash drop"
L.SOURCE_VENDOR = "Sold by %s"
L.SOURCE_QUEST = "Quest reward: %s"
L.SOURCE_CRAFTED = "Crafted (%s)"
L.SOURCE_OBJECT ="Found in a container"
L.SOURCE_WORLD = "World drop"
L.UNKNOWN_VENDOR = "a vendor"
L.PART_OF = "Part of: %s"

-- Preview
L.PREVIEW_HINT = "Drag to rotate, scroll to zoom"
L.RESET_VIEW = "Reset view"
L.UNDRESS = "Undress"
L.MY_GEAR = "My gear"
L.UNDRESS_HINT = "Switch between previewing over your current gear and over an undressed character."
L.MIX_MODE = "Mix & match"
L.MIX_MODE_HINT = "Keep the current preview when you pick another outfit, so you can combine pieces from several outfits."

-- Actions
L.TRY_ON_ALL = "Try on all"
L.TRY_ON_ALL_HINT = "Put every piece of this outfit on the preview."
L.SAVE_LOOK = "Save look"
L.SAVE_LOOK_HINT = "Save what the preview is wearing as one of your own outfits."
L.SAVE_PROMPT = "Name your outfit:"
L.SAVE_EMPTY = "The preview is not wearing any Mogtrail pieces yet."
L.SAVED = "Saved outfit \"%s\"."
L.DELETE = "Delete"
L.DELETE_HINT = "Delete this outfit. This cannot be undone."
L.DELETE_PROMPT = "Delete outfit \"%s\"?\nThis cannot be undone."
L.DELETED = "Deleted outfit \"%s\"."
L.OPTIONS = "Options"

-- Options
L.OPT_MINIMAP = "Show minimap button"
L.OPT_LEARN = "Learn item sources and sets while I play"
L.OPT_LEARN_HINT = "Remember which creature, vendor or quest gave each transmog item, and where, and which sets the items you see belong to."
L.OPT_TOOLTIP = "Show sources in item tooltips"
L.OPT_AUTO_TRY = "Try on outfits when selected"

-- Minimap / chat
L.MINIMAP_LEFT = "Left-click: open Mogtrail"
L.MINIMAP_DRAG = "Drag: move this button"
L.WAYPOINT_SET = "Waypoint set: %s (%s)"
L.WAYPOINT_FALLBACK = "%s is at %s in %s. Install TomTom for arrow navigation."
L.LEARNED_RESET = "Forgot all learned item sources and sets."
L.FORGET_PROMPT = "Forget every item source and set Mogtrail has learned?\nThis cannot be undone."
L.SETTING_ON = "%s: on"
L.SETTING_OFF = "%s: off"

-- Diagnostics (/mogtrail probe, /mogtrail validate)
L.PROBE_HEADER = "What this client supports:"
L.PROBE_YES = "yes"
L.PROBE_NO = "no"
L.PROBE_INFO = "info"
L.PROBE_UNKNOWN = "could not tell"
L.PROBE_MISSING = "not in this client"
L.PROBE_LABEL_BUILD = "Client build"
L.PROBE_LABEL_COLLECTION = "Transmog collection"
L.PROBE_LABEL_SETS = "Transmog sets"
L.PROBE_LABEL_CATALOGUE = "Catalogue in client sets"
L.PROBE_LABEL_SET_NAMES = "Item set names"
L.PROBE_SET_NAMES = "item set 189 is \"%s\""
L.PROBE_SET_NAMES_NONE = "no name for item set 189: learned sets show as \"Item set <number>\""
L.PROBE_LABEL_MAP ="Map art (for the source map)"
L.PROBE_LABEL_JOURNAL = "Encounter journal"
L.PROBE_LABEL_INSTANCES = "Journal instances"
L.PROBE_LABEL_ENTRANCES = "Dungeon entrances"
L.PROBE_INSTANCES = "%d dungeons and raids."
L.PROBE_ENTRANCES = "%d entrances in %d zones."
L.PROBE_LABEL_EVENTS = "Events"
L.PROBE_LABEL_TOOLTIPS = "Tooltips"
L.PROBE_BUILD = "%s, build %s, interface %s."
L.PROBE_BUILD_MISMATCH = "Mogtrail.toc says %d: update it to match."
L.PROBE_SETS = "%d sets, %d with items."
L.PROBE_SETS_FAILED = "the API is there but returned nothing"
L.PROBE_SETS_SAMPLE = "First: %s (%d items)."
L.PROBE_CROSS = "item %d is in: %s"
L.PROBE_CROSS_NONE = "item %d (%s) is in no client set"
L.PROBE_CROSS_UNKNOWN = "could not look up item %d"
L.PROBE_CROSS_SKIPPED = "skipped: no transmog sets in this client"
L.PROBE_MAP = "%s (map %d): %d layers, %d tiles."
L.PROBE_MAP_NOWHERE = "could not tell which map you are on"
L.PROBE_EVENTS_ALL = "all %d events Mogtrail uses exist"
L.PROBE_EVENTS_MISSING = "missing: %s"
L.PROBE_EVENTS_UNCHECKED = "this client cannot check event names"
L.PROBE_TOOLTIP_MODERN = "TooltipDataProcessor post-calls"
L.PROBE_TOOLTIP_LEGACY = "OnTooltipSetItem hooks"
L.VALIDATE_SUMMARY = "Checked %d pieces in %d outfits: %d problems."
L.VALIDATE_LOADING = "Loading item data..."
L.VALIDATE_ALL_OK = "Every piece exists, is in the slot the catalogue says and belongs to its item set."
L.VALIDATE_NOT_RELEASED = "%d pieces from raids not open yet are not in the game; run validate again once they open."
L.VALIDATE_UNCHECKED ="%d pieces had not loaded, so their item set was not checked. Run it again."
L.VALIDATE_ITEM_SET = "catalogue says item set %d, client says %s"
L.VALIDATE_NO_SET = "no item set"
L.VALIDATE_ARMOR = "catalogue says %s, client says %s"
L.VALIDATE_NAME ="catalogue says \"%s\", client says \"%s\""
L.VALIDATE_MORE = "...and %d more."
L.VALIDATE_MISSING = "not in this client"
L.VALIDATE_SLOT = "client says it is a %s piece"
L.VALIDATE_NO_APPEARANCE = "has no transmog appearance in this client"
L.DIAGNOSTICS_SAVED = "Saved to SavedVariables\\Mogtrail.lua on /reload or logout."
L.HELP = {
  "/mogtrail - open or close the window",
  "/mogtrail minimap - show or hide the minimap button",
  "/mogtrail learn - turn source learning on or off",
  "/mogtrail tooltip - turn tooltip source lines on or off",
  "/mogtrail forget - forget every learned item source and set",
  "/mogtrail probe - check what this game client supports",
  "/mogtrail validate - check the outfit catalogue against the game's items",
}

-- Key bindings (Esc > Options > Key Bindings > AddOns)
BINDING_HEADER_MOGTRAIL = "Mogtrail"
BINDING_NAME_MOGTRAIL_TOGGLE = "Open or close Mogtrail"
