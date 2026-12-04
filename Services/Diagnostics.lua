--[[
  Mogtrail - in-game checks of what the WoW Forever client offers, and of
  the shipped catalogue against the client's item data.

    /mogtrail probe     which APIs exist (build, transmog collection and
                        sets, map art, encounter journal, events, tooltips).
                        Also saves what the client can tell us for the
                        catalogue: transmog sets with item IDs, and the
                        journal's instances and their entrances.
    /mogtrail validate  every catalogue item exists, sits in the slot we
                        declared, has an appearance, matches the outfit's
                        armor type (cloaks excepted) and item set, and has
                        the name the data gives, when it gives one.

  Results print to chat and are kept in MogtrailDB.diagnostics, which WoW
  writes to SavedVariables\Mogtrail.lua on /reload or logout, so they can be
  read outside the game.

  Probing which APIs exist is this module's job, so it reads C_* namespaces
  directly; feature code still goes through Core/Compat.lua.
]]
local _, ns = ...

local L, Util, Compat = ns.L, ns.Util, ns.Compat

local Diagnostics = ns:NewModule("Diagnostics")

-- Keep in step with "## Interface:" in Mogtrail.toc (a test checks it).
Diagnostics.EXPECTED_INTERFACE = 16001

-- Events the addon relies on; RegisterEvent drops unknown ones silently.
Diagnostics.EVENTS = {
  "TRANSMOG_COLLECTION_UPDATED", "TRANSMOG_COLLECTION_SOURCE_ADDED",
  "ENCOUNTER_START", "ENCOUNTER_END", "INSTANCE_ENCOUNTER_ENGAGE_UNIT",
  "LOOT_READY", "MERCHANT_SHOW", "QUEST_DETAIL", "QUEST_COMPLETE",
}

local MAX_PROBLEMS_IN_CHAT = 15

local ICON_YES = "|TInterface\\RaidFrame\\ReadyCheck-Ready:0|t"
local ICON_NO = "|TInterface\\RaidFrame\\ReadyCheck-NotReady:0|t"
local ICON_INFO = "|TInterface\\RaidFrame\\ReadyCheck-Waiting:0|t"

local function pack(...) return { n = select("#", ...), ... } end

--- Calls fn(...) and returns its results, or nil if it errors.
local function try(fn, ...)
  if type(fn) ~= "function" then return nil end
  local results = pack(pcall(fn, ...))
  if not results[1] then return nil end
  return unpack(results, 2, results.n)
end

---------------------------------------------------------------------------
-- Transmog sets
---------------------------------------------------------------------------

local function itemIDForSource(sourceID)
  if not (C_TransmogCollection and sourceID) then return nil end
  local info = try(C_TransmogCollection.GetSourceInfo, sourceID)
  return type(info) == "table" and info.itemID or nil
end

