--[[
  Mogtrail - main window: assembles the header, the sidebar and the three
  panes, and wires messages.

    +---------------------------------------------------------------+
    | [logo] Mogtrail                     Collection [=====    ] [x] |
    +---------+-------------+------------------+--------------------+
    | Sets    |  Outfits    |  3D preview      |  Pieces + sources  |
    | Themes  |  search     |                  |                    |
    | Places  |  filters    |                  |                    |
    | Pieces  |  list       |                  |                    |
    | Mine    |             |  view toolbar    |  actions           |
    | Options |             |                  |                    |
    +---------+-------------+------------------+--------------------+
    |                                                         tips  |

  The window is created lazily on first open, so the addon costs almost
  nothing until it is used. It remembers where it was dragged, how big it
  was resized (grip in the bottom-right corner) and its scale (Options),
  in db.ui.window.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI

local MainFrame = {}
UI.MainFrame = MainFrame

local WIDTH, HEIGHT = 1110, 640
-- Narrower than this squeezes the preview toolbar; the side panes keep
-- their width and the preview takes whatever is left.
local MIN_WIDTH, MIN_HEIGHT = 1090, 550
local MIN_SCALE, MAX_SCALE, SCALE_STEP = 0.7, 1.3, 0.05
local LIST_WIDTH, PIECES_WIDTH, SIDEBAR_WIDTH = 290, 360, 122
local HEADER_HEIGHT, FOOTER_HEIGHT = 58, 30
local GAP = UI.SPACING
local ICON_OPTIONS = "Interface\\Icons\\INV_Misc_Gear_01"

local GRIP_TEXTURE = "Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-"

---------------------------------------------------------------------------
-- Position, size and scale (db.ui.window)
---------------------------------------------------------------------------

local function saveGeometry(frame)
  local window = ns.db.ui.window
  local point, _, relativePoint, x, y = frame:GetPoint(1)
  if point then
    window.point, window.relativePoint, window.x, window.y = point, relativePoint, x, y
  end
  window.width, window.height = frame:GetWidth(), frame:GetHeight()
end

local function restoreGeometry(frame)
  local window = ns.db.ui.window
  frame:SetScale(window.scale or 1)
  frame:SetSize(math.max(MIN_WIDTH, window.width or WIDTH), math.max(MIN_HEIGHT, window.height or HEIGHT))
  frame:ClearAllPoints()
  if window.point then
    frame:SetPoint(window.point, UIParent, window.relativePoint or window.point, window.x or 0, window.y or 0)
  else
    frame:SetPoint("CENTER")
  end
end

--- Bottom-right grip: drag to resize, up to the screen size.
local function createResizeGrip(frame)
  frame:SetResizable(true)
  local grip = CreateFrame("Button", nil, frame)
  grip:SetSize(16, 16)
  grip:SetPoint("BOTTOMRIGHT", -4, 4)
  grip:SetNormalTexture(GRIP_TEXTURE .. "Up")
  grip:SetPushedTexture(GRIP_TEXTURE .. "Down")
  grip:SetHighlightTexture(GRIP_TEXTURE .. "Highlight")
  grip:SetScript("OnMouseDown", function()
    local scale = frame:GetScale()
    ns.Compat.SetResizeBounds(frame, MIN_WIDTH, MIN_HEIGHT,
      math.max(MIN_WIDTH, UIParent:GetWidth() / scale), math.max(MIN_HEIGHT, UIParent:GetHeight() / scale))
    frame:StartSizing("BOTTOMRIGHT")
  end)
  grip:SetScript("OnMouseUp", function()
    frame:StopMovingOrSizing()
    saveGeometry(frame)
  end)
  UI.SetTooltip(grip, L.RESIZE, L.RESIZE_HINT)
  return grip
end

local function createWindow()
  local frame = CreateFrame("Frame", "MogtrailMainFrame", UIParent, UI.BACKDROP_TEMPLATE)
  UI.ApplyBackdrop(frame, UI.COLORS.window, UI.COLORS.windowEdge, 16)
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    saveGeometry(self)
  end)
  restoreGeometry(frame)
  frame.resizeGrip = createResizeGrip(frame)
  frame:Hide()

  local close = UI.CreateCloseButton(frame, 24, function() frame:Hide() end)
  close:SetPoint("TOPRIGHT", -12, -12)
  UI.SetTooltip(close, CLOSE)
  frame.closeButton = close

  -- Esc closes the window, like every Blizzard panel.
  tinsert(UISpecialFrames, frame:GetName())

  frame:SetScript("OnShow", function()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)
  end)
  frame:SetScript("OnHide", function()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)
    if UI.Options.frame then UI.Options.frame:Hide() end
  end)
  return frame
