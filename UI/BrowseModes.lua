--[[
  Mogtrail - the browse modes of the left pane: what each one lists.

  UI.BrowseModes holds them in sidebar order. A mode is:
    key, label, hint, icon   the sidebar entry
    search                   search placeholder for its tiles
    searchInside             the same once something is opened (optional)
    opened                   field of db.ui.browse holding what is opened in it
    scope(filters, browse, searching)  adds the mode's own query filters
    build(view, browse, list)          fills in the list (list: UI.OutfitList)

  `view` comes with query, needle, filters and openFilters (the same without
  the player's filters, to count what those hide). `build` sets:
    entries   rows (kinds in UI/OutfitRows.lua)
    label     the count, top right
    results   outfits listed, for selection; empty for tiles and pieces
    pieces    pieces listed
    hidden    outfits or pieces the filters hide (lists only, not tiles)
    naming    pieces whose names the list needs
    empty     { text, button label, button action }, when there is nothing
]]
local _, ns = ...

local L, UI, Util = ns.L, ns.UI, ns.Util
local Catalogue = ns.Data.Catalogue
local CountText = UI.OutfitRows.CountText

local Modes = {}
UI.BrowseModes = Modes

local THEME_GROUPS = {
  { key = "season", label = L.GROUP_SEASONS },
  { key = "style", label = L.GROUP_STYLES },
  { key = "element", label = L.GROUP_ELEMENTS },
}
-- Categories too long to scan get one group per armor type in Sets.
local SPLIT_BY_ARMOR = { crafted = true, world = true }
local PLACE_GROUPS = {
  { key = "dungeon", label = L.PLACES_DUNGEONS },
  { key = "raid", label = L.PLACES_RAIDS },
}

---------------------------------------------------------------------------
-- Shared by the modes
---------------------------------------------------------------------------

--- Appends a header and, unless folded, its child entries.
local function addGroup(entries, key, label, children)
  entries[#entries + 1] = { kind = "header", key = key, label = label, count = #children }
  if ns.db.ui.collapsed[key] then return end
  for _, child in ipairs(children) do
    entries[#entries + 1] = child
  end
end

local function outfitEntries(outfits)
  local entries = {}
  for _, outfit in ipairs(outfits) do
    entries[#entries + 1] = { kind = "outfit", outfit = outfit }
  end
  return entries
end

-- How many of `key`'s outfits the filters hide.
local function hiddenOf(counts, allCounts, key)
  return math.max(0, (allCounts[key] or 0) - (counts[key] or 0))
end

--- Empty state of a search: its button clears the search.
local function emptySearch(list, text)
  return { text, L.CLEAR_SEARCH, function()
    list:ClearSearch()
    list:Refresh()
  end }
end

--- Empty state of filtered results: its button clears search and filters.
local function emptyResults(list, text)
  return { text, L.EMPTY_RESULTS_ACTION, function() list:ClearFilters() end }
end

--- Lists the outfits matching the query and filters.
local function queryOutfits(view)
  view.results = ns.Outfits:Query(view.query, view.filters)
  view.hidden = #ns.Outfits:Query(view.query, view.openFilters) - #view.results
  view.label = #view.results == 1 and L.OUTFIT_COUNT_ONE or L.OUTFIT_COUNT:format(#view.results)
end

--- The outfits of one opened tile, under a row that goes back.
local function buildOpened(view, list, title, backLabel, emptyText)
  queryOutfits(view)
  view.entries = {
    { kind = "back", label = backLabel, title = title .. " · " .. CountText({ count = #view.results }) },
  }
  if #view.results == 0 then
    view.empty = { emptyText, backLabel, function() list:Open(nil) end }
  end
end

local function addOutfits(view)
  for _, entry in ipairs(outfitEntries(view.results)) do view.entries[#view.entries + 1] = entry end
end

---------------------------------------------------------------------------
-- Sets: built-in outfits grouped by category; groups fold
---------------------------------------------------------------------------

local function buildSets(view, _, list)
  queryOutfits(view)
  local groups = {} -- [group key] = outfits
  for _, outfit in ipairs(view.results) do
    local category = outfit.category or "look"
    local key = "sets:" .. category
    if SPLIT_BY_ARMOR[category] and outfit.armor then key = key .. ":" .. outfit.armor end
    groups[key] = groups[key] or {}
    table.insert(groups[key], outfit)
  end
  local function add(key, label)
    if groups[key] then addGroup(view.entries, key, label, outfitEntries(groups[key])) end
  end
  for _, category in ipairs(Catalogue.CATEGORIES) do
    local key, label = "sets:" .. category, ns.Outfits.CategoryLabel(category)
    for _, armor in ipairs(Catalogue.ARMOR) do
      add(key .. ":" .. armor, L.GROUP_ARMOR:format(label, L["ARMOR_" .. armor]))
    end
    add(key, label)
  end
  if #view.results == 0 then view.empty = emptyResults(list, L.EMPTY_RESULTS) end
end

---------------------------------------------------------------------------
-- Themes: tiles in groups; opening one lists its outfits
---------------------------------------------------------------------------

local function buildThemes(view, browse, list)
  if browse.theme then
    local theme = ns.Data.ThemesByKey[browse.theme]
    buildOpened(view, list, theme and theme.name or browse.theme, L.BACK_TO_THEMES, L.EMPTY_THEME)
    addOutfits(view)
    return
  end
  local counts = ns.Outfits:ThemeCounts(view.filters)
  local allCounts = ns.Outfits:ThemeCounts(view.openFilters)
  local shown = 0
  for _, group in ipairs(THEME_GROUPS) do
    local children = {}
    for _, theme in ipairs(ns.Data.Themes) do
      if theme.group == group.key and (view.needle == "" or Util.Matches(theme.name, view.needle)) then
        children[#children + 1] = {
          kind = "theme", theme = theme, count = counts[theme.key] or 0,
          hidden = hiddenOf(counts, allCounts, theme.key),
        }
      end
    end
    if #children > 0 then
      addGroup(view.entries, "themes:" .. group.key, group.label, children)
      shown = shown + #children
    end
  end
  view.label = L.THEME_COUNT:format(shown)
  if shown == 0 then view.empty = emptySearch(list, L.EMPTY_THEMES_SEARCH) end
end

---------------------------------------------------------------------------
-- Events: the current or next one first; opening one lists its own clothes,
-- then what goes with it
---------------------------------------------------------------------------

local function buildEvents(view, browse, list)
  local entries = view.entries
  if browse.event then
    local event = ns.Data.EventsByKey[browse.event]
    buildOpened(view, list, event and event.name or browse.event, L.BACK_TO_EVENTS, L.EMPTY_EVENT)
    local groups = { own = {}, fits = {} }
    for _, outfit in ipairs(view.results) do
      table.insert(groups[ns.GameEvents:GetMatch(outfit, browse.event)], outfit)
    end
    if #groups.own > 0 then addGroup(view.entries, "events:own", L.EVENT_OWN, outfitEntries(groups.own)) end
    if #groups.fits > 0 then addGroup(view.entries, "events:fits", L.EVENT_FITS, outfitEntries(groups.fits)) end
    return
  end
  local counts = ns.Outfits:EventCounts(view.filters)
  local allCounts = ns.Outfits:EventCounts(view.openFilters)
  for _, item in ipairs(ns.GameEvents:List()) do
    local event = item.event
    if view.needle == "" or Util.Matches(event.name, view.needle) then
      entries[#entries + 1] = {
        kind = "event", event = event, from = item.from, to = item.to, active = item.active,
        count = counts[event.key] or 0, hidden = hiddenOf(counts, allCounts, event.key),
      }
    end
  end
  view.label = L.EVENT_COUNT:format(#entries)
  if #entries == 0 then view.empty = emptySearch(list, L.EMPTY_EVENTS_SEARCH) end
end

---------------------------------------------------------------------------
-- Places: dungeons and raids by level; opening one lists the outfits with a
-- piece from there, and the pieces pane dims the other pieces
---------------------------------------------------------------------------

local function minLevel(place)
  return tonumber((place.levels or ""):match("^(%d+)")) or 0
end

local function buildPlaces(view, browse, list)
  if browse.place then
    local place = ns.Data.Instances[browse.place]
    buildOpened(view, list, place and place.name or browse.place, L.BACK_TO_PLACES, L.EMPTY_PLACE)
    addOutfits(view)
    return
  end
  local needle = view.needle
  local counts = ns.Outfits:PlaceCounts(view.filters)
  local allCounts = ns.Outfits:PlaceCounts(view.openFilters)
  local byKind = {}
  for key, place in pairs(ns.Data.Instances) do
    local matches = needle == "" or Util.Matches(place.name, needle) or Util.Matches(place.zone, needle)
    local available = not view.filters.hideUnavailable or ns.Outfits:GetPlaceStatus(key) == "live"
    if matches and available then
      byKind[place.kind] = byKind[place.kind] or {}
      table.insert(byKind[place.kind], {
        kind = "place", key = key, place = place, count = counts[key] or 0,
        hidden = hiddenOf(counts, allCounts, key),
      })
    end
  end
  local shown = 0
  for _, group in ipairs(PLACE_GROUPS) do
    local children = byKind[group.key]
    if children then
      table.sort(children, function(a, b)
        local levelA, levelB = minLevel(a.place), minLevel(b.place)
        if levelA ~= levelB then return levelA < levelB end
        return a.place.name < b.place.name
      end)
      addGroup(view.entries, "places:" .. group.key, group.label, children)
      shown = shown + #children
    end
  end
  view.label = L.PLACE_COUNT:format(shown)
  if shown == 0 then view.empty = emptyResults(list, L.EMPTY_PLACES_SEARCH) end
end

---------------------------------------------------------------------------
-- Pieces: equipment slots in character-sheet order; opening one lists every
-- known piece for that slot across all outfits
---------------------------------------------------------------------------

local function buildPieces(view, browse, list)
  local entries = view.entries
  if browse.slot then
    local pieces = ns.Outfits:Pieces(view.query, view.filters)
    local label = L.PIECES_COUNT:format(#pieces)
    entries[1] = { kind = "back", label = L.BACK_TO_SLOTS, title = ns.Data.Slots.Label(browse.slot) .. " · " .. label }
    for _, piece in ipairs(pieces) do
      entries[#entries + 1] = { kind = "piece", piece = piece }
    end
    view.pieces, view.naming, view.label = pieces, pieces, label
    view.hidden = #ns.Outfits:Pieces(view.query, view.openFilters) - #pieces
    if #pieces == 0 then view.empty = emptyResults(list, L.EMPTY_SLOT) end
    return
  end
  local counts = ns.Outfits:PieceCounts(view.filters)
  local allCounts = ns.Outfits:PieceCounts(view.openFilters)
  for _, slot in ipairs(ns.Data.Slots.ORDER) do
    if view.needle == "" or Util.Matches(ns.Data.Slots.Label(slot), view.needle) then
      entries[#entries + 1] = {
        kind = "slot", slot = slot, count = counts[slot] or 0, hidden = hiddenOf(counts, allCounts, slot),
      }
    end
  end
  view.label = L.SLOT_COUNT:format(#entries)
  if #entries == 0 then view.empty = emptySearch(list, L.EMPTY_SLOTS_SEARCH) end
end

---------------------------------------------------------------------------
-- Enchants: one row per glow. The first row opens the player's own weapons
-- (list.choosing), to choose the one that shows it
---------------------------------------------------------------------------

--- Kind of weapon Enchants shows: "oneHanded" or "twoHanded".
function Modes.WeaponKind()
  return ns.db.ui.browse.twoHanded and "twoHanded" or "oneHanded"
end

--- Every enchant with this glow that the weapon type can have.
function Modes.GlowNames(glow, twoHanded)
  local names = {}
  for _, name in ipairs(glow.names) do names[#names + 1] = name end
  for _, name in ipairs(twoHanded and glow.twoHanded or {}) do names[#names + 1] = name end
  return names
end

--- The player's weapons of a kind matching `needle`, by name.
local function ownedWeapons(needle, kind)
  local weapons = {}
  for _, weapon in ipairs(ns.Weapons:Owned(kind)) do
    local info = ns.Items:Get(weapon.id)
    if needle == "" or (info and Util.Matches(info.name, needle)) then weapons[#weapons + 1] = weapon end
  end
  table.sort(weapons, function(a, b)
    local infoA, infoB = ns.Items:Get(a.id), ns.Items:Get(b.id)
    local nameA, nameB = infoA and infoA.name or "", infoB and infoB.name or ""
    if nameA ~= nameB then return nameA < nameB end
    return a.id < b.id
  end)
  return weapons
end

local function buildWeapons(view, list)
  ns.Weapons:Load()
  local entries, weapons = view.entries, ownedWeapons(view.needle, Modes.WeaponKind())
  view.pieces, view.naming = weapons, ns.Weapons:Owned(Modes.WeaponKind())
  view.label = L.WEAPON_COUNT:format(#weapons)
  entries[1] = { kind = "back", label = L.BACK_TO_ENCHANTS, title = view.label }
  for _, weapon in ipairs(weapons) do
    entries[#entries + 1] = { kind = "choice", piece = weapon }
  end
  local percent = ns.Weapons:Progress()
  if percent then
    view.empty = { L.WEAPONS_LOADING:format(percent) }
  elseif #weapons == 0 and view.needle ~= "" then
    view.empty = emptySearch(list, L.EMPTY_WEAPONS_SEARCH)
  elseif #weapons == 0 then
    view.empty = { L.EMPTY_WEAPONS, L.BACK_TO_ENCHANTS, function() list:Open(nil) end }
  end
end

local function buildEnchants(view, browse, list)
  if list.choosing then return buildWeapons(view, list) end
  local lasting, temporary = {}, {}
  for _, glow in ipairs(ns.Data.Enchants) do
    local names = Modes.GlowNames(glow, browse.twoHanded)
    local matches = view.needle == "" and #names > 0
    for _, name in ipairs(names) do matches = matches or Util.Matches(name, view.needle) end
    if matches then
      table.insert(glow.temporary and temporary or lasting, { kind = "enchant", glow = glow, names = names })
    end
  end
  view.entries[1] = { kind = "weapon" }
  if #lasting > 0 then addGroup(view.entries, "enchants:lasting", L.GROUP_ENCHANTING, lasting) end
  if #temporary > 0 then addGroup(view.entries, "enchants:temporary", L.GROUP_TEMPORARY, temporary) end
  local shown = #lasting + #temporary
  view.label = L.GLOW_COUNT:format(shown)
  if shown == 0 then view.empty = emptySearch(list, L.EMPTY_ENCHANTS_SEARCH) end
end

---------------------------------------------------------------------------
-- Mine: favorites and saved outfits
---------------------------------------------------------------------------

local function buildMine(view, _, list)
  queryOutfits(view)
  view.entries = outfitEntries(view.results)
  if #ns.Outfits:Query("", { mine = true }) == 0 then
    -- Nothing saved or starred at all: say how to get some.
    view.empty = { L.EMPTY_MINE, L.BROWSE_SETS, function() list:SetMode("sets") end }
  elseif #view.results == 0 then
    view.empty = emptyResults(list, L.EMPTY_RESULTS)
  end
end

---------------------------------------------------------------------------
-- The modes, in sidebar order
---------------------------------------------------------------------------

local function add(mode) Modes[#Modes + 1] = mode end

add({
  key = "sets", label = L.MODE_SETS, hint = L.MODE_SETS_HINT, search = L.SEARCH_PLACEHOLDER,
  icon = "Interface\\Icons\\INV_Chest_Cloth_17",
  build = buildSets,
  scope = function(filters, _, searching)
    filters.builtIn = true
    -- Suggested looks are not game sets; they show here only in a search.
    filters.noLooks = not searching
  end,
})
add({
  key = "themes", label = L.MODE_THEMES, hint = L.MODE_THEMES_HINT, search = L.SEARCH_THEMES,
  icon = "Interface\\Icons\\INV_Misc_Flower_02",
  opened = "theme", build = buildThemes,
  scope = function(filters, browse) filters.theme = browse.theme end,
})
add({
  key = "events", label = L.MODE_EVENTS, hint = L.MODE_EVENTS_HINT, search = L.SEARCH_EVENTS,
  icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
  opened = "event", build = buildEvents,
  scope = function(filters, browse) filters.event = browse.event end,
})
add({
  key = "places", label = L.MODE_PLACES, hint = L.MODE_PLACES_HINT, search = L.SEARCH_PLACES,
  icon = "Interface\\Icons\\INV_Misc_Map_01",
  opened = "place", build = buildPlaces,
  scope = function(filters, browse) filters.instance = browse.place end,
})
add({
  key = "pieces", label = L.MODE_PIECES, hint = L.MODE_PIECES_HINT, search = L.SEARCH_SLOTS,
  icon = "Interface\\Icons\\INV_Helmet_03",
  opened = "slot", searchInside = L.SEARCH_PIECES, build = buildPieces,
  scope = function(filters, browse) filters.slot = browse.slot end,
})
add({
  key = "enchants", label = L.MODE_ENCHANTS, hint = L.MODE_ENCHANTS_HINT, search = L.SEARCH_ENCHANTS,
  icon = "Interface\\Icons\\INV_Enchant_FormulaGood_01",
  build = buildEnchants,
  scope = function() end,
})
add({
  key = "mine", label = L.MODE_MINE, hint = L.MODE_MINE_HINT, search = L.SEARCH_PLACEHOLDER,
  icon = "Interface\\Icons\\INV_Misc_Bag_08",
  build = buildMine,
  scope = function(filters) filters.mine = true end,
})
