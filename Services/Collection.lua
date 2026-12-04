--[[
  Mogtrail - "do I already have this look?"

  Uses WoW Forever's account-wide transmog collection when the client
  exposes it, and falls back to "is it in my bags or bank".
]]
local _, ns = ...

local Compat = ns.Compat

local Collection = ns:NewModule("Collection")

Collection.COLLECTED = "COLLECTED"
Collection.OWNED = "OWNED"
Collection.MISSING = "MISSING"
Collection.UNKNOWN = "UNKNOWN"

function Collection:IsTrackingSupported()
  return Compat.HasTransmogCollection()
end

local function hasTransmog(itemID)
  local api = C_TransmogCollection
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

function Collection:GetStatus(itemID)
  local tracking = self:IsTrackingSupported()
  if tracking and hasTransmog(itemID) then
    return self.COLLECTED
  end
  if (Compat.GetItemCount(itemID, true) or 0) > 0 then
    return self.OWNED
  end
  return tracking and self.MISSING or self.UNKNOWN
end

--- collected, total for a list of { id = itemID } entries.
function Collection:GetProgress(items)
  local collected = 0
  for _, item in ipairs(items) do
    if self:GetStatus(item.id) == self.COLLECTED then
      collected = collected + 1
    end
  end
  return collected, #items
end

function Collection:OnEnable()
  local function changed()
    ns:FireDebounced("COLLECTION_CHANGED", 0.5)
  end
  ns:RegisterEvent("TRANSMOG_COLLECTION_UPDATED", changed)
  ns:RegisterEvent("TRANSMOG_COLLECTION_SOURCE_ADDED", changed)
  ns:RegisterEvent("BAG_UPDATE_DELAYED", changed)
end