end

---------------------------------------------------------------------------
-- Header: logo, title and collection progress
---------------------------------------------------------------------------

--- collected, total over every piece that can be had today, of every built-in
--- and discovered outfit, each piece once; nil when the client cannot tell.
local function collectionProgress()
  local Collection = ns.Collection
  if not Collection:IsTrackingSupported() then return nil end
  local seen, collected, total = {}, 0, 0
  for _, outfit in ipairs(ns.Outfits:All()) do
    if not outfit.custom and ns.Outfits:GetStatus(outfit) == "live" then
      for _, item in ipairs(outfit.items) do
        if not seen[item.id] then
          seen[item.id] = true
          total = total + 1
          if Collection:IsCollected(item.id) then collected = collected + 1 end
        end
      end
    end
  end
  return collected, total
end

local function createHeader(frame)
  local header = CreateFrame("Frame", nil, frame)
  header:SetPoint("TOPLEFT", 8, -6)
  header:SetPoint("TOPRIGHT", -42, -6) -- clear of the close button
  header:SetHeight(HEADER_HEIGHT - 8)

  local logoFrame = CreateFrame("Frame", nil, header, UI.BACKDROP_TEMPLATE)
  logoFrame:SetSize(42, 42)
  logoFrame:SetPoint("LEFT", 6, 0)
  UI.ApplyBackdrop(logoFrame, UI.COLORS.sidebar, UI.COLORS.windowEdge, 10)
  local logo = UI.CreateIcon(logoFrame, 34)
  logo:SetPoint("CENTER")
  logo:SetTexture(UI.ICONS.logo)

  local title = UI.CreateText(header, "GameFontNormalLarge")
  UI.SetHeadingFont(title, 24)
  title:SetPoint("TOPLEFT", logoFrame, "TOPRIGHT", 10, -2)
  title:SetText(L.TITLE)
  local subtitle = UI.CreateText(header, "GameFontNormalSmall")
  subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 1, -2)
  subtitle:SetText(L.SUBTITLE)
  subtitle:SetTextColor(unpack(UI.COLORS.muted))
  header.title = title

  -- Collection progress, right-aligned: label, bar, "312 / 1243 pieces".
  -- A gold-edged trough so the bar reads even when nearly empty.
  local trough = CreateFrame("Frame", nil, header, UI.BACKDROP_TEMPLATE)
  trough:SetSize(228, 18)
  trough:SetPoint("RIGHT", -6, -6)
  UI.ApplyBackdrop(trough, UI.COLORS.button, UI.COLORS.buttonEdge, 8)
  local bar = CreateFrame("StatusBar", nil, trough)
  bar:SetPoint("TOPLEFT", 3, -3)
  bar:SetPoint("BOTTOMRIGHT", -3, 3)
  bar:SetStatusBarTexture(UI.ICONS.white)
  bar:SetStatusBarColor(unpack(UI.COLORS.selectedEdge))
  bar:SetMinMaxValues(0, 1)
  local label = UI.CreateText(header, "GameFontNormalSmall")
  label:SetPoint("BOTTOMLEFT", trough, "TOPLEFT", 1, 3)
  label:SetText(L.HEADER_COLLECTION)
  label:SetTextColor(unpack(UI.COLORS.gold))
  local value = UI.CreateText(header, "GameFontHighlightSmall", "RIGHT")
  value:SetPoint("BOTTOMRIGHT", trough, "TOPRIGHT", -1, 3)
  header.bar, header.progress, header.label = bar, value, label
  UI.SetTooltip(bar, L.HEADER_COLLECTION, L.HEADER_PROGRESS_HINT)

  local line = frame:CreateTexture(nil, "ARTWORK")
  line:SetPoint("TOPLEFT", 12, -HEADER_HEIGHT)
  line:SetPoint("TOPRIGHT", -12, -HEADER_HEIGHT)
  line:SetHeight(1)
  line:SetColorTexture(unpack(UI.COLORS.border))
  return header
