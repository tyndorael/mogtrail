--[[
  Mogtrail - learns item sets in game.

  Every item the client knows carries its item set ID. Whenever Mogtrail
  sees an item (tooltips, loot, bags, worn gear, vendors), a piece of a set
  that is not in the catalogue is recorded, so sets the guides have not
  published yet fill in as you play. Each learned set becomes a
  "Discovered" outfit with the pieces seen so far.

  Stored in MogtrailDB.learnedSets[setID] =
    { name, armor, items = { [slot] = itemID }, firstSeen, lastSeen }
  One item per slot: the first one seen wins (sets rarely have two).
  Learning follows the "Learn item sources" option.

  /mogtrail scan learns every set at once instead (StartScan): it walks
  item IDs with GetItemInfoInstant (local data, no server call) to find
  wearable items, then loads those a few at a time to read their set ID.
  The scan is asked for, so it runs even with learning turned off.
]]
local _, ns = ...

local L, Compat, Util = ns.L, ns.Compat, ns.Util

local ItemSets = ns:NewModule("ItemSets")

local INVENTORY_SLOTS = 19   -- worn gear: inventory slots 1-19
local BAG_IDS = { 0, 1, 2, 3, 4 }
local SCAN_DELAY = 2         -- seconds after login before the first scan

local outfits = {}           -- discovered outfits, rebuilt when sets change
local catalogueSets          -- [setID] = ID of the catalogue's outfit for it

local function catalogueOutfit(setID)
  if not catalogueSets then
    catalogueSets = {}
    for _, outfit in ipairs(ns.Data.Outfits) do
      if outfit.itemSet then catalogueSets[outfit.itemSet] = outfit.id end
      for _, copyID in ipairs(outfit.copies or {}) do catalogueSets[copyID] = outfit.id end
    end
  end
  return catalogueSets[setID]
end

