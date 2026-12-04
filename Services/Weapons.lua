--[[
  Mogtrail - the main-hand weapons the player has, for the Enchants view.

  The client cannot list them, so the first request walks every item ID
  (local data, a few seconds) to find the weapons; which ones the player
  has is then asked of Collection. Fires WEAPONS_CHANGED as it goes.
]]
local _, ns = ...

local Weapons = ns:NewModule("Weapons")

local TICK = 0.05   -- seconds between steps
local CHUNK = 4000  -- item IDs checked per step

local known = {}    -- { { id, slot, kind } }: every main-hand weapon in the game
local walk = false  -- { firstID, nextID, lastID } once started
local owned = false -- { [kind] = weapons }, false when it must be asked again

local function step()
  local stop = math.min(walk.nextID + CHUNK - 1, walk.lastID)
  for itemID = walk.nextID, stop do
    local _, equipLoc = ns.Items:GetInstant(itemID)
    local kind = ns.Data.Slots.WeaponKind(equipLoc)
    if kind then known[#known + 1] = { id = itemID, slot = "MAINHAND", kind = kind } end
  end
  walk.nextID = stop + 1
  if walk.nextID <= walk.lastID then C_Timer.After(TICK, step) end
  ns:Fire("WEAPONS_CHANGED")
end

--- Starts finding the game's weapons; does nothing once started.
function Weapons:Load(firstID, lastID)
  if walk then return end
  firstID = firstID or 1
  walk = { firstID = firstID, nextID = firstID, lastID = lastID or ns.ItemSets:LastItemID() }
  C_Timer.After(0, step)
end

--- Percent done, or nil when every weapon is known.
function Weapons:Progress()
  if not walk then return 0 end
  if walk.nextID > walk.lastID then return nil end
  return math.floor((walk.nextID - walk.firstID) * 100 / (walk.lastID - walk.firstID + 1))
end

--- Weapons of a kind ("oneHanded", "twoHanded") the player has collected
--- or carries. Empty until every weapon is known.
function Weapons:Owned(kind)
  if self:Progress() then return {} end
  if not owned then
    owned = { oneHanded = {}, twoHanded = {} }
    for _, weapon in ipairs(known) do
      local status = ns.Collection:GetStatus(weapon.id)
      if status == ns.Collection.COLLECTED or status == ns.Collection.OWNED then
        table.insert(owned[weapon.kind], weapon)
      end
    end
  end
  return owned[kind]
end

function Weapons:OnInitialize()
  ns:On("COLLECTION_CHANGED", function() owned = false end)
end
