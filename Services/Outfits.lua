--[[
  Mogtrail - outfit catalogue: built-in + user-made outfits, search,
  filters, favorites.
]]
local _, ns = ...

local L, Util = ns.L, ns.Util

local Outfits = ns:NewModule("Outfits")

local itemIndex = {} -- [itemID] = { outfit, ... }
local searchText = {} -- [outfit] = lower-cased haystack
local placesOf = {} -- [outfit] = { [instanceKey] = true }

local function sourceText(source)
  if not source then return "" end
  return table.concat({
    source.npc or "", source.quest or "", source.profession or "", source.zone or "", source.note or "",
  }, " ")
end

--- Every instance any piece of the outfit comes from.
local function collectPlaces(outfit)
  local places = {}
  if outfit.instance then places[outfit.instance] = true end
  for _, item in ipairs(outfit.items) do
    for _, key in ipairs(item.source and item.source.instances or {}) do
      places[key] = true
    end
  end
  return places
end

local function buildSearchText(outfit)
  local parts = { outfit.name, Util.ClassName(outfit.class) or "" }
  if outfit.category then
    parts[#parts + 1] = Outfits.CategoryLabel(outfit.category)
  end
  for _, tag in ipairs(outfit.tags or {}) do
    parts[#parts + 1] = tag
  end
  for _, key in ipairs(outfit.themes or {}) do
    local theme = ns.Data.ThemesByKey[key]
    parts[#parts + 1] = theme and theme.name or key
  end
  for _, key in ipairs(outfit.events or {}) do
    local event = ns.Data.EventsByKey[key]
    parts[#parts + 1] = event and event.name or key
  end
  for _, item in ipairs(outfit.items) do
    parts[#parts + 1] = sourceText(item.source)
  end
  return table.concat(parts, " "):lower()
end

local function rebuildIndexes()
  wipe(itemIndex)
  wipe(searchText)
  wipe(placesOf)
  for _, outfit in ipairs(Outfits:All()) do
    searchText[outfit] = buildSearchText(outfit)
    placesOf[outfit] = collectPlaces(outfit)
    for _, item in ipairs(outfit.items) do
      local list = itemIndex[item.id]
      if not list then
        list = {}
        itemIndex[item.id] = list
      end
      list[#list + 1] = outfit
    end
  end
end

-- Pieces of a saved look that can be read.
local function readablePieces(items)
  local pieces = {}
  for _, item in ipairs(type(items) == "table" and items or {}) do
    if type(item) == "table" and type(item.id) == "number" and ns.Data.Slots.INFO[item.slot or ""] then
      pieces[#pieces + 1] = item
    end
  end
  return pieces
end

-- Repairs saved looks with damaged data, and drops what is not a look at
-- all: one bad look must not take the whole list down.
local function repairCustomOutfits()
  local saved = ns.db.customOutfits
  for index = #saved, 1, -1 do
    local outfit = saved[index]
    if type(outfit) == "table" and type(outfit.id) == "string" then
      outfit.custom = true
      outfit.name = type(outfit.name) == "string" and outfit.name or L.MY_OUTFIT
      outfit.items = readablePieces(outfit.items)
    else
      table.remove(saved, index)
    end
  end
end

function Outfits:OnInitialize()
  repairCustomOutfits()
  rebuildIndexes()
end

--- Rebuilds search and item indexes, e.g. after a set is learned.
function Outfits:Rebuild()
  rebuildIndexes()
end

---------------------------------------------------------------------------
-- Reading
---------------------------------------------------------------------------

--- Custom outfits first (they are the user's own), then built-in ones,
--- then sets learned in game.
function Outfits:All()
  local all = {}
  for _, outfit in ipairs(ns.db.customOutfits) do
    all[#all + 1] = outfit
  end
  for _, outfit in ipairs(ns.Data.Outfits) do
    all[#all + 1] = outfit
  end
  -- Sets learned in game that the catalogue does not have.
  for _, outfit in ipairs(ns.ItemSets:GetOutfits()) do
    all[#all + 1] = outfit
  end
  return all
end

function Outfits:Get(outfitID)
  if not outfitID then return nil end
  for _, outfit in ipairs(self:All()) do
    if outfit.id == outfitID then return outfit end
  end
  return nil
end

function Outfits:GetOutfitsForItem(itemID)
  return itemIndex[itemID] or {}
end

--- Readable name of a catalogue category ("dungeon" -> "Dungeon").
function Outfits.CategoryLabel(category)
  return L["CATEGORY_" .. category:upper()]
end

--- Instance keys the outfit's pieces come from, sorted by name.
function Outfits:GetPlaces(outfit)
  local keys = {}
  for key in pairs(placesOf[outfit] or collectPlaces(outfit)) do
    keys[#keys + 1] = key
  end
  local instances = ns.Data.Instances
  table.sort(keys, function(a, b)
    return (instances[a] and instances[a].name or a) < (instances[b] and instances[b].name or b)
  end)
  return keys
end

function Outfits:HasTheme(outfit, themeKey)
  for _, key in ipairs(outfit.themes or {}) do
    if key == themeKey then return true end
  end
  return false
end

--- "live", "upcoming" (opens later than today) or "unannounced" for an
--- instance key; "live" for unknown keys.
function Outfits:GetPlaceStatus(key)
  local place = key and ns.Data.Instances[key]
  if place then
    if place.status then return place.status end
    if place.opens and place.opens > Util.Today() then return "upcoming" end
  end
  return "live"
end

--- "live", "upcoming" or "unannounced". An explicit `status` on the
--- outfit wins over its instance's.
function Outfits:GetStatus(outfit)
  return outfit.status or self:GetPlaceStatus(outfit.instance)
end

--- Seed sources declared in the data files for an item, each once even
--- when several outfits share the piece.
function Outfits:GetDeclaredSources(itemID)
  local sources, seen = {}, {}
  for _, outfit in ipairs(self:GetOutfitsForItem(itemID)) do
    for _, item in ipairs(outfit.items) do
      local key = item.source and (item.source.kind .. "|" .. sourceText(item.source))
      if item.id == itemID and key and not seen[key] then
        seen[key] = true
        sources[#sources + 1] = item.source
      end
    end
  end
  return sources
end

---------------------------------------------------------------------------
-- Search & filters
---------------------------------------------------------------------------

local function matchesText(outfit, needle)
  if needle == "" then return true end
  if searchText[outfit] and searchText[outfit]:find(needle, 1, true) then
    return true
  end
  -- Item names are only known once loaded, so check them live.
  for _, item in ipairs(outfit.items) do
    local info = ns.Items:Get(item.id)
    if info and Util.Matches(info.name, needle) then return true end
  end
  return false
end

--- True when the player's class can transmog this piece: it is not
--- armor (cloak, shirt, tabard, weapon) or it is the class's armor type.
local function classCanWear(itemID, classArmor)
  local armor = ns.Compat.GetArmorType(itemID)
  return armor == nil or classArmor == nil or armor == classArmor
end

-- Slots with no armor type: every class wears them.
local NO_ARMOR_SLOT = { BACK = true, SHIRT = true, TABARD = true, MAINHAND = true, OFFHAND = true, RANGED = true }

--- Armor type of one piece: "CLOTH".."PLATE", false when it has none
--- (cloaks, shirts, tabards, weapons), or the outfit's type when the client
--- does not know the item (raids not out yet); nil when nobody can tell.
local function pieceArmor(item, outfitArmor)
  if NO_ARMOR_SLOT[item.slot] then return false end
  local armor = ns.Compat.GetArmorType(item.id)
  if armor then return armor end
  if ns.Compat.IsItemKnown(item.id) then return false end
  return outfitArmor
end

--- The armor filter: an outfit of one type needs that type; a mixed look
--- needs at least one piece of it and none of another, so choosing plate
--- never shows cloth.
local function matchesArmor(outfit, armor)
  if outfit.armor then return outfit.armor == armor end
  local any = false
  for _, item in ipairs(outfit.items) do
    local itemArmor = pieceArmor(item, nil)
    if itemArmor == armor then
      any = true
    elseif itemArmor ~= false then
      return false -- another type, or one nobody can tell
    end
  end
  return any
end

--- My class: an outfit of one armor type needs the class's type; a mixed
--- look must have no piece of another type, as the class could not
--- transmog it (cloaks, shirts, tabards, weapons and pieces nobody can
--- tell pass).
local function suitsClassArmor(outfit, classArmor)
  if not classArmor then return true end
  if outfit.armor then return outfit.armor == classArmor end
  for _, item in ipairs(outfit.items) do
    local armor = pieceArmor(item, nil)
    if armor and armor ~= classArmor then return false end
  end
  return true
end

local function passesFilters(outfit, filters, playerClass)
  if filters.myClass and outfit.class and outfit.class ~= playerClass then
    return false
  end
  if filters.myClass and not suitsClassArmor(outfit, ns.Data.Slots.CLASS_ARMOR[playerClass or ""]) then
    return false
  end
  if filters.favorites and not Outfits:IsFavorite(outfit.id) then
    return false
  end
  if filters.custom and not outfit.custom then
    return false
  end
  if filters.builtIn and outfit.custom then
    return false
  end
  if filters.mine and not (outfit.custom or Outfits:IsFavorite(outfit.id)) then
    return false
  end
  if filters.category and outfit.category ~= filters.category then
    return false
  end
  if filters.noLooks and (outfit.category or "look") == "look" then
    return false
  end
  if filters.armor and not matchesArmor(outfit, filters.armor) then
    return false
  end
  if filters.theme and not Outfits:HasTheme(outfit, filters.theme) then
    return false
  end
  if filters.event and not ns.GameEvents:GetMatch(outfit, filters.event) then
    return false
  end
  if filters.instance and not (placesOf[outfit] and placesOf[outfit][filters.instance]) then
    return false
  end
  if filters.hideUnavailable and Outfits:GetStatus(outfit) ~= "live" then
    return false
  end
  if filters.missing and ns.Collection:IsTrackingSupported() then
    local collected, total = ns.Collection:GetProgress(outfit.items)
    if collected >= total then return false end
  end
  return true
end

--- Outfits matching `query` and `filters`, favorites first, then by name.
--- Filters: myClass, favorites, missing, custom, builtIn, mine (favorite or
--- custom), noLooks (no suggested looks), hideUnavailable (booleans);
--- category, armor, theme, event, instance (keys; nil means any).
function Outfits:Query(query, filters)
  local needle = Util.Normalize(query)
  local playerClass = Util.PlayerClass()
  local results = {}
  for _, outfit in ipairs(self:All()) do
    if passesFilters(outfit, filters, playerClass) and matchesText(outfit, needle) then
      results[#results + 1] = outfit
    end
  end
  table.sort(results, function(a, b)
    local favA, favB = self:IsFavorite(a.id), self:IsFavorite(b.id)
    if favA ~= favB then return favA end
    if (a.custom or false) ~= (b.custom or false) then return a.custom or false end
    return a.name < b.name
  end)
  return results
end

--- Number of outfits passing `filters` for each theme: { [themeKey] = n }.
function Outfits:ThemeCounts(filters)
  local counts = {}
  for _, outfit in ipairs(self:Query("", filters)) do
    for _, key in ipairs(outfit.themes or {}) do
      counts[key] = (counts[key] or 0) + 1
    end
  end
  return counts
end

--- Number of outfits passing `filters` for each event: { [eventKey] = n }.
function Outfits:EventCounts(filters)
  local counts = {}
  for _, outfit in ipairs(self:Query("", filters)) do
    for _, event in ipairs(ns.Data.Events) do
      if ns.GameEvents:GetMatch(outfit, event.key) then
        counts[event.key] = (counts[event.key] or 0) + 1
      end
    end
  end
  return counts
end

--- Number of outfits passing `filters` with a piece from each instance:
--- { [instanceKey] = n }.
function Outfits:PlaceCounts(filters)
  local counts = {}
  for _, outfit in ipairs(self:Query("", filters)) do
    for key in pairs(placesOf[outfit] or {}) do
      counts[key] = (counts[key] or 0) + 1
    end
  end
  return counts
end

---------------------------------------------------------------------------
-- Pieces: one slot across every outfit
---------------------------------------------------------------------------

--- Unique pieces (by item ID) for `slot` (nil: every slot) from outfits
--- passing `filters`. The `missing` filter applies to each piece rather
--- than to the whole outfit, and so do the armor filter and myClass's armor
--- type (a mixed look's leather boots are not a mage's, and a plate set's
--- cloak is no plate). Entries: { id, slot, outfit, armor } (armor: the
--- piece's own type, nil for none).
local function collectPieces(slot, filters)
  local outfitFilters = {}
  for key, value in pairs(filters) do outfitFilters[key] = value end
  outfitFilters.missing, outfitFilters.armor = nil, nil
  local onlyMissing = filters.missing and ns.Collection:IsTrackingSupported()
  local classArmor = filters.myClass and ns.Data.Slots.CLASS_ARMOR[Util.PlayerClass() or ""]

  local pieces, seen = {}, {}
  for _, outfit in ipairs(Outfits:Query("", outfitFilters)) do
    for _, item in ipairs(outfit.items) do
      if (slot == nil or item.slot == slot) and not seen[item.id] then
        seen[item.id] = true
        local armor = pieceArmor(item, outfit.armor)
        if (not onlyMissing or not ns.Collection:IsCollected(item.id))
            and (not classArmor or classCanWear(item.id, classArmor))
            and (not filters.armor or armor == false or armor == filters.armor) then
          pieces[#pieces + 1] = { id = item.id, slot = item.slot, outfit = outfit, armor = armor or nil }
        end
      end
    end
  end
  return pieces
end

local function pieceName(piece)
  local info = ns.Items:Get(piece.id)
  return info and info.name or nil
end

--- Pieces for `filters.slot` matching `query` (the piece's name, or its
--- outfit's name, bosses and zones), sorted by name once names are known.
function Outfits:Pieces(query, filters)
  local needle = Util.Normalize(query)
  local results = {}
  for _, piece in ipairs(collectPieces(filters.slot, filters)) do
    local name = pieceName(piece)
    if needle == "" or Util.Matches(name, needle)
        or (searchText[piece.outfit] and searchText[piece.outfit]:find(needle, 1, true)) then
      results[#results + 1] = piece
    end
  end
  table.sort(results, function(a, b)
    local nameA, nameB = pieceName(a), pieceName(b)
    if nameA and nameB and nameA ~= nameB then return nameA < nameB end
    if (nameA ~= nil) ~= (nameB ~= nil) then return nameA ~= nil end
    return a.id < b.id
  end)
  return results
end

--- Number of unique pieces per slot from outfits passing `filters`.
function Outfits:PieceCounts(filters)
  local counts = {}
  for _, piece in ipairs(collectPieces(nil, filters)) do
    counts[piece.slot] = (counts[piece.slot] or 0) + 1
  end
  return counts
end

---------------------------------------------------------------------------
-- Favorites
---------------------------------------------------------------------------

function Outfits:IsFavorite(outfitID)
  return ns.db.favorites[outfitID] == true
end

function Outfits:ToggleFavorite(outfitID)
  ns.db.favorites[outfitID] = (not self:IsFavorite(outfitID)) or nil
  ns:Fire("OUTFITS_CHANGED")
end

---------------------------------------------------------------------------
-- Custom outfits
---------------------------------------------------------------------------

--- Saves `slotItems` ({ [slot] = itemID }) as a new outfit. Returns it.
function Outfits:SaveCustom(name, slotItems)
  local db = ns.db
  name = Util.Trim(name)
  if name == "" then
    name = ("%s %d"):format(L.MY_OUTFIT, db.nextCustomID)
  end

  local items = {}
  for slot, itemID in pairs(slotItems) do
    items[#items + 1] = { id = itemID, slot = slot }
  end
  table.sort(items, function(a, b)
    return ns.Data.Slots.SortIndex(a.slot) < ns.Data.Slots.SortIndex(b.slot)
  end)

  local outfit = {
    id = "custom-" .. db.nextCustomID,
    name = name,
    custom = true,
    class = Util.PlayerClass(),
    items = items,
  }
  db.nextCustomID = db.nextCustomID + 1
  table.insert(db.customOutfits, 1, outfit)

  rebuildIndexes()
  ns:Fire("OUTFITS_CHANGED")
  return outfit
end

function Outfits:DeleteCustom(outfitID)
  for index, outfit in ipairs(ns.db.customOutfits) do
    if outfit.id == outfitID then
      table.remove(ns.db.customOutfits, index)
      ns.db.favorites[outfitID] = nil
      rebuildIndexes()
      ns:Fire("OUTFITS_CHANGED")
      return true
    end
  end
  return false
end
