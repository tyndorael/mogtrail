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
-- slotName is the GetInventorySlotInfo name (for the empty-slot icon).
Slots.INFO = {
  HEAD     = { inventorySlot = 1,  slotName = "HeadSlot", label = HEADSLOT or "Head" },
  SHOULDER = { inventorySlot = 3,  slotName = "ShoulderSlot", label = SHOULDERSLOT or "Shoulder" },
  SHIRT    = { inventorySlot = 4,  slotName = "ShirtSlot", label = SHIRTSLOT or "Shirt" },
  CHEST    = { inventorySlot = 5,  slotName = "ChestSlot", label = CHESTSLOT or "Chest" },
  WAIST    = { inventorySlot = 6,  slotName = "WaistSlot", label = WAISTSLOT or "Waist" },
  LEGS     = { inventorySlot = 7,  slotName = "LegsSlot", label = LEGSSLOT or "Legs" },
  FEET     = { inventorySlot = 8,  slotName = "FeetSlot", label = FEETSLOT or "Feet" },
  WRIST    = { inventorySlot = 9,  slotName = "WristSlot", label = WRISTSLOT or "Wrist" },
  HANDS    = { inventorySlot = 10, slotName = "HandsSlot", label = HANDSSLOT or "Hands" },
  BACK     = { inventorySlot = 15, slotName = "BackSlot", label = BACKSLOT or "Back" },
  MAINHAND = { inventorySlot = 16, slotName = "MainHandSlot", label = MAINHANDSLOT or "Main Hand" },
  OFFHAND  = { inventorySlot = 17, slotName = "SecondaryHandSlot", label = SECONDARYHANDSLOT or "Off Hand" },
  RANGED   = { inventorySlot = 18, slotName = "RangedSlot", label = RANGEDSLOT or "Ranged" },
  TABARD   = { inventorySlot = 19, slotName = "TabardSlot", label = TABARDSLOT or "Tabard" },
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

-- The one armor type each class can transmog, as on the modern client:
-- a mage uses cloth appearances only, a warrior plate only. Cloaks,
-- shirts and tabards are not armor types and suit every class.
Slots.CLASS_ARMOR = {
  MAGE = "CLOTH", PRIEST = "CLOTH", WARLOCK = "CLOTH",
  ROGUE = "LEATHER", DRUID = "LEATHER", MONK = "LEATHER", DEMONHUNTER = "LEATHER",
  HUNTER = "MAIL", SHAMAN = "MAIL", EVOKER = "MAIL",
  WARRIOR = "PLATE", PALADIN = "PLATE", DEATHKNIGHT = "PLATE",
}

--- Slot key for an item's equip location, or nil if it has no appearance
--- (rings, trinkets, necks, bags...).
function Slots.FromEquipLoc(equipLoc)
  return EQUIP_LOC_TO_SLOT[equipLoc]
end

local WEAPON_KIND = {
  INVTYPE_WEAPON = "oneHanded",
  INVTYPE_WEAPONMAINHAND = "oneHanded",
  INVTYPE_2HWEAPON = "twoHanded",
}

--- "oneHanded" or "twoHanded" for a main-hand weapon, else nil.
function Slots.WeaponKind(equipLoc)
  return equipLoc and WEAPON_KIND[equipLoc]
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
