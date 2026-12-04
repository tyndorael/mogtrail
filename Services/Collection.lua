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

--- True when the look is collected. Cheaper than GetStatus, which also
--- looks in the bags: use it to count.
function Collection:IsCollected(itemID)
  return Compat.PlayerHasTransmog(itemID)
end

function Collection:GetStatus(itemID)
  local tracking = self:IsTrackingSupported()
  if tracking and self:IsCollected(itemID) then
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
    if self:IsCollected(item.id) then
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
