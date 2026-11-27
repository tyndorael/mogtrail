--[[
  Mogtrail - shared widget factory and design tokens.

  Every pane builds its controls from here so spacing, colours and
  tooltip behaviour stay consistent across the window.
]]
local _, ns = ...

local UI = ns.UI

-- Design tokens -------------------------------------------------------------
UI.SPACING = 8
UI.ROW_HEIGHT = 40
UI.BUTTON_HEIGHT = 24

UI.COLORS = {
  panel = { 0.04, 0.04, 0.06, 0.82 },
  border = { 0.32, 0.32, 0.38, 1 },
  hover = { 1, 1, 1, 0.08 },
  selected = { 1, 0.82, 0, 0.16 },
  selectedEdge = { 1, 0.82, 0, 0.9 },
  muted = { 0.62, 0.62, 0.66 },
  success = { 0.35, 0.85, 0.45 },
  warning = { 1, 0.8, 0.25 },
  brand = { 0.56, 0.84, 1 },
}

UI.ICONS = {
  collected = "Interface\\RaidFrame\\ReadyCheck-Ready",
  missing = "Interface\\RaidFrame\\ReadyCheck-NotReady",
  owned = "Interface\\RaidFrame\\ReadyCheck-Waiting",
  favorite = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1",
  white = "Interface\\Buttons\\WHITE8X8",
}

local BACKDROP_TEMPLATE = BackdropTemplateMixin and "BackdropTemplate" or nil

-- Tooltips ------------------------------------------------------------------

--- Attaches a tooltip. `title`/`body` may be strings or functions(frame)
--- returning strings, so the text can follow state (e.g. favorite on/off).
--- Text from a string, or from a function(frame) that may return nil.
--- (Not `f and f(frame) or f`: that hands back the function when it
--- returns nil, and GameTooltip:SetText errors on a function.)
local function resolveText(value, frame)
  if type(value) == "function" then return value(frame) end
  return value
end

function UI.SetTooltip(frame, title, body, anchor)
  frame:HookScript("OnEnter", function(self)
    local titleText = resolveText(title, self)
    local bodyText = resolveText(body, self)
    if not titleText then return end
    GameTooltip:SetOwner(self, anchor or "ANCHOR_RIGHT")
    GameTooltip:SetText(titleText, 1, 1, 1)
    if bodyText and bodyText ~= "" then
      GameTooltip:AddLine(bodyText, nil, nil, nil, true)
    end
    GameTooltip:Show()
  end)
  frame:HookScript("OnLeave", GameTooltip_Hide)
end

-- Containers ----------------------------------------------------------------

function UI.CreatePanel(parent)
  local panel = CreateFrame("Frame", nil, parent, BACKDROP_TEMPLATE)
  panel:SetBackdrop({ bgFile = UI.ICONS.white, edgeFile = UI.ICONS.white, edgeSize = 1 })
  panel:SetBackdropColor(unpack(UI.COLORS.panel))
  panel:SetBackdropBorderColor(unpack(UI.COLORS.border))
  return panel
end

function UI.CreateText(parent, fontObject, justify)
  local text = parent:CreateFontString(nil, "OVERLAY", fontObject or "GameFontHighlight")
  text:SetJustifyH(justify or "LEFT")
  text:SetWordWrap(false)
  return text
end

--- Section heading used at the top of each pane.
function UI.CreateHeading(parent, label)
  local heading = UI.CreateText(parent, "GameFontNormalLarge")
  heading:SetText(label)
  return heading
end

-- Controls ------------------------------------------------------------------

function UI.CreateButton(parent, label, width, onClick)
  local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  button:SetSize(width or 100, UI.BUTTON_HEIGHT)
  button:SetText(label)
  button:SetScript("OnClick", onClick)
  return button
end

