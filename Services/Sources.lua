--[[
  Mogtrail - where does an item come from?

  Two kinds of source entries are merged:
    * learned  - recorded in game when you loot, browse a vendor or view a
                 quest. These are real WoW Forever data and always win.
    * declared - shipped in Data/Sets/*.lua (original Classic tables).

  Entry shape: { kind, npc, npcID, quest, zone, mapID, x, y, price,
                 count, lastSeen, learned }
  kind: "boss" | "trash" | "vendor" | "quest" | "object" | "world"
]]
local _, ns = ...

local L, Util, Compat = ns.L, ns.Util, ns.Compat

local Sources = ns:NewModule("Sources")

local MAX_ENTRIES_PER_ITEM = 6

---------------------------------------------------------------------------
-- Reading
---------------------------------------------------------------------------

local function byRelevance(a, b)
  if (a.count or 0) ~= (b.count or 0) then
    return (a.count or 0) > (b.count or 0)
  end
  return (a.lastSeen or 0) > (b.lastSeen or 0)
end

local function isFrom(declared, zone)
  for _, key in ipairs(declared.instances or {}) do
    local place = ns.Data.Instances[key]
    if place and Util.SamePlace(place.name, zone) then return true end
  end
  return false
end

--- Inside Forever's dungeons the client hides who a creature is, so boss loot
--- is recorded as trash. When the item is declared there as boss loot only,
--- the entry is shown as that boss's (no name when several drop it).
local function withBoss(entry, declared)
  if entry.kind ~= "trash" then return entry end
  local found, npc = false, nil
  for _, source in ipairs(declared) do
    if isFrom(source, entry.zone) then
      if source.kind ~= "boss" then return entry end
      npc = (not found or npc == source.npc) and source.npc or nil
      found = true
    end
  end
  if not found then return entry end
  local boss = {}
  for key, value in pairs(entry) do boss[key] = value end
  boss.kind, boss.npc = "boss", npc
  return boss
end

--- All known sources for an item, best first.
function Sources:Get(itemID)
  local results = {}
  local learned = ns.db.learned[itemID]
  local declared = ns.Outfits:GetDeclaredSources(itemID)
  if learned then
    for _, entry in pairs(learned) do
      results[#results + 1] = withBoss(entry, declared)
    end
    table.sort(results, byRelevance)
  end
  for _, entry in ipairs(declared) do
    results[#results + 1] = entry
  end
  return results
end

--- Instance names or keys an entry happened in: declared sources list
--- instance keys; learned ones inside an instance carry its name as zone.
local function placesOfEntry(entry)
  if entry.instances then return entry.instances end
  if entry.zone and not entry.mapID then return { entry.zone } end
  return {}
end

--- True when any known source of the item is in instance `key`
--- (Data/Instances.lua), declared or learned there.
function Sources:ComesFrom(itemID, key)
  local place = ns.Data.Instances[key]
  for _, entry in ipairs(self:Get(itemID)) do
    for _, where in ipairs(placesOfEntry(entry)) do
      if where == key or (place and Util.SamePlace(where, place.name)) then return true end
    end
  end
  return false
end

--- Where to send the player for an item, for waypoints: the first source
--- with map coordinates, else the learned entrance of the first instance
--- it drops in. An entrance result has `entrance` = the instance's name.
function Sources:GetLocatable(itemID)
  local entries = self:Get(itemID)
  for _, entry in ipairs(entries) do
    if entry.mapID and entry.x and entry.y then
      return entry
    end
  end
  for _, entry in ipairs(entries) do
    for _, place in ipairs(placesOfEntry(entry)) do
      local spot = ns.Entrances:Get(place)
      if spot then
        local instance = ns.Data.Instances[place]
        return {
          kind = entry.kind, npc = entry.npc, entrance = instance and instance.name or place,
          mapID = spot.mapID, x = spot.x, y = spot.y, zone = spot.zone,
        }
      end
    end
  end
  return nil
end

--- Human-readable one-liner, e.g. "Drops from Baron Rivendare · Stratholme".
function Sources:Describe(entry)
  local what
  if entry.kind == "boss" then
    what = entry.npc and L.SOURCE_BOSS:format(entry.npc) or L.SOURCE_BOSS_UNKNOWN
  elseif entry.kind == "trash" then
    what = L.SOURCE_TRASH
  elseif entry.kind == "vendor" then
    what = L.SOURCE_VENDOR:format(entry.npc or L.UNKNOWN_VENDOR)
  elseif entry.kind == "quest" then
    what = entry.quest and L.SOURCE_QUEST:format(entry.quest) or L.SOURCE_QUEST_UNKNOWN
  elseif entry.kind == "crafted" then
    local profession = entry.profession or "?"
    if entry.skill then profession = profession .. " " .. entry.skill end
    what = L.SOURCE_CRAFTED:format(profession)
  elseif entry.kind == "object" then
    what = L.SOURCE_OBJECT
  else
    what = L.SOURCE_WORLD
  end

  local parts = { what }
  if entry.zone and entry.zone ~= "" then
    parts[#parts + 1] = entry.zone
  end
  if entry.note then
    parts[#parts + 1] = entry.note
  end
  if entry.x and entry.y then
    parts[#parts + 1] = Util.FormatCoords(entry.x, entry.y)
  end
  local text = table.concat(parts, " · ")

  local price = Util.FormatMoney(entry.price)
  if price then
    text = text .. "  " .. price
  end
  return text
end

---------------------------------------------------------------------------
-- Learning
---------------------------------------------------------------------------

local function isTransmogItem(link)
  local _, _, _, equipLoc = Compat.GetItemInfoInstant(link)
  return ns.Data.Slots.FromEquipLoc(equipLoc) ~= nil
end

-- Unit reads in instances can be secrets (see Compat.IsSecret): they come
-- back as nil here, so a creature we cannot read is recorded as trash and
-- a quest or vendor without a readable name keeps only what we can read.
local Plain = Compat.Plain
local function unitGUID(unit) return Plain(UnitGUID(unit)) end
local function unitName(unit) return Plain(UnitName(unit)) end

local function currentLocation()
  local zone = Plain(GetRealZoneText())
  local inInstance = IsInInstance()
  if inInstance then
    return { zone = zone } -- instance maps have no useful world coords
  end
  local mapID, x, y = Compat.GetPlayerMapPosition()
  return { zone = zone, mapID = mapID, x = x, y = y }
end

local function npcIDFromGUID(guid)
  if not guid then return nil end
  local unitType, _, _, _, _, id = strsplit("-", guid)
  return unitType, tonumber(id)
end

--- Unit token for `guid` if we can see that unit (target or mouseover).
local function unitForGUID(guid)
  for _, unit in ipairs({ "target", "mouseover", "npc" }) do
    if unitGUID(unit) == guid then
      return unit
    end
  end
  return nil
end

---------------------------------------------------------------------------
-- Boss or trash?
---------------------------------------------------------------------------
-- Loot only tells us the corpse's GUID, so remember which creatures were
-- bosses while they were alive: the boss1..bossN units of an encounter,
-- and the names of encounters that ended in a kill.

local MAX_BOSS_UNITS = 5
local NAMED_CLASSIFICATIONS = { worldboss = true, rare = true, rareelite = true }

local bossGUIDs = {} -- [guid] = name, or true when the name was not known
local bossNames = {} -- [name] = true

local function rememberBossUnits()
  for index = 1, MAX_BOSS_UNITS do
    local unit = "boss" .. index
    local ok, guid = pcall(UnitGUID, unit)
    guid = ok and Plain(guid)
    if guid then
      local name = unitName(unit)
      bossGUIDs[guid] = name or true
      if name then bossNames[name] = true end
    end
  end
end

local function onEncounterEnd(_, _, encounterName, _, _, success)
  encounterName = Plain(encounterName)
  if encounterName and (success == 1 or success == true) then
    bossNames[encounterName] = true
  end
end

local function isDeclaredBoss(link, name)
  local itemID = Util.ItemIDFromLink(link)
  for _, source in ipairs(ns.Outfits:GetDeclaredSources(itemID)) do
    if source.kind == "boss" and source.npc == name then return true end
  end
  return false
end

--- kind ("boss" or "trash") and name for a looted creature. Named rares
--- count as "boss" too: they are a specific creature worth naming.
local function classifyCreature(guid, link)
  local known = bossGUIDs[guid]
  if type(known) == "string" then return "boss", known end

  local unit = unitForGUID(guid)
  local name = unit and unitName(unit)
  if name and (known or bossNames[name] or isDeclaredBoss(link, name)
      or NAMED_CLASSIFICATIONS[Plain(UnitClassification(unit)) or ""]) then
    return "boss", name
  end
  if known then return "boss", nil end
  return "trash", nil
end

local function evictOldest(entries)
  local count, oldestKey, oldestTime = 0, nil, math.huge
  for key, entry in pairs(entries) do
    count = count + 1
    if (entry.lastSeen or 0) < oldestTime then
      oldestKey, oldestTime = key, entry.lastSeen or 0
    end
  end
  if count > MAX_ENTRIES_PER_ITEM and oldestKey then
    entries[oldestKey] = nil
  end
end

--- Stores (or bumps) one observation for an item link.
function Sources:Record(link, entry)
  if not ns.db.settings.learnSources then return end
  local itemID = Util.ItemIDFromLink(link)
  if not itemID or not isTransmogItem(link) then return end

  local key = table.concat({
    entry.kind, tostring(entry.npcID or entry.npc or entry.quest or ""), entry.zone or "",
  }, ":")

  local entries = ns.db.learned[itemID]
  if not entries then
    entries = {}
    ns.db.learned[itemID] = entries
  end

  local existing = entries[key]
  if existing then
    existing.count = (existing.count or 1) + 1
    existing.lastSeen = time()
    -- Keep the freshest coordinates and names.
    existing.npc = entry.npc or existing.npc
    existing.mapID, existing.x, existing.y = entry.mapID or existing.mapID, entry.x or existing.x, entry.y or existing.y
    existing.price = entry.price or existing.price
  else
    entry.learned = true
    entry.count = 1
    entry.lastSeen = time()
    entries[key] = entry
    evictOldest(entries)
  end
  ns:FireDebounced("SOURCES_CHANGED", 0.5)
end

local function withLocation(entry)
  local location = currentLocation()
  entry.zone, entry.mapID, entry.x, entry.y = location.zone, location.mapID, location.x, location.y
  return entry
end

-- LOOT_READY can fire more than once per loot window (auto-loot), so each
-- source+item pair is only counted once until the window closes.
local seenThisLoot = {}

local function onLootReady()
  if not GetLootSourceInfo then return end
  for slot = 1, GetNumLootItems() do
    local link = Plain(GetLootSlotLink(slot))
    local guid = link and Plain(GetLootSourceInfo(slot))
    local seenKey = guid and (guid .. link)
    if seenKey and not seenThisLoot[seenKey] then
      seenThisLoot[seenKey] = true
      local unitType, npcID = npcIDFromGUID(guid)
      if unitType == "GameObject" then
        Sources:Record(link, withLocation({ kind = "object", npcID = npcID }))
      elseif unitType == "Creature" or unitType == "Vehicle" then
        local kind, name = classifyCreature(guid, link)
        -- Trash is one entry per zone (no npcID), so many different mobs
        -- dropping the same item do not push the bosses out.
        Sources:Record(link, withLocation({
          kind = kind,
          npcID = (kind == "boss") and npcID or nil,
          npc = name,
        }))
      end
    end
  end
end

local function onMerchantShow()
  local vendor = unitName("npc")
  local _, npcID = npcIDFromGUID(unitGUID("npc"))
  for index = 1, GetMerchantNumItems() do
    local link = Plain(GetMerchantItemLink(index))
    if link then
      local price = Compat.GetMerchantItemPrice(index)
      Sources:Record(link, withLocation({ kind = "vendor", npc = vendor, npcID = npcID, price = price }))
    end
  end
end

local function onQuestShown()
  local questName = Plain(GetTitleText())
  -- For a quest shared by a group member, "npc" is that player: their name is
  -- not ours to keep, and we are not where the quest is given.
  local isPlayer = Plain(UnitIsPlayer("npc"))
  local giver = isPlayer == false and unitName("npc") or nil
  local function record(kind, count)
    for index = 1, count do
      local link = Plain(GetQuestItemLink(kind, index))
      if link then
        local entry = { kind = "quest", quest = questName, npc = giver }
        Sources:Record(link, isPlayer and entry or withLocation(entry))
      end
    end
  end
  record("choice", GetNumQuestChoices())
  record("reward", GetNumQuestRewards())
end

function Sources:OnEnable()
  ns:RegisterEvent("LOOT_READY", onLootReady)
  ns:RegisterEvent("LOOT_CLOSED", function() wipe(seenThisLoot) end)
  ns:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT", rememberBossUnits)
  ns:RegisterEvent("ENCOUNTER_START", rememberBossUnits)
  ns:RegisterEvent("ENCOUNTER_END", onEncounterEnd)
  ns:RegisterEvent("PLAYER_ENTERING_WORLD", function() wipe(bossGUIDs) end)
  ns:RegisterEvent("MERCHANT_SHOW", onMerchantShow)
  ns:RegisterEvent("QUEST_DETAIL", onQuestShown)
  ns:RegisterEvent("QUEST_COMPLETE", onQuestShown)
end

function Sources:ForgetAll()
  wipe(ns.db.learned)
  ns:Fire("SOURCES_CHANGED")
end
