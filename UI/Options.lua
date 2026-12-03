--[[
  Mogtrail - options popover (opened from the window footer).
  Kept inside the main window so settings are one click away from
  the thing they change.
]]
local _, ns = ...

local L, UI = ns.L, ns.UI

local Options = {}
UI.Options = Options

-- key in db.settings, label, optional tooltip, optional onChange
local OPTIONS = {
  { key = "autoTryOn", label = L.OPT_AUTO_TRY },
  { key = "tooltipSources", label = L.OPT_TOOLTIP },
  { key = "learnSources", label = L.OPT_LEARN, hint = L.OPT_LEARN_HINT },
  {
    key = "showMinimapButton",
    label = L.OPT_MINIMAP,
    onChange = function() UI.MinimapButton:UpdateVisibility() end,
  },
}

local ROW = 26

local function scaleText()
  return L.OPT_SCALE_VALUE:format(math.floor(UI.MainFrame:GetScale() * 100 + 0.5))
end

--- Window scale (- / +) and a button that puts the window back as it was.
local function createWindowControls(self, panel, top)
  local label = UI.CreateText(panel, "GameFontHighlightSmall")
  label:SetPoint("TOPLEFT", 12, top - 6)
  label:SetText(L.OPT_SCALE)

  local value = UI.CreateText(panel, "GameFontHighlightSmall", "CENTER")
  value:SetWidth(44)
  self.scaleValue = value

  local smaller = UI.CreateButton(panel, "-", 24, function()
    UI.MainFrame:StepScale(-1)
    value:SetText(scaleText())
  end)
  local bigger = UI.CreateButton(panel, "+", 24, function()
    UI.MainFrame:StepScale(1)
    value:SetText(scaleText())
  end)
  smaller:SetHeight(20)
  bigger:SetHeight(20)
  bigger:SetPoint("TOPRIGHT", -10, top - 2)
  value:SetPoint("RIGHT", bigger, "LEFT", -2, 0)
  smaller:SetPoint("RIGHT", value, "LEFT", -2, 0)
  UI.SetTooltip(smaller, L.OPT_SCALE, L.OPT_SCALE_HINT)
  UI.SetTooltip(bigger, L.OPT_SCALE, L.OPT_SCALE_HINT)
  self.scaleDown, self.scaleUp = smaller, bigger

  local reset = UI.CreateButton(panel, L.OPT_RESET_WINDOW, 160, function()
    UI.MainFrame:ResetGeometry()
    value:SetText(scaleText())
  end)
  reset:SetHeight(20)
  reset:SetPoint("TOPLEFT", 10, top - ROW - 2)
  UI.SetTooltip(reset, L.OPT_RESET_WINDOW, L.OPT_RESET_WINDOW_HINT)
  self.resetWindow = reset
end

local function scanText()
  local percent = ns.ItemSets:ScanProgress()
  if percent then return L.OPT_SCAN_STOP:format(percent) end
  return L.OPT_SCAN
end

--- Starts /mogtrail scan, or stops it while it runs.
local function createScanButton(self, panel, top)
  local button = UI.CreateButton(panel, scanText(), 240, function()
    if ns.ItemSets:ScanProgress() then
      ns.ItemSets:StopScan()
    else
      ns.ItemSets:StartScan()
    end
  end)
  button:SetHeight(20)
  button:SetPoint("TOPLEFT", 10, top - 2)
  UI.SetTooltip(button, L.OPT_SCAN, L.OPT_SCAN_HINT)
  self.scanButton = button
  ns:On("SCAN_CHANGED", function() button:SetText(scanText()) end)
end

function Options:Create(parent, anchor)
  local panel = UI.CreatePanel(parent)
  panel:SetFrameStrata("DIALOG")
  panel:SetSize(260, 16 + (#OPTIONS + 3) * ROW)
  panel:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 4)
  UI.ApplyBackdrop(panel, UI.COLORS.popover, UI.COLORS.windowEdge)
  -- A solid fill under the backdrop's: the list must not read through.
  local fill = panel:CreateTexture(nil, "BACKGROUND", nil, -8)
  fill:SetPoint("TOPLEFT", 3, -3)
  fill:SetPoint("BOTTOMRIGHT", -3, 3)
  fill:SetColorTexture(unpack(UI.COLORS.popover))
  panel:EnableMouse(true) -- swallow clicks so they do not reach the panes
  panel:Hide()
  self.frame = panel
  self.checks = {}

  for index, option in ipairs(OPTIONS) do
    local check = UI.CreateCheckbox(panel, option.label, function(checked)
      ns.db.settings[option.key] = checked
      if option.onChange then option.onChange(checked) end
    end)
    check:SetPoint("TOPLEFT", 8, -8 - (index - 1) * ROW)
    if option.hint then
      UI.SetTooltip(check, option.label, option.hint)
    end
    self.checks[option.key] = check
  end
  createWindowControls(self, panel, -8 - #OPTIONS * ROW)
  createScanButton(self, panel, -8 - (#OPTIONS + 2) * ROW)
  return panel
end

function Options:Sync()
  for key, check in pairs(self.checks) do
    check:SetChecked(ns.db.settings[key])
  end
  self.scaleValue:SetText(scaleText())
  self.scanButton:SetText(scanText())
end

function Options:Toggle()
  if self.frame:IsShown() then
    self.frame:Hide()
  else
    self:Sync()
    self.frame:Show()
  end
end
