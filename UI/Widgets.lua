--[[
  Mogtrail - shared widget factory and design tokens.

  Every pane builds its controls from here so spacing, colours, fonts and
  tooltip behaviour stay consistent across the window.

  The look is "Telar" (a dye loom): deep plum panels, saffron for what is
  selected or does something, teal for what is collected, rounded corners
  and pill-shaped controls. Fonts are Outfit (headings) and Nunito (text),
  shipped in Media/Fonts under the SIL Open Font License. Rounded shapes
  are drawn from one disc texture (Media/Textures/Circle.tga): four
  quarters for the corners and three flat bands between them.
]]
local addonName, ns = ...

local UI = ns.UI

local MEDIA = "Interface\\AddOns\\" .. addonName .. "\\Media\\"

-- Design tokens -------------------------------------------------------------
UI.SPACING = 8
UI.ROW_HEIGHT = 40
UI.BUTTON_HEIGHT = 24

UI.COLORS = {
  window = { 0.114, 0.078, 0.141, 1 },   -- #1D1424 plum: window, fields
  popover = { 0.114, 0.078, 0.141, 1 },  -- opaque: nothing reads through it
  panel = { 0.149, 0.106, 0.184, 1 },    -- #261B2F: panes, header
  raised = { 0.2, 0.145, 0.247, 1 },     -- #33253F: buttons, chips, tracks
  raisedHover = { 0.255, 0.188, 0.31, 1 }, -- #41304F
  border = { 0.29, 0.227, 0.341, 1 },    -- #4A3A57: edges, dividers
  hover = { 1, 1, 1, 0.05 },
  selected = { 0.227, 0.165, 0.278, 1 }, -- #3A2A47: the chosen row
  chipOn = { 0.278, 0.204, 0.196, 1 },   -- saffron at 16% over the panel
  accent = { 0.961, 0.71, 0.247, 1 },    -- #F5B53F saffron: selection, actions
  accentHover = { 1, 0.78, 0.37, 1 },
  onAccent = { 0.114, 0.078, 0.141 },    -- text on saffron
  text = { 0.957, 0.918, 0.949 },        -- #F4EAF2
  textSoft = { 0.851, 0.792, 0.863 },    -- #D9CADC
  muted = { 0.718, 0.651, 0.737 },       -- #B7A6BC (7:1 on the window)
  success = { 0.298, 0.788, 0.69 },      -- #4CC9B0 teal: collected
  warning = { 0.941, 0.612, 0.765 },     -- #F09CC3 rose: in your bags
  brand = { 0.961, 0.71, 0.247 },
}
local C = UI.COLORS

UI.ICONS = {
  -- Status: shape and colour both differ, and a label always goes with them.
  collected = MEDIA .. "Textures\\StatusCollected", -- teal disc, tick
  owned = MEDIA .. "Textures\\StatusOwned",         -- rose ring, dot
  missing = MEDIA .. "Textures\\StatusMissing",     -- empty ring
  upcoming = MEDIA .. "Textures\\StatusUpcoming",   -- saffron clock
  unannounced = MEDIA .. "Textures\\StatusUnannounced", -- ring, dash
  rotate = MEDIA .. "Textures\\Rotate",             -- white, counter-clockwise
  back = MEDIA .. "Textures\\Back",                 -- saffron arrow on mauve
  favorite = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_1",
  white = "Interface\\Buttons\\WHITE8X8",
  logo = "Interface\\Icons\\INV_Chest_Cloth_17",
  circle = MEDIA .. "Textures\\Circle",
  weave = MEDIA .. "Textures\\Weave",
  check = "Interface\\Buttons\\UI-CheckBox-Check",
}

-- Fonts ---------------------------------------------------------------------

UI.FONTS = {
  heading = MEDIA .. "Fonts\\Outfit-Bold.ttf",
  headingSemi = MEDIA .. "Fonts\\Outfit-SemiBold.ttf",
  body = MEDIA .. "Fonts\\Nunito-Regular.ttf",
  bodySemi = MEDIA .. "Fonts\\Nunito-SemiBold.ttf",
  bodyBold = MEDIA .. "Fonts\\Nunito-Bold.ttf",
}

