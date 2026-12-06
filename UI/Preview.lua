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
local MODEL_LOAD_FALLBACK = 0.5 -- seconds to wait for OnModelLoaded
local SPIN_STEP = math.pi / 12 -- one click of a rotate button
local SPIN_SPEED = 2.5         -- radians per second while it is held
local ROTATE_SIZE = 30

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

--- Solo: the player's own gear stays off, whatever the Undress toggle
--- says, so the previewed pieces are seen alone (the Pieces view).
function Preview:SetSolo(solo)
  solo = solo and true or false
  if self.solo == solo then return end
  self.solo = solo
  if self.RefreshUndressButton then self.RefreshUndressButton() end
  self:Render()
end

---------------------------------------------------------------------------
-- Weapon glow (the Enchants view)
---------------------------------------------------------------------------
Preview.weaponKind = false -- "oneHanded" / "twoHanded" in Enchants, else false
Preview.glow = false       -- enchant ID shown on the weapon, false for none

local MAIN_HAND = ns.Data.Slots.INFO.MAINHAND.inventorySlot

--- The weapon that carries the glow: the chosen one, else the previewed
--- one, else the one the player wears, else a sample. Always of the kind shown.
function Preview:GlowWeapon()
  local kind = self.weaponKind or "oneHanded"
  local function fits(itemID)
    if not itemID then return false end
    local _, equipLoc = ns.Items:GetInstant(itemID)
    return ns.Data.Slots.WeaponKind(equipLoc) == kind
  end
  local chosen = ns.db.ui.glowWeapon[kind]
  if chosen then return chosen end
  if fits(self.slots.MAINHAND) then return self.slots.MAINHAND end
  local worn = ns.Compat.GetWornItemID(MAIN_HAND)
  if fits(worn) then return worn end
  return ns.Data.SampleWeapons[kind]
end

--- Shows a kind of weapon with an enchant's glow (false: no glow). Kind
--- false, outside Enchants, gives the main hand back to the look. Neither
--- is ever part of the look: GetSlots and saved outfits leave them out.
function Preview:SetWeapon(kind, enchantID)
  if self.weaponKind == kind and self.glow == enchantID then return end
  self.weaponKind, self.glow = kind, enchantID
  self:Render()
  if not kind then return end
  local weapon = self:GlowWeapon()
  if ns.Items:Get(weapon) == nil then
    ns.Items:Load({ weapon }, function()
      if self.weaponKind == kind then self:Render() end
    end)
  end
end

--- Chooses the weapon of the kind shown; nil: none chosen.
function Preview:ChooseWeapon(itemID)
  ns.db.ui.glowWeapon[self.weaponKind] = itemID
  self:Render()
end

--- Weapon to put in the main hand instead of the look's, or nil.
local function enchantWeapon(self)
  local kind = self.weaponKind
  if kind and (self.glow or ns.db.ui.glowWeapon[kind]) then return self:GlowWeapon() end
  return nil
end

---------------------------------------------------------------------------
-- Rendering
---------------------------------------------------------------------------
-- SetUnit loads the character model asynchronously, and TryOn calls made
-- before it finishes are dropped. So the model is loaded only when the
-- preview is shown, and the outfit is (re)applied once it reports
-- OnModelLoaded. Later changes re-dress the loaded model in place.

local function applyOutfit(self)
  local model = self.model
  model:Undress()
  if not (ns.db.ui.undressed or self.solo) then
    model:Dress()
  end
  local weapon = enchantWeapon(self)
  for slot, itemID in pairs(self.slots) do
    if not (weapon and slot == "MAINHAND") then
      model:TryOn("item:" .. itemID)
    end
  end
  if weapon then
    -- With the main hand full, a one-handed weapon could go to the off hand.
    if model.UndressSlot then model:UndressSlot(MAIN_HAND) end
    -- The enchant goes in the link: TryOn's own enchant argument lost its
    -- glow after a moment on Forever (seen in game 2026-12-03).
    model:TryOn("item:" .. weapon .. (self.glow and (":" .. self.glow) or ""))
  end
  model:SetFacing(self.facing)
  model:SetPortraitZoom(self.zoom)
