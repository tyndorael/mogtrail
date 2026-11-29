--[[
  Mogtrail - main window: assembles the three panes and wires messages.

    +-------------+------------------+-------------------+
    |  Outfits    |  3D preview      |  Pieces + sources |
    |  search     |                  |                   |
    |  filters    |                  |                   |
    |  list       |  view toolbar    |  actions          |
    +-------------+------------------+-------------------+
    | Options                                    tips    |

  The window is created lazily on first open, so the addon costs almost
  nothing until it is used. It remembers where it was dragged, how big it
  was resized (grip in the bottom-right corner) and its scale (Options),
  in db.ui.window.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI

local MainFrame = {}
UI.MainFrame = MainFrame

local WIDTH, HEIGHT = 980, 600
-- Narrower than this squeezes the preview toolbar; the side panes keep
-- their width and the preview takes whatever is left.
local MIN_WIDTH, MIN_HEIGHT = 960, 520
local MIN_SCALE, MAX_SCALE, SCALE_STEP = 0.7, 1.3, 0.05
local LIST_WIDTH, PIECES_WIDTH = 290, 360
local GAP = UI.SPACING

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
  local frame = CreateFrame("Frame", "MogtrailMainFrame", UIParent, "BasicFrameTemplateWithInset")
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

  local title = frame.TitleText or frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  if not frame.TitleText then title:SetPoint("TOP", 0, -5) end
  title:SetText(L.TITLE .. "  |cff9e9ea8" .. L.SUBTITLE .. "|r")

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

local function layoutPanes(frame)
  local top, bottom = -30, 36

  local list = UI.OutfitList:Create(frame)
  list:SetPoint("TOPLEFT", 10, top)
  list:SetPoint("BOTTOMLEFT", 10, bottom)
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
  local options = UI.CreateButton(frame, L.OPTIONS, 90, function()
    UI.Options:Toggle()
  end)
  options:SetPoint("BOTTOMLEFT", 10, 8)
  UI.Options:Create(frame, options)

  local tip = UI.CreateText(frame, "GameFontDisableSmall", "RIGHT")
  tip:SetPoint("BOTTOMRIGHT", -26, 14) -- clear of the resize grip
  tip:SetPoint("LEFT", options, "RIGHT", 12, 0)
  tip:SetText(L.HINT_SHIFT .. "   ·   " .. L.HINT_CTRL)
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

  local function refreshAll()
    if not MainFrame.frame:IsShown() then return end
    UI.OutfitList:Refresh(true)
    UI.ItemList:Refresh(true)
  end
  ns:On("OUTFITS_CHANGED", refreshAll)
  ns:On("COLLECTION_CHANGED", refreshAll)
  ns:On("SOURCES_CHANGED", refreshAll)
end

function MainFrame:Create()
  if self.frame then return end
  local frame = createWindow()
  self.frame = frame
  layoutPanes(frame)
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