-- Drops learned sets an update has added to the catalogue (a favorite moves
-- to the catalogue's outfit), and any whose saved data is damaged.
local function pruneLearnedSets()
  local db = ns.db
  for setID, set in pairs(db.learnedSets) do
    local outfitID = catalogueOutfit(setID)
    if outfitID and db.favorites["set-" .. setID] then
      db.favorites["set-" .. setID] = nil
      db.favorites[outfitID] = true
    end
    if outfitID or type(set) ~= "table" or type(set.items) ~= "table" then
      db.learnedSets[setID] = nil
    end
  end
end

local function outfitFor(setID, set)
  local items = {}
  for slot, itemID in pairs(set.items) do
    items[#items + 1] = { id = itemID, slot = slot }
  end
  table.sort(items, function(a, b)
    return ns.Data.Slots.SortIndex(a.slot) < ns.Data.Slots.SortIndex(b.slot)
  end)
  return {
    id = "set-" .. setID,
    name = set.name or L.UNKNOWN_SET:format(setID),
    category = "discovered",
    armor = set.armor,
    itemSet = setID,
    discovered = true,
    tags = { L.DISCOVERED_TAG },
    items = items,
  }
end

local function rebuild()
  wipe(outfits)
  for setID, set in pairs(ns.db.learnedSets) do
    outfits[#outfits + 1] = outfitFor(setID, set)
  end
  table.sort(outfits, function(a, b) return a.name < b.name end)
end

--- Discovered outfits, sorted by name.
function ItemSets:GetOutfits()
  return outfits
end

local function changed()
  rebuild()
  ns.Outfits:Rebuild()
  ns:FireDebounced("OUTFITS_CHANGED")
end

-- Records `itemID` when it is a transmog piece of a set the catalogue
-- does not have; true when something new was learned. Does not rebuild.
local function record(itemID)
  local setID = Compat.GetItemSetID(itemID)
  if not setID or catalogueOutfit(setID) then return false end
  local _, _, _, equipLoc = Compat.GetItemInfoInstant(itemID)
  local slot = ns.Data.Slots.FromEquipLoc(equipLoc)
  if not slot then return false end

  local sets = ns.db.learnedSets
  local set = sets[setID]
  if not set then
    set = { items = {}, firstSeen = time() }
    sets[setID] = set
  end
  set.lastSeen = time()
  local learned = false
  if not set.name then
    set.name = Compat.GetItemSetName(setID)
    learned = set.name ~= nil
  end
  if not set.items[slot] then
    set.items[slot] = itemID
    set.armor = set.armor or Compat.GetArmorType(itemID)
    learned = true
  end
  return learned
end

--- Records `itemID` if it is a transmog piece of a set the catalogue does
--- not have. Returns true when something new was learned.
function ItemSets:Observe(itemID)
  itemID = Compat.Plain(itemID)
  if not (itemID and ns.db.settings.learnSources) then return false end
  local learned = record(itemID)
  if learned then changed() end
  return learned
end

function ItemSets:ObserveLink(link)
  return self:Observe(ns.Util.ItemIDFromLink(link))
end

--- Looks at the player's bags and worn gear.
function ItemSets:Scan()
  if Compat.GetContainerNumSlots and Compat.GetContainerItemID then
    for _, bag in ipairs(BAG_IDS) do
      for slot = 1, Compat.GetContainerNumSlots(bag) or 0 do
        self:Observe(Compat.GetContainerItemID(bag, slot))
      end
    end
  end
  for slot = 1, INVENTORY_SLOTS do
    self:Observe(Compat.GetWornItemID(slot))
  end
end

local function onLootReady()
  for slot = 1, GetNumLootItems() do
    ItemSets:ObserveLink(GetLootSlotLink(slot))
  end
end

local function onMerchantShow()
  for index = 1, GetMerchantNumItems() do
    ItemSets:ObserveLink(GetMerchantItemLink(index))
  end
end

function ItemSets:OnInitialize()
  pruneLearnedSets()
  rebuild()
end

function ItemSets:OnEnable()
  ns:RegisterEvent("LOOT_READY", onLootReady)
  ns:RegisterEvent("MERCHANT_SHOW", onMerchantShow)
  ns:RegisterEvent("BAG_UPDATE_DELAYED", function() ItemSets:Scan() end)
  ns:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function(_, slot)
    ItemSets:Observe(Compat.GetWornItemID(slot))
  end)
  C_Timer.After(SCAN_DELAY, function() ItemSets:Scan() end)
end

---------------------------------------------------------------------------
-- Client scan (/mogtrail scan)
---------------------------------------------------------------------------

local SCAN_TICK = 0.1           -- seconds between scan steps
local SCAN_CHUNK = 4000         -- item IDs checked locally per step
local SCAN_MAX_PENDING = 30     -- item loads waiting on the server at once
local SCAN_MAX_PER_STEP = 200   -- items asked about per step (cached ones answer at once)
local SCAN_TIMEOUT = 50         -- steps (5 s) before a load counts as failed
local SCAN_MIN_LAST_ID = 300000 -- Forever's own items reach 280000+
local SCAN_ID_MARGIN = 20000    -- IDs checked past the catalogue's highest

local scan = false              -- the running scan, or false

--- Highest item ID worth checking: past every catalogue item, with room
--- for newer ones.
function ItemSets:LastItemID()
  local highest = 0
  for _, outfit in ipairs(ns.Data.Outfits) do
    for _, item in ipairs(outfit.items) do
      if item.id > highest then highest = item.id end
    end
  end
  return math.max(SCAN_MIN_LAST_ID, highest + SCAN_ID_MARGIN)
end

local function setCount()
  local count = 0
  for _ in pairs(ns.db.learnedSets) do count = count + 1 end
  return count
end

local function newSets(state)
  return math.max(0, setCount() - state.setsBefore)
end

-- What MogtrailDB.diagnostics.scan keeps, so the file can be sent.
local function report(state)
  local _, build = GetBuildInfo()
  return {
    at = time(), build = build, lastID = state.lastID, done = state.done,
    candidates = #state.queue, loaded = state.loaded, failed = state.failed,
    inSets = state.inSets, newSets = newSets(state),
  }
end

-- Wearable items (anything with a transmog slot) among the next IDs.
local function indexStep(state)
  local stop = math.min(state.nextID + SCAN_CHUNK - 1, state.lastID)
  for itemID = state.nextID, stop do
    local _, _, _, equipLoc = Compat.GetItemInfoInstant(itemID)
    if equipLoc and ns.Data.Slots.FromEquipLoc(equipLoc) then
      state.queue[#state.queue + 1] = itemID
    end
  end
  state.nextID = stop + 1
end

local function isLoaded(itemID)
  return Compat.GetItemInfo(itemID) ~= nil
end

local function settle(state, itemID)
  state.loaded = state.loaded + 1
  if Compat.GetItemSetID(itemID) then state.inSets = state.inSets + 1 end
  if record(itemID) then state.learned = true end
end

local function loadStep(state)
  for itemID, since in pairs(state.pending) do
    if isLoaded(itemID) then
      state.pending[itemID] = nil
      state.inFlight = state.inFlight - 1
      settle(state, itemID)
    elseif state.step - since >= SCAN_TIMEOUT then
      state.pending[itemID] = nil
      state.inFlight = state.inFlight - 1
      state.failed = state.failed + 1
    end
  end
  -- Asking for an item's info is what makes the client load it.
  local asked = 0
  while state.inFlight < SCAN_MAX_PENDING and asked < SCAN_MAX_PER_STEP
    and state.cursor <= #state.queue do
    local itemID = state.queue[state.cursor]
    state.cursor = state.cursor + 1
    asked = asked + 1
    if isLoaded(itemID) then
      settle(state, itemID)
    else
      state.pending[itemID] = state.step
      state.inFlight = state.inFlight + 1
    end
  end
end

local function progress(state)
  local total = #state.queue
  if total == 0 then return 100 end
  return math.floor((state.loaded + state.failed) * 100 / total)
end

local function finish(state)
  scan = false
  state.done = true
  if state.learned then changed() end
  local result = report(state)
  ns.db.diagnostics.scan = result
  Util.Print(L.SCAN_DONE, result.candidates, result.inSets, result.newSets)
  if result.failed > 0 then Util.Print(L.SCAN_FAILED, result.failed) end
  if result.newSets > 0 then Util.Print(L.SCAN_WHERE) end
  ns:Fire("SCAN_CHANGED")
end

local function step(state)
  if scan ~= state then return end -- stopped, or forgotten
  state.step = state.step + 1
  if state.nextID <= state.lastID then
    indexStep(state)
    if state.nextID > state.lastID then Util.Print(L.SCAN_INDEXED, #state.queue) end
  else
    loadStep(state)
    if state.cursor > #state.queue and state.inFlight == 0 then
      return finish(state)
    end
    local percent = progress(state)
    if percent ~= state.lastPercent then
      state.lastPercent = percent
      ns:Fire("SCAN_CHANGED")
    end
    if percent >= state.nextReport then
      state.nextReport = state.nextReport + 10
      if state.learned then
        state.learned = false
        changed()
      end
      Util.Print(L.SCAN_PROGRESS, percent, newSets(state))
    end
  end
  C_Timer.After(SCAN_TICK, function() step(state) end)
end

--- Learns every item set in the client by checking item IDs `firstID`
--- to `lastID` (default: 1 to past the catalogue's highest). Returns
--- false when a scan is already running.
function ItemSets:StartScan(firstID, lastID)
  if scan then return false end
  local state = {
    nextID = firstID or 1, lastID = lastID or self:LastItemID(),
    queue = {}, cursor = 1, pending = {}, inFlight = 0, step = 0,
    loaded = 0, failed = 0, inSets = 0, learned = false, nextReport = 10,
    setsBefore = setCount(), done = false, lastPercent = 0,
  }
  scan = state
  Util.Print(L.SCAN_START, state.lastID)
  ns:Fire("SCAN_CHANGED")
  C_Timer.After(0, function() step(state) end)
  return true
end

--- Stops a running scan; what it learned so far is kept.
function ItemSets:StopScan()
  if not scan then return false end
  local state = scan
  scan = false
  if state.learned then changed() end
  ns.db.diagnostics.scan = report(state)
  Util.Print(L.SCAN_STOPPED, newSets(state))
  ns:Fire("SCAN_CHANGED")
  return true
end

--- The running scan's percent done, or nil when none runs.
function ItemSets:ScanProgress()
  if not scan then return nil end
  if scan.nextID <= scan.lastID then return 0 end
  return progress(scan)
end

--- Forgets every learned set (with the learned sources) and stops a
--- running scan.
function ItemSets:ForgetAll()
  local wasScanning = scan ~= false
  scan = false
  wipe(ns.db.learnedSets)
  changed()
  if wasScanning then ns:Fire("SCAN_CHANGED") end
end
