--[[
  Mogtrail - shared widget factory and design tokens.

  Every pane builds its controls from here so spacing, colours and
  tooltip behaviour stay consistent across the window.
]]
local _, ns = ...

local UI = ns.UI

-- Design tokens -------------------------------------------------------------
-- A warm, crafted look: dark leather-brown panels, thin gold edges, gold
-- serif headings. Only textures and fonts that ship with the game.
UI.SPACING = 8
UI.ROW_HEIGHT = 40
UI.BUTTON_HEIGHT = 24

UI.COLORS = {
  window = { 0.07, 0.05, 0.035, 0.97 },
  popover = { 0.07, 0.05, 0.035, 1 }, -- opaque: nothing reads through it
  windowEdge = { 0.78, 0.6, 0.3, 1 },
  panel = { 0.11, 0.08, 0.055, 0.92 },
  border = { 0.45, 0.34, 0.18, 1 },
  sidebar = { 0.05, 0.035, 0.025, 0.95 },
  button = { 0.2, 0.13, 0.07, 1 },
  buttonEdge = { 0.62, 0.47, 0.22, 1 },
  hover = { 1, 0.8, 0.45, 0.1 },
  selected = { 0.85, 0.6, 0.2, 0.2 },
  selectedEdge = { 1, 0.78, 0.3, 1 },
  gold = { 1, 0.8, 0.42 },
  text = { 0.93, 0.87, 0.76 },
  muted = { 0.66, 0.6, 0.5 },
  success = { 0.4, 0.85, 0.45 },
  warning = { 1, 0.75, 0.25 },
  brand = { 1, 0.8, 0.42 },
}

UI.ICONS = {
  collected = "Interface\\RaidFrame\\ReadyCheck-Ready",
  missing = "Interface\\RaidFrame\\ReadyCheck-NotReady",
  owned = "Interface\\RaidFrame\\ReadyCheck-Waiting",
  favorite = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1",
  white = "Interface\\Buttons\\WHITE8X8",
  logo = "Interface\\Icons\\INV_Chest_Cloth_17",
}

-- Serif display font for headings (ships with every client).
UI.HEADING_FONT = "Fonts\\MORPHEUS.TTF"
-- Soft rounded edge, tinted gold: the tooltip border scales to any size.
local EDGE_FILE = "Interface\\Tooltips\\UI-Tooltip-Border"

local BACKDROP_TEMPLATE = BackdropTemplateMixin and "BackdropTemplate" or nil
UI.BACKDROP_TEMPLATE = BACKDROP_TEMPLATE

--- Gold serif text, for titles and pane headings.
function UI.SetHeadingFont(fontString, size)
  fontString:SetFont(UI.HEADING_FONT, size or 16, "")
  fontString:SetTextColor(unpack(UI.COLORS.gold))
  fontString:SetShadowOffset(1, -1)
end

--- Dark backdrop with a rounded gold-tinted edge.
function UI.ApplyBackdrop(frame, color, edgeColor, edgeSize)
  edgeSize = edgeSize or 12
  local inset = math.floor(edgeSize / 4)
  frame:SetBackdrop({
    bgFile = UI.ICONS.white, edgeFile = EDGE_FILE, edgeSize = edgeSize,
    insets = { left = inset, right = inset, top = inset, bottom = inset },
  })
  frame:SetBackdropColor(unpack(color or UI.COLORS.panel))
  frame:SetBackdropBorderColor(unpack(edgeColor or UI.COLORS.border))
end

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
  UI.ApplyBackdrop(panel)
  -- A faint warm glow along the top edge, like lamplight on leather.
  local glow = panel:CreateTexture(nil, "BORDER")
  glow:SetPoint("TOPLEFT", 3, -3)
  glow:SetPoint("TOPRIGHT", -3, -3)
  glow:SetHeight(28)
  glow:SetColorTexture(1, 1, 1, 1)
  if glow.SetGradient and CreateColor then
    glow:SetGradient("VERTICAL", CreateColor(1, 0.75, 0.4, 0), CreateColor(1, 0.75, 0.4, 0.07))
  else
    glow:SetAlpha(0.04)
  end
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
  UI.SetHeadingFont(heading, 17)
  heading:SetText(label)
  return heading
