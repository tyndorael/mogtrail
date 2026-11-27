--[[
  Mogtrail - right pane: pieces of the selected outfit, their collection
  status and where each one comes from.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI
local Slots = ns.Data.Slots
local Collection = ns.Collection

local ItemList = {}
UI.ItemList = ItemList

local ROW_HEIGHT = 50
local ELSEWHERE_ALPHA = 0.45 -- pieces not from the place being browsed

local STATUS_STYLE = {
  [Collection.COLLECTED] = { icon = UI.ICONS.collected, text = L.STATUS_COLLECTED, color = UI.COLORS.success },
  [Collection.OWNED] = { icon = UI.ICONS.owned, text = L.STATUS_OWNED, color = UI.COLORS.warning },
  [Collection.MISSING] = { icon = UI.ICONS.missing, text = L.STATUS_MISSING, color = UI.COLORS.muted },
}

---------------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------------

local function sourceLine(itemID)
  local best = ns.Sources:Get(itemID)[1]
  if not best then
    return L.NO_SOURCE, nil
  end
  local tag = best.learned and ("|cff59d96c" .. L.SOURCE_SEEN .. "|r")
    or ("|cff9e9ea8" .. L.SOURCE_CLASSIC .. "|r")
  return ns.Sources:Describe(best), tag, best
end

local function showItemTooltip(row)
  local item = row.item
  GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
  GameTooltip:SetHyperlink(ns.Items:GetLink(item.id)) -- Tooltip.lua appends sources
  GameTooltip:AddLine(" ")
  GameTooltip:AddLine(L.HINT_CLICK, 0.6, 0.6, 0.65)
  GameTooltip:AddLine(L.HINT_SHIFT, 0.6, 0.6, 0.65)
  GameTooltip:AddLine(L.HINT_CTRL, 0.6, 0.6, 0.65)
  GameTooltip:Show()
end

local function togglePreview(row)
  local item = row.item
  if ns.UI.Preview:Has(item.slot, item.id) then
    ns.UI.Preview:RemoveItem(item.slot)
  else
    ns.UI.Preview:SetItem(item.slot, item.id)
  end
end

local function createRow(row)
  UI.DecorateRow(row)
  row:RegisterForClicks("LeftButtonUp")

  row.check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
  row.check:SetSize(22, 22)
  row.check:SetPoint("LEFT", 2, 0)
  row.check:SetScript("OnClick", function(self) togglePreview(self:GetParent()) end)
  UI.SetTooltip(row.check, L.SHOW_ON_MODEL, L.SHOW_ON_MODEL_HINT)

  row.icon = UI.CreateIcon(row, 34)
  row.icon:SetPoint("LEFT", row.check, "RIGHT", 2, 0)

  row.statusIcon = row:CreateTexture(nil, "ARTWORK")
  row.statusIcon:SetSize(14, 14)
  row.statusText = UI.CreateText(row, "GameFontHighlightSmall", "RIGHT")
  row.statusText:SetPoint("TOPRIGHT", -8, -7)
  row.statusIcon:SetPoint("RIGHT", row.statusText, "LEFT", -3, 0)

  row.name = UI.CreateText(row, "GameFontNormal")
  row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 0)
  row.name:SetPoint("RIGHT", row.statusIcon, "LEFT", -6, 0)

  row.map = UI.CreateButton(row, L.MAP, 48)
  row.map:SetHeight(20)
  row.map:SetPoint("BOTTOMRIGHT", -6, 5)
  row.map:SetScript("OnClick", function(self)
    local parent = self:GetParent()
    local info = ns.Items:Get(parent.item.id)
    ns.Waypoints:Navigate(parent.locatable, info and info.name or "")
  end)
  UI.SetTooltip(row.map, L.MAP, function(self)
    local locatable = self:GetParent().locatable
    if locatable and locatable.entrance then
      return L.MAP_HINT_ENTRANCE:format(locatable.entrance)
    end
    return L.MAP_HINT
  end)

  row.source = UI.CreateText(row, "GameFontHighlightSmall")
  row.source:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 0)
  row.source:SetPoint("RIGHT", row.map, "LEFT", -6, 0)

  row:SetScript("OnClick", function(self)
    local link = ns.Items:GetLink(self.item.id)
    -- Standard WoW modifiers: shift = link to chat, ctrl = dressing room.
    if (IsShiftKeyDown() or IsControlKeyDown()) and HandleModifiedItemClick(link) then return end
    togglePreview(self)
  end)
  row:SetScript("OnEnter", showItemTooltip)
  row:SetScript("OnLeave", GameTooltip_Hide)
  -- The map follows the hovered piece, then goes back to the outfit's.
  row:HookScript("OnEnter", function(self) ItemList:ShowSource(self.item) end)
  row:HookScript("OnLeave", function() ItemList:ShowSource(nil) end)
end