end

--- Refreshes the header's collection bar.
function MainFrame:UpdateProgress()
  local header = self.header
  if not header then return end
  local collected, total = collectionProgress()
  header.label:SetShown(collected ~= nil) -- the long notice needs its room
  if not collected then
    header.bar:SetValue(0)
    header.progress:SetText(L.HEADER_NO_TRACKING)
    header.progress:SetTextColor(unpack(UI.COLORS.muted))
    return
  end
  local share = total > 0 and collected / total or 0
  header.bar:SetValue(share)
  -- "<1%" rather than "0%" once something is collected.
  local percent = math.floor(share * 100)
  local percentText = (percent == 0 and collected > 0) and L.PERCENT_UNDER_ONE or L.PERCENT:format(percent)
  header.progress:SetText(L.HEADER_PROGRESS:format(collected, total, percentText))
  header.progress:SetTextColor(unpack(UI.COLORS.text))
end

---------------------------------------------------------------------------
-- Sidebar: browse modes, then Options at the bottom
---------------------------------------------------------------------------

local function createSidebar(frame)
  local sidebar = CreateFrame("Frame", nil, frame, UI.BACKDROP_TEMPLATE)
  UI.ApplyBackdrop(sidebar, UI.COLORS.sidebar, UI.COLORS.border)
  sidebar:SetPoint("TOPLEFT", 10, -(HEADER_HEIGHT + GAP))
  sidebar:SetPoint("BOTTOMLEFT", 10, FOOTER_HEIGHT + 6)
  sidebar:SetWidth(SIDEBAR_WIDTH)

  local heading = UI.CreateText(sidebar, "GameFontNormalSmall")
  heading:SetPoint("TOPLEFT", 12, -10)
  heading:SetText(L.SIDEBAR_BROWSE)
  heading:SetTextColor(unpack(UI.COLORS.muted))

  local previous
  for _, button in ipairs(UI.OutfitList:CreateNav(sidebar)) do
    if previous then
      button:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", 0, -2)
      button:SetPoint("TOPRIGHT", previous, "BOTTOMRIGHT", 0, -2)
    else
      button:SetPoint("TOPLEFT", 4, -28)
      button:SetPoint("TOPRIGHT", -4, -28)
    end
    previous = button
  end

  local options = UI.CreateNavButton(sidebar, L.OPTIONS, ICON_OPTIONS, function()
    UI.Options:Toggle()
  end)
  options:SetPoint("BOTTOMLEFT", 4, 6)
  options:SetPoint("BOTTOMRIGHT", -4, 6)
  UI.Options:Create(frame, options)
  sidebar.options = options
  return sidebar
end

