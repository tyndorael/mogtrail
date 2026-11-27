--[[
  Mogtrail - API compatibility layer.

  WoW Forever runs on a modern Classic client, but Blizzard has been moving
  global functions into C_* namespaces. Resolve each API once here so the
  rest of the code never has to care which flavour of the client it is on.
]]
local _, ns = ...

local Compat = {}
ns.Compat = Compat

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

--- Player's map position as mapID, x, y (0-1). nil inside instances.
function Compat.GetPlayerMapPosition()
  if not (C_Map and C_Map.GetBestMapForUnit) then return nil end
  local mapID = C_Map.GetBestMapForUnit("player")
  if not mapID then return nil end
  local position = C_Map.GetPlayerMapPosition(mapID, "player")
  if not position then return mapID end
  local x, y = position:GetXY()
  return mapID, x, y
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
