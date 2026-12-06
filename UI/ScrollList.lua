--[[
  Mogtrail - minimal virtualized list.

  Only enough row frames to fill the visible height are created; scrolling
  re-binds data to the same rows. Self-contained so it works on every
  client flavour without depending on ScrollBox availability.

  Usage:
    local list = UI.CreateScrollList(parent, {
      rowHeight = 40,
      createRow = function(row) ... end,          -- build row once
      updateRow = function(row, item, index) end, -- bind data
    })
    list:SetData(items)
]]
local _, ns = ...

local UI = ns.UI

local ScrollListMixin = {}

function ScrollListMixin:EnsureRows()
  local height = self:GetHeight()
  if height <= 0 then return end
  local needed = math.floor(height / self.rowHeight)
  for index = #self.rows + 1, needed do
    local row = CreateFrame("Button", nil, self)
    row:SetHeight(self.rowHeight)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * self.rowHeight)
    row:SetPoint("RIGHT", self.scrollBar, "LEFT", -2, 0)
    self.createRow(row)
    self.rows[index] = row
  end
  self.visibleRows = needed
end

function ScrollListMixin:MaxOffset()
  return math.max(0, #self.data - (self.visibleRows or 0))
end

function ScrollListMixin:SetOffset(offset)
  offset = math.max(0, math.min(math.floor(offset + 0.5), self:MaxOffset()))
  if offset == self.offset and self.rendered then return end
  self.offset = offset
  self.scrollBar:SetMinMaxValues(0, self:MaxOffset())
  self.scrollBar:SetValue(offset)
  self:Render()
end

function ScrollListMixin:Render()
  self:EnsureRows()
  self.rendered = true
  for index, row in ipairs(self.rows) do
    local dataIndex = self.offset + index
    local item = self.data[dataIndex]
    if item and index <= (self.visibleRows or 0) then
      self.updateRow(row, item, dataIndex)
      row:Show()
    else
      row:Hide()
    end
  end

  local maxOffset = self:MaxOffset()
  self.scrollBar:SetMinMaxValues(0, maxOffset)
  self.scrollBar:SetShown(maxOffset > 0)
end

--- Replaces the data. `keepOffset` preserves scroll position on refresh.
function ScrollListMixin:SetData(data, keepOffset)
  self.data = data or {}
  self:EnsureRows()
  self.rendered = false
  self:SetOffset(keepOffset and self.offset or 0)
end

--- Scrolls so `dataIndex` is visible.
function ScrollListMixin:ScrollTo(dataIndex)
  local visible = self.visibleRows or 1
  if dataIndex <= self.offset then
    self:SetOffset(dataIndex - 1)
  elseif dataIndex > self.offset + visible then
    self:SetOffset(dataIndex - visible)
  end
end

function UI.CreateScrollList(parent, options)
  local list = CreateFrame("Frame", nil, parent)
  Mixin(list, ScrollListMixin)
  list.rowHeight = options.rowHeight
  list.createRow = options.createRow
  list.updateRow = options.updateRow
  list.rows = {}
  list.data = {}
  list.offset = 0

  local bar = CreateFrame("Slider", nil, list)
  bar:SetWidth(8)
  bar:SetPoint("TOPRIGHT")
  bar:SetPoint("BOTTOMRIGHT")
  bar:SetOrientation("VERTICAL")
  bar:SetValueStep(1)
  bar:SetMinMaxValues(0, 0)
  if bar.SetObeyStepDuringDrag then bar:SetObeyStepDuringDrag(true) end

  local track = bar:CreateTexture(nil, "BACKGROUND")
  track:SetAllPoints()
  track:SetColorTexture(unpack(UI.COLORS.window))

  local thumb = bar:CreateTexture(nil, "OVERLAY")
  thumb:SetSize(8, 32)
  local accent = UI.COLORS.accent
  thumb:SetColorTexture(accent[1], accent[2], accent[3], 0.7)
  bar:SetThumbTexture(thumb)

  bar:SetScript("OnValueChanged", function(_, value)
    -- Ignore echoes of our own SetValue calls.
    if math.floor(value + 0.5) ~= list.offset then
      list:SetOffset(value)
    end
  end)
  list.scrollBar = bar

  list:EnableMouseWheel(true)
  list:SetScript("OnMouseWheel", function(self, delta)
    self:SetOffset(self.offset - delta * (IsShiftKeyDown() and 5 or 1))
  end)
  list:SetScript("OnSizeChanged", function(self)
    if self.rendered then self:Render() end
  end)

  return list
end