-- Outfit and Nunito have Latin letters only (Nunito adds Cyrillic, Outfit
-- does not): on these clients item and place names would come out blank, so
-- text keeps the game's fonts there.
local LATIN_ONLY = { koKR = true, zhCN = true, zhTW = true, ruRU = true }
UI.OWN_FONTS = not LATIN_ONLY[GetLocale()]

-- Text set once in one of our fonts can stay blank in game (seen
-- 2026-12-05 after /reload: Options, My class, Undress, Reset and the map
-- buttons were empty while labels set again later showed). So every font
-- is used once when the addon loads, and the window, the options and the
-- dialog set their text again when they show (UI.RepaintOnShow).
local fontStrings = setmetatable({}, { __mode = "k" })

--- Sets one of Mogtrail's fonts (`role` in UI.FONTS). Where the client has
--- no such letters, or cannot load the file, the font string keeps the
--- game font it was created with.
function UI.SetFont(fontString, role, size)
  if not UI.OWN_FONTS then
    if fontString.SetFontHeight then fontString:SetFontHeight(size) end
    return
  end
  local ok = fontString:SetFont(UI.FONTS[role] or UI.FONTS.body, size, "")
  if ok == false then
    fontString:SetFontObject("GameFontHighlight")
  else
    fontStrings[fontString] = true
  end
end

if UI.OWN_FONTS then
  local preload = CreateFrame("Frame", nil, UIParent)
  preload:SetSize(1, 1)
  preload:SetPoint("TOPLEFT")
  preload:SetAlpha(0)
  for _, path in pairs(UI.FONTS) do
    local text = preload:CreateFontString(nil, "BACKGROUND", "GameFontHighlight")
    text:SetFont(path, 12, "")
    text:SetText("Mogtrail")
  end
end

--- Sets the text of every font string in our fonts again, so none stays
--- blank. Returns how many it set.
function UI.RepaintText()
  local count = 0
  for fontString in pairs(fontStrings) do
    local text = fontString:GetText()
    if type(text) == "string" and text ~= "" then
      fontString:SetText("")
      fontString:SetText(text)
      count = count + 1
    end
  end
  return count
end

--- Repaints the text when `frame` shows, and once more on the next frame.
function UI.RepaintOnShow(frame)
  frame:HookScript("OnShow", function()
    UI.RepaintText()
    C_Timer.After(0, UI.RepaintText)
  end)
end

--- Heading text: Outfit, light, for titles and pane headings.
function UI.SetHeadingFont(fontString, size)
  UI.SetFont(fontString, "heading", size or 16)
  fontString:SetTextColor(unpack(C.text))
  fontString:SetShadowOffset(0, 0)
end

-- The game font objects callers name, read as Mogtrail's type scale:
-- role, size and colour.
local TEXT_STYLES = {
  GameFontHighlight = { "body", 13, "text" },
  GameFontHighlightSmall = { "body", 12, "textSoft" },
  GameFontNormal = { "bodyBold", 13, "text" },
  GameFontNormalSmall = { "bodySemi", 12, "muted" },
  GameFontNormalLarge = { "heading", 16, "text" },
  GameFontDisableSmall = { "body", 11, "muted" },
}

-- Shapes --------------------------------------------------------------------
-- A rounded rectangle as seven textures: four quarters of the disc for the
-- corners, then a top band, a bottom band and the middle between them. They
-- never overlap, so a translucent colour stays even.

local QUARTERS = {
  { "TOPLEFT", 0, 0.5, 0, 0.5 },
  { "TOPRIGHT", 0.5, 1, 0, 0.5 },
  { "BOTTOMLEFT", 0, 0.5, 0.5, 1 },
  { "BOTTOMRIGHT", 0.5, 1, 0.5, 1 },
}

