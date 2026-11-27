--[[
  Mogtrail - draggable minimap button (no library dependencies).
]]
local _, ns = ...

local L, UI = ns.L, ns.UI

local MinimapButton = ns:NewModule("MinimapButton")
UI.MinimapButton = MinimapButton

local ICON = "Interface\\Icons\\INV_Chest_Cloth_17"
local BORDER = "Interface\\Minimap\\MiniMap-TrackingBorder"
local BACKGROUND = "Interface\\Minimap\\UI-Minimap-Background"
local ROUND_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local EDGE_OFFSET = 10

local function updatePosition(button)
  local angle = math.rad(ns.db.settings.minimapAngle)
  local radius = (Minimap:GetWidth() / 2) + EDGE_OFFSET
  button:ClearAllPoints()
  button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function onDragUpdate(button)
  local centerX, centerY = Minimap:GetCenter()
  local cursorX, cursorY = GetCursorPosition()
  local scale = Minimap:GetEffectiveScale()
  local dx, dy = cursorX / scale - centerX, cursorY / scale - centerY
  ns.db.settings.minimapAngle = math.deg(math.atan2(dy, dx)) % 360
  updatePosition(button)
end

local function createButton()
  local button = CreateFrame("Button", "MogtrailMinimapButton", Minimap)
  button:SetSize(31, 31)
  button:SetFrameStrata("MEDIUM")
  button:SetFrameLevel(8)
  button:RegisterForClicks("LeftButtonUp")
  button:RegisterForDrag("LeftButton")
  button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

  -- Same layout as the usual minimap buttons: a dark disc, the icon on top,
  -- and the gold ring over both. The icon is square, so it is masked round
  -- where the client allows it; otherwise its corners show past the ring.
  local modern = ns.Compat.HasAddonCompartment()

  local background = button:CreateTexture(nil, "BACKGROUND")
  background:SetTexture(BACKGROUND)
  local icon = button:CreateTexture(nil, "ARTWORK")
  icon:SetTexture(ICON)
  icon:SetTexCoord(0.05, 0.95, 0.05, 0.95)
  if modern then
    background:SetSize(24, 24)
    background:SetPoint("CENTER")
    icon:SetSize(18, 18)
    icon:SetPoint("CENTER")
  else
    background:SetSize(20, 20)
    background:SetPoint("TOPLEFT", 7, -5)
    icon:SetSize(17, 17)
    icon:SetPoint("TOPLEFT", 7, -6)
  end

  if button.CreateMaskTexture and icon.AddMaskTexture then
    local mask = button:CreateMaskTexture()
    mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(icon)
    icon:AddMaskTexture(mask)
    button.iconMask = mask
  end

  local border = button:CreateTexture(nil, "OVERLAY")
  border:SetSize(modern and 50 or 53, modern and 50 or 53)
  border:SetPoint("TOPLEFT")
  border:SetTexture(BORDER)
  button.icon, button.background, button.border = icon, background, border

  button:SetScript("OnClick", function() ns.UI.MainFrame:Toggle() end)
  button:SetScript("OnDragStart", function(self)
    self:SetScript("OnUpdate", onDragUpdate)
  end)
  button:SetScript("OnDragStop", function(self)
    self:SetScript("OnUpdate", nil)
  end)

  button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L.TITLE, 1, 1, 1)
    GameTooltip:AddLine(L.MINIMAP_LEFT)
    GameTooltip:AddLine(L.MINIMAP_DRAG)
    GameTooltip:Show()
  end)
  button:SetScript("OnLeave", GameTooltip_Hide)

  return button
end

function MinimapButton:OnEnable()
  self.button = createButton()
  updatePosition(self.button)
  self:UpdateVisibility()
end

function MinimapButton:UpdateVisibility()
  if self.button then
    self.button:SetShown(ns.db.settings.showMinimapButton)
  end
end
