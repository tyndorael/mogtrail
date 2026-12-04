--[[
  Mogtrail - places where gear comes from: dungeons and raids.

  Schema
  ------
  KEY = {
    name   = "Display name",
    kind   = "dungeon" | "raid",
    size   = 5,                      -- players
    levels = "57-60",
    zone   = "Western Plaguelands",  -- zone with the entrance, if known
    origin = "classic" | "forever",  -- original instance or new in Forever
    opens  = "2026-12-09",           -- optional: not open before this date
    status = "unannounced",          -- optional: in the client, not released
    entrance = { mapID = 1455, x = 0.275, y = 0.481, zone = "Ironforge" },
                                     -- optional: used until the player has
                                     -- walked in (Services/Entrances.lua)
  }

  Data notes
  ----------
  Level ranges and zones come from fan sites (woweternity.com,
  mmonster.co); they disagree by a level or two. Zones are left out where
  no source says where the entrance is. Zones of the new dungeons are from
  mmonster.co guides (2026-11-27): Hall of Thanes under the High Seat in
  Ironforge, Dalaran by Lordamere Lake, The Drowned City on Gillijim's Isle,
  Krol'dok in Riverglades, Blackmaw Hold under Darkwhisper Gorge.
  Forever's encounter journal is empty, so map coordinates are learned in
  game instead (Services/Entrances.lua). Each `entrance` here was recorded
  that way by walking in; add more as they are learned.
]]
local _, ns = ...

