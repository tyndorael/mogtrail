--[[
  Mogtrail - left pane: search, filters and the list of outfits.
]]
local _, ns = ...

local L, UI, Util = ns.L, ns.UI, ns.Util

local OutfitList = {}
UI.OutfitList = OutfitList

local ROW_HEIGHT = 44

-- Filter checkboxes in display order: key in db.ui.filters, label.
local FILTERS = {
  { key = "myClass", label = L.FILTER_MY_CLASS },
  { key = "favorites", label = L.FILTER_FAVORITES },
  { key = "missing", label = L.FILTER_MISSING },
  { key = "custom", label = L.FILTER_CUSTOM },
}

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------

--- Representative icon: chest piece if any, else first piece.
local function outfitIcon(outfit)
  local pick = outfit.items[1]
  for _, item in ipairs(outfit.items) do
    if item.slot == "CHEST" then pick = item break end
  end
  if not pick then return 134400 end
  return (ns.Items:GetInstant(pick.id))
end

local function subtitle(outfit)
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
  return table.concat(parts, " · ")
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
    ns.Outfits:ToggleFavorite(self:GetParent().outfit.id)
  end)
  UI.SetTooltip(row.favorite, function(self)
    return ns.Outfits:IsFavorite(self:GetParent().outfit.id) and L.FAVORITE_REMOVE or L.FAVORITE_ADD
  end)

  row.name = UI.CreateText(row, "GameFontNormal")
  row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -2)
  row.name:SetPoint("RIGHT", row.favorite, "LEFT", -4, 0)

  row.progress = UI.CreateText(row, "GameFontHighlightSmall", "RIGHT")
  row.progress:SetPoint("BOTTOMRIGHT", -6, 6)

  row.sub = UI.CreateText(row, "GameFontHighlightSmall")
  row.sub:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 2)
  row.sub:SetPoint("RIGHT", row.progress, "LEFT", -6, 0)
  row.sub:SetTextColor(unpack(UI.COLORS.muted))

  row:SetScript("OnClick", function(self)
    OutfitList:Select(self.outfit.id)
  end)
end

local function updateRow(row, outfit)
  row.outfit = outfit
  row.icon:SetTexture(outfitIcon(outfit))
  row.name:SetText(outfit.name)
  row.sub:SetText(subtitle(outfit))

  local isFavorite = ns.Outfits:IsFavorite(outfit.id)
  row.favorite.icon:SetDesaturated(not isFavorite)
  row.favorite.icon:SetAlpha(isFavorite and 1 or 0.3)

  if ns.Collection:IsTrackingSupported() then
    local collected, total = ns.Collection:GetProgress(outfit.items)
    row.progress:SetText(L.PROGRESS:format(collected, total))
    if total > 0 and collected == total then
      row.progress:SetTextColor(unpack(UI.COLORS.success))
    else
      row.progress:SetTextColor(unpack(UI.COLORS.muted))
    end
  else
    row.progress:SetText(L.PIECES_COUNT:format(#outfit.items))
    row.progress:SetTextColor(unpack(UI.COLORS.muted))
  end

  UI.SetRowSelected(row, outfit.id == OutfitList.selectedID)
end

---------------------------------------------------------------------------
-- Pane
---------------------------------------------------------------------------
function OutfitList:Create(parent)
  local db = ns.db
  local panel = UI.CreatePanel(parent)
  self.frame = panel
  self.query = ""

  local heading = UI.CreateHeading(panel, L.OUTFITS)
  heading:SetPoint("TOPLEFT", 10, -10)

  local count = UI.CreateText(panel, "GameFontDisableSmall", "RIGHT")
  count:SetPoint("TOPRIGHT", -10, -14)
  self.count = count

  local search = UI.CreateSearchBox(panel, L.SEARCH_PLACEHOLDER, function(text)
    self.query = text
    self:Refresh()
  end)
  search:SetPoint("TOPLEFT", 16, -36)
  search:SetPoint("TOPRIGHT", -10, -36)
  self.search = search

  -- Two columns of filter checkboxes.
  self.filterChecks = {}
  for index, filter in ipairs(FILTERS) do
    local check = UI.CreateCheckbox(panel, filter.label, function(checked)
      db.ui.filters[filter.key] = checked
      self:Refresh()
    end)
    local column, line = (index - 1) % 2, math.floor((index - 1) / 2)
    check:SetPoint("TOPLEFT", 8 + column * 128, -64 - line * 24)
    check:SetChecked(db.ui.filters[filter.key])
    self.filterChecks[filter.key] = check
  end

  local missing = self.filterChecks.missing
  if not ns.Collection:IsTrackingSupported() then
    missing:Disable()
    missing.label:SetTextColor(unpack(UI.COLORS.muted))
    UI.SetTooltip(missing, L.FILTER_MISSING, L.FILTER_MISSING_UNAVAILABLE)
  end

  local list = UI.CreateScrollList(panel, {
    rowHeight = ROW_HEIGHT,
    createRow = createRow,
    updateRow = updateRow,
  })
  list:SetPoint("TOPLEFT", 4, -118)
  list:SetPoint("BOTTOMRIGHT", -4, 4)
  self.list = list

  self.empty = UI.CreateEmptyState(list, L.EMPTY_RESULTS, L.EMPTY_RESULTS_ACTION, function()
    self:ClearFilters()
  end)

  return panel
end

function OutfitList:ClearFilters()
  for key, check in pairs(self.filterChecks) do
    ns.db.ui.filters[key] = false
    check:SetChecked(false)
  end
  self.search:SetText("") -- triggers Refresh via OnTextChanged
  self:Refresh()
end

function OutfitList:Refresh(keepScroll)
  self.results = ns.Outfits:Query(self.query, ns.db.ui.filters)
  self.list:SetData(self.results, keepScroll)
  self.empty:SetShown(#self.results == 0)

  local total = #self.results
  self.count:SetText(total == 1 and L.OUTFIT_COUNT_ONE or L.OUTFIT_COUNT:format(total))
end

function OutfitList:Select(outfitID)
  self.selectedID = outfitID
  ns.db.ui.lastOutfitID = outfitID
  self.list:Render()
  ns:Fire("OUTFIT_SELECTED", ns.Outfits:Get(outfitID))
end

--- Selects the saved outfit, or the first result, so the window never
--- opens to a blank preview.
function OutfitList:SelectInitial()
  local wanted = ns.db.ui.lastOutfitID
  for index, outfit in ipairs(self.results or {}) do
    if outfit.id == wanted then
      self.list:ScrollTo(index)
      return self:Select(outfit.id)
    end
  end
  local first = self.results and self.results[1]
  if first then
    self:Select(first.id)
  else
    ns:Fire("OUTFIT_SELECTED", nil)
  end
end
