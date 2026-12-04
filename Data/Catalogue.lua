--[[
  Mogtrail - catalogue vocabulary and the helpers set files use.

  Set files (Data/Sets/*.lua) call `Catalogue.Add { ... }` with outfits in
  this shape:

  {
    id       = "d1-valor",             -- unique and stable: favorites are saved by id
    name     = "Battlegear of Valor",
    class    = "WARRIOR",              -- class token, or nil for any class
    category = "dungeon",              -- see CATEGORIES
    armor    = "PLATE",                -- see ARMOR, nil for mixed or cosmetic
    itemSet  = 189,                    -- optional: the game's item set ID
                                       -- (wowhead.com/forever/item-set=189);
                                       -- /mogtrail validate checks it
    copies   = { 1778 },               -- optional: item sets that look the same
                                       -- and are not listed on their own
    instance = "HYJAL",                -- optional: the one place it all comes
                                       -- from (key in Data/Instances.lua)
    status   = "unannounced",          -- optional, see STATUSES; otherwise
                                       -- taken from `instance`
    themes   = { "knight" },           -- keys in Data/Themes.lua
    events   = { "winterveil" },       -- optional: its clothes come from these
                                       -- events (keys in Data/Events.lua)
    tags     = { "Dungeon Set 1" },    -- extra search words
    items    = {
      { id = 16731, slot = "HEAD", source = boss("Darkmaster Gandling", "SCHOLO") },
    },
  }

  Source helpers take instance keys (Data/Instances.lua), several when the
  piece drops in more than one place:
    boss(npc, key)            creature or boss drop (npc nil: "Boss drop")
    trash(key, ...)           drop from regular mobs
    vendor(npc, key)          bought from a vendor (key may be nil)
    quest(name, key)          quest reward (key may be nil)
    crafted(profession, skill) made with a profession
    world(note)               world drop; note e.g. "Feast of Winter Veil"

  Hand-picked items (Looks) also carry `name`, the English item name:
  /mogtrail validate compares it with the client's, so a wrong ID shows.
]]
local _, ns = ...

local Catalogue = {}
ns.Data.Catalogue = Catalogue
ns.Data.Outfits = {}

-- Display order.
Catalogue.CATEGORIES = { "dungeon", "raid", "pvp", "crafted", "world", "holiday", "look", "discovered" }
Catalogue.ARMOR = { "CLOTH", "LEATHER", "MAIL", "PLATE" }
Catalogue.STATUSES = { "live", "upcoming", "unannounced" }
Catalogue.SOURCE_KINDS = { "boss", "trash", "vendor", "quest", "crafted", "object", "world" }
Catalogue.CLASSES = {
  "WARRIOR", "PALADIN", "HUNTER", "ROGUE", "PRIEST",
  "SHAMAN", "MAGE", "WARLOCK", "DRUID",
}

--- Appends outfits to the built-in catalogue.
function Catalogue.Add(outfits)
  for _, outfit in ipairs(outfits) do
    ns.Data.Outfits[#ns.Data.Outfits + 1] = outfit
  end
end

--- Source entry at the given instance keys. `zone` is the readable text
--- shown and searched; unknown keys show as themselves (a test catches them).
local function at(source, ...)
  local keys = { ... }
  if #keys > 0 then
    local names = {}
    for index, key in ipairs(keys) do
      local place = ns.Data.Instances[key]
      names[index] = place and place.name or key
    end
    source.instance = keys[1]
    source.instances = keys
    source.zone = table.concat(names, ", ")
  end
  return source
end

Catalogue.Source = {
  boss = function(npc, ...) return at({ kind = "boss", npc = npc }, ...) end,
  trash = function(...) return at({ kind = "trash" }, ...) end,
  vendor = function(npc, ...) return at({ kind = "vendor", npc = npc }, ...) end,
  quest = function(name, ...) return at({ kind = "quest", quest = name }, ...) end,
  crafted = function(profession, skill) return { kind = "crafted", profession = profession, skill = skill } end,
  world = function(note) return { kind = "world", note = note } end,
}