ns.Data.Instances = {
  -- Classic dungeons
  RFC      = { name = "Ragefire Chasm", kind = "dungeon", size = 5, levels = "13-18", zone = "Orgrimmar", origin = "classic" },
  WC       = { name = "Wailing Caverns", kind = "dungeon", size = 5, levels = "17-24", zone = "The Barrens", origin = "classic" },
  DM       = { name = "The Deadmines", kind = "dungeon", size = 5, levels = "18-23", zone = "Westfall", origin = "classic", entrance = { mapID = 1415, x = 0.4068, y = 0.7958, zone = "Westfall" } },
  SFK      = { name = "Shadowfang Keep", kind = "dungeon", size = 5, levels = "22-30", zone = "Silverpine Forest", origin = "classic" },
  BFD      = { name = "Blackfathom Deeps", kind = "dungeon", size = 5, levels = "24-32", zone = "Ashenvale", origin = "classic" },
  STOCKS   = { name = "The Stockade", kind = "dungeon", size = 5, levels = "24-32", zone = "Stormwind City", origin = "classic" },
  GNOMER   = { name = "Gnomeregan", kind = "dungeon", size = 5, levels = "29-38", zone = "Dun Morogh", origin = "classic" },
  RFK      = { name = "Razorfen Kraul", kind = "dungeon", size = 5, levels = "29-38", zone = "The Barrens", origin = "classic" },
  SM       = { name = "Scarlet Monastery", kind = "dungeon", size = 5, levels = "29-45", zone = "Tirisfal Glades", origin = "classic" },
  RFD      = { name = "Razorfen Downs", kind = "dungeon", size = 5, levels = "37-46", zone = "Thousand Needles", origin = "classic" },
  ULDA     = { name = "Uldaman", kind = "dungeon", size = 5, levels = "41-51", zone = "Badlands", origin = "classic" },
  ZF       = { name = "Zul'Farrak", kind = "dungeon", size = 5, levels = "44-54", zone = "Tanaris", origin = "classic" },
  MARA     = { name = "Maraudon", kind = "dungeon", size = 5, levels = "46-55", zone = "Desolace", origin = "classic" },
  ST       = { name = "The Temple of Atal'Hakkar", kind = "dungeon", size = 5, levels = "50-60", zone = "Swamp of Sorrows", origin = "classic" },
  BRD      = { name = "Blackrock Depths", kind = "dungeon", size = 5, levels = "52-60", zone = "Blackrock Mountain", origin = "classic" },
  LBRS     = { name = "Lower Blackrock Spire", kind = "dungeon", size = 5, levels = "55-60", zone = "Blackrock Mountain", origin = "classic" },
  DIREMAUL = { name = "Dire Maul", kind = "dungeon", size = 5, levels = "55-60", zone = "Feralas", origin = "classic" },
  SCHOLO   = { name = "Scholomance", kind = "dungeon", size = 5, levels = "57-60", zone = "Western Plaguelands", origin = "classic" },
  STRAT    = { name = "Stratholme", kind = "dungeon", size = 5, levels = "58-60", zone = "Eastern Plaguelands", origin = "classic" },

  -- Dungeons new in Forever
  HALL_OF_THANES   = { name = "Hall of Thanes", kind = "dungeon", size = 5, levels = "13-18", zone = "Ironforge", origin = "forever", entrance = { mapID = 1455, x = 0.2751, y = 0.4811, zone = "Ironforge" } },
  RUINS_LORDAERON  = { name = "Ruins of Lordaeron", kind = "dungeon", size = 5, levels = "15-20", zone = "Tirisfal Glades", origin = "forever" },
  EXCAVATION_SITE  = { name = "Excavation Site: Wetlands", kind = "dungeon", size = 5, levels = "24-29", zone = "Wetlands", origin = "forever" },
  DALARAN          = { name = "City of Dalaran", kind = "dungeon", size = 5, levels = "28-33", zone = "Alterac Mountains", origin = "forever" },
  DROWNED_CITY     = { name = "The Drowned City", kind = "dungeon", size = 5, levels = "35-40", zone = "Stranglethorn Vale", origin = "forever" },
  KROLDOK          = { name = "Krol'dok Stronghold", kind = "dungeon", size = 5, levels = "40-45", zone = "Riverglades", origin = "forever" },
  ALCAZ_PRISON     = { name = "Alcaz Prison", kind = "dungeon", size = 5, levels = "48-53", zone = "Dustwallow Marsh", origin = "forever" },
  BLACKMAW_HOLD    = { name = "Blackmaw Hold", kind = "dungeon", size = 5, levels = "55-60", zone = "Azshara", origin = "forever" },
  SHAPERS_TERRACE  = { name = "Shaper's Terrace", kind = "dungeon", size = 5, levels = "58-60", zone = "Un'Goro Crater", origin = "forever" },

  -- Raids: Forever's first tier
  UBRS         = { name = "Upper Blackrock Spire", kind = "raid", size = 10, levels = "58-60", zone = "Blackrock Mountain", origin = "classic" },
  ONYXIA       = { name = "Onyxia's Lair", kind = "raid", size = 40, levels = "60", zone = "Dustwallow Marsh", origin = "classic", opens = "2026-12-09" },
  HYJAL        = { name = "Hyjal Summit", kind = "raid", size = 20, levels = "60", origin = "forever", opens = "2026-12-09" },
  BARROW_DEEPS = { name = "The Barrow Deeps", kind = "raid", size = 10, levels = "60", origin = "forever", opens = "2026-12-09" },

  -- Classic raids: their sets are in the client but Forever has not announced them
  MC   = { name = "Molten Core", kind = "raid", size = 40, levels = "60", zone = "Blackrock Mountain", origin = "classic", status = "unannounced" },
  BWL  = { name = "Blackwing Lair", kind = "raid", size = 40, levels = "60", zone = "Blackrock Mountain", origin = "classic", status = "unannounced" },
  ZG   = { name = "Zul'Gurub", kind = "raid", size = 20, levels = "60", zone = "Stranglethorn Vale", origin = "classic", status = "unannounced" },
  AQ20 = { name = "Ruins of Ahn'Qiraj", kind = "raid", size = 20, levels = "60", zone = "Silithus", origin = "classic", status = "unannounced" },
  AQ40 = { name = "Temple of Ahn'Qiraj", kind = "raid", size = 40, levels = "60", zone = "Silithus", origin = "classic", status = "unannounced" },
  NAXX = { name = "Naxxramas", kind = "raid", size = 40, levels = "60", zone = "Eastern Plaguelands", origin = "classic", status = "unannounced" },
}
