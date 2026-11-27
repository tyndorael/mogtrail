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
]]
local _, ns = ...

local L, Compat = ns.L, ns.Compat

local ItemSets = ns:NewModule("ItemSets")

local INVENTORY_SLOTS = 19   -- worn gear: inventory slots 1-19
local BAG_IDS = { 0, 1, 2, 3, 4 }
local SCAN_DELAY = 2         -- seconds after login before the first scan

local outfits = {}           -- discovered outfits, rebuilt when sets change
local catalogueSets          -- [setID] = true for sets the catalogue has

local function isInCatalogue(setID)
  if not catalogueSets then
    catalogueSets = {}
    for _, outfit in ipairs(ns.Data.Outfits) do
      if outfit.itemSet then catalogueSets[outfit.itemSet] = true end
    end
  end
  return catalogueSets[setID] == true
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

--- Records `itemID` if it is a transmog piece of a set the catalogue does
--- not have. Returns true when something new was learned.
function ItemSets:Observe(itemID)
  if not (itemID and ns.db.settings.learnSources) then return false end
  local setID = Compat.GetItemSetID(itemID)
  if not setID or isInCatalogue(setID) then return false end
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
  if GetInventoryItemID then
    for slot = 1, INVENTORY_SLOTS do
      self:Observe(GetInventoryItemID("player", slot))
    end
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
  rebuild()
end

function ItemSets:OnEnable()
  ns:RegisterEvent("LOOT_READY", onLootReady)
  ns:RegisterEvent("MERCHANT_SHOW", onMerchantShow)
  ns:RegisterEvent("BAG_UPDATE_DELAYED", function() ItemSets:Scan() end)
  ns:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function(_, slot)
    if GetInventoryItemID then ItemSets:Observe(GetInventoryItemID("player", slot)) end
  end)
  C_Timer.After(SCAN_DELAY, function() ItemSets:Scan() end)
end

--- Forgets every learned set (with the learned sources).
function ItemSets:ForgetAll()
  wipe(ns.db.learnedSets)
  changed()
end
