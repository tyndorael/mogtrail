--[[
  Mogtrail - equipment slots that can carry a transmog appearance.
]]
local _, ns = ...

local Slots = {}
ns.Data.Slots = Slots

-- Display order, top of the character to the weapons.
Slots.ORDER = {
  "HEAD", "SHOULDER", "BACK", "CHEST", "SHIRT", "TABARD", "WRIST",
  "HANDS", "WAIST", "LEGS", "FEET", "MAINHAND", "OFFHAND", "RANGED",
}

-- inventorySlot matches GetInventorySlotInfo / model slot IDs.
Slots.INFO = {
  HEAD     = { inventorySlot = 1,  label = HEADSLOT or "Head" },
  SHOULDER = { inventorySlot = 3,  label = SHOULDERSLOT or "Shoulder" },
  SHIRT    = { inventorySlot = 4,  label = SHIRTSLOT or "Shirt" },
  CHEST    = { inventorySlot = 5,  label = CHESTSLOT or "Chest" },
  WAIST    = { inventorySlot = 6,  label = WAISTSLOT or "Waist" },
  LEGS     = { inventorySlot = 7,  label = LEGSSLOT or "Legs" },
  FEET     = { inventorySlot = 8,  label = FEETSLOT or "Feet" },
  WRIST    = { inventorySlot = 9,  label = WRISTSLOT or "Wrist" },
  HANDS    = { inventorySlot = 10, label = HANDSSLOT or "Hands" },
  BACK     = { inventorySlot = 15, label = BACKSLOT or "Back" },
  MAINHAND = { inventorySlot = 16, label = MAINHANDSLOT or "Main Hand" },
  OFFHAND  = { inventorySlot = 17, label = SECONDARYHANDSLOT or "Off Hand" },
  RANGED   = { inventorySlot = 18, label = RANGEDSLOT or "Ranged" },
  TABARD   = { inventorySlot = 19, label = TABARDSLOT or "Tabard" },
}

local EQUIP_LOC_TO_SLOT = {
  INVTYPE_HEAD = "HEAD",
  INVTYPE_SHOULDER = "SHOULDER",
  INVTYPE_BODY = "SHIRT",
  INVTYPE_CHEST = "CHEST",
  INVTYPE_ROBE = "CHEST",
  INVTYPE_WAIST = "WAIST",
  INVTYPE_LEGS = "LEGS",
  INVTYPE_FEET = "FEET",
  INVTYPE_WRIST = "WRIST",
  INVTYPE_HAND = "HANDS",
  INVTYPE_CLOAK = "BACK",
  INVTYPE_WEAPON = "MAINHAND",
  INVTYPE_2HWEAPON = "MAINHAND",
  INVTYPE_WEAPONMAINHAND = "MAINHAND",
  INVTYPE_WEAPONOFFHAND = "OFFHAND",
  INVTYPE_SHIELD = "OFFHAND",
  INVTYPE_HOLDABLE = "OFFHAND",
  INVTYPE_RANGED = "RANGED",
  INVTYPE_RANGEDRIGHT = "RANGED",
  INVTYPE_THROWN = "RANGED",
  INVTYPE_TABARD = "TABARD",
}

--- Slot key for an item's equip location, or nil if it has no appearance
--- (rings, trinkets, necks, bags...).
function Slots.FromEquipLoc(equipLoc)
  return EQUIP_LOC_TO_SLOT[equipLoc]
end

function Slots.Label(slot)
  local info = Slots.INFO[slot]
  return info and info.label or slot
end

--- Sort index for a slot key (unknown slots go last).
local orderIndex = {}
for index, slot in ipairs(Slots.ORDER) do
  orderIndex[slot] = index
end

function Slots.SortIndex(slot)
  return orderIndex[slot] or #Slots.ORDER + 1
end
