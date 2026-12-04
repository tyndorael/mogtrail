--[[
  Mogtrail - left pane: browse modes, search, filters and the list.

  Modes (db.ui.browse.mode):
    sets    built-in outfits grouped by category; groups fold
    themes  theme tiles; opening one lists its outfits
    places  dungeons and raids; opening one lists the outfits with a piece
            from there, and the pieces pane dims the other pieces
    pieces  equipment slots; opening one lists every known piece for that
            slot across all outfits. Click tries a piece on (again: takes
            it off), so a look can be built slot by slot; hover shows its
            tooltip and puts it on the source map
    enchants  weapon enchants, one row per glow; click shows it on the weapon.
            The first row opens the player's own weapons, to choose one
    mine    favorites and saved outfits

  The list shows entries of several kinds: header, outfit, theme, place,
  slot, piece, enchant, weapon (the one shown), choice (one to choose) and
  back. `self.results` holds only the outfits shown, for
  selection; `self.pieces` the pieces shown.
]]
local _, ns = ...

local L, UI, Util = ns.L, ns.UI, ns.Util
local Catalogue = ns.Data.Catalogue

local OutfitList = { choosing = false } -- choosing: the player's weapons are open in Enchants
UI.OutfitList = OutfitList

local ROW_HEIGHT = 44

-- Browse modes, in sidebar order (the sidebar is built by MainFrame).
local MODES = {
  { key = "sets", label = L.MODE_SETS, hint = L.MODE_SETS_HINT, search = L.SEARCH_PLACEHOLDER,
    icon = "Interface\\Icons\\INV_Chest_Cloth_17" },
  { key = "themes", label = L.MODE_THEMES, hint = L.MODE_THEMES_HINT, search = L.SEARCH_THEMES,
    icon = "Interface\\Icons\\INV_Misc_Flower_02" },
  { key = "events", label = L.MODE_EVENTS, hint = L.MODE_EVENTS_HINT, search = L.SEARCH_EVENTS,
    icon = "Interface\\Icons\\INV_Misc_PocketWatch_01" },
  { key = "places", label = L.MODE_PLACES, hint = L.MODE_PLACES_HINT, search = L.SEARCH_PLACES,
    icon = "Interface\\Icons\\INV_Misc_Map_01" },
  { key = "pieces", label = L.MODE_PIECES, hint = L.MODE_PIECES_HINT, search = L.SEARCH_SLOTS,
    icon = "Interface\\Icons\\INV_Helmet_03" },
  { key = "enchants", label = L.MODE_ENCHANTS, hint = L.MODE_ENCHANTS_HINT, search = L.SEARCH_ENCHANTS,
    icon = "Interface\\Icons\\INV_Enchant_FormulaGood_01" },
  { key = "mine", label = L.MODE_MINE, hint = L.MODE_MINE_HINT, search = L.SEARCH_PLACEHOLDER,
    icon = "Interface\\Icons\\INV_Misc_Bag_08" },
}
local MODE_BY_KEY = {}
for _, mode in ipairs(MODES) do MODE_BY_KEY[mode.key] = mode end

-- Filter checkboxes: key in db.ui.filters, label. Armor is a cycle button.
local FILTERS = {
  { key = "myClass", label = L.FILTER_MY_CLASS, hint = L.FILTER_MY_CLASS_HINT },
  { key = "missing", label = L.FILTER_MISSING },
  { key = "hideUnavailable", label = L.FILTER_HIDE_UNAVAILABLE, hint = L.FILTER_HIDE_UNAVAILABLE_HINT },
}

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

-- List top: below two lines of filters, or below the weapon type button.
local LIST_TOP, LIST_TOP_ENCHANTS = -114, -90

local ICON_DUNGEON = "Interface\\Icons\\INV_Misc_Key_03"
local ICON_RAID = "Interface\\Icons\\INV_Misc_Head_Dragon_01"
local ICON_BACK = "Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up"
local ICON_UPCOMING = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:0|t "
local ICON_UNANNOUNCED = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:0|t "

---------------------------------------------------------------------------
-- Text helpers
---------------------------------------------------------------------------

--- Icon + text + colour for anything not available yet; nil when live.
local function statusBadge(status, opens)
  if status == "upcoming" then
    return ICON_UPCOMING .. Util.Colorize(opens and L.STATUS_OPENS:format(opens) or L.STATUS_UPCOMING, "ffffcc40")
  elseif status == "unannounced" then
    return ICON_UNANNOUNCED .. Util.Colorize(L.STATUS_UNANNOUNCED, "ffe07070")
  end
  return nil
end

-- Tile subtitle: how many outfits (or pieces) it holds, and how many the
-- filters hide, so a tile at 0 never reads as empty when it is not.
local function tileCountText(count, hidden, emptyText, countFormat, oneText)
  if count == 0 and hidden > 0 then return L.TILE_ALL_HIDDEN:format(hidden) end
  if count == 0 then return emptyText end
  local text = (count == 1 and oneText) or countFormat:format(count)
  if hidden > 0 then text = L.TILE_SOME_HIDDEN:format(text, hidden) end
  return text
end

local function countText(entry)
  return tileCountText(entry.count, entry.hidden or 0, L.NO_OUTFITS_YET, L.OUTFIT_COUNT, L.OUTFIT_COUNT_ONE)
end

local function pieceCountText(entry)
  return tileCountText(entry.count, entry.hidden or 0, L.NO_PIECES_YET, L.PIECES_COUNT, nil)
end

-- How many of `key`'s outfits the filters hide.
local function hiddenOf(counts, allCounts, key)
  return math.max(0, (allCounts[key] or 0) - (counts[key] or 0))
end

local function minLevel(place)
  return tonumber((place.levels or ""):match("^(%d+)")) or 0
end

--- Representative icon: chest piece if any, else first piece.
local function outfitIcon(outfit)
  local pick = outfit.items[1]
  for _, item in ipairs(outfit.items) do
    if item.slot == "CHEST" then pick = item break end
  end
  if not pick then return 134400 end
  return (ns.Items:GetInstant(pick.id))
end

