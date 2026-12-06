--[[
  Mogtrail - left pane: search, filters and the list.

  What is listed depends on the browse mode (db.ui.browse.mode): see
  UI/BrowseModes.lua. How rows look is in UI/OutfitRows.lua.

  `self.entries` holds the rows, `self.results` only the outfits shown, for
  selection, and `self.pieces` the pieces shown.
]]
local _, ns = ...

local L, UI, Util = ns.L, ns.UI, ns.Util
local Catalogue, Modes, Rows = ns.Data.Catalogue, UI.BrowseModes, UI.OutfitRows

local OutfitList = { choosing = false } -- choosing: the player's weapons are open in Enchants
UI.OutfitList = OutfitList

local SEARCH_DELAY = 0.2 -- seconds without typing before a search runs

local MODE_BY_KEY = {}
for _, mode in ipairs(Modes) do MODE_BY_KEY[mode.key] = mode end

-- Filter checkboxes: key in db.ui.filters, label. Armor is a cycle button.
local FILTERS = {
  { key = "myClass", label = L.FILTER_MY_CLASS, hint = L.FILTER_MY_CLASS_HINT },
  { key = "missing", label = L.FILTER_MISSING },
  { key = "hideUnavailable", label = L.FILTER_HIDE_UNAVAILABLE, hint = L.FILTER_HIDE_UNAVAILABLE_HINT },
}

-- List top: below two lines of filter chips, or below the weapon type chip.
local LIST_TOP, LIST_TOP_ENCHANTS = -128, -102
local CHIP_TOP, CHIP_LINE, CHIP_GAP = -74, 26, 6

---------------------------------------------------------------------------
-- Pane
---------------------------------------------------------------------------

function OutfitList:Create(parent)
  local db = ns.db
  local panel = UI.CreatePanel(parent)
  self.frame = panel
  self.query = ""

  local heading = UI.CreateHeading(panel, L.OUTFITS) -- then the mode's name
  heading:SetPoint("TOPLEFT", 14, -12)
  self.heading = heading

  -- "24 outfits · 12 hidden": the hidden part says the filters are at
  -- work, and a click on it clears them (the search stays).
  local countButton = CreateFrame("Button", nil, panel)
  countButton:SetSize(190, 18)
  countButton:SetPoint("TOPRIGHT", -12, -13)
  countButton.hidden = 0
  local count = UI.CreateText(countButton, "GameFontDisableSmall", "RIGHT")
  count:SetPoint("RIGHT", -2, 0)
  self.count, self.countButton = count, countButton
  countButton:SetScript("OnClick", function(button)
    if button.hidden > 0 then
      PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_OFF)
      self:ClearFilters(true)
    end
  end)
  -- Hover lights the count up when a click would do something.
  countButton:SetScript("OnEnter", function(button)
    if button.hidden > 0 then count:SetTextColor(unpack(UI.COLORS.accent)) end
  end)
  countButton:SetScript("OnLeave", function() count:SetTextColor(unpack(UI.COLORS.muted)) end)
  UI.SetTooltip(countButton, function(button)
    return button.hidden > 0 and L.HIDDEN_TITLE:format(button.hidden) or nil
  end, function() return self:ActiveFiltersText() end)

  -- A search looks through every outfit, so it waits for a pause in typing.
  -- (The field also reports text set by code, which has refreshed already.)
  local search = UI.CreateSearchBox(panel, L.SEARCH_PLACEHOLDER, function(text)
    if text == self.query then return end
    self.query = text
    C_Timer.After(SEARCH_DELAY, function()
      if self.query == text then self:Refresh() end
    end)
  end)
  search:SetPoint("TOPLEFT", 12, -38)
  search:SetPoint("TOPRIGHT", -12, -38)
  self.search = search

  -- Chips on two lines: my class, missing / available now, armor. Each
  -- follows the one before it, so a chip that grows when on pushes the next.
  self.filterChecks = {}
  local previous
  for index, filter in ipairs(FILTERS) do
    local chip = UI.CreateChip(panel, filter.label, function(checked)
      db.ui.filters[filter.key] = checked
      self:Refresh()
    end)
    if index % 2 == 1 then
      chip:SetPoint("TOPLEFT", 12, CHIP_TOP - math.floor(index / 2) * CHIP_LINE)
    else
      chip:SetPoint("LEFT", previous, "RIGHT", CHIP_GAP, 0)
    end
    chip:SetChecked(db.ui.filters[filter.key])
    if filter.hint then UI.SetTooltip(chip, filter.label, filter.hint) end
    self.filterChecks[filter.key] = chip
    previous = chip
  end

  local missing = self.filterChecks.missing
  if not ns.Collection:IsTrackingSupported() then
    missing:Disable()
    UI.SetTooltip(missing, L.FILTER_MISSING, L.FILTER_MISSING_UNAVAILABLE)
  end

  local armor = UI.CreateChipButton(panel, "", function(_, button)
    self:CycleArmor(button == "RightButton")
  end)
  armor:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  armor:SetPoint("LEFT", previous, "RIGHT", CHIP_GAP, 0)
  UI.SetTooltip(armor, L.FILTER_ARMOR_TITLE, L.FILTER_ARMOR_HINT)
  self.armorButton = armor

  -- Enchants has no outfits to filter: one chip for the weapon type.
  local weapon = UI.CreateChipButton(panel, "", function() self:ToggleWeaponKind() end)
  weapon:SetPoint("TOPLEFT", 12, CHIP_TOP)
  UI.SetTooltip(weapon, L.WEAPON_KIND_TITLE, L.WEAPON_KIND_HINT)
  self.weaponButton = weapon

  local list = UI.CreateScrollList(panel, {
    rowHeight = Rows.HEIGHT,
    createRow = Rows.Create,
    updateRow = Rows.Update,
  })
  list:SetPoint("TOPLEFT", 8, LIST_TOP)
  list:SetPoint("BOTTOMRIGHT", -6, 8)
  self.list = list

  self.empty = UI.CreateEmptyState(list, "", L.EMPTY_RESULTS_ACTION, function()
    if self.emptyAction then self.emptyAction() end
  end)

  self:SyncControls()
  return panel