local function buildLayer(frame, layer, sublevel, radius, inset)
  local parts, corner = {}, {}
  for _, quarter in ipairs(QUARTERS) do
    local point = quarter[1]
    local texture = frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetTexture(UI.ICONS.circle)
    texture:SetTexCoord(quarter[2], quarter[3], quarter[4], quarter[5])
    texture:SetSize(radius, radius)
    local x = point:find("LEFT") and inset or -inset
    local y = point:find("TOP") and -inset or inset
    texture:SetPoint(point, x, y)
    corner[point] = texture
    parts[#parts + 1] = texture
  end
  local function band(fromCorner, fromPoint, toCorner, toPoint)
    local texture = frame:CreateTexture(nil, layer, nil, sublevel)
    texture:SetTexture(UI.ICONS.white)
    texture:SetPoint("TOPLEFT", corner[fromCorner], fromPoint)
    texture:SetPoint("BOTTOMRIGHT", corner[toCorner], toPoint)
    parts[#parts + 1] = texture
  end
  band("TOPLEFT", "TOPRIGHT", "TOPRIGHT", "BOTTOMLEFT")
  band("BOTTOMLEFT", "TOPRIGHT", "BOTTOMRIGHT", "BOTTOMLEFT")
  band("TOPLEFT", "BOTTOMLEFT", "BOTTOMRIGHT", "TOPRIGHT")
  return parts
end

local Shape = {}
Shape.__index = Shape

local function paintParts(parts, color)
  if not color then return end
  for _, texture in ipairs(parts) do
    texture:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
  end
end

function Shape:SetColor(color) paintParts(self.fill, color) end
function Shape:SetEdgeColor(color) paintParts(self.edge, color) end

function Shape:SetShown(shown)
  self.shown = shown and true or false
  for _, texture in ipairs(self.fill) do texture:SetShown(self.shown) end
  for _, texture in ipairs(self.edge) do texture:SetShown(self.shown) end
end
function Shape:Show() self:SetShown(true) end
function Shape:Hide() self:SetShown(false) end
function Shape:IsShown() return self.shown end

--- Draws a rounded rectangle filling `frame`. Options:
---   radius     corner radius (default 10); a pill is half the height
---   color      fill colour
---   edge       edge colour, drawn edgeWidth (1) wide under an opaque fill
---   layer, sublevel   draw layer (BACKGROUND, 0)
---   inset      distance from the frame's edges (0)
function UI.CreateShape(frame, options)
  options = options or {}
  local radius, inset = options.radius or 10, options.inset or 0
  local layer, sublevel = options.layer or "BACKGROUND", options.sublevel or 0
  local shape = setmetatable({ fill = {}, edge = {}, shown = true }, Shape)
  if options.edge then
    local width = options.edgeWidth or 1
    shape.edge = buildLayer(frame, layer, sublevel, radius, inset)
    shape.fill = buildLayer(frame, layer, sublevel + 1, math.max(radius - width, 0), inset + width)
    shape:SetEdgeColor(options.edge)
  else
    shape.fill = buildLayer(frame, layer, sublevel, radius, inset)
  end
  shape:SetColor(options.color or C.panel)
  return shape
end

--- A ring of dots that fills clockwise from the top, for a share 0..1.
--- The frame answers SetValue / GetValue like a status bar.
function UI.CreateRing(parent, size, count)
  local ring = CreateFrame("Frame", nil, parent)
  ring:SetSize(size, size)
  ring.value = 0
  ring.dots = {}
  count = count or 32
  local radius = size / 2 - 3
  for index = 1, count do
    local angle = math.pi / 2 - (index - 1) / count * 2 * math.pi
    local dot = ring:CreateTexture(nil, "ARTWORK")
    dot:SetTexture(UI.ICONS.circle)
    dot:SetSize(4, 4)
    dot:SetPoint("CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
    ring.dots[index] = dot
  end
  function ring.SetValue(self, value)
    self.value = math.max(0, math.min(1, value or 0))
    local lit = math.floor(self.value * count + 0.5)
    if lit == 0 and self.value > 0 then lit = 1 end
    for index, dot in ipairs(self.dots) do
      local color = index <= lit and C.accent or C.border
      dot:SetVertexColor(color[1], color[2], color[3], 1)
    end
  end
  function ring.GetValue(self) return self.value end
  ring:SetValue(0)
  return ring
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

--- A rounded pane. `color` and `edge` default to the pane colour, no edge.
function UI.CreatePanel(parent, color, edge)
  local panel = CreateFrame("Frame", nil, parent)
  panel.shape = UI.CreateShape(panel, { radius = 12, color = color or C.panel, edge = edge })
  return panel
end

--- Text in Mogtrail's type scale. `fontObject` names the game font it reads
--- as (GameFontHighlight body, GameFontNormalLarge heading...), which also
--- stays as the fallback.
function UI.CreateText(parent, fontObject, justify)
  fontObject = fontObject or "GameFontHighlight"
  local text = parent:CreateFontString(nil, "OVERLAY", fontObject)
  local style = TEXT_STYLES[fontObject]
  if style then
    UI.SetFont(text, style[1], style[2])
    text:SetTextColor(unpack(C[style[3]]))
    text:SetShadowOffset(0, 0)
  end
  text:SetJustifyH(justify or "LEFT")
  text:SetWordWrap(false)
  return text
end

--- Section heading used at the top of each pane.
function UI.CreateHeading(parent, label)
  local heading = UI.CreateText(parent, "GameFontNormalLarge")
  UI.SetHeadingFont(heading, 16)
  heading:SetText(label)
  return heading
end

-- Controls ------------------------------------------------------------------

local BUTTON_STYLES = {
  default = { fill = C.raised, hover = C.raisedHover, text = C.text },
  primary = { fill = C.accent, hover = C.accentHover, text = C.onAccent },
}

local function paintButton(button)
  local style = button.style
  local enabled = button:IsEnabled()
  button.shape:SetColor((enabled and button.hovered) and style.hover or style.fill)
  button.shape:SetShown(true)
  local label = button.label
  if enabled then
    label:SetTextColor(unpack(style.text))
    label:SetAlpha(1)
  else
    label:SetTextColor(unpack(C.muted))
    label:SetAlpha(0.7)
  end
end

--- Pill button. `style` is "primary" (saffron, the main action) or nil.
--- A width of "auto" follows the label.
function UI.CreateButton(parent, label, width, onClick, style)
  local button = CreateFrame("Button", nil, parent)
  local auto = width == "auto"
  button:SetSize(auto and 80 or (width or 100), UI.BUTTON_HEIGHT)
  button.style = BUTTON_STYLES[style or "default"]
  button.hovered = false
  -- 9 suits every height in use (18 to 32): a pill at 18, soft above.
  button.shape = UI.CreateShape(button, { radius = 9 })

  -- The label is a font string of our own, not the button's text: a
  -- Button given one with SetFontString drew nothing in game (seen
  -- 2026-12-05) until its text was set again after the window showed.
  -- SetText and GetText on the button go to it.
  local text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  text:SetPoint("LEFT", 8, 0)
  text:SetPoint("RIGHT", -8, 0)
  text:SetJustifyH("CENTER")
  text:SetWordWrap(false)
  UI.SetFont(text, "bodyBold", 12)
  text:SetShadowOffset(0, 0)
  button.label = text

  button.SetText = function(self, value)
    self.label:SetText(value or "")
    if auto then
      self:SetWidth(math.ceil(self.label:GetStringWidth() or 56) + 24)
    end
  end
  button.GetText = function(self) return self.label:GetText() end

  button:SetText(label)
  button:SetScript("OnClick", onClick)
  button:HookScript("OnEnter", function(self) self.hovered = true paintButton(self) end)
  button:HookScript("OnLeave", function(self) self.hovered = false paintButton(self) end)
  button:SetScript("OnEnable", paintButton)
  button:SetScript("OnDisable", paintButton)
  paintButton(button)
  return button
end

--- Header tab for a browse mode: a pill that turns saffron when open.
function UI.CreateTab(parent, label, onClick)
  local button = CreateFrame("Button", nil, parent)
  button:SetHeight(28)
  button.hover = UI.CreateShape(button, { radius = 14, color = C.hover })
  button.hover:Hide()
  button.selected = UI.CreateShape(button, { radius = 14, color = C.accent, sublevel = 1 })
  button.selected:Hide()

  local text = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  text:SetPoint("CENTER")
  text:SetShadowOffset(0, 0)
  text:SetText(label)
  text:SetTextColor(unpack(C.textSoft))
  button.label = text
  -- Sized for the bold label it gets when open.
  UI.SetFont(text, "bodyBold", 13)
  button:SetWidth(math.ceil(text:GetStringWidth() or 40) + 26)
  UI.SetFont(text, "bodySemi", 13)

  button:SetScript("OnEnter", function(self)
    if not self.selected:IsShown() then self.hover:Show() end
  end)
  button:SetScript("OnLeave", function(self) self.hover:Hide() end)
  button:SetScript("OnClick", function(self, mouseButton)
    PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    self.hover:Hide()
    onClick(self, mouseButton)
  end)
  return button
end

--- Marks a tab as the open one (saffron pill, dark label).
function UI.SetTabSelected(button, isSelected)
  button.selected:SetShown(isSelected)
  if isSelected then
    button:LockHighlight()
    button.label:SetTextColor(unpack(C.onAccent))
    UI.SetFont(button.label, "bodyBold", 13)
  else
    button:UnlockHighlight()
    button.label:SetTextColor(unpack(C.textSoft))
    UI.SetFont(button.label, "bodySemi", 13)
  end
end

--- An X drawn with two crossed lines (no texture file to go missing).
function UI.DrawCross(frame, size, thickness)
  local lines = {}
  for index, angle in ipairs({ math.pi / 4, -math.pi / 4 }) do
    local line = frame:CreateTexture(nil, "ARTWORK")
    line:SetSize(size, thickness or 2)
    line:SetPoint("CENTER")
    line:SetColorTexture(unpack(C.textSoft))
    line:SetRotation(angle)
    lines[index] = line
  end
  frame.crossLines = lines
  return lines
end

--- Round button with an X: closes windows, clears fields.
function UI.CreateCloseButton(parent, size, onClick)
  local button = CreateFrame("Button", nil, parent)
  size = size or 22
  button:SetSize(size, size)
  button.shape = UI.CreateShape(button, { radius = size / 2, color = C.raised })
  UI.DrawCross(button, math.floor(size * 0.45), 2)
  button:SetScript("OnEnter", function(self) self.shape:SetColor(C.raisedHover) end)
  button:SetScript("OnLeave", function(self) self.shape:SetColor(C.raised) end)
  button:SetScript("OnClick", onClick)
  return button
end

--- Small rounded check box without a label.
function UI.CreateCheckButton(parent, size)
  local check = CreateFrame("CheckButton", nil, parent)
  size = size or 18
  check:SetSize(size, size)
  check.shape = UI.CreateShape(check, { radius = 5, color = C.window, edge = C.border })
  check:SetCheckedTexture(UI.ICONS.check)
  check:SetDisabledCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check-Disabled")
  check:HookScript("OnEnter", function(self) self.shape:SetEdgeColor(C.accent) end)
  check:HookScript("OnLeave", function(self) self.shape:SetEdgeColor(C.border) end)
  return check
end

--- Checkbox with a clickable label (bigger hit area than the box alone).
function UI.CreateCheckbox(parent, label, onToggle)
  local check = UI.CreateCheckButton(parent, 18)
  local text = UI.CreateText(check, "GameFontHighlightSmall")
  text:SetPoint("LEFT", check, "RIGHT", 7, 0)
  text:SetText(label)
  text:SetTextColor(unpack(C.text))
  check.label = text
  check:SetHitRectInsets(0, -(text:GetStringWidth() + 8), -3, -3)

  check:SetScript("OnClick", function(self)
    local checked = self:GetChecked() and true or false
    PlaySound(checked and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    onToggle(checked)
  end)
  return check
end

local CHIP_HEIGHT = 22

--- Chip state: on is a saffron edge, a tint, a tick and a bold label.
local function paintChip(chip)
  local on = chip:GetChecked() and true or false
  chip.shape:SetEdgeColor(on and C.accent or C.raised)
  chip.shape:SetColor(on and C.chipOn or C.raised)
  chip.tick:SetShown(on)
  chip.label:ClearAllPoints()
  chip.label:SetPoint("LEFT", on and 22 or 11, 0)
  if chip:IsEnabled() then
    chip.label:SetTextColor(unpack(on and C.accent or C.textSoft))
  else
    chip.label:SetTextColor(unpack(C.muted))
  end
  UI.SetFont(chip.label, on and "bodyBold" or "bodySemi", 12)
  local width = chip.label:GetStringWidth() or 40
  chip:SetWidth(math.ceil(width) + (on and 33 or 22))
end

--- Filter toggle as a pill. Answers like a checkbox: SetChecked, GetChecked,
--- `label`, and onToggle(checked) on click.
function UI.CreateChip(parent, label, onToggle)
  local chip = CreateFrame("CheckButton", nil, parent)
  chip:SetHeight(CHIP_HEIGHT)
  chip.shape = UI.CreateShape(chip, { radius = CHIP_HEIGHT / 2, edge = C.raised, edgeWidth = 1 })

  local tick = chip:CreateTexture(nil, "ARTWORK")
  tick:SetTexture(UI.ICONS.check)
  tick:SetSize(14, 14)
  tick:SetPoint("LEFT", 6, 0)
  tick:SetVertexColor(unpack(C.accent))
  chip.tick = tick

  local text = UI.CreateText(chip, "GameFontHighlightSmall")
  text:SetText(label)
  chip.label = text

  local setChecked = chip.SetChecked
  chip.SetChecked = function(self, checked)
    setChecked(self, checked)
    paintChip(self)
  end
  local disable = chip.Disable
  chip.Disable = function(self)
    disable(self)
    paintChip(self)
  end

  chip:SetScript("OnClick", function(self)
    local checked = self:GetChecked() and true or false
    PlaySound(checked and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON or SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
    paintChip(self)
    onToggle(checked)
  end)
  paintChip(chip)
  return chip
end

--- A chip that is a button (the armor cycle, the weapon type): the label
--- sets its width.
function UI.CreateChipButton(parent, label, onClick)
  local button = UI.CreateButton(parent, label, "auto", onClick)
  button:SetHeight(CHIP_HEIGHT)
  return button
end

--- Pill text field on the window colour; the edge turns saffron on focus.
function UI.CreateInput(parent, height)
  height = height or UI.BUTTON_HEIGHT
  local box = CreateFrame("EditBox", nil, parent)
  box:SetAutoFocus(false)
  box:SetHeight(height)
  box:SetFontObject("GameFontHighlight")
  UI.SetFont(box, "body", 13)
  box:SetTextColor(unpack(C.text))
  box:SetTextInsets(12, 12, 0, 0)
  box.shape = UI.CreateShape(box, { radius = height / 2, color = C.window, edge = C.border })
  box:SetScript("OnEditFocusGained", function(self)
    self.shape:SetEdgeColor(C.accent)
  end)
  box:SetScript("OnEditFocusLost", function(self)
    self.shape:SetEdgeColor(C.border)
    self:HighlightText(0, 0)
  end)
  return box
end

--- Search field with placeholder, clear button and Esc-to-clear.
function UI.CreateSearchBox(parent, placeholder, onChange)
  local box = UI.CreateInput(parent, 28)
  box:SetTextInsets(14, 28, 0, 0)

  local hint = UI.CreateText(box, "GameFontDisableSmall")
  UI.SetFont(hint, "body", 12)
  hint:SetPoint("LEFT", 14, 0)
  hint:SetText(placeholder)
  box.hint = hint -- placeholder text, may change with context

  local clear = UI.CreateCloseButton(box, 18, function()
    box:SetText("")
    box:ClearFocus()
  end)
  clear:SetPoint("RIGHT", -5, 0)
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

--- Adds hover and selected backgrounds to a list row button: a soft rounded
--- light on hover, and a saffron-edged card when chosen.
function UI.DecorateRow(row)
  row.hover = UI.CreateShape(row, { radius = 10, color = C.hover, inset = 1 })
  row.hover:Hide()
  row.selected = UI.CreateShape(row, {
    radius = 10, color = C.selected, edge = C.accent, edgeWidth = 1, inset = 1, sublevel = 2,
  })
  row.selected:Hide()

  row:HookScript("OnEnter", function(self) self.hover:Show() end)
  row:HookScript("OnLeave", function(self) self.hover:Hide() end)
end

function UI.SetRowSelected(row, isSelected)
  row.selected:SetShown(isSelected)
end

--- An item icon; `round` cuts it to a disc, like a spool of thread.
function UI.CreateIcon(parent, size, round)
  local icon = parent:CreateTexture(nil, "ARTWORK")
  icon:SetSize(size, size)
  icon:SetTexCoord(0.07, 0.93, 0.07, 0.93) -- trim the default icon border
  if round then
    local mask = parent:CreateMaskTexture()
    mask:SetTexture(UI.ICONS.circle, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    mask:SetAllPoints(icon)
    icon:AddMaskTexture(mask)
    icon.mask = mask
  end
  return icon
end

--- Centered message + optional action, for "nothing here" states.
function UI.CreateEmptyState(parent, message, actionLabel, onAction)
  local frame = CreateFrame("Frame", nil, parent)
  frame:SetAllPoints()
  frame:Hide()

  local text = UI.CreateText(frame, "GameFontHighlight", "CENTER")
  text:SetWordWrap(true)
  text:SetPoint("LEFT", 16, 10)
  text:SetPoint("RIGHT", -16, 10)
  text:SetText(message)
  text:SetTextColor(unpack(C.muted))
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
-- a title, a message, an optional text field and two buttons, centred
-- over the window. Esc cancels (out of combat, where the client lets an
-- addon hold a key back); Enter in the field accepts.

local Dialog = { frame = false, current = false }
UI.Dialog = Dialog

local DIALOG_WIDTH = 360
local ALERT_ICON = "Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew"

local function buildDialog()
  local frame = CreateFrame("Frame", nil, UIParent)
  frame:SetFrameStrata("FULLSCREEN_DIALOG")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:EnableMouse(true)
  frame:SetWidth(DIALOG_WIDTH)
  frame.shape = UI.CreateShape(frame, { radius = 14, color = C.popover, edge = C.border })
  frame:Hide()
  UI.RepaintOnShow(frame)

  local title = UI.CreateText(frame, "GameFontNormalLarge", "CENTER")
  UI.SetHeadingFont(title, 18)
  title:SetPoint("TOP", 0, -16)
  title:SetText(ns.L.TITLE)

  local alert = frame:CreateTexture(nil, "ARTWORK")
  alert:SetSize(26, 26)
  alert:SetPoint("TOPLEFT", 14, -10)
  alert:SetTexture(ALERT_ICON)
  frame.alert = alert

  local text = UI.CreateText(frame, "GameFontHighlight", "CENTER")
  text:SetWordWrap(true)
  text:SetPoint("TOPLEFT", 22, -44)
  text:SetPoint("TOPRIGHT", -22, -44)
  text:SetTextColor(unpack(C.text))
  frame.text = text

  local input = UI.CreateInput(frame, 28)
  input:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 6, -12)
  input:SetPoint("TOPRIGHT", text, "BOTTOMRIGHT", -6, -12)
  input:SetScript("OnEnterPressed", function() Dialog:Accept() end)
  input:SetScript("OnEscapePressed", function() Dialog:Cancel() end)
  frame.input = input

  local accept = UI.CreateButton(frame, "", 130, function() Dialog:Accept() end, "primary")
  accept:SetHeight(28)
  accept:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 16)
  local cancel = UI.CreateButton(frame, "", 130, function() Dialog:Cancel() end)
  cancel:SetHeight(28)
  cancel:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 16)
  frame.accept, frame.cancel = accept, cancel

  -- Esc cancels; every other key goes on to the game.
  frame:SetScript("OnKeyDown", function(self, key)
    local escape = key == "ESCAPE"
    if not ns.Compat.InCombat() then self:SetPropagateKeyboardInput(not escape) end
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
  frame:SetHeight(44 + textHeight + (options.editBox and 40 or 0) + 62)

  local main = UI.MainFrame and UI.MainFrame.frame
  frame:ClearAllPoints()
  if main and main:IsShown() then
    frame:SetPoint("CENTER", main, "CENTER", 0, 60)
  else
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
  end

  -- Holding Esc back needs keyboard input, which combat does not allow.
  local keys = not ns.Compat.InCombat()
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
