--[[
  Mogtrail - learns where dungeon and raid entrances are.

  Forever's encounter journal is empty, so the addon learns entrances the
  way it learns sources: while you are outdoors it notes your position
  every second, and when a loading screen puts you inside a dungeon or
  raid, the last position (if it is fresh) is where you walked in.

  A summon or a teleport into an instance would record the wrong spot, so
  each instance keeps a few spots with a count, and the most-used one
  wins. Reloading or logging in inside an instance records nothing.

  Stored in MogtrailDB.entrances[instanceName][cellKey] =
    { mapID, x, y, zone, count, lastSeen, instanceID }
  Keyed by the client's instance name, which matches `name` in
  Data/Instances.lua on English clients, give or take a "The".
]]
local _, ns = ...

local Compat, Util = ns.Compat, ns.Util

local Entrances = ns:NewModule("Entrances")

local SAMPLE_INTERVAL = 1    -- seconds between position samples outdoors
local MAX_SAMPLE_AGE = 5     -- older samples mean we did not walk in
local GRID = 50              -- spots within 2% of the map are the same spot
local MAX_SPOTS = 4          -- per instance; the least-used one is evicted
local RECORDED_TYPES = { party = true, raid = true }

local lastSample -- { mapID, x, y, zone, time }

--- Notes the player's position if outdoors. Called every SAMPLE_INTERVAL.
function Entrances:Sample()
  if IsInInstance() then return end
  local mapID, x, y = Compat.GetPlayerMapPosition()
  if not (mapID and x and y) then return end
  lastSample = { mapID = mapID, x = x, y = y, zone = Compat.Plain(GetRealZoneText()), time = GetTime() }
end

local function spotKey(sample)
  return ("%d:%d:%d"):format(sample.mapID, math.floor(sample.x * GRID), math.floor(sample.y * GRID))
end

--- Keeps MAX_SPOTS spots, never evicting `keepKey` (the one just added).
local function evictLeastUsed(spots, keepKey)
  local count, worstKey, worst = 0, nil, nil
  for key, spot in pairs(spots) do
    count = count + 1
    if key ~= keepKey and (not worst or spot.count < worst.count
        or (spot.count == worst.count and spot.lastSeen < worst.lastSeen)) then
      worstKey, worst = key, spot
    end
  end
  if count > MAX_SPOTS then spots[worstKey] = nil end
end

--- Records `sample` as an entrance of the instance the player is now in.
function Entrances:Record(instanceName, instanceID, sample)
  local all = ns.db.entrances
  local spots = all[instanceName]
  if not spots then
    spots = {}
    all[instanceName] = spots
  end

  local key = spotKey(sample)
  local spot = spots[key]
  if spot then
    -- Running average, so repeated visits settle on the portal itself.
    spot.x = (spot.x * spot.count + sample.x) / (spot.count + 1)
    spot.y = (spot.y * spot.count + sample.y) / (spot.count + 1)
    spot.count = spot.count + 1
    spot.lastSeen = time()
  else
    spot = { mapID = sample.mapID, x = sample.x, y = sample.y, zone = sample.zone, count = 1, lastSeen = time() }
    spots[key] = spot
    evictLeastUsed(spots, key)
  end
  spot.instanceID = instanceID
  ns:Fire("SOURCES_CHANGED")
end

local function onEnteringWorld(_, isInitialLogin, isReloadingUi)
  local sample = lastSample
  lastSample = nil
  if isInitialLogin or isReloadingUi then return end

  local inInstance, instanceType = IsInInstance()
  if not (inInstance and RECORDED_TYPES[instanceType]) then
    Entrances:Sample() -- back outdoors: start from here
    return
  end
  if not sample or GetTime() - sample.time > MAX_SAMPLE_AGE then return end

  local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
  name = Compat.Plain(name)
  if name and name ~= "" then
    Entrances:Record(name, Compat.Plain(instanceID), sample)
  end
end

-- The entrance Data/Instances.lua has for an instance name, if any.
local function shippedEntrance(name)
  for _, place in pairs(ns.Data.Instances) do
    if place.entrance and Util.SamePlace(place.name, name) then return place.entrance end
  end
end

--- Best-known entrance for an instance key (Data/Instances.lua) or an
--- instance name, or nil: { mapID, x, y, zone, ... }. One the player has
--- used comes before the one Mogtrail ships with.
function Entrances:Get(keyOrName)
  if not keyOrName then return nil end
  local place = ns.Data.Instances[keyOrName]
  local name = place and place.name or keyOrName
  local best
  for instanceName, spots in pairs(ns.db.entrances) do
    for _, spot in pairs(Util.SamePlace(instanceName, name) and spots or {}) do
      if not best or spot.count > best.count
          or (spot.count == best.count and spot.lastSeen > best.lastSeen) then
        best = spot
      end
    end
  end
  return best or shippedEntrance(name)
end

--- The entrance of an instance key as a place to navigate to (Waypoints and
--- the source map take it), or nil when it is not known.
function Entrances:GetTarget(key)
  local place, spot = ns.Data.Instances[key], self:Get(key)
  if not (place and spot) then return nil end
  return { entrance = place.name, mapID = spot.mapID, x = spot.x, y = spot.y, zone = spot.zone }
end

function Entrances:ForgetAll()
  wipe(ns.db.entrances)
  ns:Fire("SOURCES_CHANGED")
end

function Entrances:OnEnable()
  ns:RegisterEvent("PLAYER_ENTERING_WORLD", onEnteringWorld)
  if C_Timer.NewTicker then
    C_Timer.NewTicker(SAMPLE_INTERVAL, function() Entrances:Sample() end)
  end
end