end

-- Controls ------------------------------------------------------------------

--- Flat leather button with a gold edge and gold text; brightens on hover.
function UI.CreateButton(parent, label, width, onClick)
  local button = CreateFrame("Button", nil, parent, BACKDROP_TEMPLATE)
  button:SetSize(width or 100, UI.BUTTON_HEIGHT)
  UI.ApplyBackdrop(button, UI.COLORS.button, UI.COLORS.buttonEdge, 10)
  button:SetNormalFontObject("GameFontNormalSmall")
  button:SetHighlightFontObject("GameFontHighlightSmall")
  button:SetDisabledFontObject("GameFontDisableSmall")
  local highlight = button:CreateTexture(nil, "HIGHLIGHT")
  highlight:SetPoint("TOPLEFT", 2, -2)
  highlight:SetPoint("BOTTOMRIGHT", -2, 2)
  highlight:SetColorTexture(unpack(UI.COLORS.hover))
  button:SetText(label)
  button:SetScript("OnClick", onClick)
  button:HookScript("OnMouseDown", function(self)
    if self:IsEnabled() then self:SetBackdropBorderColor(unpack(UI.COLORS.selectedEdge)) end
  end)
  button:HookScript("OnMouseUp", function(self)
    self:SetBackdropBorderColor(unpack(UI.COLORS.buttonEdge))
  end)
  return button
end

--- Sidebar entry: icon and label; the open one gets a gold edge.
function UI.CreateNavButton(parent, label, icon, onClick)
  local button = CreateFrame("Button", nil, parent)
  button:SetHeight(34)
  UI.DecorateRow(button)

  local image = UI.CreateIcon(button, 22)
  image:SetPoint("LEFT", 10, 0)
  image:SetTexture(icon)
  button.icon = image

  local text = UI.CreateText(button, "GameFontHighlight")
  text:SetPoint("LEFT", image, "RIGHT", 8, 0)
  text:SetPoint("RIGHT", -6, 0)
  text:SetText(label)
  text:SetTextColor(unpack(UI.COLORS.text))
  button.label = text

  button:SetScript("OnClick", function(self, mouseButton)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    onClick(self, mouseButton)
  end)
  return button
end

--- Marks a sidebar entry as the open one (highlight locked, gold label).
function UI.SetNavSelected(button, isSelected)
  UI.SetRowSelected(button, isSelected)
  if isSelected then
    button:LockHighlight()
    button.label:SetTextColor(unpack(UI.COLORS.gold))
  else
    button:UnlockHighlight()
    button.label:SetTextColor(unpack(UI.COLORS.text))
  end
end

--- A gold X drawn with two crossed lines (no texture file to go missing).
function UI.DrawCross(frame, size, thickness)
  local lines = {}
  for index, angle in ipairs({ math.pi / 4, -math.pi / 4 }) do
    local line = frame:CreateTexture(nil, "ARTWORK")
    line:SetSize(size, thickness or 2)
    line:SetPoint("CENTER")
    line:SetColorTexture(unpack(UI.COLORS.gold))
    line:SetRotation(angle)
    lines[index] = line
  end
  frame.crossLines = lines
  return lines
end

--- Small square button with a gold X: closes windows, clears fields.
function UI.CreateCloseButton(parent, size, onClick)
  local button = CreateFrame("Button", nil, parent, BACKDROP_TEMPLATE)
  size = size or 22
  button:SetSize(size, size)
  UI.ApplyBackdrop(button, UI.COLORS.button, UI.COLORS.buttonEdge, 8)
  UI.DrawCross(button, math.floor(size * 0.55), 2)
  local highlight = button:CreateTexture(nil, "HIGHLIGHT")
  highlight:SetPoint("TOPLEFT", 2, -2)
  highlight:SetPoint("BOTTOMRIGHT", -2, 2)
  highlight:SetColorTexture(unpack(UI.COLORS.hover))
  button:SetScript("OnClick", onClick)
  return button