local function layoutPanes(frame, sidebar)
  local top, bottom = -(HEADER_HEIGHT + GAP), FOOTER_HEIGHT + 6

  local list = UI.OutfitList:Create(frame)
  list:SetPoint("TOPLEFT", sidebar, "TOPRIGHT", GAP, 0)
  list:SetPoint("BOTTOMLEFT", sidebar, "BOTTOMRIGHT", GAP, 0)
  list:SetWidth(LIST_WIDTH)

  local pieces = UI.ItemList:Create(frame)
  pieces:SetPoint("TOPRIGHT", -10, top)
  pieces:SetPoint("BOTTOMRIGHT", -10, bottom)
  pieces:SetWidth(PIECES_WIDTH)

  local preview = UI.Preview:Create(frame)
  preview:SetPoint("TOPLEFT", list, "TOPRIGHT", GAP, 0)
  preview:SetPoint("BOTTOMRIGHT", pieces, "BOTTOMLEFT", -GAP, 0)
end

local function layoutFooter(frame)
  local tip = UI.CreateText(frame, "GameFontDisableSmall", "RIGHT")
  tip:SetPoint("BOTTOMRIGHT", -26, 12) -- clear of the resize grip
  tip:SetPoint("BOTTOMLEFT", 16, 12)
  tip:SetText(L.HINT_SHIFT .. "   ·   " .. L.HINT_CTRL)
  tip:SetTextColor(unpack(UI.COLORS.muted))
end

local function wireMessages()
  ns:On("OUTFIT_SELECTED", function(outfit)
    UI.ItemList:SetOutfit(outfit)
    UI.Preview:SetTitle(outfit and outfit.name)
    if outfit and ns.db.settings.autoTryOn then
      if ns.db.ui.mixMode then
        UI.Preview:AddOutfit(outfit.items)
      else
        UI.Preview:SetOutfit(outfit.items)
      end
    end
  end)

  ns:On("PREVIEW_CHANGED", function()
    UI.ItemList:Refresh(true)
    UI.OutfitList:OnPreviewChanged()
  end)

  ns:On("WEAPONS_CHANGED", function() UI.OutfitList:OnWeaponsChanged() end)

  local function refreshPanes()
    if not MainFrame.frame:IsShown() then return end
    UI.OutfitList:Refresh(true)
    UI.ItemList:Refresh(true)
  end
  -- The bar asks about every piece in the game, so only when it can change.
  local function refreshAll()
    refreshPanes()
    if MainFrame.frame:IsShown() then MainFrame:UpdateProgress() end
  end
  ns:On("OUTFITS_CHANGED", refreshAll)
  ns:On("COLLECTION_CHANGED", refreshAll)
  ns:On("SOURCES_CHANGED", refreshPanes)
end

function MainFrame:Create()
  if self.frame then return end
  local frame = createWindow()
  self.frame = frame
  self.header = createHeader(frame)
  self.sidebar = createSidebar(frame)
  layoutPanes(frame, self.sidebar)
  layoutFooter(frame)
  wireMessages()

  UI.OutfitList:Refresh()
  UI.OutfitList:SelectInitial()
end

function MainFrame:Show()
  self:Create()
  self.frame:Show()
  -- Refresh in case collection or sources changed while closed.
  UI.OutfitList:Refresh(true)
  UI.ItemList:Refresh(true)
  self:UpdateProgress()
end

function MainFrame:Hide()
  if self.frame then self.frame:Hide() end
end

--- Window scale, kept between MIN_SCALE and MAX_SCALE in SCALE_STEP steps.
function MainFrame:GetScale()
  return ns.db.ui.window.scale or 1
end

function MainFrame:SetScale(scale)
  scale = math.floor(scale / SCALE_STEP + 0.5) * SCALE_STEP
  scale = math.max(MIN_SCALE, math.min(MAX_SCALE, scale))
  ns.db.ui.window.scale = scale
  if self.frame then self.frame:SetScale(scale) end
  return scale
end

function MainFrame:StepScale(direction)
  return self:SetScale(self:GetScale() + direction * SCALE_STEP)
end

--- Back to the default size, scale and a centered position.
function MainFrame:ResetGeometry()
  wipe(ns.db.ui.window)
  if self.frame then restoreGeometry(self.frame) end
end

function MainFrame:Toggle()
  if self.frame and self.frame:IsShown() then
    self:Hide()
  else
    self:Show()
  end
end
