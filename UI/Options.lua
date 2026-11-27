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

function Options:Create(parent, anchor)
  local panel = UI.CreatePanel(parent)
  panel:SetFrameStrata("DIALOG")
  panel:SetSize(260, 16 + #OPTIONS * 26)
  panel:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 4)
  panel:SetBackdropColor(0.02, 0.02, 0.03, 0.97)
  panel:EnableMouse(true) -- swallow clicks so they do not reach the panes
  panel:Hide()
  self.frame = panel
  self.checks = {}

  for index, option in ipairs(OPTIONS) do
    local check = UI.CreateCheckbox(panel, option.label, function(checked)
      ns.db.settings[option.key] = checked
      if option.onChange then option.onChange(checked) end
    end)
    check:SetPoint("TOPLEFT", 8, -8 - (index - 1) * 26)
    if option.hint then
      UI.SetTooltip(check, option.label, option.hint)
    end
    self.checks[option.key] = check
  end
  return panel
end

function Options:Sync()
  for key, check in pairs(self.checks) do
    check:SetChecked(ns.db.settings[key])
  end
end

function Options:Toggle()
  if self.frame:IsShown() then
    self.frame:Hide()
  else
    self:Sync()
    self.frame:Show()
  end
end