local function updateRow(row, item)
  row.item = item
  local info = ns.Items:Get(item.id)
  local icon = ns.Items:GetInstant(item.id)
  row.icon:SetTexture((info and info.icon) or icon)

  if info then
    local r, g, b = ns.Compat.GetQualityColor(info.quality)
    row.name:SetText(info.name)
    row.name:SetTextColor(r, g, b)
  else
    local text = L.LOADING
    if info == false then
      -- Pieces of raids not open yet are often missing from the client.
      local outfit = ItemList.outfit
      local released = not outfit or ns.Outfits:GetStatus(outfit) == "live"
      text = released and L.UNKNOWN_ITEM:format(item.id) or L.ITEM_NOT_RELEASED
    end
    row.name:SetText(text)
    row.name:SetTextColor(unpack(UI.COLORS.muted))
  end

  local style = STATUS_STYLE[Collection:GetStatus(item.id)]
  row.statusIcon:SetShown(style ~= nil)
  if style then
    row.statusIcon:SetTexture(style.icon)
    row.statusText:SetText(style.text)
    row.statusText:SetTextColor(unpack(style.color))
  else
    row.statusText:SetText("")
  end

  local text, tag, best = sourceLine(item.id)
  local slotLabel = "|cff9e9ea8" .. Slots.Label(item.slot) .. "|r"
  row.source:SetText(slotLabel .. "  " .. text .. (tag and ("  " .. tag) or ""))
  if not best then
    row.source:SetTextColor(unpack(UI.COLORS.muted))
  else
    row.source:SetTextColor(1, 1, 1)
  end

  row.locatable = ns.Sources:GetLocatable(item.id)
  row.map:SetShown(row.locatable ~= nil)
  row.check:SetChecked(ns.UI.Preview:Has(item.slot, item.id))

  -- Browsing a place: pieces from elsewhere step back.
  local focus = ItemList.placeFocus
  row:SetAlpha((focus and not ns.Sources:ComesFrom(item.id, focus)) and ELSEWHERE_ALPHA or 1)
end