end

--- Undresses the loaded model, puts the player's gear back unless the
--- preview is undressed, then tries on every previewed piece.
function Preview:ApplyOutfit()
  if self.applying then return end
  self.applying = true
  local ok, err = pcall(applyOutfit, self)
  self.applying = false
  if not ok then error(err, 0) end
end

function Preview:OnModelLoaded()
  self.modelReady = true
  -- WoW Forever reloads the model inside Dress() and fires OnModelLoaded
  -- right there. The outfit is already being applied, so stop here, or
  -- ApplyOutfit and Dress call each other until the C stack overflows.
  if self.applying then return end
  if self.model:IsVisible() then
    self:ApplyOutfit()
  end
end

function Preview:LoadModel()
  self.modelReady = false
  self.loadToken = (self.loadToken or 0) + 1
  local token = self.loadToken
  self.model:SetUnit("player")
  if self.modelReady then return end -- OnModelLoaded fired synchronously

  -- A cached model is usable at once, and some clients never fire
  -- OnModelLoaded for it (or have no such script), so apply now and stop
  -- waiting after a short delay.
  self:ApplyOutfit()
  C_Timer.After(MODEL_LOAD_FALLBACK, function()
    if token == self.loadToken and not self.modelReady then
      self:OnModelLoaded()
    end
  end)
end

function Preview:Render()
  local model = self.model
  if not (model and model:IsVisible()) then return end

  -- While a load is in flight, OnModelLoaded applies the new state.
  if self.modelReady then
    self:ApplyOutfit()
  end
  ns:Fire("PREVIEW_CHANGED")
end

function Preview:ResetView()
  self.facing, self.zoom = DEFAULT_FACING, 0
  if self.model then
    self.model:SetFacing(self.facing)
    self.model:SetPortraitZoom(self.zoom)
  end
end