--- Item IDs in a transmog set, using whichever API this client has.
local function setItemIDs(setID)
  local sourceIDs = try(C_TransmogSets.GetAllSourceIDs, setID)
  if type(sourceIDs) ~= "table" then
    sourceIDs = {}
    local primary = try(C_TransmogSets.GetSetPrimaryAppearances, setID)
    for _, entry in ipairs(type(primary) == "table" and primary or {}) do
      -- Despite the name, appearanceID here is a source ID.
      sourceIDs[#sourceIDs + 1] = entry.appearanceID
    end
  end
  local itemIDs = {}
  for _, sourceID in ipairs(sourceIDs) do
    local itemID = itemIDForSource(sourceID)
    if itemID then itemIDs[#itemIDs + 1] = itemID end
  end
  return itemIDs
end

local SET_FIELDS = {
  "name", "label", "description", "classMask", "expansionID",
  "requiredFaction", "hiddenUntilCollected", "validForCharacter",
}

--- Every transmog set the client knows, with item IDs, or nil.
function Diagnostics:ReadTransmogSets()
  if not Compat.HasTransmogSets() then return nil end
  local sets = try(C_TransmogSets.GetAllSets)
  if type(sets) ~= "table" then return nil end
  local result = {}
  for _, set in ipairs(sets) do
    local entry = { setID = set.setID, items = setItemIDs(set.setID) }
    for _, field in ipairs(SET_FIELDS) do
      entry[field] = set[field]
    end
    result[#result + 1] = entry
  end
  return result
end

--- Names of the client's transmog sets that contain `itemID`.
local function setsContainingItem(itemID)
  local _, sourceID = Compat.GetItemAppearance(itemID)
  if not (sourceID and C_TransmogSets) then return nil end
  local setIDs = try(C_TransmogSets.GetSetsContainingSourceID, sourceID)
  if type(setIDs) ~= "table" then return nil end
  local names = {}
  for _, setID in ipairs(setIDs) do
    local info = try(C_TransmogSets.GetSetInfo, setID)
    names[#names + 1] = type(info) == "table" and info.name or ("#" .. tostring(setID))
  end
  return names
end

---------------------------------------------------------------------------
-- Encounter journal: instances and their entrances
---------------------------------------------------------------------------

local MAX_INSTANCES_PER_TIER = 100 -- guards the index loop on odd clients

--- Every instance in the encounter journal, or nil without the API.
function Diagnostics:ReadJournalInstances()
  if not (EJ_GetNumTiers and EJ_SelectTier and EJ_GetInstanceByIndex) then return nil end
  local result = {}
  for tier = 1, try(EJ_GetNumTiers) or 0 do
    try(EJ_SelectTier, tier)
    for _, isRaid in ipairs({ false, true }) do
      for index = 1, MAX_INSTANCES_PER_TIER do
        local journalInstanceID, name = try(EJ_GetInstanceByIndex, index, isRaid)
        if not journalInstanceID then break end
        result[#result + 1] = { journalInstanceID = journalInstanceID, name = name, raid = isRaid, tier = tier }
      end
    end
  end
  return result
end

--- Top of the map tree the player is in (the world or cosmic map).
local function rootMap()
  local mapID = try(C_Map.GetBestMapForUnit, "player")
  for _ = 1, 10 do
    local info = mapID and try(C_Map.GetMapInfo, mapID)
    if not (type(info) == "table" and info.parentMapID and info.parentMapID ~= 0) then break end
    mapID = info.parentMapID
  end
  return mapID
end

local MAP_TYPE_ZONE = 3 -- Enum.UIMapType.Zone

--- Every dungeon and raid entrance on every zone map, or nil without the API.
--- Entries: { mapID, zone, name, journalInstanceID, x, y } (x, y in 0-1).
function Diagnostics:ReadEntrances()
  if not (C_EncounterJournal and C_EncounterJournal.GetDungeonEntrancesForMap
      and C_Map and C_Map.GetMapChildrenInfo) then
    return nil
  end
  local root = rootMap()
  if not root then return nil end
  local maps = try(C_Map.GetMapChildrenInfo, root, nil, true)
  local result = {}
  for _, map in ipairs(type(maps) == "table" and maps or {}) do
    if map.mapType == nil or map.mapType == MAP_TYPE_ZONE then
      local entrances = try(C_EncounterJournal.GetDungeonEntrancesForMap, map.mapID)
      for _, entrance in ipairs(type(entrances) == "table" and entrances or {}) do
        local position = entrance.position or {}
        result[#result + 1] = {
          mapID = map.mapID, zone = map.name, name = entrance.name,
          journalInstanceID = entrance.journalInstanceID, x = position.x, y = position.y,
        }
      end
    end
  end
  return result
end

---------------------------------------------------------------------------
-- Probe
---------------------------------------------------------------------------

local function checkBuild()
  local version, build, _, interface = try(GetBuildInfo)
  if not version then return false, L.PROBE_UNKNOWN end
  local detail = L.PROBE_BUILD:format(version, tostring(build), tostring(interface))
  if interface ~= Diagnostics.EXPECTED_INTERFACE then
    return false, detail .. " " .. L.PROBE_BUILD_MISMATCH:format(Diagnostics.EXPECTED_INTERFACE)
  end
  return true, detail
end

local function checkCollection()
  if not Compat.HasTransmogCollection() then return false, L.PROBE_MISSING end
  local functions = {}
  for _, name in ipairs({ "PlayerHasTransmogByItemInfo", "PlayerHasTransmog", "GetItemInfo", "GetSourceInfo" }) do
    if C_TransmogCollection[name] then functions[#functions + 1] = name end
  end
  return true, table.concat(functions, ", ")
end

local function checkSets(sets)
  if not Compat.HasTransmogSets() then return false, L.PROBE_MISSING end
  if not sets then return false, L.PROBE_SETS_FAILED end
  local withItems = 0
  for _, set in ipairs(sets) do
    if #set.items > 0 then withItems = withItems + 1 end
  end
  local detail = L.PROBE_SETS:format(#sets, withItems)
  if sets[1] then
    detail = detail .. " " .. L.PROBE_SETS_SAMPLE:format(tostring(sets[1].name), #sets[1].items)
  end
  return #sets > 0 and withItems > 0, detail
end

--- Is the first catalogue item in one of the client's sets?
local function checkCatalogueInSets()
  local outfit = ns.Data.Outfits[1]
  local item = outfit and outfit.items[1]
  if not item then return nil, L.PROBE_UNKNOWN end
  if not Compat.HasTransmogSets() then return nil, L.PROBE_CROSS_SKIPPED end
  local names = setsContainingItem(item.id)
  if not names then return false, L.PROBE_CROSS_UNKNOWN:format(item.id) end
  if #names == 0 then return false, L.PROBE_CROSS_NONE:format(item.id, outfit.name) end
  return true, L.PROBE_CROSS:format(item.id, table.concat(names, ", "))
end

--- Can the client name an item set? Uses Battlegear of Valor (189).
local function checkSetNames()
  local name = Compat.GetItemSetName(189)
  if not name then return false, L.PROBE_SET_NAMES_NONE end
  return true, L.PROBE_SET_NAMES:format(name)
end

local function checkMapArt()
  if not (C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then
    return false, L.PROBE_MISSING
  end
  local mapID = try(C_Map.GetBestMapForUnit, "player")
  if not mapID then return nil, L.PROBE_MAP_NOWHERE end
  local info = try(C_Map.GetMapInfo, mapID)
  local name = type(info) == "table" and info.name or "?"
  local layers = try(C_Map.GetMapArtLayers, mapID)
  local textures = try(C_Map.GetMapArtLayerTextures, mapID, 1)
  local layerCount = type(layers) == "table" and #layers or 0
  local textureCount = type(textures) == "table" and #textures or 0
  return textureCount > 0, L.PROBE_MAP:format(name, mapID, layerCount, textureCount)
end

local function checkEncounterJournal()
  local found = {}
  if C_EncounterJournal then found[#found + 1] = "C_EncounterJournal" end
  if EJ_GetInstanceInfo then found[#found + 1] = "EJ_GetInstanceInfo" end
  if #found == 0 then return false, L.PROBE_MISSING end
  return true, table.concat(found, ", ")
end

local function checkJournalInstances(instances)
  if not instances then return false, L.PROBE_MISSING end
  return #instances > 0, L.PROBE_INSTANCES:format(#instances)
end

local function checkEntrances(entrances)
  if not entrances then return false, L.PROBE_MISSING end
  local zones = {}
  local zoneCount = 0
  for _, entrance in ipairs(entrances) do
    if not zones[entrance.mapID] then
      zones[entrance.mapID] = true
      zoneCount = zoneCount + 1
    end
  end
  return #entrances > 0, L.PROBE_ENTRANCES:format(#entrances, zoneCount)
end

local function checkEvents()
  if not (C_EventUtils and C_EventUtils.IsEventValid) then
    return nil, L.PROBE_EVENTS_UNCHECKED
  end
  local missing = {}
  for _, event in ipairs(Diagnostics.EVENTS) do
    if not C_EventUtils.IsEventValid(event) then missing[#missing + 1] = event end
  end
  if #missing == 0 then return true, L.PROBE_EVENTS_ALL:format(#Diagnostics.EVENTS) end
  return false, L.PROBE_EVENTS_MISSING:format(table.concat(missing, ", "))
end

local function checkTooltips()
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall then
    return true, L.PROBE_TOOLTIP_MODERN
  end
  return true, L.PROBE_TOOLTIP_LEGACY
end

--- Runs every check. Returns { { key, label, ok, detail } }, where ok is
--- true, false, or nil for "information only". Saves the results, every
--- transmog set with its item IDs, and the encounter journal's instances
--- and entrances (whichever the client has).
function Diagnostics:Probe()
  local sets = self:ReadTransmogSets()
  local instances = self:ReadJournalInstances()
  local entrances = self:ReadEntrances()
  local checks = {
    { "build", L.PROBE_LABEL_BUILD, checkBuild },
    { "collection", L.PROBE_LABEL_COLLECTION, checkCollection },
    { "sets", L.PROBE_LABEL_SETS, function() return checkSets(sets) end },
    { "catalogue", L.PROBE_LABEL_CATALOGUE, checkCatalogueInSets },
    { "setNames", L.PROBE_LABEL_SET_NAMES, checkSetNames },
    { "mapArt", L.PROBE_LABEL_MAP, checkMapArt },
    { "journal", L.PROBE_LABEL_JOURNAL, checkEncounterJournal },
    { "instances", L.PROBE_LABEL_INSTANCES, function() return checkJournalInstances(instances) end },
    { "entrances", L.PROBE_LABEL_ENTRANCES, function() return checkEntrances(entrances) end },
    { "events", L.PROBE_LABEL_EVENTS, checkEvents },
    { "tooltips", L.PROBE_LABEL_TOOLTIPS, checkTooltips },
  }
  local results = {}
  for _, check in ipairs(checks) do
    local ok, detail = check[3]()
    results[#results + 1] = { key = check[1], label = check[2], ok = ok, detail = detail }
  end

  local saved = ns.db.diagnostics
  saved.probe = { at = time(), results = results }
  saved.sets = sets
  saved.instances = instances
  saved.entrances = entrances
  return results
end

---------------------------------------------------------------------------
-- Validate
---------------------------------------------------------------------------

--- nil when the item is in `itemSet` (or not loaded yet: counted in
--- report.unchecked), else the problem text.
local function checkItemSet(item, itemSet, report)
  if not Compat.GetItemInfo(item.id) then
    report.unchecked = report.unchecked + 1
    return nil
  end
  local setID = select(16, Compat.GetItemInfo(item.id))
  if setID == itemSet then return nil end
  return L.VALIDATE_ITEM_SET:format(itemSet, setID and tostring(setID) or L.VALIDATE_NO_SET)
end

local function checkItem(item, outfit, report)
  if not Compat.DoesItemExist(item.id) then return L.VALIDATE_MISSING end
  local _, _, _, equipLoc = Compat.GetItemInfoInstant(item.id)
  if not equipLoc then return L.VALIDATE_MISSING end
  local slot = ns.Data.Slots.FromEquipLoc(equipLoc)
  if slot ~= item.slot then
    local actual = slot and ns.Data.Slots.Label(slot) or equipLoc
    return L.VALIDATE_SLOT:format(actual)
  end
  if C_TransmogCollection and C_TransmogCollection.GetItemInfo and not Compat.GetItemAppearance(item.id) then
    return L.VALIDATE_NO_APPEARANCE
  end
  -- Cloaks count as cloth for every class, and shirts have no armor type.
  local armor = outfit.armor and item.slot ~= "BACK" and Compat.GetArmorType(item.id)
  if armor and armor ~= outfit.armor then
    return L.VALIDATE_ARMOR:format(L["ARMOR_" .. outfit.armor], L["ARMOR_" .. armor])
  end
  -- Names in the data are English, so only English clients can compare.
  local clientName = item.name and GetLocale():sub(1, 2) == "en" and Compat.GetItemInfo(item.id)
  if clientName and clientName ~= item.name then
    return L.VALIDATE_NAME:format(item.name, clientName)
  end
  if outfit.itemSet then
    return checkItemSet(item, outfit.itemSet, report)
  end
  return nil
end

--- Checks every built-in catalogue item against the client, once their
--- info has loaded (item sets need the full item info). Pieces missing
--- from outfits not released yet (raids not open) are counted in
--- `notReleased`, not reported as problems: the client often ships them
--- only when the raid opens. Calls onDone(report): { checked, outfits,
--- unchecked, notReleased, problems = { { outfit, itemID, slot, problem } } }.
function Diagnostics:Validate(onDone)
  local itemIDs = {}
  for _, outfit in ipairs(ns.Data.Outfits) do
    for _, item in ipairs(outfit.items) do
      itemIDs[#itemIDs + 1] = item.id
    end
  end

  ns.Items:Load(itemIDs, function()
    local report = { checked = 0, outfits = 0, unchecked = 0, notReleased = 0, problems = {} }
    for _, outfit in ipairs(ns.Data.Outfits) do
      report.outfits = report.outfits + 1
      local released = ns.Outfits:GetStatus(outfit) == "live"
      for _, item in ipairs(outfit.items) do
        report.checked = report.checked + 1
        local problem = checkItem(item, outfit, report)
        if problem == L.VALIDATE_MISSING and not released then
          report.notReleased = report.notReleased + 1
        elseif problem then
          report.problems[#report.problems + 1] = {
            outfit = outfit.id, itemID = item.id, slot = item.slot, problem = problem,
          }
        end
      end
    end
    report.at = time()
    ns.db.diagnostics.validate = report
    if onDone then onDone(report) end
  end)
end

function Diagnostics:ForgetAll()
  wipe(ns.db.diagnostics)
end

---------------------------------------------------------------------------
-- Chat output (slash commands)
---------------------------------------------------------------------------

local function statusText(ok)
  if ok == true then return ICON_YES .. " " .. Util.Colorize(L.PROBE_YES, "ff40c040") end
  if ok == false then return ICON_NO .. " " .. Util.Colorize(L.PROBE_NO, "ffe05050") end
  return ICON_INFO .. " " .. Util.Colorize(L.PROBE_INFO, "ffc0c0c0")
end

function Diagnostics:PrintProbe()
  Util.Print(L.PROBE_HEADER)
  for _, result in ipairs(self:Probe()) do
    Util.Print("%s %s: %s", statusText(result.ok), result.label, result.detail or "")
  end
  Util.Print(L.DIAGNOSTICS_SAVED)
end

local function printValidateReport(report)
  local count = #report.problems
  Util.Print(L.VALIDATE_SUMMARY, report.checked, report.outfits, count)
  for index, problem in ipairs(report.problems) do
    if index > MAX_PROBLEMS_IN_CHAT then
      Util.Print(L.VALIDATE_MORE, count - MAX_PROBLEMS_IN_CHAT)
      break
    end
    local outfit = ns.Outfits:Get(problem.outfit)
    Util.Print("%s %s · %s · %d: %s", statusText(false), outfit and outfit.name or problem.outfit,
      ns.Data.Slots.Label(problem.slot), problem.itemID, problem.problem)
  end
  if count == 0 then
    Util.Print("%s %s", statusText(true), L.VALIDATE_ALL_OK)
  end
  if report.notReleased > 0 then
    Util.Print("%s %s", statusText(nil), L.VALIDATE_NOT_RELEASED:format(report.notReleased))
  end
  if report.unchecked > 0 then
    Util.Print("%s %s", statusText(nil), L.VALIDATE_UNCHECKED:format(report.unchecked))
  end
  Util.Print(L.DIAGNOSTICS_SAVED)
end

function Diagnostics:PrintValidate()
  Util.Print(L.VALIDATE_LOADING)
  self:Validate(printValidateReport)
end
