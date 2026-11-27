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
  nothing until it is used.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI

local MainFrame = {}
UI.MainFrame = MainFrame

local WIDTH, HEIGHT = 980, 600
local LIST_WIDTH, PIECES_WIDTH = 290, 360
local GAP = UI.SPACING

local function createWindow()
  local frame = CreateFrame("Frame", "MogtrailMainFrame", UIParent, "BasicFrameTemplateWithInset")
  frame:SetSize(WIDTH, HEIGHT)
  frame:SetPoint("CENTER")
  frame:SetFrameStrata("HIGH")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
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
  tip:SetPoint("BOTTOMRIGHT", -14, 14)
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

function MainFrame:Toggle()
  if self.frame and self.frame:IsShown() then
    self:Hide()
  else
    self:Show()
  end
end