--- Turns the model by `direction` steps (-1 left, 1 right, as in
--- Blizzard's Model_RotateLeft / Model_RotateRight).
function Preview:Rotate(direction)
  self.facing = self.facing + direction * SPIN_STEP
  if self.model then self.model:SetFacing(self.facing) end
end

---------------------------------------------------------------------------
-- Frame
---------------------------------------------------------------------------

--- Rotate button, like the dressing room's: a click turns a step, holding
--- it keeps turning (the model's OnUpdate reads `spin`). Round, lighter on
--- hover, saffron while held. The arrow turns counter-clockwise; mirrored,
--- it turns the other way.
local function createRotateButton(preview, parent, direction, label)
  local colors = UI.COLORS
  local button = CreateFrame("Button", nil, parent)
  button:SetSize(ROTATE_SIZE, ROTATE_SIZE)
  button.shape = UI.CreateShape(button, { radius = ROTATE_SIZE / 2, color = colors.raised })

  local arrow = button:CreateTexture(nil, "ARTWORK")
  arrow:SetTexture(UI.ICONS.rotate)
  arrow:SetSize(18, 18)
  arrow:SetPoint("CENTER")
  if direction > 0 then arrow:SetTexCoord(1, 0, 0, 1) end
  arrow:SetVertexColor(unpack(colors.textSoft))
  button.arrow = arrow

  local function paint(held)
    button.shape:SetColor(held and colors.accent or (button:IsMouseOver() and colors.raisedHover or colors.raised))
    arrow:SetVertexColor(unpack(held and colors.onAccent or colors.textSoft))
  end
  button:SetScript("OnEnter", function() paint(false) end)
  button:SetScript("OnLeave", function() button.shape:SetColor(colors.raised) end)
  button:SetScript("OnMouseDown", function()
    preview:Rotate(direction)
    preview.spin = direction
    paint(true)
  end)
  button:SetScript("OnMouseUp", function()
    preview.spin = false
    paint(false)
  end)
  button:SetScript("OnHide", function() preview.spin = false end)
  UI.SetTooltip(button, label, L.ROTATE_HINT)
  return button
end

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
    preview.dragX, preview.spin = nil, false
    -- Reload on the next show: gear may change while the window is closed.
    preview.modelReady = false
    preview.loadToken = (preview.loadToken or 0) + 1
  end)
  model:SetScript("OnUpdate", function(self, elapsed)
    -- A rotate button held down keeps turning the model.
    if preview.spin then
      preview.facing = preview.facing + preview.spin * SPIN_SPEED * (elapsed or 0)
      self:SetFacing(preview.facing)
    end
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
    preview:LoadModel()
    ns:Fire("PREVIEW_CHANGED")
  end)
  if model:HasScript("OnModelLoaded") then
    model:SetScript("OnModelLoaded", function()
      preview:OnModelLoaded()
    end)
  end
end

function Preview:Create(parent)
  self.facing, self.zoom = DEFAULT_FACING, 0

  local panel = UI.CreatePanel(parent)
  self.frame = panel

  local title = UI.CreateText(panel, "GameFontNormalLarge", "CENTER")
  UI.SetHeadingFont(title, 18)
  title:SetPoint("TOPLEFT", 12, -12)
  title:SetPoint("TOPRIGHT", -12, -12)
  self.title = title

  local model = CreateFrame("DressUpModel", nil, panel)
  model:SetPoint("TOPLEFT", 6, -36)
  model:SetPoint("BOTTOMRIGHT", -6, 72)
  self.model = model
  setupInteraction(self, model)

  local hint = UI.CreateText(panel, "GameFontDisableSmall", "CENTER")
  hint:SetPoint("BOTTOM", model, "BOTTOM", 0, 4)
  hint:SetText(L.PREVIEW_HINT)

  -- Toolbar: view controls (left) and preview-mode toggles (right).
  local reset = UI.CreateButton(panel, L.RESET_VIEW, 96, function() self:ResetView() end)
  reset:SetHeight(28)
  reset:SetPoint("BOTTOMLEFT", 12, 40)

  local undress = UI.CreateButton(panel, "", 96)
  undress:SetHeight(28)
  undress:SetPoint("LEFT", reset, "RIGHT", 6, 0)
  local function refreshUndressLabel()
    undress:SetText(ns.db.ui.undressed and L.MY_GEAR or L.UNDRESS)
    -- In solo (Pieces) the gear is off anyway, so the toggle waits.
    undress:SetEnabled(not self.solo)
  end
  self.RefreshUndressButton = refreshUndressLabel
  undress:SetScript("OnClick", function()
    ns.db.ui.undressed = not ns.db.ui.undressed
    refreshUndressLabel()
    self:Render()
  end)
  UI.SetTooltip(undress, function() return undress:GetText() end, function()
    return self.solo and L.UNDRESS_SOLO_HINT or L.UNDRESS_HINT
  end)
  refreshUndressLabel()
  self.undressButton = undress

  -- Rotation without dragging, on the right of the toolbar.
  local rotateRight = createRotateButton(self, panel, 1, L.ROTATE_RIGHT)
  rotateRight:SetPoint("BOTTOMRIGHT", -12, 41)
  local rotateLeft = createRotateButton(self, panel, -1, L.ROTATE_LEFT)
  rotateLeft:SetPoint("RIGHT", rotateRight, "LEFT", -6, 0)
  self.rotateLeft, self.rotateRight = rotateLeft, rotateRight

  local mix = UI.CreateCheckbox(panel, L.MIX_MODE, function(checked)
    ns.db.ui.mixMode = checked
  end)
  mix:SetPoint("BOTTOMLEFT", 14, 13)
  mix:SetChecked(ns.db.ui.mixMode)
  UI.SetTooltip(mix, L.MIX_MODE, L.MIX_MODE_HINT)

  return panel
end

function Preview:SetTitle(text)
  self.title:SetText(text or "")
end
