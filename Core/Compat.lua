--[[
  Mogtrail - API compatibility layer.

  WoW Forever runs on a modern Classic client, but Blizzard has been moving
  global functions into C_* namespaces. Resolve each API once here so the
  rest of the code never has to care which flavour of the client it is on.
]]
local _, ns = ...

local Compat = {}
ns.Compat = Compat

-- Secret values (seen in a Forever dungeon 2026-11-28): in instances and
-- combat, unit APIs such as UnitGUID and UnitName can return values that
-- addon code may hold but not compare, concatenate or use as table keys.
local issecretvalue = issecretvalue
local function equalsEmpty(value) return value == "" end

--- True when `value` is a secret this addon cannot read.
function Compat.IsSecret(value)
  if issecretvalue then return issecretvalue(value) and true or false end
  return not pcall(equalsEmpty, value)
end

--- `value`, or nil when it is a secret: use on anything read from a unit.
function Compat.Plain(value)
  if Compat.IsSecret(value) then return nil end
  return value
end

local C_Item = C_Item

Compat.GetItemInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
Compat.GetItemInfoInstant = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
Compat.GetItemCount = (C_Item and C_Item.GetItemCount) or GetItemCount

--- True when the client knows this item ID (avoids waiting forever on bad data).
function Compat.DoesItemExist(itemID)
  if C_Item and C_Item.DoesItemExistByID then
    return C_Item.DoesItemExistByID(itemID)
  end
  return true
end

--- Returns r, g, b, hex for an item quality.
function Compat.GetQualityColor(quality)
  local color = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[quality or 1]
  if color then
    return color.r, color.g, color.b, color.hex
  end
  return 1, 1, 1, "|cffffffff"
end

--- True when the client has account-wide transmog collections.
function Compat.HasTransmogCollection()
  return C_TransmogCollection ~= nil
    and (C_TransmogCollection.PlayerHasTransmogByItemInfo ~= nil
      or C_TransmogCollection.PlayerHasTransmog ~= nil)
end

--- True when the player has collected the look of an item.
function Compat.PlayerHasTransmog(itemID)
  local api = C_TransmogCollection
  if not api then return false end
  if api.PlayerHasTransmogByItemInfo then
    local ok, result = pcall(api.PlayerHasTransmogByItemInfo, "item:" .. itemID)
    if ok and result then return true end
  end
  -- By ID, so it can also answer for an item whose info is not loaded.
  if api.PlayerHasTransmog then
    local ok, result = pcall(api.PlayerHasTransmog, itemID)
    if ok and result then return true end
  end
  return false
end

local C_Container = C_Container
Compat.GetContainerNumSlots = (C_Container and C_Container.GetContainerNumSlots) or GetContainerNumSlots
Compat.GetContainerItemID = (C_Container and C_Container.GetContainerItemID) or GetContainerItemID