local function outfitSubtitle(outfit)
  local parts = {}
  if outfit.custom then
    parts[#parts + 1] = L.MY_OUTFIT
  end
  if outfit.class then
    parts[#parts + 1] = Util.ClassText(outfit.class)
  end
  if outfit.tags and outfit.tags[1] then
    parts[#parts + 1] = outfit.tags[1]
  end
  local place = outfit.instance and ns.Data.Instances[outfit.instance]
  local badge = statusBadge(ns.Outfits:GetStatus(outfit), place and place.opens)
  if badge then parts[#parts + 1] = badge end
  return table.concat(parts, " · ")
end

local function placeSubtitle(key, place)
  local parts = { L.LEVELS:format(place.levels or "?") }
  if place.zone then parts[#parts + 1] = place.zone end
  local badge = statusBadge(ns.Outfits:GetPlaceStatus(key), place.opens)
  if badge then parts[#parts + 1] = badge end
  return table.concat(parts, " · ")
end

--- When an event is on, or when it starts.
local function eventSubtitle(entry)
  if entry.active then
    return ("|T%s:0|t "):format(UI.ICONS.collected)
      .. Util.Colorize(L.EVENT_ACTIVE:format(Util.ShortDate(entry.to)), "ff66d973")
  end
  return entry.from and L.EVENT_STARTS:format(Util.ShortDate(entry.from)) or L.EVENT_NO_DATE
end

local PIECE_STATUS = {
  [ns.Collection.COLLECTED] = { icon = UI.ICONS.collected, text = L.STATUS_COLLECTED, color = UI.COLORS.success },
  [ns.Collection.OWNED] = { icon = UI.ICONS.owned, text = L.STATUS_OWNED, color = UI.COLORS.warning },
  [ns.Collection.MISSING] = { icon = UI.ICONS.missing, text = L.STATUS_MISSING, color = UI.COLORS.muted },
}

---------------------------------------------------------------------------
-- Outfit tooltip: what the set is, and every piece with its status
---------------------------------------------------------------------------

local function pieceName(itemID)
  local info = ns.Items:Get(itemID)
  if info then return info.name, ns.Compat.GetQualityColor(info.quality) end
  local muted = UI.COLORS.muted
  local text = info == false and L.UNKNOWN_ITEM:format(itemID) or L.LOADING
  return text, muted[1], muted[2], muted[3]
end

local function showOutfitTooltip(row, outfit, reloaded)
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:SetText(outfit.name, 1, 0.82, 0)
  local subtitle = outfitSubtitle(outfit)
  if subtitle ~= "" then GameTooltip:AddLine(subtitle, 0.62, 0.62, 0.66) end

  local tracking = ns.Collection:IsTrackingSupported()
  if tracking then
    GameTooltip:AddLine(L.PROGRESS_LONG:format(ns.Collection:GetProgress(outfit.items)), 1, 1, 1)
  end
  GameTooltip:AddLine(" ")

  local items, ids = {}, {}
  for _, item in ipairs(outfit.items) do items[#items + 1] = item end
  table.sort(items, function(a, b) return ns.Data.Slots.SortIndex(a.slot) < ns.Data.Slots.SortIndex(b.slot) end)
  for _, item in ipairs(items) do
    local name, r, g, b = pieceName(item.id)
    if ns.Items:Get(item.id) == nil then ids[#ids + 1] = item.id end
    local style = tracking and PIECE_STATUS[ns.Collection:GetStatus(item.id)]
    local left = ("|cff9e9ea8%s|r  %s"):format(ns.Data.Slots.Label(item.slot), name)
    if style then
      GameTooltip:AddDoubleLine(left, ("|T%s:0|t %s"):format(style.icon, style.text), r, g, b, unpack(style.color))
    else
      GameTooltip:AddLine(left, r, g, b)
    end
  end

  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L.HINT_OUTFIT_CLICK, 0.6, 0.6, 0.65)
  GameTooltip:Show()

  -- Names still loading: show the tooltip again once they arrive (once:
  -- an item that times out stays unknown).
  if #ids > 0 and not reloaded then
    ns.Items:Load(ids, function()
      if row.entry and row.entry.outfit == outfit and GameTooltip:IsOwned(row) then
        showOutfitTooltip(row, outfit, true)
      end
    end)
  end
end

--- Every enchant with this glow that the weapon type can have.
local function glowNames(glow, twoHanded)
  local names = {}
  for _, name in ipairs(glow.names) do names[#names + 1] = name end
  for _, name in ipairs(twoHanded and glow.twoHanded or {}) do names[#names + 1] = name end
  return names
end

local function showEnchantTooltip(row, names)
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:SetText(names[1], 1, 0.82, 0)
  if #names > 1 then
    GameTooltip:AddLine(L.GLOW_SAME, 0.62, 0.62, 0.66)
    for _, name in ipairs(names) do GameTooltip:AddLine(name, 1, 1, 1) end
  end
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L.HINT_GLOW_CLICK, 0.6, 0.6, 0.65)
  GameTooltip:Show()
end

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------

local function navigateToEntrance(key)
  local place = ns.Data.Instances[key]
  local spot = ns.Entrances:Get(key)
  if not (place and spot) then return end
  ns.Waypoints:Navigate({
    entrance = place.name, mapID = spot.mapID, x = spot.x, y = spot.y, zone = spot.zone,
  }, place.name)
end

local function createRow(row)
  UI.DecorateRow(row)
  row:RegisterForClicks("LeftButtonUp")

  row.icon = UI.CreateIcon(row, 32)
  row.icon:SetPoint("LEFT", 6, 0)

  row.favorite = CreateFrame("Button", nil, row)
  row.favorite:SetSize(20, 20)
  row.favorite:SetPoint("TOPRIGHT", -4, -4)
  row.favorite.icon = row.favorite:CreateTexture(nil, "ARTWORK")
  row.favorite.icon:SetAllPoints()
  row.favorite.icon:SetTexture(UI.ICONS.favorite)
  row.favorite:SetScript("OnClick", function(self)
    ns.Outfits:ToggleFavorite(self:GetParent().entry.outfit.id)
  end)
  UI.SetTooltip(row.favorite, function(self)
    return ns.Outfits:IsFavorite(self:GetParent().entry.outfit.id) and L.FAVORITE_REMOVE or L.FAVORITE_ADD
  end)

  row.map = UI.CreateButton(row, L.MAP, 44, function(self)
    navigateToEntrance(self:GetParent().entry.key)
  end)
  row.map:SetHeight(18)
  row.map:SetPoint("TOPRIGHT", -4, -4)
  UI.SetTooltip(row.map, L.MAP, L.MAP_HINT_PLACE)

  row.name = UI.CreateText(row, "GameFontNormal")
  row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -2)

  row.progress = UI.CreateText(row, "GameFontHighlightSmall", "RIGHT")
  row.progress:SetPoint("BOTTOMRIGHT", -6, 6)

  row.sub = UI.CreateText(row, "GameFontHighlightSmall")
  row.sub:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 2)
  row.sub:SetPoint("RIGHT", row.progress, "LEFT", -6, 0)
  row.sub:SetTextColor(unpack(UI.COLORS.muted))

  -- Group headers: a label on a divider line.
  row.heading = UI.CreateText(row, "GameFontNormal")
  row.heading:SetPoint("BOTTOMLEFT", 8, 7)
  row.headingCount = UI.CreateText(row, "GameFontDisableSmall", "RIGHT")
  row.headingCount:SetPoint("BOTTOMRIGHT", -8, 8)
  row.heading:SetPoint("RIGHT", row.headingCount, "LEFT", -6, 0)
  row.divider = row:CreateTexture(nil, "ARTWORK")
  row.divider:SetPoint("BOTTOMLEFT", 6, 2)
  row.divider:SetPoint("BOTTOMRIGHT", -6, 2)
  row.divider:SetHeight(1)
  row.divider:SetColorTexture(unpack(UI.COLORS.border))

  row:SetScript("OnClick", function(self)
    OutfitList:Activate(self.entry)
  end)

  -- Outfit rows: every piece and its status. Piece rows: the item's
  -- tooltip, and its source on the map.
  row:HookScript("OnEnter", function(self)
    if self.entry and self.entry.kind == "outfit" then
      showOutfitTooltip(self, self.entry.outfit)
      return
    end
    if self.entry and self.entry.kind == "enchant" then
      showEnchantTooltip(self, self.entry.names)
      return
    end
    if not (self.entry and self.entry.piece) then return end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetHyperlink(ns.Items:GetLink(self.entry.piece.id))
    GameTooltip:AddLine(" ")
    local hint = self.entry.kind == "choice" and L.HINT_WEAPON_CLICK or L.HINT_PIECE_CLICK
    GameTooltip:AddLine(hint, 0.6, 0.6, 0.65)
    GameTooltip:AddLine(L.HINT_SHIFT, 0.6, 0.6, 0.65)
    GameTooltip:AddLine(L.HINT_CTRL, 0.6, 0.6, 0.65)
    GameTooltip:Show()
    UI.ItemList:ShowSource(self.entry.piece)
  end)
  row:HookScript("OnLeave", function(self)
    local kind = self.entry and self.entry.kind
    if kind == "outfit" or kind == "enchant" then GameTooltip_Hide() return end
    if not (self.entry and self.entry.piece) then return end
    GameTooltip_Hide()
    UI.ItemList:ShowSource(nil)
  end)
end

--- "Mail · Drops from Baron Rivendare · Stratholme"
local function pieceSubtitle(piece)
  local parts = {}
  if piece.armor then parts[#parts + 1] = L["ARMOR_" .. piece.armor] end
  local best = ns.Sources:Get(piece.id)[1]
  parts[#parts + 1] = best and ns.Sources:Describe(best) or L.SOURCE_UNKNOWN_SHORT
  return table.concat(parts, " · ")
end

local function updatePieceRow(row, piece)
  local info = ns.Items:Get(piece.id)
  row.icon:SetTexture((info and info.icon) or ns.Items:GetInstant(piece.id))
  if info then
    local r, g, b = ns.Compat.GetQualityColor(info.quality)
    row.name:SetText(info.name)
    row.name:SetTextColor(r, g, b)
  else
    row.name:SetText(info == false and L.UNKNOWN_ITEM:format(piece.id) or L.LOADING)
    row.name:SetTextColor(unpack(UI.COLORS.muted))
  end
  row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  row.sub:SetText(pieceSubtitle(piece))

  local style = PIECE_STATUS[ns.Collection:GetStatus(piece.id)]
  if style then
    row.progress:SetText(("|T%s:0|t %s"):format(style.icon, style.text))
    row.progress:SetTextColor(unpack(style.color))
  end
  UI.SetRowSelected(row, ns.UI.Preview:Has(piece.slot, piece.id))
end

--- Shows the widgets one kind of row uses and resets per-row state.
local function prepareRow(row, kind)
  local isHeader = kind == "header"
  row.icon:SetShown(not isHeader)
  row.name:SetShown(not isHeader)
  row.sub:SetShown(not isHeader)
  row.progress:SetShown(not isHeader)
  row.heading:SetShown(isHeader)
  row.headingCount:SetShown(isHeader)
  row.divider:SetShown(isHeader)
  row.favorite:SetShown(kind == "outfit")
  row.map:Hide()
  row.icon:SetDesaturated(false)
  row.progress:SetText("")
  row.progress:SetTextColor(unpack(UI.COLORS.muted))
  row.name:SetTextColor(1, 0.82, 0)
  row.name:SetPoint("RIGHT", row.favorite, "LEFT", -4, 0)
  UI.SetRowSelected(row, false)
end

local function updateOutfitRow(row, outfit)
  row.icon:SetTexture(outfitIcon(outfit))
  row.name:SetText(outfit.name)
  row.sub:SetText(outfitSubtitle(outfit))

  local isFavorite = ns.Outfits:IsFavorite(outfit.id)
  row.favorite.icon:SetDesaturated(not isFavorite)
  row.favorite.icon:SetAlpha(isFavorite and 1 or 0.3)

  if ns.Collection:IsTrackingSupported() then
    local collected, total = ns.Collection:GetProgress(outfit.items)
    row.progress:SetText(L.PROGRESS:format(collected, total))
    if total > 0 and collected == total then
      row.progress:SetTextColor(unpack(UI.COLORS.success))
    end
  else
    row.progress:SetText(L.PIECES_COUNT:format(#outfit.items))
  end
  UI.SetRowSelected(row, outfit.id == OutfitList.selectedID)
end

local function updateRow(row, entry)
  row.entry = entry
  prepareRow(row, entry.kind)

  if entry.kind == "header" then
    local folded = ns.db.ui.collapsed[entry.key]
    row.heading:SetText((folded and "+  " or "-  ") .. entry.label)
    row.headingCount:SetText(entry.count)
  elseif entry.kind == "outfit" then
    updateOutfitRow(row, entry.outfit)
  elseif entry.kind == "theme" then
    row.icon:SetTexture(entry.theme.icon)
    row.icon:SetDesaturated(entry.count == 0)
    row.name:SetText(entry.theme.name)
    row.sub:SetText(countText(entry))
    if entry.count == 0 then row.name:SetTextColor(unpack(UI.COLORS.muted)) end
  elseif entry.kind == "event" then
    row.icon:SetTexture(entry.event.icon)
    row.icon:SetDesaturated(entry.count == 0)
    row.name:SetText(entry.event.name)
    row.sub:SetText(eventSubtitle(entry))
    row.progress:SetText(countText(entry))
    if entry.count == 0 then row.name:SetTextColor(unpack(UI.COLORS.muted)) end
  elseif entry.kind == "place" then
    local place = entry.place
    row.icon:SetTexture(place.kind == "raid" and ICON_RAID or ICON_DUNGEON)
    row.icon:SetDesaturated(entry.count == 0)
    row.name:SetText(place.name)
    row.sub:SetText(placeSubtitle(entry.key, place))
    row.progress:SetText(countText(entry))
    if entry.count == 0 then row.name:SetTextColor(unpack(UI.COLORS.muted)) end
    local hasEntrance = ns.Entrances:Get(entry.key) ~= nil
    row.map:SetShown(hasEntrance)
    row.name:SetPoint("RIGHT", hasEntrance and row.map or row, hasEntrance and "LEFT" or "RIGHT", -4, 0)
  elseif entry.kind == "slot" then
    local slotInfo = ns.Data.Slots.INFO[entry.slot]
    row.icon:SetTexture(ns.Compat.GetSlotTexture(slotInfo and slotInfo.slotName))
    row.icon:SetDesaturated(entry.count == 0)
    row.name:SetText(ns.Data.Slots.Label(entry.slot))
    row.sub:SetText(pieceCountText(entry))
    if entry.count == 0 then row.name:SetTextColor(unpack(UI.COLORS.muted)) end
  elseif entry.kind == "piece" then
    updatePieceRow(row, entry.piece)
  elseif entry.kind == "choice" then
    updatePieceRow(row, entry.piece)
    UI.SetRowSelected(row, UI.Preview:GlowWeapon() == entry.piece.id)
  elseif entry.kind == "weapon" then
    local weapon = UI.Preview:GlowWeapon()
    local name, r, g, b = pieceName(weapon)
    row.icon:SetTexture((ns.Items:GetInstant(weapon)))
    row.name:SetText(name)
    row.name:SetTextColor(r, g, b)
    row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.sub:SetText(L.WEAPON_CHOOSE)
  elseif entry.kind == "enchant" then
    row.icon:SetTexture(entry.glow.icon)
    row.name:SetText(entry.names[1])
    row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
    row.sub:SetText(entry.names[2] and L.GLOW_ALSO:format(table.concat(entry.names, ", ", 2)) or "")
    UI.SetRowSelected(row, UI.Preview.glow == entry.glow.id)
  elseif entry.kind == "back" then
    row.icon:SetTexture(ICON_BACK)
    row.name:SetText(entry.label)
    row.sub:SetText(entry.title)
    row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  end
end

---------------------------------------------------------------------------
-- Entries per mode
---------------------------------------------------------------------------

local function isFolded(key)
  return ns.db.ui.collapsed[key] == true
end

--- Appends a header and, unless folded, its child entries.
local function addGroup(entries, key, label, children, count)
  entries[#entries + 1] = { kind = "header", key = key, label = label, count = count or #children }
  if isFolded(key) then return end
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

local function buildSets(results)
  local groups = {} -- [group key] = outfits
  for _, outfit in ipairs(results) do
    local category = outfit.category or "look"
    local key = "sets:" .. category
    if SPLIT_BY_ARMOR[category] and outfit.armor then key = key .. ":" .. outfit.armor end
    groups[key] = groups[key] or {}
    table.insert(groups[key], outfit)
  end
  local entries = {}
  local function add(key, label)
    if groups[key] then addGroup(entries, key, label, outfitEntries(groups[key])) end
  end
  for _, category in ipairs(Catalogue.CATEGORIES) do
    local key, label = "sets:" .. category, ns.Outfits.CategoryLabel(category)
    for _, armor in ipairs(Catalogue.ARMOR) do
      add(key .. ":" .. armor, L.GROUP_ARMOR:format(label, L["ARMOR_" .. armor]))
    end
    add(key, label)
  end
  return entries
end

--- Event tiles matching `needle`, the current or next one first. Returns
--- entries, tile count.
local function buildEvents(needle, filters, openFilters)
  local counts = ns.Outfits:EventCounts(filters)
  local allCounts = ns.Outfits:EventCounts(openFilters)
  local entries = {}
  for _, item in ipairs(ns.GameEvents:List()) do
    local event = item.event
    if needle == "" or Util.Matches(event.name, needle) then
      entries[#entries + 1] = {
        kind = "event", event = event, from = item.from, to = item.to, active = item.active,
        count = counts[event.key] or 0, hidden = hiddenOf(counts, allCounts, event.key),
      }
    end
  end
  return entries, #entries
end

--- One event's outfits: its own clothes, then what goes with it.
local function addEventGroups(entries, results, eventKey)
  local groups = { own = {}, fits = {} }
  for _, outfit in ipairs(results) do
    table.insert(groups[ns.GameEvents:GetMatch(outfit, eventKey)], outfit)
  end
  if #groups.own > 0 then addGroup(entries, "events:own", L.EVENT_OWN, outfitEntries(groups.own)) end
  if #groups.fits > 0 then addGroup(entries, "events:fits", L.EVENT_FITS, outfitEntries(groups.fits)) end
end

--- Theme tiles matching `needle`, grouped. Returns entries, tile count.
local function buildThemes(needle, filters, openFilters)
  local counts = ns.Outfits:ThemeCounts(filters)
  local allCounts = ns.Outfits:ThemeCounts(openFilters)
  local entries, shown = {}, 0
  for _, group in ipairs(THEME_GROUPS) do
    local children = {}
    for _, theme in ipairs(ns.Data.Themes) do
      if theme.group == group.key and (needle == "" or Util.Matches(theme.name, needle)) then
        children[#children + 1] = {
          kind = "theme", theme = theme, count = counts[theme.key] or 0,
          hidden = hiddenOf(counts, allCounts, theme.key),
        }
      end
    end
    if #children > 0 then
      addGroup(entries, "themes:" .. group.key, group.label, children)
      shown = shown + #children
    end
  end
  return entries, shown
end

--- Slot tiles matching `needle`, in character-sheet order. Returns
--- entries, tile count.
local function buildSlots(needle, filters, openFilters)
  local counts = ns.Outfits:PieceCounts(filters)
  local allCounts = ns.Outfits:PieceCounts(openFilters)
  local entries = {}
  for _, slot in ipairs(ns.Data.Slots.ORDER) do
    if needle == "" or Util.Matches(ns.Data.Slots.Label(slot), needle) then
      entries[#entries + 1] = {
        kind = "slot", slot = slot, count = counts[slot] or 0, hidden = hiddenOf(counts, allCounts, slot),
      }
    end
  end
  return entries, #entries
end

--- Glows for the weapon type with an enchant matching `needle`. Returns
--- entries, glow count.
local function buildEnchants(needle, twoHanded)
  local lasting, temporary = {}, {}
  for _, glow in ipairs(ns.Data.Enchants) do
    local names = glowNames(glow, twoHanded)
    local matches = needle == "" and #names > 0
    for _, name in ipairs(names) do matches = matches or Util.Matches(name, needle) end
    if matches then
      table.insert(glow.temporary and temporary or lasting, { kind = "enchant", glow = glow, names = names })
    end
  end
  local entries = { { kind = "weapon" } }
  if #lasting > 0 then addGroup(entries, "enchants:lasting", L.GROUP_ENCHANTING, lasting) end
  if #temporary > 0 then addGroup(entries, "enchants:temporary", L.GROUP_TEMPORARY, temporary) end
  return entries, #lasting + #temporary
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

local function weaponKind()
  return ns.db.ui.browse.twoHanded and "twoHanded" or "oneHanded"
end

--- Place tiles matching `needle`, grouped by kind and sorted by level.
local function buildPlaces(needle, filters, openFilters)
  local counts = ns.Outfits:PlaceCounts(filters)
  local allCounts = ns.Outfits:PlaceCounts(openFilters)
  local byKind = {}
  for key, place in pairs(ns.Data.Instances) do
    local matches = needle == "" or Util.Matches(place.name, needle) or Util.Matches(place.zone, needle)
    local available = not filters.hideUnavailable or ns.Outfits:GetPlaceStatus(key) == "live"
    if matches and available then
      byKind[place.kind] = byKind[place.kind] or {}
      table.insert(byKind[place.kind], {
        kind = "place", key = key, place = place, count = counts[key] or 0,
        hidden = hiddenOf(counts, allCounts, key),
      })
    end
  end
  local entries, shown = {}, 0
  for _, group in ipairs(PLACE_GROUPS) do
    local children = byKind[group.key]
    if children then
      table.sort(children, function(a, b)
        local levelA, levelB = minLevel(a.place), minLevel(b.place)
        if levelA ~= levelB then return levelA < levelB end
        return a.place.name < b.place.name
      end)
      addGroup(entries, "places:" .. group.key, group.label, children)
      shown = shown + #children
    end
  end
  return entries, shown
end

---------------------------------------------------------------------------
-- Pane
---------------------------------------------------------------------------

function OutfitList:Create(parent)
  local db = ns.db
  local panel = UI.CreatePanel(parent)
  self.frame = panel
  self.query = ""

  local heading = UI.CreateHeading(panel, L.OUTFITS) -- then the mode's name
  heading:SetPoint("TOPLEFT", 12, -10)
  self.heading = heading

  -- "24 outfits · 12 hidden": the hidden part says the filters are at
  -- work, and a click on it clears them (the search stays).
  local countButton = CreateFrame("Button", nil, panel)
  countButton:SetSize(170, 18)
  countButton:SetPoint("TOPRIGHT", -8, -11)
  countButton.hidden = 0
  local count = UI.CreateText(countButton, "GameFontDisableSmall", "RIGHT")
  count:SetPoint("RIGHT", -2, 0)
  self.count, self.countButton = count, countButton
  countButton:SetScript("OnClick", function(button)
    if button.hidden > 0 then
      PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
      self:ClearFilters(true)
    end
  end)
  -- Hover lights the count up when a click would do something.
  countButton:SetScript("OnEnter", function(button)
    if button.hidden > 0 then count:SetTextColor(1, 1, 1) end
  end)
  countButton:SetScript("OnLeave", function() count:SetTextColor(0.5, 0.5, 0.5) end)
  UI.SetTooltip(countButton, function(button)
    return button.hidden > 0 and L.HIDDEN_TITLE:format(button.hidden) or nil
  end, function() return self:ActiveFiltersText() end)

  local search = UI.CreateSearchBox(panel, L.SEARCH_PLACEHOLDER, function(text)
    self.query = text
    self:Refresh()
  end)
  search:SetPoint("TOPLEFT", 16, -36)
  search:SetPoint("TOPRIGHT", -10, -36)
  self.search = search

  -- Two columns: my class, missing / available now, armor.
  self.filterChecks = {}
  for index, filter in ipairs(FILTERS) do
    local check = UI.CreateCheckbox(panel, filter.label, function(checked)
      db.ui.filters[filter.key] = checked
      self:Refresh()
    end)
    local column, line = (index - 1) % 2, math.floor((index - 1) / 2)
    check:SetPoint("TOPLEFT", 8 + column * 128, -62 - line * 24)
    check:SetChecked(db.ui.filters[filter.key])
    if filter.hint then UI.SetTooltip(check, filter.label, filter.hint) end
    self.filterChecks[filter.key] = check
  end

  local missing = self.filterChecks.missing
  if not ns.Collection:IsTrackingSupported() then
    missing:Disable()
    missing.label:SetTextColor(unpack(UI.COLORS.muted))
    UI.SetTooltip(missing, L.FILTER_MISSING, L.FILTER_MISSING_UNAVAILABLE)
  end

  local armor = UI.CreateButton(panel, "", 128, function(_, button)
    self:CycleArmor(button == "RightButton")
  end)
  armor:SetHeight(20)
  armor:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  armor:SetPoint("TOPLEFT", 140, -88)
  UI.SetTooltip(armor, L.FILTER_ARMOR_TITLE, L.FILTER_ARMOR_HINT)
  self.armorButton = armor

  -- Enchants has no outfits to filter: one button for the weapon type.
  local weapon = UI.CreateButton(panel, "", 170, function() self:ToggleWeaponKind() end)
  weapon:SetHeight(20)
  weapon:SetPoint("TOPLEFT", 8, -64)
  UI.SetTooltip(weapon, L.WEAPON_KIND_TITLE, L.WEAPON_KIND_HINT)
  self.weaponButton = weapon

  local list = UI.CreateScrollList(panel, {
    rowHeight = ROW_HEIGHT,
    createRow = createRow,
    updateRow = updateRow,
  })
  list:SetPoint("TOPLEFT", 4, LIST_TOP)
  list:SetPoint("BOTTOMRIGHT", -4, 4)
  self.list = list

  self.empty = UI.CreateEmptyState(list, "", L.EMPTY_RESULTS_ACTION, function()
    if self.emptyAction then self.emptyAction() end
  end)

  self:SyncControls()
  return panel
end

--- One sidebar entry per browse mode, in order. MainFrame places them;
--- call before Create so the open mode is marked from the start.
function OutfitList:CreateNav(parent)
  self.tabs = {}
  local buttons = {}
  for _, mode in ipairs(MODES) do
    local button = UI.CreateNavButton(parent, mode.label, mode.icon, function()
      self:SetMode(mode.key)
    end)
    UI.SetTooltip(button, mode.label, mode.hint)
    self.tabs[mode.key] = button
    buttons[#buttons + 1] = button
  end
  return buttons
end

--- Sidebar, heading, placeholder and armor label follow the saved state.
function OutfitList:SyncControls()
  local browse = ns.db.ui.browse
  if not MODE_BY_KEY[browse.mode] then browse.mode = "sets" end
  for key, tab in pairs(self.tabs or {}) do
    UI.SetNavSelected(tab, key == browse.mode)
  end
  local mode = MODE_BY_KEY[browse.mode]
  self.heading:SetText(mode.label)
  local inRoot = (browse.mode == "themes" and not browse.theme) or (browse.mode == "places" and not browse.place)
    or (browse.mode == "pieces" and not browse.slot) or (browse.mode == "events" and not browse.event)
    or browse.mode == "enchants"
  local inside = browse.mode == "pieces" and L.SEARCH_PIECES or L.SEARCH_PLACEHOLDER
  self.search.hint:SetText(self.choosing and L.SEARCH_WEAPONS or inRoot and mode.search or inside)

  local armor = ns.db.ui.filters.armor
  self.armorButton:SetText(L.FILTER_ARMOR:format(armor and L["ARMOR_" .. armor] or L.ARMOR_ANY))

  local enchants = browse.mode == "enchants"
  for _, check in pairs(self.filterChecks) do check:SetShown(not enchants) end
  self.armorButton:SetShown(not enchants)
  self.weaponButton:SetShown(enchants)
  self.weaponButton:SetText(L.WEAPON_KIND:format(browse.twoHanded and L.WEAPON_TWO_HANDED or L.WEAPON_ONE_HANDED))
  self.list:SetPoint("TOPLEFT", 4, enchants and LIST_TOP_ENCHANTS or LIST_TOP)
end

local function clearSearch(self)
  self.query = ""
  self.search:SetText("")
end

function OutfitList:SetMode(modeKey)
  if not MODE_BY_KEY[modeKey] then return end
  local entering = modeKey == "pieces" and ns.db.ui.browse.mode ~= "pieces"
  ns.db.ui.browse.mode = modeKey
  self.choosing = false
  -- Pieces starts from a bare character (Mix & match keeps what is on).
  if entering and not ns.db.ui.mixMode and UI.Preview.model then
    UI.Preview:SetOutfit({})
  end
  clearSearch(self)
  self:SyncControls()
  self:Refresh()
end

--- Opens a theme, event, place, slot or the weapons, as the mode has it;
--- nil goes back.
function OutfitList:Open(key)
  local browse = ns.db.ui.browse
  if browse.mode == "themes" then
    browse.theme = key
  elseif browse.mode == "events" then
    browse.event = key
  elseif browse.mode == "places" then
    browse.place = key
  elseif browse.mode == "pieces" then
    browse.slot = key
  elseif browse.mode == "enchants" then
    self.choosing = key ~= nil -- the player's weapons
  end
  clearSearch(self)
  self:SyncControls()
  self:Refresh()
end

function OutfitList:ToggleGroup(key)
  ns.db.ui.collapsed[key] = (not isFolded(key)) or nil
  self:Refresh(true)
end

function OutfitList:CycleArmor(reset)
  local filters = ns.db.ui.filters
  local nextArmor
  if not reset then
    if not filters.armor then
      nextArmor = Catalogue.ARMOR[1]
    else
      for index, armor in ipairs(Catalogue.ARMOR) do
        if armor == filters.armor then nextArmor = Catalogue.ARMOR[index + 1] end
      end
    end
  end
  filters.armor = nextArmor
  self:SyncControls()
  self:Refresh()
end

--- Pieces view click: Shift links the piece, Ctrl opens the dressing room.
--- Otherwise the undressed preview shows just this piece, or adds it to
--- the others with Mix & match; clicking a piece that is on takes it off.
function OutfitList:TogglePiece(piece)
  local link = ns.Items:GetLink(piece.id)
  if (IsShiftKeyDown() or IsControlKeyDown()) and HandleModifiedItemClick(link) then return end
  local preview = UI.Preview
  if preview:Has(piece.slot, piece.id) then
    preview:RemoveItem(piece.slot)
  elseif ns.db.ui.mixMode then
    preview:SetItem(piece.slot, piece.id)
  else
    preview:SetOutfit({ piece })
  end
end

--- Enchants view click: shows the glow, or takes it off when it is on.
function OutfitList:ToggleGlow(glow)
  local isOn = UI.Preview.glow == glow.id
  UI.Preview:SetWeapon(weaponKind(), not isOn and glow.id)
end

--- Own weapons click: Shift links it, Ctrl opens the dressing room. Else
--- the glow goes on it, or back to the worn weapon when it was chosen.
function OutfitList:ChooseWeapon(weapon)
  local link = ns.Items:GetLink(weapon.id)
  if (IsShiftKeyDown() or IsControlKeyDown()) and HandleModifiedItemClick(link) then return end
  local isChosen = ns.db.ui.glowWeapon[weapon.kind] == weapon.id
  UI.Preview:ChooseWeapon(not isChosen and weapon.id or nil)
end

--- More of the game's weapons are known: list the player's.
function OutfitList:OnWeaponsChanged()
  if self.choosing then self:Refresh(true) end
end

--- One-handed or two-handed: the enchants listed and the weapon shown. A
--- glow the new type cannot have goes off.
function OutfitList:ToggleWeaponKind()
  local browse = ns.db.ui.browse
  browse.twoHanded = not browse.twoHanded
  local keep = false
  for _, glow in ipairs(ns.Data.Enchants) do
    if glow.id == UI.Preview.glow and #glowNames(glow, browse.twoHanded) > 0 then keep = glow.id end
  end
  UI.Preview:SetWeapon(weaponKind(), keep)
  self:SyncControls()
  self:Refresh()
end

--- The preview changed: repaint which pieces or glow are on.
function OutfitList:OnPreviewChanged()
  local mode = ns.db.ui.browse.mode
  if (mode == "pieces" or mode == "enchants") and self.list then self.list:Render() end
end

--- Handles a click on any list entry.
function OutfitList:Activate(entry)
  if not entry then return end
  if entry.kind == "header" then
    self:ToggleGroup(entry.key)
  elseif entry.kind == "outfit" then
    self:Select(entry.outfit.id)
  elseif entry.kind == "theme" then
    self:Open(entry.theme.key)
  elseif entry.kind == "event" then
    self:Open(entry.event.key)
  elseif entry.kind == "slot" then
    self:Open(entry.slot)
  elseif entry.kind == "piece" then
    self:TogglePiece(entry.piece)
  elseif entry.kind == "enchant" then
    self:ToggleGlow(entry.glow)
  elseif entry.kind == "weapon" then
    self:Open("weapons")
  elseif entry.kind == "choice" then
    self:ChooseWeapon(entry.piece)
  elseif entry.kind == "place" then
    self:Open(entry.key)
  elseif entry.kind == "back" then
    self:Open(nil)
  end
end

--- Turns every filter off; also clears the search unless `keepSearch`.
function OutfitList:ClearFilters(keepSearch)
  local filters = ns.db.ui.filters
  for key, check in pairs(self.filterChecks) do
    filters[key] = false
    check:SetChecked(false)
  end
  filters.armor = nil
  if not keepSearch then
    clearSearch(self) -- also triggers Refresh via OnTextChanged in game
  end
  self:SyncControls()
  self:Refresh()
end

--- "My class, Armor: Plate", then what a click does: the count's tooltip.
function OutfitList:ActiveFiltersText()
  local saved, active = ns.db.ui.filters, {}
  for _, filter in ipairs(FILTERS) do
    if saved[filter.key] then active[#active + 1] = filter.label end
  end
  if saved.armor then active[#active + 1] = L.FILTER_ARMOR:format(L["ARMOR_" .. saved.armor]) end
  return L.HIDDEN_BY:format(table.concat(active, ", ")) .. "\n" .. L.HIDDEN_CLICK
end

--- The same filters with only the mode's own left on (no class, missing,
--- availability or armor), to count what the filters hide.
local function withoutFilters(filters)
  local open = {}
  for key, value in pairs(filters) do open[key] = value end
  open.myClass, open.missing, open.hideUnavailable, open.armor = false, false, false, nil
  return open
end

--- Query filters for the current mode and saved filter settings.
function OutfitList:QueryFilters()
  local saved, browse = ns.db.ui.filters, ns.db.ui.browse
  local filters = {
    myClass = saved.myClass, missing = saved.missing,
    hideUnavailable = saved.hideUnavailable, armor = saved.armor,
  }
  if browse.mode == "sets" then
    filters.builtIn = true
    -- Suggested looks are not game sets; they show here only in a search.
    filters.noLooks = Util.Normalize(self.query) == ""
  elseif browse.mode == "mine" then
    filters.mine = true
  elseif browse.mode == "themes" then
    filters.theme = browse.theme
  elseif browse.mode == "events" then
    filters.event = browse.event
  elseif browse.mode == "places" then
    filters.instance = browse.place
  elseif browse.mode == "pieces" then
    filters.slot = browse.slot
  end
  return filters
end

--- Sets the empty-state text and its button (nil label hides it).
function OutfitList:SetEmpty(shown, message, actionLabel, action)
  self.empty:SetShown(shown)
  if not shown then return end
  self.empty.text:SetText(message)
  self.empty.button:SetShown(actionLabel ~= nil)
  self.empty.button:SetText(actionLabel or "")
  self.emptyAction = action
end

function OutfitList:Refresh(keepScroll)
  local browse = ns.db.ui.browse
  local filters = self:QueryFilters()
  local needle = Util.Normalize(self.query)
  local entries, label
  local results = {} -- outfits; stays empty at the roots and in pieces
  local pieces = {}
  local hidden = 0 -- outfits or pieces the filters hide (lists only, not tiles)
  local clear = function() self:ClearFilters() end

  if browse.mode == "themes" and not browse.theme then
    local shown
    entries, shown = buildThemes(needle, filters, withoutFilters(filters))
    label = L.THEME_COUNT:format(shown)
    self:SetEmpty(shown == 0, L.EMPTY_THEMES_SEARCH, L.CLEAR_SEARCH, function()
      clearSearch(self)
      self:Refresh()
    end)
  elseif browse.mode == "events" and not browse.event then
    local shown
    entries, shown = buildEvents(needle, filters, withoutFilters(filters))
    label = L.EVENT_COUNT:format(shown)
    self:SetEmpty(shown == 0, L.EMPTY_EVENTS_SEARCH, L.CLEAR_SEARCH, function()
      clearSearch(self)
      self:Refresh()
    end)
  elseif browse.mode == "places" and not browse.place then
    local shown
    entries, shown = buildPlaces(needle, filters, withoutFilters(filters))
    label = L.PLACE_COUNT:format(shown)
    self:SetEmpty(shown == 0, L.EMPTY_PLACES_SEARCH, L.EMPTY_RESULTS_ACTION, clear)
  elseif self.choosing then
    ns.Weapons:Load()
    pieces = ownedWeapons(needle, weaponKind())
    label = L.WEAPON_COUNT:format(#pieces)
    entries = { { kind = "back", label = L.BACK_TO_ENCHANTS, title = label } }
    for _, weapon in ipairs(pieces) do
      entries[#entries + 1] = { kind = "choice", piece = weapon }
    end
    local percent = ns.Weapons:Progress()
    if percent then
      self:SetEmpty(true, L.WEAPONS_LOADING:format(percent))
    elseif needle ~= "" then
      self:SetEmpty(#pieces == 0, L.EMPTY_WEAPONS_SEARCH, L.CLEAR_SEARCH, function()
        clearSearch(self)
        self:Refresh()
      end)
    else
      self:SetEmpty(#pieces == 0, L.EMPTY_WEAPONS, L.BACK_TO_ENCHANTS, function() self:Open(nil) end)
    end
    self:LoadPieceNames(ns.Weapons:Owned(weaponKind()))
  elseif browse.mode == "enchants" then
    local shown
    entries, shown = buildEnchants(needle, browse.twoHanded)
    label = L.GLOW_COUNT:format(shown)
    self:SetEmpty(shown == 0, L.EMPTY_ENCHANTS_SEARCH, L.CLEAR_SEARCH, function()
      clearSearch(self)
      self:Refresh()
    end)
  elseif browse.mode == "pieces" and not browse.slot then
    local shown
    entries, shown = buildSlots(needle, filters, withoutFilters(filters))
    label = L.SLOT_COUNT:format(shown)
    self:SetEmpty(shown == 0, L.EMPTY_SLOTS_SEARCH, L.CLEAR_SEARCH, function()
      clearSearch(self)
      self:Refresh()
    end)
  elseif browse.mode == "pieces" then
    pieces = ns.Outfits:Pieces(self.query, filters)
    local title = ns.Data.Slots.Label(browse.slot) .. " · " .. L.PIECES_COUNT:format(#pieces)
    entries = { { kind = "back", label = L.BACK_TO_SLOTS, title = title } }
    for _, piece in ipairs(pieces) do
      entries[#entries + 1] = { kind = "piece", piece = piece }
    end
    label = L.PIECES_COUNT:format(#pieces)
    hidden = #ns.Outfits:Pieces(self.query, withoutFilters(filters)) - #pieces
    self:SetEmpty(#pieces == 0, L.EMPTY_SLOT, L.EMPTY_RESULTS_ACTION, clear)
    self:LoadPieceNames(pieces)
  else
    results = ns.Outfits:Query(self.query, filters)
    hidden = #ns.Outfits:Query(self.query, withoutFilters(filters)) - #results
    if browse.mode == "sets" then
      entries = buildSets(results)
      self:SetEmpty(#results == 0, L.EMPTY_RESULTS, L.EMPTY_RESULTS_ACTION, clear)
    elseif browse.mode == "mine" then
      entries = outfitEntries(results)
      if #ns.Outfits:Query("", { mine = true }) == 0 then
        -- Nothing saved or starred at all: say how to get some.
        self:SetEmpty(true, L.EMPTY_MINE, L.BROWSE_SETS, function() self:SetMode("sets") end)
      else
        self:SetEmpty(#results == 0, L.EMPTY_RESULTS, L.EMPTY_RESULTS_ACTION, clear)
      end
    else
      local back = function() self:Open(nil) end
      local title, backLabel, emptyText
      if browse.mode == "themes" then
        local theme = ns.Data.ThemesByKey[browse.theme]
        title, backLabel, emptyText = theme and theme.name or browse.theme, L.BACK_TO_THEMES, L.EMPTY_THEME
      elseif browse.mode == "events" then
        local event = ns.Data.EventsByKey[browse.event]
        title, backLabel, emptyText = event and event.name or browse.event, L.BACK_TO_EVENTS, L.EMPTY_EVENT
      else
        local place = ns.Data.Instances[browse.place]
        title, backLabel, emptyText = place and place.name or browse.place, L.BACK_TO_PLACES, L.EMPTY_PLACE
      end
      entries = { { kind = "back", label = backLabel, title = title .. " · " .. countText({ count = #results }) } }
      if browse.mode == "events" then
        addEventGroups(entries, results, browse.event)
      else
        for _, entry in ipairs(outfitEntries(results)) do entries[#entries + 1] = entry end
      end
      self:SetEmpty(#results == 0, emptyText, backLabel, back)
    end
    label = #results == 1 and L.OUTFIT_COUNT_ONE or L.OUTFIT_COUNT:format(#results)
  end

  self.entries, self.results, self.pieces = entries, results, pieces
  self.list:SetData(entries, keepScroll)
  hidden = math.max(0, hidden)
  self.countButton.hidden = hidden
  self.count:SetText(hidden > 0 and L.COUNT_HIDDEN:format(label, hidden) or label)

  -- The pieces pane dims pieces that do not come from the opened place.
  if UI.ItemList.frame then
    UI.ItemList:SetPlaceFocus(browse.mode == "places" and browse.place or nil)
  end
  -- In Pieces the character shows only the previewed pieces, no own gear.
  if UI.Preview.model then
    UI.Preview:SetSolo(browse.mode == "pieces")
    local enchants = browse.mode == "enchants"
    UI.Preview:SetWeapon(enchants and weaponKind(), enchants and UI.Preview.glow)
  end
end

--- Piece names arrive asynchronously; once they do, list (and sort) again.
function OutfitList:LoadPieceNames(pieces)
  local missing = {}
  for _, piece in ipairs(pieces) do
    if ns.Items:Get(piece.id) == nil then missing[#missing + 1] = piece.id end
  end
  if #missing == 0 then return end
  local browse = ns.db.ui.browse
  local mode, slot, choosing = browse.mode, browse.slot, self.choosing
  ns.Items:Load(missing, function()
    if browse.mode == mode and browse.slot == slot and self.choosing == choosing then self:Refresh(true) end
  end)
end

function OutfitList:Select(outfitID)
  self.selectedID = outfitID
  ns.db.ui.lastOutfitID = outfitID
  self.list:Render()
  ns:Fire("OUTFIT_SELECTED", ns.Outfits:Get(outfitID))
end

--- Shows a saved outfit where it lives (Mine) and selects it.
function OutfitList:Reveal(outfitID)
  local outfit = ns.Outfits:Get(outfitID)
  if outfit and outfit.custom and ns.db.ui.browse.mode ~= "mine" then
    self:SetMode("mine")
  end
  self:Select(outfitID)
end

--- Selects the saved outfit if it is listed, else the first one listed
--- (top of the list, not first by name), else keeps showing the saved one,
--- so the window never opens blank.
function OutfitList:SelectInitial()
  local wanted = ns.db.ui.lastOutfitID
  local firstShown
  for index, entry in ipairs(self.entries or {}) do
    if entry.kind == "outfit" then
      firstShown = firstShown or entry.outfit
      if entry.outfit.id == wanted then
        self.list:ScrollTo(index)
        return self:Select(wanted)
      end
    end
  end
  local first = firstShown or (self.results and self.results[1])
  if first then
    self:Select(first.id)
  elseif ns.Outfits:Get(wanted) then
    self:Select(wanted)
  else
    ns:Fire("OUTFIT_SELECTED", nil)
  end
end