end

--- One header tab per browse mode, in order. MainFrame places them;
--- call before Create so the open mode is marked from the start.
function OutfitList:CreateNav(parent)
  self.tabs = {}
  local buttons = {}
  for _, mode in ipairs(Modes) do
    local button = UI.CreateTab(parent, mode.label, function()
      self:SetMode(mode.key)
    end)
    UI.SetTooltip(button, mode.label, mode.hint)
    self.tabs[mode.key] = button
    buttons[#buttons + 1] = button
  end
  return buttons
end

--- Tabs, heading, placeholder and armor label follow the saved state.
function OutfitList:SyncControls()
  local browse = ns.db.ui.browse
  if not MODE_BY_KEY[browse.mode] then browse.mode = "sets" end
  for key, tab in pairs(self.tabs or {}) do
    UI.SetTabSelected(tab, key == browse.mode)
  end
  local mode = MODE_BY_KEY[browse.mode]
  self.heading:SetText(mode.label)
  local enchants = browse.mode == "enchants"
  local showsTiles = enchants or (mode.opened and not browse[mode.opened])
  local hint = showsTiles and mode.search or mode.searchInside or L.SEARCH_PLACEHOLDER
  self.search.hint:SetText(self.choosing and L.SEARCH_WEAPONS or hint)

  local armor = ns.db.ui.filters.armor
  self.armorButton:SetText(L.FILTER_ARMOR:format(armor and L["ARMOR_" .. armor] or L.ARMOR_ANY))

  for _, check in pairs(self.filterChecks) do check:SetShown(not enchants) end
  self.armorButton:SetShown(not enchants)
  self.weaponButton:SetShown(enchants)
  self.weaponButton:SetText(L.WEAPON_KIND:format(browse.twoHanded and L.WEAPON_TWO_HANDED or L.WEAPON_ONE_HANDED))
  self.list:SetPoint("TOPLEFT", 8, enchants and LIST_TOP_ENCHANTS or LIST_TOP)
end

--- Empties the search; the caller refreshes.
function OutfitList:ClearSearch()
  self.query = ""
  self.search:SetText("")
end

function OutfitList:SetMode(modeKey)
  if not MODE_BY_KEY[modeKey] then return end
  local from = ns.db.ui.browse.mode
  ns.db.ui.browse.mode = modeKey
  self.choosing = false
  -- Pieces starts from a bare character and leaves none of its pieces on
  -- (Mix & match keeps what is on).
  if (modeKey == "pieces") ~= (from == "pieces") and not ns.db.ui.mixMode and UI.Preview.model then
    UI.Preview:SetOutfit({})
  end
  self:ClearSearch()
  self:SyncControls()
  self:Refresh()
end

--- Opens a theme, event, place, slot or the weapons, as the mode has it;
--- nil goes back.
function OutfitList:Open(key)
  local browse = ns.db.ui.browse
  local opened = MODE_BY_KEY[browse.mode].opened
  if opened then
    browse[opened] = key
  elseif browse.mode == "enchants" then
    self.choosing = key ~= nil -- the player's weapons
  end
  self:ClearSearch()
  self:SyncControls()
  self:Refresh()
end

function OutfitList:ToggleGroup(key)
  ns.db.ui.collapsed[key] = (not ns.db.ui.collapsed[key]) or nil
  self:Refresh(true)
end

function OutfitList:CycleArmor(reset)
  local filters = ns.db.ui.filters
  local nextArmor
  if not reset then
    if not filters.armor then
      nextArmor = Catalogue.ARMOR[1]
    else
      for index, armor in ipairs(Catalogue.ARMOR) do
        if armor == filters.armor then nextArmor = Catalogue.ARMOR[index + 1] end
      end
    end
  end
  filters.armor = nextArmor
  self:SyncControls()
  self:Refresh()
end

--- Pieces view click: Shift links the piece, Ctrl opens the dressing room.
--- Otherwise the undressed preview shows just this piece, or adds it to
--- the others with Mix & match; clicking a piece that is on takes it off.
function OutfitList:TogglePiece(piece)
  local link = ns.Items:GetLink(piece.id)
  if (IsShiftKeyDown() or IsControlKeyDown()) and HandleModifiedItemClick(link) then return end
  local preview = UI.Preview
  if preview:Has(piece.slot, piece.id) then
    preview:RemoveItem(piece.slot)
  elseif ns.db.ui.mixMode then
    preview:SetItem(piece.slot, piece.id)
  else
    preview:SetOutfit({ piece })
  end
end

--- Enchants view click: shows the glow, or takes it off when it is on.
function OutfitList:ToggleGlow(glow)
  local isOn = UI.Preview.glow == glow.id
  UI.Preview:SetWeapon(Modes.WeaponKind(), not isOn and glow.id)
end

--- Own weapons click: Shift links it, Ctrl opens the dressing room. Else
--- the glow goes on it, or back to the worn weapon when it was chosen.
function OutfitList:ChooseWeapon(weapon)
  local link = ns.Items:GetLink(weapon.id)
  if (IsShiftKeyDown() or IsControlKeyDown()) and HandleModifiedItemClick(link) then return end
  local isChosen = ns.db.ui.glowWeapon[weapon.kind] == weapon.id
  UI.Preview:ChooseWeapon(not isChosen and weapon.id or nil)
end

--- More of the game's weapons are known: list the player's.
function OutfitList:OnWeaponsChanged()
  if self.choosing then self:Refresh(true) end
end

--- One-handed or two-handed: the enchants listed and the weapon shown. A
--- glow the new type cannot have goes off.
function OutfitList:ToggleWeaponKind()
  local browse = ns.db.ui.browse
  browse.twoHanded = not browse.twoHanded
  local keep = false
  for _, glow in ipairs(ns.Data.Enchants) do
    if glow.id == UI.Preview.glow and #Modes.GlowNames(glow, browse.twoHanded) > 0 then keep = glow.id end
  end
  UI.Preview:SetWeapon(Modes.WeaponKind(), keep)
  self:SyncControls()
  self:Refresh()
end

--- The preview changed: repaint which pieces or glow are on.
function OutfitList:OnPreviewChanged()
  local mode = ns.db.ui.browse.mode
  if (mode == "pieces" or mode == "enchants") and self.list then self.list:Render() end
end

-- [entry kind] = function(list, entry): what a click does.
local ACTIVATE = {
  header = function(list, entry) list:ToggleGroup(entry.key) end,
  outfit = function(list, entry) list:Select(entry.outfit.id) end,
  theme = function(list, entry) list:Open(entry.theme.key) end,
  event = function(list, entry) list:Open(entry.event.key) end,
  place = function(list, entry) list:Open(entry.key) end,
  slot = function(list, entry) list:Open(entry.slot) end,
  piece = function(list, entry) list:TogglePiece(entry.piece) end,
  enchant = function(list, entry) list:ToggleGlow(entry.glow) end,
  weapon = function(list) list:Open("weapons") end,
  choice = function(list, entry) list:ChooseWeapon(entry.piece) end,
  back = function(list) list:Open(nil) end,
}

--- Handles a click on any list entry.
function OutfitList:Activate(entry)
  if entry then ACTIVATE[entry.kind](self, entry) end
end

--- Turns every filter off and unticks the chips; the caller refreshes.
function OutfitList:ResetFilters()
  local filters = ns.db.ui.filters
  for key, check in pairs(self.filterChecks) do
    filters[key] = false
    check:SetChecked(false)
  end
  filters.armor = nil
end

--- Turns every filter off; also clears the search unless `keepSearch`.
function OutfitList:ClearFilters(keepSearch)
  self:ResetFilters()
  if not keepSearch then
    self:ClearSearch()
  end
  self:SyncControls()
  self:Refresh()
end

--- "My class, Armor: Plate", then what a click does: the count's tooltip.
function OutfitList:ActiveFiltersText()
  local saved, active = ns.db.ui.filters, {}
  for _, filter in ipairs(FILTERS) do
    if saved[filter.key] then active[#active + 1] = filter.label end
  end
  if saved.armor then active[#active + 1] = L.FILTER_ARMOR:format(L["ARMOR_" .. saved.armor]) end
  return L.HIDDEN_BY:format(table.concat(active, ", ")) .. "\n" .. L.HIDDEN_CLICK
end

--- The same filters with only the mode's own left on (no class, missing,
--- availability or armor), to count what the filters hide.
local function withoutFilters(filters)
  local open = {}
  for key, value in pairs(filters) do open[key] = value end
  open.myClass, open.missing, open.hideUnavailable, open.armor = false, false, false, nil
  return open
end

--- Query filters for the current mode and saved filter settings.
function OutfitList:QueryFilters()
  local saved, browse = ns.db.ui.filters, ns.db.ui.browse
  local filters = {
    myClass = saved.myClass, missing = saved.missing,
    hideUnavailable = saved.hideUnavailable, armor = saved.armor,
  }
  MODE_BY_KEY[browse.mode].scope(filters, browse, Util.Normalize(self.query) ~= "")
  return filters
end

--- Shows an empty state ({ text, button label, button action }; no label
--- hides the button), or hides it.
function OutfitList:SetEmpty(empty)
  self.empty:SetShown(empty ~= false)
  if not empty then return end
  local text, actionLabel, action = unpack(empty)
  self.empty.text:SetText(text)
  self.empty.button:SetShown(actionLabel ~= nil)
  self.empty.button:SetText(actionLabel or "")
  self.emptyAction = action
end

--- Lists what the mode builds (UI/BrowseModes.lua).
function OutfitList:Refresh(keepScroll)
  local browse = ns.db.ui.browse
  local filters = self:QueryFilters()
  local view = {
    query = self.query, needle = Util.Normalize(self.query),
    filters = filters, openFilters = withoutFilters(filters),
    entries = {}, results = {}, pieces = {}, naming = {}, hidden = 0, label = "", empty = false,
  }
  MODE_BY_KEY[browse.mode].build(view, browse, self)

  self.entries, self.results, self.pieces = view.entries, view.results, view.pieces
  self:DropUnlistedSelection()
  self:SetEmpty(view.empty)
  self.list:SetData(view.entries, keepScroll)
  local hidden = math.max(0, view.hidden)
  self.countButton.hidden = hidden
  self.count:SetText(hidden > 0 and L.COUNT_HIDDEN:format(view.label, hidden) or view.label)

  -- The pieces pane dims pieces that do not come from the opened place.
  if UI.ItemList.frame then
    UI.ItemList:SetPlaceFocus(browse.mode == "places" and browse.place or nil)
  end
  -- In Pieces the character shows only the previewed pieces, no own gear.
  if UI.Preview.model then
    UI.Preview:SetSolo(browse.mode == "pieces")
    local enchants = browse.mode == "enchants"
    UI.Preview:SetWeapon(enchants and Modes.WeaponKind(), enchants and UI.Preview.glow)
  end
  self:LoadPieceNames(view.naming)
end

--- Piece names arrive asynchronously; once they do, list (and sort) again.
function OutfitList:LoadPieceNames(pieces)
  local missing = {}
  for _, piece in ipairs(pieces) do
    if ns.Items:Get(piece.id) == nil then missing[#missing + 1] = piece.id end
  end
  if #missing == 0 then return end
  local browse = ns.db.ui.browse
  local mode, slot, choosing = browse.mode, browse.slot, self.choosing
  ns.Items:Load(missing, function()
    -- Nothing new: stop, or an item the server never answers for would be
    -- asked about again and again.
    local anyArrived = false
    for _, itemID in ipairs(missing) do anyArrived = anyArrived or ns.Items:Get(itemID) ~= nil end
    if anyArrived and browse.mode == mode and browse.slot == slot and self.choosing == choosing then
      self:Refresh(true)
    end
  end)
end

function OutfitList:Select(outfitID)
  self.selectedID = outfitID
  ns.db.ui.lastOutfitID = outfitID
  self.list:Render()
  ns:Fire("OUTFIT_SELECTED", ns.Outfits:Get(outfitID))
end

--- The pieces pane and the preview show only an outfit the list shows: when
--- a filter, search or mode hides the selected one, it is let go, and the
--- preview takes it off (Mix & match keeps what is on). A folded group
--- still lists its outfits.
function OutfitList:DropUnlistedSelection()
  local selected = self.selectedID
  if not selected then return end
  for _, outfit in ipairs(self.results) do
    if outfit.id == selected then return end
  end
  self.selectedID = nil
  if not ns.db.ui.mixMode and UI.Preview.model then UI.Preview:SetOutfit({}) end
  ns:Fire("OUTFIT_SELECTED", nil)
end

--- Shows a saved outfit where it lives (Mine) and selects it. Filters that
--- would hide it there go off, as it was just made to be seen.
function OutfitList:Reveal(outfitID)
  local outfit = ns.Outfits:Get(outfitID)
  if outfit and outfit.custom then
    local saved = ns.db.ui.filters
    local inMine = ns.Outfits:Query("", {
      mine = true, myClass = saved.myClass, missing = saved.missing,
      hideUnavailable = saved.hideUnavailable, armor = saved.armor,
    })
    local listed = false
    for _, shown in ipairs(inMine) do listed = listed or shown.id == outfitID end
    if not listed then self:ResetFilters() end
    self.selectedID = outfitID -- listed in Mine: the switch keeps it on
    if ns.db.ui.browse.mode ~= "mine" then
      self:SetMode("mine")
    else
      self:ClearSearch()
      self:SyncControls()
      self:Refresh()
    end
  end
  self:Select(outfitID)
end

--- Selects the saved outfit if it is listed, else the first one listed
--- (top of the list, not first by name), else nothing: the pieces pane
--- never shows an outfit the list does not.
function OutfitList:SelectInitial()
  local wanted = ns.db.ui.lastOutfitID
  local firstShown
  for index, entry in ipairs(self.entries or {}) do
    if entry.kind == "outfit" then
      firstShown = firstShown or entry.outfit
      if entry.outfit.id == wanted then
        self.list:ScrollTo(index)
        return self:Select(wanted)
      end
    end
  end
  local first = firstShown or (self.results and self.results[1])
  if first then
    self:Select(first.id)
  else
    self.selectedID = nil
    self.list:Render()
    ns:Fire("OUTFIT_SELECTED", nil)
  end
end