--- Item set ID of an item (GetItemInfo's 16th return), or nil when it is
--- in no set or its info is not loaded yet.
function Compat.GetItemSetID(itemID)
  local setID = select(16, Compat.GetItemInfo(itemID))
  if setID and setID ~= 0 then return setID end
  return nil
end

--- Name of an item set, or nil when the client cannot say.
function Compat.GetItemSetName(setID)
  local getInfo = (C_Item and C_Item.GetItemSetInfo) or GetItemSetInfo
  if not getInfo then return nil end
  local ok, name = pcall(getInfo, setID)
  if ok and type(name) == "string" and name ~= "" then return name end
  return nil
end

--- "CLOTH", "LEATHER", "MAIL" or "PLATE" for an armor item, else nil.
--- Cloaks are nil too: the client files them as cloth, but every class
--- wears them.
local ARMOR_BY_SUBCLASS = { [1] = "CLOTH", [2] = "LEATHER", [3] = "MAIL", [4] = "PLATE" }
local ARMOR_CLASS_ID = 4
function Compat.GetArmorType(itemID)
  local _, _, _, equipLoc, _, classID, subclassID = Compat.GetItemInfoInstant(itemID)
  if classID ~= ARMOR_CLASS_ID or equipLoc == "INVTYPE_CLOAK" then return nil end
  return ARMOR_BY_SUBCLASS[subclassID]
end

--- True when the client knows the item locally (GetItemInfoInstant).
function Compat.IsItemKnown(itemID)
  local _, _, _, _, _, classID = Compat.GetItemInfoInstant(itemID)
  return classID ~= nil
end

--- True when the client has the transmog sets API (wardrobe Sets tab).
function Compat.HasTransmogSets()
  return C_TransmogSets ~= nil and C_TransmogSets.GetAllSets ~= nil
end

--- appearanceID, sourceID for an item, or nil when the item has no
--- appearance in this client or the client cannot say.
function Compat.GetItemAppearance(itemID)
  if not (C_TransmogCollection and C_TransmogCollection.GetItemInfo) then return nil end
  local ok, appearanceID, sourceID = pcall(C_TransmogCollection.GetItemInfo, itemID)
  if not ok then return nil end
  return appearanceID, sourceID
end

--- Map art of a zone: the first art layer ({ layerWidth, layerHeight,
--- tileWidth, tileHeight, ... }) and its tile textures in rows, or nil when
--- the client cannot draw that map.
function Compat.GetMapArt(mapID)
  if not (mapID and C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then return nil end
  local ok, layers = pcall(C_Map.GetMapArtLayers, mapID)
  local layer = ok and type(layers) == "table" and layers[1]
  if not (layer and layer.layerWidth and layer.tileWidth) then return nil end
  local okTextures, textures = pcall(C_Map.GetMapArtLayerTextures, mapID, 1)
  if not (okTextures and type(textures) == "table" and #textures > 0) then return nil end
  return layer, textures
end

--- Empty-slot icon of the character sheet for a slot name ("ChestSlot"),
--- or the question mark when the client cannot say.
function Compat.GetSlotTexture(slotName)
  if slotName and GetInventorySlotInfo then
    local ok, _, texture = pcall(GetInventorySlotInfo, slotName)
    if ok and texture then return texture end
  end
  return 134400
end

--- Price in copper of a vendor's item, or nil when the client cannot say.
--- Modern clients answer through C_MerchantFrame, with a table.
function Compat.GetMerchantItemPrice(index)
  if C_MerchantFrame and C_MerchantFrame.GetItemInfo then
    local info = C_MerchantFrame.GetItemInfo(index)
    return info and Compat.Plain(info.price)
  end
  return GetMerchantItemInfo and Compat.Plain((select(3, GetMerchantItemInfo(index)))) or nil
end

--- Item ID the player wears in an inventory slot, or nil.
function Compat.GetWornItemID(inventorySlot)
  return GetInventoryItemID and Compat.Plain(GetInventoryItemID("player", inventorySlot)) or nil
end

--- True while the player is in combat, when addons may not open the game's
--- own panels or hold keys back.
function Compat.InCombat()
  return InCombatLockdown and InCombatLockdown() or false
end

--- Puts the game's own map pin at a position (0-1) and tracks it. Returns
--- false when the client cannot.
function Compat.SetMapPin(mapID, x, y)
  if not (C_Map and C_Map.SetUserWaypoint and UiMapPoint) then return false end
  if C_Map.CanSetUserWaypointOnMap and not C_Map.CanSetUserWaypointOnMap(mapID) then
    return false
  end
  C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapID, x, y))
  if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
  end
  return true
end

--- Opens the world map at `mapID`. Returns false when there is none, or in
--- combat.
function Compat.OpenWorldMap(mapID)
  if not WorldMapFrame or Compat.InCombat() then return false end
  if OpenWorldMap then
    OpenWorldMap(mapID)
  else
    ShowUIPanel(WorldMapFrame)
    if WorldMapFrame.SetMapID then WorldMapFrame:SetMapID(mapID) end
  end
  return true
end

--- Player's map position as mapID, x, y (0-1). nil inside instances, and
--- for anything that is a secret.
function Compat.GetPlayerMapPosition()
  if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
  local mapID = Compat.Plain(C_Map.GetBestMapForUnit("player"))
  if not mapID then return nil end
  local position = C_Map.GetPlayerMapPosition(mapID, "player")
  if not position then return mapID end
  local x, y = position:GetXY()
  return mapID, Compat.Plain(x), Compat.Plain(y)
end

--- True on clients with the modern minimap, which has the addon compartment.
--- Minimap buttons are laid out slightly differently there.
function Compat.HasAddonCompartment()
  return AddonCompartmentFrame ~= nil
end

function Compat.IsAddOnLoaded(name)
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    return C_AddOns.IsAddOnLoaded(name)
  end
  return IsAddOnLoaded and IsAddOnLoaded(name)
end

--- Size limits for a resizable frame: SetResizeBounds on modern clients,
--- SetMinResize / SetMaxResize on older ones.
function Compat.SetResizeBounds(frame, minWidth, minHeight, maxWidth, maxHeight)
  if frame.SetResizeBounds then
    frame:SetResizeBounds(minWidth, minHeight, maxWidth, maxHeight)
  else
    if frame.SetMinResize then frame:SetMinResize(minWidth, minHeight) end
    if frame.SetMaxResize then frame:SetMaxResize(maxWidth, maxHeight) end
  end
end
