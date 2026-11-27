--[[
  Mogtrail - 3D character preview.

  Holds the "what is the preview wearing" state ({ [slot] = itemID }) and
  re-renders the DressUpModel from it, so the model is always a pure
  function of that state.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI

local Preview = {}
UI.Preview = Preview

local ROTATE_SPEED = 0.012
local ZOOM_STEP = 0.1
local MAX_ZOOM = 0.9
local DEFAULT_FACING = 0

---------------------------------------------------------------------------
-- State
---------------------------------------------------------------------------
Preview.slots = {}

function Preview:Has(slot, itemID)
  return self.slots[slot] == itemID
end

function Preview:SetItem(slot, itemID)
  self.slots[slot] = itemID
  self:Render()
end

function Preview:RemoveItem(slot)
  self.slots[slot] = nil
  self:Render()
end

--- Replaces the preview with every piece of `items` ({ { id, slot } }).
function Preview:SetOutfit(items)
  wipe(self.slots)
  self:AddOutfit(items)
end

--- Adds every piece of `items` on top of what is already shown.
function Preview:AddOutfit(items)
  for _, item in ipairs(items) do
    self.slots[item.slot] = item.id
  end
  self:Render()
end

function Preview:GetSlots()
  return self.slots
end

function Preview:IsEmpty()
  return next(self.slots) == nil
end

---------------------------------------------------------------------------
-- Rendering
---------------------------------------------------------------------------
function Preview:Render()
  local model = self.model
  if not (model and model:IsVisible()) then return end

  model:SetUnit("player")
  if ns.db.ui.undressed then
    model:Undress()
  end
  for _, itemID in pairs(self.slots) do
    model:TryOn("item:" .. itemID)
  end
  model:SetFacing(self.facing)
  model:SetPortraitZoom(self.zoom)
  ns:Fire("PREVIEW_CHANGED")
end

function Preview:ResetView()
  self.facing, self.zoom = DEFAULT_FACING, 0
  if self.model then
    self.model:SetFacing(self.facing)
    self.model:SetPortraitZoom(self.zoom)
  end
end

---------------------------------------------------------------------------
-- Frame
---------------------------------------------------------------------------
local function setupInteraction(preview, model)
  model:EnableMouse(true)
  model:EnableMouseWheel(true)

  model:SetScript("OnMouseDown", function(_, button)
    if button == "LeftButton" then
      preview.dragX = GetCursorPosition()
    end
  end)
  model:SetScript("OnMouseUp", function()
    preview.dragX = nil
  end)
  model:SetScript("OnHide", function()
    preview.dragX = nil
  end)
  model:SetScript("OnUpdate", function(self)
    if not preview.dragX then return end
    local x = GetCursorPosition()
    preview.facing = preview.facing + (x - preview.dragX) * ROTATE_SPEED
    preview.dragX = x
    self:SetFacing(preview.facing)
  end)
  model:SetScript("OnMouseWheel", function(self, delta)
    preview.zoom = math.max(0, math.min(MAX_ZOOM, preview.zoom + delta * ZOOM_STEP))
    self:SetPortraitZoom(preview.zoom)
  end)
  model:SetScript("OnShow", function()
    preview:Render()
  end)
end

function Preview:Create(parent)
  self.facing, self.zoom = DEFAULT_FACING, 0

  local panel = UI.CreatePanel(parent)
  self.frame = panel

  local title = UI.CreateText(panel, "GameFontNormalLarge", "CENTER")
  title:SetPoint("TOPLEFT", 8, -10)
  title:SetPoint("TOPRIGHT", -8, -10)
  self.title = title

  local model = CreateFrame("DressUpModel", nil, panel)
  model:SetPoint("TOPLEFT", 4, -34)
  model:SetPoint("BOTTOMRIGHT", -4, 64)
  self.model = model
  setupInteraction(self, model)

  local hint = UI.CreateText(panel, "GameFontDisableSmall", "CENTER")
  hint:SetPoint("BOTTOM", model, "BOTTOM", 0, 4)
  hint:SetText(L.PREVIEW_HINT)

  -- Toolbar: view controls (left) and preview-mode toggles (right).
  local reset = UI.CreateButton(panel, L.RESET_VIEW, 96, function() self:ResetView() end)
  reset:SetPoint("BOTTOMLEFT", 8, 36)

  local undress = UI.CreateButton(panel, "", 96)
  undress:SetPoint("LEFT", reset, "RIGHT", 6, 0)
  local function refreshUndressLabel()
    undress:SetText(ns.db.ui.undressed and L.MY_GEAR or L.UNDRESS)
  end
  undress:SetScript("OnClick", function()
    ns.db.ui.undressed = not ns.db.ui.undressed
    refreshUndressLabel()
    self:Render()
  end)
  UI.SetTooltip(undress, function() return undress:GetText() end, L.UNDRESS_HINT)
  refreshUndressLabel()

  local mix = UI.CreateCheckbox(panel, L.MIX_MODE, function(checked)
    ns.db.ui.mixMode = checked
  end)
  mix:SetPoint("BOTTOMLEFT", 8, 8)
  mix:SetChecked(ns.db.ui.mixMode)
  UI.SetTooltip(mix, L.MIX_MODE, L.MIX_MODE_HINT)

  return panel
end

function Preview:SetTitle(text)
  self.title:SetText(text or "")
end