end

--- Square gold-edged check box without a label.
function UI.CreateCheckButton(parent, size)
  local check = CreateFrame("CheckButton", nil, parent, BACKDROP_TEMPLATE)
  check:SetSize(size or 18, size or 18)
  UI.ApplyBackdrop(check, { 0, 0, 0, 0.55 }, UI.COLORS.buttonEdge, 8)
  check:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
  check:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
  local highlight = check:CreateTexture(nil, "HIGHLIGHT")
  highlight:SetPoint("TOPLEFT", 2, -2)
  highlight:SetPoint("BOTTOMRIGHT", -2, 2)
  highlight:SetColorTexture(unpack(UI.COLORS.hover))
  return check
end

--- Checkbox with a clickable label (bigger hit area than the box alone).
function UI.CreateCheckbox(parent, label, onToggle)
  local check = UI.CreateCheckButton(parent, 18)
  local text = check:CreateFontString(nil, "OVERLAY")
  text:SetPoint("LEFT", check, "RIGHT", 6, 0)
  text:SetFontObject("GameFontHighlightSmall")
  text:SetText(label)
  text:SetTextColor(unpack(UI.COLORS.text))
  check.label = text
  check:SetHitRectInsets(0, -(text:GetStringWidth() + 8), -3, -3)

  check:SetScript("OnClick", function(self)
    local checked = self:GetChecked() and true or false
    PlaySound(checked and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    onToggle(checked)
  end)
  return check
end

--- Text field on a dark inset with a gold edge that brightens on focus.
function UI.CreateInput(parent, height)
  local box = CreateFrame("EditBox", nil, parent, BACKDROP_TEMPLATE)
  box:SetAutoFocus(false)
  box:SetHeight(height or UI.BUTTON_HEIGHT)
  box:SetFontObject("GameFontHighlight")
  box:SetTextInsets(8, 8, 0, 0)
  UI.ApplyBackdrop(box, { 0, 0, 0, 0.55 }, UI.COLORS.buttonEdge, 10)
  box:SetScript("OnEditFocusGained", function(self)
    self:SetBackdropBorderColor(unpack(UI.COLORS.selectedEdge))
  end)
  box:SetScript("OnEditFocusLost", function(self)
    self:SetBackdropBorderColor(unpack(UI.COLORS.buttonEdge))
    self:HighlightText(0, 0)
  end)
  return box
end

--- Search field with placeholder, clear button and Esc-to-clear.
function UI.CreateSearchBox(parent, placeholder, onChange)
  local box = UI.CreateInput(parent)
  box:SetTextInsets(8, 24, 0, 0)

  local hint = box:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
  hint:SetPoint("LEFT", 8, 0)
  hint:SetText(placeholder)
  box.hint = hint -- placeholder text, may change with context

  local clear = UI.CreateCloseButton(box, 16, function()
    box:SetText("")
    box:ClearFocus()
  end)
  clear:SetPoint("RIGHT", -4, 0)
  clear:Hide()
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

-- Dialog ---------------------------------------------------------------------
-- Mogtrail's own modal in the window's style, in place of StaticPopup:
-- a gold title, a message, an optional text field and two buttons, centred
-- over the window. Esc cancels (out of combat, where the client lets an
-- addon hold a key back); Enter in the field accepts.

local Dialog = { frame = false, current = false }
UI.Dialog = Dialog

local DIALOG_WIDTH = 360
local ALERT_ICON = "Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew"

local function inCombat()
  return InCombatLockdown and InCombatLockdown() or false
end

local function buildDialog()
  local frame = CreateFrame("Frame", nil, UIParent, BACKDROP_TEMPLATE)
  frame:SetFrameStrata("FULLSCREEN_DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:EnableMouse(true)
  frame:SetWidth(DIALOG_WIDTH)
  UI.ApplyBackdrop(frame, UI.COLORS.popover, UI.COLORS.windowEdge, 16)
  frame:Hide()

  local title = UI.CreateText(frame, "GameFontNormalLarge", "CENTER")
  UI.SetHeadingFont(title, 18)
  title:SetPoint("TOP", 0, -14)
  title:SetText(ns.L.TITLE)

  local alert = frame:CreateTexture(nil, "ARTWORK")
  alert:SetSize(26, 26)
  alert:SetPoint("TOPLEFT", 14, -10)
  alert:SetTexture(ALERT_ICON)
  frame.alert = alert

  local text = UI.CreateText(frame, "GameFontHighlight", "CENTER")
  text:SetWordWrap(true)
  text:SetPoint("TOPLEFT", 22, -42)
  text:SetPoint("TOPRIGHT", -22, -42)
  text:SetTextColor(unpack(UI.COLORS.text))
  frame.text = text

  local input = UI.CreateInput(frame, 26)
  input:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 6, -12)
  input:SetPoint("TOPRIGHT", text, "BOTTOMRIGHT", -6, -12)
  input:SetScript("OnEnterPressed", function() Dialog:Accept() end)
  input:SetScript("OnEscapePressed", function() Dialog:Cancel() end)
  frame.input = input

  local accept = UI.CreateButton(frame, "", 130, function() Dialog:Accept() end)
  accept:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 16)
  local cancel = UI.CreateButton(frame, "", 130, function() Dialog:Cancel() end)
  cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 16)
  frame.accept, frame.cancel = accept, cancel

  -- Esc cancels; every other key goes on to the game.
  frame:SetScript("OnKeyDown", function(self, key)
    local escape = key == "ESCAPE"
    if not inCombat() then self:SetPropagateKeyboardInput(not escape) end
    if escape then Dialog:Cancel() end
  end)
  return frame
