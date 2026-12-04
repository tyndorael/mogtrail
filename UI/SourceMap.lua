--[[
  Mogtrail - small map showing where a piece comes from.

  Draws the zone's map art (C_Map art layer tiles, through Compat) scaled
  to fit, with a pin at the source: a learned position, or the learned
  entrance of the dungeon it drops in. A line under the map says what and
  where. Click: set a waypoint there and open the world map.

  Without a position it says how to get one; without map art (a client
  that cannot draw maps) it keeps the line and the click.

  Usage:
    local map = UI.CreateSourceMap(parent)
    map:SetEntry(entry, title, missing)
      entry    from Sources:GetLocatable or Entrances:GetTarget, or nil
      missing  what to say without one (optional)
]]
local _, ns = ...

local L, UI, Util, Compat = ns.L, ns.UI, ns.Util, ns.Compat

local ART_HEIGHT = 132
local LABEL_HEIGHT = 16
local PIN_SIZE = 16

UI.SOURCE_MAP_HEIGHT = ART_HEIGHT + LABEL_HEIGHT + 4

local SourceMapMixin = {}

--- "Stratholme entrance · Eastern Plaguelands · 31.0, 15.0" or the source line.
local function describe(entry)
  if not entry.entrance then return ns.Sources:Describe(entry) end
  local parts = { L.ENTRANCE_OF:format(entry.entrance) }
  if entry.zone then parts[#parts + 1] = entry.zone end
  parts[#parts + 1] = Util.FormatCoords(entry.x, entry.y)
  return table.concat(parts, " · ")
end

local function hasPosition(entry)
  return entry ~= nil and entry.mapID ~= nil and entry.x ~= nil and entry.y ~= nil
end

--- Shows `entry` (nil: no known position). `title` names the waypoint.
--- Empty fields hold false, not nil: on a frame, a missing field would
--- fall through to the widget API (and the test mock answers every name).
function SourceMapMixin:SetEntry(entry, title, missing)
  self.entry = hasPosition(entry) and entry or false
  self.title = title or false
  self.missing = missing or L.MAP_NO_POSITION
  self:Render()
end

function SourceMapMixin:Render()
  for _, tile in ipairs(self.tiles) do tile:Hide() end
  self.pin:Hide()
  self.tileCount, self.pinX, self.pinY = 0, false, false

  local entry = self.entry
  if not entry then
    self.label:SetText("")
    self.message:SetText(self.missing)
    self.message:Show()
    return
  end
  self.label:SetText(describe(entry))

  local layer, textures = Compat.GetMapArt(entry.mapID)
  if not layer then
    self.message:SetText(L.MAP_NO_ART)
    self.message:Show()
    return
  end
  self.message:Hide()

  -- Fit the whole zone, centered (letterboxed).
  local width, height = self.art:GetWidth(), self.art:GetHeight()
  if width <= 0 or height <= 0 then return end -- not laid out yet; OnSizeChanged renders again
  local scale = math.min(width / layer.layerWidth, height / layer.layerHeight)
  local offsetX = (width - layer.layerWidth * scale) / 2
  local offsetY = (height - layer.layerHeight * scale) / 2
  local tileWidth, tileHeight = layer.tileWidth * scale, (layer.tileHeight or layer.tileWidth) * scale
  local columns = math.ceil(layer.layerWidth / layer.tileWidth)

  for index, texture in ipairs(textures) do
    local tile = self.tiles[index]
    if not tile then
      tile = self.art:CreateTexture(nil, "ARTWORK")
      self.tiles[index] = tile
    end
    local column, row = (index - 1) % columns, math.floor((index - 1) / columns)
    tile:SetTexture(texture)
    tile:SetSize(tileWidth, tileHeight)
    tile:ClearAllPoints()
    tile:SetPoint("TOPLEFT", offsetX + column * tileWidth, -(offsetY + row * tileHeight))
    tile:Show()
  end
  self.tileCount = #textures

  self.pinX = offsetX + entry.x * layer.layerWidth * scale
  self.pinY = offsetY + entry.y * layer.layerHeight * scale
  self.pin:ClearAllPoints()
  self.pin:SetPoint("CENTER", self.art, "TOPLEFT", self.pinX, -self.pinY)
  self.pin:Show()
end

--- Sets a waypoint at the shown position and opens the world map there.
function SourceMapMixin:Navigate()
  if not self.entry then return false end
  ns.Waypoints:Navigate(self.entry, self.title or "")
  if not Compat.OpenWorldMap(self.entry.mapID) and Compat.InCombat() then
    Util.Print(L.MAP_IN_COMBAT)
  end
  return true
end

function UI.CreateSourceMap(parent)
  local frame = CreateFrame("Button", nil, parent)
  Mixin(frame, SourceMapMixin)
  frame:SetHeight(UI.SOURCE_MAP_HEIGHT)
  frame.tiles = {}

  local art = CreateFrame("Frame", nil, frame)
  art:SetPoint("TOPLEFT")
  art:SetPoint("TOPRIGHT")
  art:SetHeight(ART_HEIGHT)
  if art.SetClipsChildren then art:SetClipsChildren(true) end
  art:SetScript("OnSizeChanged", function() frame:Render() end)
  frame.art = art

  local background = art:CreateTexture(nil, "BACKGROUND")
  background:SetAllPoints()
  background:SetColorTexture(0, 0, 0, 0.45)

  local pin = art:CreateTexture(nil, "OVERLAY")
  pin:SetSize(PIN_SIZE, PIN_SIZE)
  pin:SetTexture(UI.ICONS.favorite)
  frame.pin = pin

  local message = UI.CreateText(art, "GameFontDisableSmall", "CENTER")
  message:SetWordWrap(true)
  message:SetPoint("LEFT", 12, 0)
  message:SetPoint("RIGHT", -12, 0)
  frame.message = message

  local label = UI.CreateText(frame, "GameFontHighlightSmall")
  label:SetPoint("BOTTOMLEFT", 2, 0)
  label:SetPoint("BOTTOMRIGHT", -2, 0)
  label:SetHeight(LABEL_HEIGHT)
  frame.label = label

  frame:RegisterForClicks("LeftButtonUp")
  frame:SetScript("OnClick", function(self) self:Navigate() end)
  UI.SetTooltip(frame, function(self)
    return self.entry and L.MAP or nil
  end, L.SOURCE_MAP_HINT)

  frame:SetEntry(nil)
  return frame
end