---------------------------------------------------------------------------
-- Pane
---------------------------------------------------------------------------
function ItemList:Create(parent)
  local panel = UI.CreatePanel(parent)
  self.frame = panel

  local heading = UI.CreateHeading(panel, L.PIECES)
  heading:SetPoint("TOPLEFT", 10, -10)

  local progressText = UI.CreateText(panel, "GameFontHighlightSmall", "RIGHT")
  progressText:SetPoint("TOPRIGHT", -10, -14)
  self.progressText = progressText

  local bar = CreateFrame("StatusBar", nil, panel)
  bar:SetPoint("TOPLEFT", 10, -36)
  bar:SetPoint("TOPRIGHT", -10, -36)
  bar:SetHeight(6)
  bar:SetStatusBarTexture(UI.ICONS.white)
  bar:SetStatusBarColor(unpack(UI.COLORS.success))
  local barBg = bar:CreateTexture(nil, "BACKGROUND")
  barBg:SetAllPoints()
  barBg:SetColorTexture(1, 1, 1, 0.08)
  self.progressBar = bar

  local list = UI.CreateScrollList(panel, {
    rowHeight = ROW_HEIGHT,
    createRow = createRow,
    updateRow = updateRow,
  })
  list:SetPoint("TOPLEFT", 4, -50)
  list:SetPoint("BOTTOMRIGHT", -4, 40 + UI.SOURCE_MAP_HEIGHT + 6)
  self.list = list

  self.empty = UI.CreateEmptyState(list, L.EMPTY_SELECTION)

  -- Where the hovered piece (or the outfit's first locatable piece) is.
  local map = UI.CreateSourceMap(panel)
  map:SetPoint("BOTTOMLEFT", 8, 40)
  map:SetPoint("BOTTOMRIGHT", -8, 40)
  self.sourceMap = map

  -- Footer actions, primary action first.
  local tryAll = UI.CreateButton(panel, L.TRY_ON_ALL, 96, function()
    if self.outfit then ns.UI.Preview:SetOutfit(self.outfit.items) end
  end)
  tryAll:SetPoint("BOTTOMLEFT", 8, 8)
  UI.SetTooltip(tryAll, L.TRY_ON_ALL, L.TRY_ON_ALL_HINT)
  self.tryAll = tryAll

  local save = UI.CreateButton(panel, L.SAVE_LOOK, 96, function() ItemList:PromptSave() end)
  save:SetPoint("LEFT", tryAll, "RIGHT", 6, 0)
  UI.SetTooltip(save, L.SAVE_LOOK, L.SAVE_LOOK_HINT)

  local delete = UI.CreateButton(panel, L.DELETE, 80, function() ItemList:PromptDelete() end)
  delete:SetPoint("BOTTOMRIGHT", -8, 8)
  UI.SetTooltip(delete, L.DELETE, L.DELETE_HINT)
  self.delete = delete

  self:SetOutfit(nil)
  return panel
end

function ItemList:SetOutfit(outfit)
  self.outfit = outfit
  self.hoveredItem = nil
  self.items = {}
  if outfit then
    for _, item in ipairs(outfit.items) do
      self.items[#self.items + 1] = item
    end
    table.sort(self.items, function(a, b)
      return Slots.SortIndex(a.slot) < Slots.SortIndex(b.slot)
    end)
    -- Names arrive asynchronously; repaint once they do.
    local ids = {}
    for _, item in ipairs(self.items) do ids[#ids + 1] = item.id end
    ns.Items:Load(ids, function()
      if self.outfit == outfit then self:Refresh(true) end
    end)
  end

  self.empty.text:SetText(outfit and L.EMPTY_CUSTOM or L.EMPTY_SELECTION)
  self.tryAll:SetEnabled(outfit ~= nil and #self.items > 0)
  self.delete:SetShown(outfit ~= nil and outfit.custom == true)
  self.list:SetData(self.items)
  self:Refresh(true)
end

--- Dims pieces that do not come from instance `key` (nil: none dimmed).
function ItemList:SetPlaceFocus(key)
  if self.placeFocus == key then return end
  self.placeFocus = key
  self:Refresh(true)
end

--- Shows `item`'s source on the map; nil shows the outfit's first piece
--- with a known position (or says there is none).
function ItemList:ShowSource(item)
  local map = self.sourceMap
  if not map then return end
  map:SetShown(self.outfit ~= nil or item ~= nil) -- item: hovered here or in Pieces
  self.hoveredItem = item
  if not item then
    for _, piece in ipairs(self.items or {}) do
      if ns.Sources:GetLocatable(piece.id) then item = piece break end
    end
  end
  local info = item and ns.Items:Get(item.id)
  map:SetEntry(item and ns.Sources:GetLocatable(item.id), info and info.name or nil)
end

function ItemList:Refresh(keepScroll)
  self.list:SetData(self.items, keepScroll)
  self.empty:SetShown(#self.items == 0)
  self:ShowSource(self.hoveredItem)

  if not self.outfit then
    self.progressText:SetText("")
    self.progressBar:Hide()
    return
  end

  if Collection:IsTrackingSupported() then
    local collected, total = Collection:GetProgress(self.items)
    self.progressText:SetText(L.PROGRESS_LONG:format(collected, total))
    self.progressBar:SetMinMaxValues(0, math.max(total, 1))
    self.progressBar:SetValue(collected)
    self.progressBar:Show()
  else
    self.progressText:SetText(L.PROGRESS_UNAVAILABLE)
    self.progressBar:Hide()
  end
end

---------------------------------------------------------------------------
-- Save / delete dialogs
---------------------------------------------------------------------------
local function editBoxOf(popup)
  return popup.editBox or popup.EditBox
end

local function saveLook(name)
  local outfit = ns.Outfits:SaveCustom(name, ns.UI.Preview:GetSlots())
  ns.Util.Print(L.SAVED, outfit.name)
  ns.UI.OutfitList:Refresh()
  ns.UI.OutfitList:Reveal(outfit.id) -- saved outfits are listed under Mine
end

StaticPopupDialogs.MOGTRAIL_SAVE_OUTFIT = {
  text = L.SAVE_PROMPT,
  button1 = SAVE,
  button2 = CANCEL,
  hasEditBox = true,
  maxLetters = 40,
  OnShow = function(self)
    editBoxOf(self):SetText("")
    editBoxOf(self):SetFocus()
  end,
  OnAccept = function(self)
    saveLook(editBoxOf(self):GetText())
  end,
  EditBoxOnEnterPressed = function(self)
    saveLook(self:GetText())
    self:GetParent():Hide()
  end,
  EditBoxOnEscapePressed = function(self)
    self:GetParent():Hide()
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  preferredIndex = 3,
}

StaticPopupDialogs.MOGTRAIL_DELETE_OUTFIT = {
  text = L.DELETE_PROMPT,
  button1 = DELETE,
  button2 = CANCEL,
  OnAccept = function(_, outfit)
    if ns.Outfits:DeleteCustom(outfit.id) then
      ns.Util.Print(L.DELETED, outfit.name)
      ns.UI.OutfitList:Refresh()
      ns.UI.OutfitList:SelectInitial()
    end
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  showAlert = true,
  preferredIndex = 3,
}

function ItemList:PromptSave()
  if ns.UI.Preview:IsEmpty() then
    ns.Util.Print(L.SAVE_EMPTY)
    return
  end
  StaticPopup_Show("MOGTRAIL_SAVE_OUTFIT")
end

function ItemList:PromptDelete()
  local outfit = self.outfit
  if not (outfit and outfit.custom) then return end
  StaticPopup_Show("MOGTRAIL_DELETE_OUTFIT", outfit.name, nil, outfit)
end
