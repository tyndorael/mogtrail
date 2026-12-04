--[[
  Mogtrail - item info cache.

  Item names and links arrive from the server asynchronously. Icons and
  equip slots are available instantly. This service hides that difference:
  call Items:Get() for whatever is known now, and Items:Load() to be told
  when a batch is ready.
]]
local _, ns = ...

local Compat = ns.Compat

local Items = ns:NewModule("Items")

local LOAD_TIMEOUT = 3 -- seconds; never leave the UI waiting on a bad item ID

local cache = {} -- [itemID] = info table, or false for IDs the client does not have

local function readInfo(itemID)
  local name, link, quality, _, _, _, _, _, equipLoc, icon = Compat.GetItemInfo(itemID)
  if not name then return nil end
  return {
    id = itemID,
    name = name,
    link = link,
    quality = quality or 1,
    equipLoc = equipLoc,
    icon = icon,
  }
end

--- Instant data, always available: icon, equipLoc.
function Items:GetInstant(itemID)
  local _, _, _, equipLoc, icon = Compat.GetItemInfoInstant(itemID)
  return icon or 134400, equipLoc -- 134400 = question mark icon
end

--- Returns the info table, nil while still loading, or false if invalid.
function Items:Get(itemID)
  local info = cache[itemID]
  if info ~= nil then return info end
  info = readInfo(itemID)
  if info then
    cache[itemID] = info
  end
  return info
end

--- Link usable in chat, tooltips and the dressing room.
function Items:GetLink(itemID)
  local info = self:Get(itemID)
  return (info and info.link) or ("item:" .. itemID)
end

--- Requests every item in `itemIDs`; calls `onDone()` once all of them
--- are loaded (or after LOAD_TIMEOUT, whichever comes first).
function Items:Load(itemIDs, onDone)
  local remaining = 0
  local queued = false
  local finished = false

  local function finish()
    if finished then return end
    finished = true
    if onDone then onDone() end
  end

  local function onItemLoaded(itemID)
    cache[itemID] = readInfo(itemID) -- nil when not there yet: asked again later
    remaining = remaining - 1
    if queued and remaining == 0 then finish() end
  end

  for _, itemID in ipairs(itemIDs) do
    if self:Get(itemID) == nil then
      if Compat.DoesItemExist(itemID) then
        remaining = remaining + 1
        Item:CreateFromItemID(itemID):ContinueOnItemLoad(function()
          onItemLoaded(itemID)
        end)
      else
        cache[itemID] = false
      end
    end
  end

  -- Callbacks can fire synchronously for cached items, so only finish
  -- once every request has been queued.
  queued = true
  if remaining == 0 then
    finish()
  else
    C_Timer.After(LOAD_TIMEOUT, finish)
  end
end
