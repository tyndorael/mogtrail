--[[
  Mogtrail - rows of the left pane's list: how each kind of entry looks, and
  its tooltip. What a click does is OutfitList:Activate.

  Kinds: header, outfit, theme, event, place, slot, piece, enchant, weapon
  (the one shown), choice (one to choose) and back.
]]
local _, ns = ...

local L, UI, Util = ns.L, ns.UI, ns.Util

local Rows = { HEIGHT = 44 }
UI.OutfitRows = Rows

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

function Rows.CountText(entry)
  return tileCountText(entry.count, entry.hidden or 0, L.NO_OUTFITS_YET, L.OUTFIT_COUNT, L.OUTFIT_COUNT_ONE)
end

local function pieceCountText(entry)
  return tileCountText(entry.count, entry.hidden or 0, L.NO_PIECES_YET, L.PIECES_COUNT, nil)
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
  local target = ns.Entrances:GetTarget(key)
  if target then ns.Waypoints:Navigate(target, target.entrance) end
end

function Rows.Create(row)
  UI.DecorateRow(row)
  row:RegisterForClicks("LeftButtonUp")

  row.icon = UI.CreateIcon(row, 30, true)
  row.icon:SetPoint("LEFT", 8, 0)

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
  row.map:SetPoint("TOPRIGHT", -6, -5)
  UI.SetTooltip(row.map, L.MAP, L.MAP_HINT_PLACE)

  row.name = UI.CreateText(row, "GameFontNormal")
  row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 10, -1)

  row.progress = UI.CreateText(row, "GameFontHighlightSmall", "RIGHT")
  UI.SetFont(row.progress, "headingSemi", 13)
  row.progress:SetPoint("BOTTOMRIGHT", -10, 7)

  row.sub = UI.CreateText(row, "GameFontDisableSmall")
  row.sub:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 10, 1)
  row.sub:SetPoint("RIGHT", row.progress, "LEFT", -6, 0)

  -- Group headers: a soft label, its count, a thin thread under them.
  row.heading = UI.CreateText(row, "GameFontNormalLarge")
  UI.SetFont(row.heading, "headingSemi", 14)
  row.heading:SetTextColor(unpack(UI.COLORS.textSoft))
  row.heading:SetPoint("BOTTOMLEFT", 8, 8)
  row.headingCount = UI.CreateText(row, "GameFontDisableSmall", "RIGHT")
  row.headingCount:SetPoint("BOTTOMRIGHT", -10, 9)
  row.heading:SetPoint("RIGHT", row.headingCount, "LEFT", -6, 0)
  row.divider = row:CreateTexture(nil, "ARTWORK")
  row.divider:SetPoint("BOTTOMLEFT", 8, 3)
  row.divider:SetPoint("BOTTOMRIGHT", -8, 3)
  row.divider:SetHeight(1)
  row.divider:SetColorTexture(unpack(UI.COLORS.raised))

  row:SetScript("OnClick", function(self)
    UI.OutfitList:Activate(self.entry)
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
  row.name:SetTextColor(unpack(UI.COLORS.text))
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
  UI.SetRowSelected(row, outfit.id == UI.OutfitList.selectedID)
end

-- [entry kind] = function(row, entry): fills in a row prepared for that kind.
local UPDATE = {}

-- Tiles (theme, event, place, slot) step back when nothing is in them.
local function dimEmptyTile(row, entry)
  row.icon:SetDesaturated(entry.count == 0)
  if entry.count == 0 then row.name:SetTextColor(unpack(UI.COLORS.muted)) end
end

function UPDATE.header(row, entry)
  local folded = ns.db.ui.collapsed[entry.key]
  row.heading:SetText((folded and "+  " or "-  ") .. entry.label)
  row.headingCount:SetText(entry.count)
end

function UPDATE.outfit(row, entry) updateOutfitRow(row, entry.outfit) end

function UPDATE.theme(row, entry)
  row.icon:SetTexture(entry.theme.icon)
  row.name:SetText(entry.theme.name)
  row.sub:SetText(Rows.CountText(entry))
  dimEmptyTile(row, entry)
end

function UPDATE.event(row, entry)
  row.icon:SetTexture(entry.event.icon)
  row.name:SetText(entry.event.name)
  row.sub:SetText(eventSubtitle(entry))
  row.progress:SetText(Rows.CountText(entry))
  dimEmptyTile(row, entry)
end

function UPDATE.place(row, entry)
  local place = entry.place
  row.icon:SetTexture(place.kind == "raid" and ICON_RAID or ICON_DUNGEON)
  row.name:SetText(place.name)
  row.sub:SetText(placeSubtitle(entry.key, place))
  row.progress:SetText(Rows.CountText(entry))
  dimEmptyTile(row, entry)
  local hasEntrance = ns.Entrances:Get(entry.key) ~= nil
  row.map:SetShown(hasEntrance)
  row.name:SetPoint("RIGHT", hasEntrance and row.map or row, hasEntrance and "LEFT" or "RIGHT", -4, 0)
end

function UPDATE.slot(row, entry)
  local slotInfo = ns.Data.Slots.INFO[entry.slot]
  row.icon:SetTexture(ns.Compat.GetSlotTexture(slotInfo and slotInfo.slotName))
  row.name:SetText(ns.Data.Slots.Label(entry.slot))
  row.sub:SetText(pieceCountText(entry))
  dimEmptyTile(row, entry)
end

function UPDATE.piece(row, entry) updatePieceRow(row, entry.piece) end

function UPDATE.choice(row, entry)
  updatePieceRow(row, entry.piece)
  UI.SetRowSelected(row, UI.Preview:GlowWeapon() == entry.piece.id)
end

function UPDATE.weapon(row)
  local weapon = UI.Preview:GlowWeapon()
  local name, r, g, b = pieceName(weapon)
  row.icon:SetTexture((ns.Items:GetInstant(weapon)))
  row.name:SetText(name)
  row.name:SetTextColor(r, g, b)
  row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  row.sub:SetText(L.WEAPON_CHOOSE)
end

function UPDATE.enchant(row, entry)
  row.icon:SetTexture(entry.glow.icon)
  row.name:SetText(entry.names[1])
  row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
  row.sub:SetText(entry.names[2] and L.GLOW_ALSO:format(table.concat(entry.names, ", ", 2)) or "")
  UI.SetRowSelected(row, UI.Preview.glow == entry.glow.id)
end

function UPDATE.back(row, entry)
  row.icon:SetTexture(ICON_BACK)
  row.name:SetText(entry.label)
  row.sub:SetText(entry.title)
  row.name:SetPoint("RIGHT", row, "RIGHT", -4, 0)
end

function Rows.Update(row, entry)
  row.entry = entry
  prepareRow(row, entry.kind)
  UPDATE[entry.kind](row, entry)
end