end

--- Opens the dialog, replacing any open one. `options`:
---   key        names the question (tests and callers can check it)
---   text       the message
---   accept     label of the confirm button; cancel: of the other (Cancel)
---   editBox    true for a text field; maxLetters caps it
---   alert      true for questions that cannot be undone (warning icon)
---   onAccept   function(text) run on confirm, text from the field or nil
function Dialog:Show(options)
  local frame = self.frame or buildDialog()
  self.frame = frame
  self.current = options

  frame.text:SetText(options.text)
  frame.accept:SetText(options.accept)
  frame.cancel:SetText(options.cancel or CANCEL)
  frame.alert:SetShown(options.alert == true)
  frame.input:SetShown(options.editBox == true)
  frame.input:SetMaxLetters(options.maxLetters or 0)
  frame.input:SetText("")

  local textHeight = frame.text:GetStringHeight() or 14
  frame:SetHeight(42 + textHeight + (options.editBox and 38 or 0) + 58)

  local main = UI.MainFrame and UI.MainFrame.frame
  frame:ClearAllPoints()
  if main and main:IsShown() then
    frame:SetPoint("CENTER", main, "CENTER", 0, 60)
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
  end

  -- Holding Esc back needs keyboard input, which combat does not allow.
  local keys = not inCombat()
  frame:EnableKeyboard(keys)
  if keys then frame:SetPropagateKeyboardInput(true) end

  frame:Show()
  PlaySound(SOUNDKIT.IG_MAINMENU_OPEN)
  if options.editBox then frame.input:SetFocus() end
end

--- Runs the open question's onAccept and closes the dialog.
function Dialog:Accept()
  local current = self.current
  if not current then return end
  local text = current.editBox and self.frame.input:GetText() or nil
  self:Hide()
  if current.onAccept then current.onAccept(text) end
end

function Dialog:Cancel()
  if self.current then PlaySound(SOUNDKIT.IG_MAINMENU_CLOSE) end
  self:Hide()
end

function Dialog:Hide()
  self.current = false
  if self.frame then
    self.frame.input:ClearFocus()
    self.frame:Hide()
  end
end

--- The open question's key, or nil.
function Dialog:OpenKey()
  return self.current and self.current.key or nil
end
