--[[
  Mogtrail - main window: assembles the header, the three panes and the
  footer, and wires messages.

    +---------------------------------------------------------------------+
    | [logo] Mogtrail  (Sets)(Themes)(Events)...   (o) Collection  [Opt][x] |
    |~~~~~~~~~~~~~~~~~~~~~~~~~~~ woven band ~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~|
    |  +-------------+  +------------------+  +--------------------+       |
    |  |  search     |  |  3D preview      |  |  Pieces + sources  |       |
    |  |  filters    |  |                  |  |                    |       |
    |  |  list       |  |  view toolbar    |  |  actions           |       |
    |  +-------------+  +------------------+  +--------------------+       |
    |                                                               tips    |

  Browse modes are pill tabs in the header (no sidebar), so the lists get
  the width. The window is created lazily on first open, so the addon costs
  almost nothing until it is used. It remembers where it was dragged, how
  big it was resized (grip in the bottom-right corner) and its scale
  (Options), in db.ui.window.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI
local C = UI.COLORS

local MainFrame = {}
UI.MainFrame = MainFrame

local WIDTH, HEIGHT = 1110, 640
-- Narrower than this crowds the header tabs and the preview toolbar; the
-- side panes keep their width and the preview takes whatever is left.
local MIN_WIDTH, MIN_HEIGHT = 1090, 550
local MIN_SCALE, MAX_SCALE, SCALE_STEP = 0.7, 1.3, 0.05
local LIST_WIDTH, PIECES_WIDTH = 330, 350
local HEADER_HEIGHT, WEAVE_HEIGHT, FOOTER_HEIGHT = 58, 4, 28
local PAD = 12 -- around and between the panes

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
  grip:SetPoint("BOTTOMRIGHT", -6, 6)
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
  local frame = CreateFrame("Frame", "MogtrailMainFrame", UIParent)
  frame.shape = UI.CreateShape(frame, { radius = 16, color = C.window, edge = C.border, sublevel = -8 })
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

  -- Esc closes the window, like every Blizzard panel.
  tinsert(UISpecialFrames, frame:GetName())

  frame:SetScript("OnShow", function()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_OPEN)
  end)
  UI.RepaintOnShow(frame)
  frame:SetScript("OnHide", function()
    PlaySound(SOUNDKIT.IG_CHARACTER_INFO_CLOSE)
    if UI.Options.frame then UI.Options.frame:Hide() end
  end)
  return frame
end

---------------------------------------------------------------------------
-- Header: logo, title, mode tabs, collection ring, Options and close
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

--- The mark: a saffron square with threads, woven across in teal.
local function createLogo(parent)
  local logo = CreateFrame("Frame", nil, parent)
  logo:SetSize(28, 28)
  UI.CreateShape(logo, { radius = 8, color = C.accent })
  for index = 0, 2 do
    local weft = logo:CreateTexture(nil, "ARTWORK")
    weft:SetColorTexture(unpack(C.window))
    weft:SetSize(16, 2)
    weft:SetPoint("CENTER", 0, 5 - index * 5)
  end
  for index = 0, 1 do
    local warp = logo:CreateTexture(nil, "OVERLAY")
    warp:SetColorTexture(unpack(C.success))
    warp:SetSize(2, 18)
    warp:SetPoint("CENTER", index == 0 and -3 or 3, 0)
  end
  return logo
end

--- The browse modes as pill tabs on a recessed track.
local function createTabs(header)
  local track = CreateFrame("Frame", nil, header)
  track:SetHeight(36)
  UI.CreateShape(track, { radius = 18, color = C.window })
  local width, previous = 4, nil
  for _, tab in ipairs(UI.OutfitList:CreateNav(track)) do
    if previous then
      tab:SetPoint("LEFT", previous, "RIGHT", 4, 0)
      width = width + 4
    else
      tab:SetPoint("LEFT", 4, 0)
    end
    width = width + tab:GetWidth()
    previous = tab
  end
  track:SetWidth(width + 4)
  return track
end

local function createHeader(frame)
  local header = CreateFrame("Frame", nil, frame)
  header:SetPoint("TOPLEFT", 1, -1)
  header:SetPoint("TOPRIGHT", -1, -1)
  header:SetHeight(HEADER_HEIGHT)
  -- Rounded at the top with the window, square where the weave starts.
  UI.CreateShape(header, { radius = 15, color = C.panel })
  local lower = header:CreateTexture(nil, "BACKGROUND", nil, 1)
  lower:SetColorTexture(unpack(C.panel))
  lower:SetPoint("BOTTOMLEFT")
  lower:SetPoint("BOTTOMRIGHT")
  lower:SetHeight(HEADER_HEIGHT / 2)

  local weave = frame:CreateTexture(nil, "ARTWORK")
  weave:SetTexture(UI.ICONS.weave, "REPEAT", "CLAMP")
  weave:SetHorizTile(true)
  weave:SetPoint("TOPLEFT", header, "BOTTOMLEFT")
  weave:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT")
  weave:SetHeight(WEAVE_HEIGHT)

  local logo = createLogo(header)
  logo:SetPoint("LEFT", 16, 0)

  local title = UI.CreateText(header, "GameFontNormalLarge")
  UI.SetHeadingFont(title, 21)
  title:SetPoint("LEFT", logo, "RIGHT", 10, 0)
  title:SetText(L.TITLE)
  header.title = title

  local tabs = createTabs(header)
  tabs:SetPoint("LEFT", title, "RIGHT", 16, 0)
  header.tabs = tabs

  local close = UI.CreateCloseButton(header, 32, function() frame:Hide() end)
  close:SetPoint("RIGHT", -14, 0)
  UI.SetTooltip(close, CLOSE)
  frame.closeButton = close

  local options = UI.CreateButton(header, L.OPTIONS, "auto", function()
    UI.Options:Toggle()
  end)
  options:SetHeight(32)
  options:SetPoint("RIGHT", close, "LEFT", -8, 0)
  UI.Options:Create(frame, options)
  header.options = options

  -- Collection: a ring of dots, "Collection" and "312 / 1243 pieces (25%)".
  local progress = UI.CreateText(header, "GameFontDisableSmall")
  progress:SetWidth(176)
  progress:SetWordWrap(true)
  progress:SetPoint("BOTTOMRIGHT", options, "BOTTOMLEFT", -14, 1)
  local label = UI.CreateText(header, "GameFontNormalLarge")
  UI.SetFont(label, "headingSemi", 14)
  label:SetPoint("BOTTOMLEFT", progress, "TOPLEFT", 0, 2)
  label:SetText(L.HEADER_COLLECTION)
  local ring = UI.CreateRing(header, 34)
  ring:SetPoint("RIGHT", progress, "LEFT", -8, 6)
  ring:EnableMouse(true)
  header.bar, header.progress, header.label = ring, progress, label
  UI.SetTooltip(ring, L.HEADER_COLLECTION, L.HEADER_PROGRESS_HINT)
  return header
end

--- Refreshes the header's collection ring.
function MainFrame:UpdateProgress()
  local header = self.header
  if not header then return end
  local collected, total = collectionProgress()
  header.label:SetShown(collected ~= nil) -- the long notice needs its room
  if not collected then
    header.bar:SetValue(0)
    header.progress:SetText(L.HEADER_NO_TRACKING)
    header.progress:SetTextColor(unpack(C.muted))
    return
  end
  local share = total > 0 and collected / total or 0
  header.bar:SetValue(share)
  -- "<1%" rather than "0%" once something is collected.
  local percent = math.floor(share * 100)
  local percentText = (percent == 0 and collected > 0) and L.PERCENT_UNDER_ONE or L.PERCENT:format(percent)
  header.progress:SetText(L.HEADER_PROGRESS:format(collected, total, percentText))
  header.progress:SetTextColor(unpack(C.muted))
end

---------------------------------------------------------------------------
-- Panes and footer
---------------------------------------------------------------------------

local function layoutPanes(frame)
  local top, bottom = -(HEADER_HEIGHT + WEAVE_HEIGHT + PAD), FOOTER_HEIGHT

  local list = UI.OutfitList:Create(frame)
  list:SetPoint("TOPLEFT", PAD, top)
  list:SetPoint("BOTTOMLEFT", PAD, bottom)
  list:SetWidth(LIST_WIDTH)

  local pieces = UI.ItemList:Create(frame)
  pieces:SetPoint("TOPRIGHT", -PAD, top)
  pieces:SetPoint("BOTTOMRIGHT", -PAD, bottom)
  pieces:SetWidth(PIECES_WIDTH)

  local preview = UI.Preview:Create(frame)
  preview:SetPoint("TOPLEFT", list, "TOPRIGHT", PAD, 0)
  preview:SetPoint("BOTTOMRIGHT", pieces, "BOTTOMLEFT", -PAD, 0)
end

local function layoutFooter(frame)
  local tip = UI.CreateText(frame, "GameFontDisableSmall")
  tip:SetPoint("BOTTOMLEFT", 18, 9)
  tip:SetPoint("BOTTOMRIGHT", -28, 9) -- clear of the resize grip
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

  ns:On("WEAPONS_CHANGED", function() UI.OutfitList:OnWeaponsChanged() end)

  local function refreshPanes()
    if not MainFrame.frame:IsShown() then return end
    UI.OutfitList:Refresh(true)
    UI.ItemList:Refresh(true)
  end
  -- The ring asks about every piece in the game, so only when it can change.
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
  -- Nothing selected (a filter or mode let it go): the first one listed.
  if not UI.OutfitList.selectedID then UI.OutfitList:SelectInitial() end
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