--- Checkbox with a clickable label (bigger hit area than the box alone).
function UI.CreateCheckbox(parent, label, onToggle)
  local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  check:SetSize(24, 24)

  local text = check.Text or check.text
  if not text then
    text = check:CreateFontString(nil, "OVERLAY")
    text:SetPoint("LEFT", check, "RIGHT", 2, 0)
  end
  text:SetFontObject("GameFontHighlightSmall")
  text:SetText(label)
  check.label = text
  check:SetHitRectInsets(0, -(text:GetStringWidth() + 6), 0, 0)

  check:SetScript("OnClick", function(self)
    local checked = self:GetChecked() and true or false
    PlaySound(checked and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    onToggle(checked)
  end)
  return check
end

--- Search field with placeholder, clear button and Esc-to-clear.
function UI.CreateSearchBox(parent, placeholder, onChange)
  local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  box:SetAutoFocus(false)
  box:SetHeight(UI.BUTTON_HEIGHT)
  box:SetTextInsets(0, 20, 0, 0)

  local hint = box:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  hint:SetPoint("LEFT", 2, 0)
  hint:SetText(placeholder)
  box.hint = hint -- placeholder text, may change with context

  local clear = CreateFrame("Button", nil, box, "UIPanelCloseButton")
  clear:SetSize(22, 22)
  clear:SetPoint("RIGHT", 2, 0)
  clear:Hide()
  clear:SetScript("OnClick", function()
    box:SetText("")
    box:ClearFocus()
  end)
  UI.SetTooltip(clear, ns.L.CLEAR_SEARCH)

  box:SetScript("OnTextChanged", function(self)
    local text = self:GetText()
    local empty = text == ""
    hint:SetShown(empty)
    clear:SetShown(not empty)
    onChange(text)
  end)
  box:SetScript("OnEnterPressed", box.ClearFocus)
  box:SetScript("OnEscapePressed", function(self)
    -- First Esc clears the text, second Esc leaves the field.
    if self:GetText() ~= "" then
      self:SetText("")
    else
      self:ClearFocus()
    end
  end)
  return box
end

-- Row visuals ---------------------------------------------------------------

--- Adds hover + selected backgrounds to a list row button.
function UI.DecorateRow(row)
  local hover = row:CreateTexture(nil, "BACKGROUND")
  hover:SetAllPoints()
  hover:SetColorTexture(unpack(UI.COLORS.hover))
  hover:Hide()
  row.hover = hover

  local selected = row:CreateTexture(nil, "BACKGROUND")
  selected:SetAllPoints()
  selected:SetColorTexture(unpack(UI.COLORS.selected))
  selected:Hide()
  row.selected = selected

  local edge = row:CreateTexture(nil, "ARTWORK")
  edge:SetPoint("TOPLEFT")
  edge:SetPoint("BOTTOMLEFT")
  edge:SetWidth(3)
  edge:SetColorTexture(unpack(UI.COLORS.selectedEdge))
  edge:Hide()
  row.selectedEdge = edge

  row:HookScript("OnEnter", function(self) self.hover:Show() end)
  row:HookScript("OnLeave", function(self) self.hover:Hide() end)
end

function UI.SetRowSelected(row, isSelected)
  row.selected:SetShown(isSelected)
  row.selectedEdge:SetShown(isSelected)
end

function UI.CreateIcon(parent, size)
  local icon = parent:CreateTexture(nil, "ARTWORK")
  icon:SetSize(size, size)
  icon:SetTexCoord(0.07, 0.93, 0.07, 0.93) -- trim the default icon border
  return icon
end

--- Centered message + optional action, for "nothing here" states.
function UI.CreateEmptyState(parent, message, actionLabel, onAction)
  local frame = CreateFrame("Frame", nil, parent)
  frame:SetAllPoints()
  frame:Hide()

  local text = UI.CreateText(frame, "GameFontNormal", "CENTER")
  text:SetWordWrap(true)
  text:SetPoint("LEFT", 16, 10)
  text:SetPoint("RIGHT", -16, 10)
  text:SetText(message)
  text:SetTextColor(unpack(UI.COLORS.muted))
  frame.text = text

  if actionLabel then
    local button = UI.CreateButton(frame, actionLabel, 180, onAction)
    button:SetPoint("TOP", text, "BOTTOM", 0, -12)
    frame.button = button
  end
  return frame
end
