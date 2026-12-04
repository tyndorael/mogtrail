--[[
  Mogtrail - bootstrap.

  Owns the shared namespace (`ns`), a tiny module system, the game-event
  dispatcher, an internal message bus and the saved-variables lifecycle.
  Every other file receives `ns` through the `...` vararg, so the addon
  exposes only one deliberate global table: `Mogtrail`.
]]
local addonName, ns = ...

ns.name = addonName
ns.Data = {}
ns.UI = {}

local GetAddOnMetadata = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
ns.version = GetAddOnMetadata(addonName, "Version") or "dev"

---------------------------------------------------------------------------
-- Modules
---------------------------------------------------------------------------
-- A module is a plain table with optional `OnInitialize` (saved variables
-- are ready) and `OnEnable` (player is in the world) methods.

local moduleOrder = {}

function ns:NewModule(name)
  assert(self[name] == nil, "Mogtrail: module name already used: " .. name)
  local module = { name = name }
  self[name] = module
  moduleOrder[#moduleOrder + 1] = module
  return module
end

-- Runs fn(...) and reports an error to the game's handler instead of
-- raising it, so one broken module cannot stop the others.
-- (Lua 5.1's xpcall passes no arguments on, hence the closure.)
local function safeCall(fn, ...)
  local count, args = select("#", ...), { ... }
  xpcall(function() fn(unpack(args, 1, count)) end, geterrorhandler())
end

local function callModules(method)
  for _, module in ipairs(moduleOrder) do
    if module[method] then safeCall(module[method], module) end
  end
end

---------------------------------------------------------------------------
-- Game events
---------------------------------------------------------------------------
local eventFrame = CreateFrame("Frame")
local eventHandlers = {}

local function isEventValid(event)
  if C_EventUtils and C_EventUtils.IsEventValid then
    return C_EventUtils.IsEventValid(event)
  end
  return true
end

--- Registers `handler(event, ...)` for a game event.
--- Returns false (instead of erroring) when the client does not know the
--- event, so optional features degrade gracefully on WoW Forever.
function ns:RegisterEvent(event, handler)
  if not isEventValid(event) then
    return false
  end
  local handlers = eventHandlers[event]
  if not handlers then
    if not pcall(eventFrame.RegisterEvent, eventFrame, event) then
      return false
    end
    handlers = {}
    eventHandlers[event] = handlers
  end
  handlers[#handlers + 1] = handler
  return true
end

eventFrame:SetScript("OnEvent", function(_, event, ...)
  local handlers = eventHandlers[event]
  if not handlers then return end
  for i = 1, #handlers do
    safeCall(handlers[i], event, ...)
  end
end)

---------------------------------------------------------------------------
-- Internal messages (decouple services from UI)
---------------------------------------------------------------------------
local listeners = {}
local pendingMessages = {}

function ns:On(message, callback)
  local list = listeners[message]
  if not list then
    list = {}
    listeners[message] = list
  end
  list[#list + 1] = callback
end

function ns:Fire(message, ...)
  local list = listeners[message]
  if not list then return end
  for i = 1, #list do
    safeCall(list[i], ...)
  end
end

--- Fires `message` once after `delay` seconds, collapsing bursts
--- (e.g. twenty BAG_UPDATE events become one refresh).
function ns:FireDebounced(message, delay)
  if pendingMessages[message] then return end
  pendingMessages[message] = true
  C_Timer.After(delay or 0.2, function()
    pendingMessages[message] = nil
    ns:Fire(message)
  end)
end

---------------------------------------------------------------------------
-- Saved variables
---------------------------------------------------------------------------
local DB_VERSION = 2

local DEFAULTS = {
  version = DB_VERSION,
  settings = {
    showMinimapButton = true,
    minimapAngle = 215,
    learnSources = true,
    tooltipSources = true,
    autoTryOn = true,
  },
  ui = {
    -- armor (nil = any) is also kept here.
    filters = { myClass = true, missing = false, hideUnavailable = false },
    -- also theme / event / place / slot: the one opened in that mode, and
    -- twoHanded: the kind of weapon Enchants shows
    browse = { mode = "sets" },
    collapsed = {},             -- [groupKey] = true for folded list groups
    glowWeapon = {},            -- oneHanded / twoHanded = itemID chosen in Enchants
    mixMode = false,
    undressed = false,
    -- point, relativePoint, x, y, width, height, scale; unset = default.
    window = {},
  },
  favorites = {},      -- [outfitID] = true
  customOutfits = {},  -- array of { id, name, items = { { id, slot } } }
  nextCustomID = 1,
  learned = {},        -- [itemID] = { [key] = sourceEntry }
  learnedSets = {},    -- [setID] = { name, armor, items = { [slot] = itemID } } (Services/ItemSets.lua)
  diagnostics = {},    -- last /mogtrail probe and validate results
  entrances = {},      -- [instanceName] = { [spotKey] = entrance } (Services/Entrances.lua)
}

-- [targetVersion] = function(db) ... end. Add one per schema change.
local MIGRATIONS = {
  -- Version 1 stored whoever shared a quest as its giver, at the player's own
  -- position. Player names are one word, so quest entries with a one-word
  -- giver go; a real NPC among them is learned again at the next visit.
  [2] = function(db)
    if type(db.learned) ~= "table" then return end
    for itemID, entries in pairs(db.learned) do
      for key, entry in pairs(entries) do
        if entry.kind == "quest" and entry.npc and not entry.npc:find(" ", 1, true) then
          entries[key] = nil
        end
      end
      if next(entries) == nil then db.learned[itemID] = nil end
    end
  end,
}

--- Fills in what is missing, and replaces values of the wrong type.
local function applyDefaults(target, defaults)
  for key, value in pairs(defaults) do
    if type(target[key]) ~= type(value) then
      target[key] = type(value) == "table" and {} or value
    end
    if type(value) == "table" then
      applyDefaults(target[key], value)
    end
  end
end

local function migrate(db)
  local from = tonumber(db.version) or DB_VERSION
  for version = from + 1, DB_VERSION do
    if MIGRATIONS[version] then
      safeCall(MIGRATIONS[version], db)
    end
  end
  -- Data from a newer Mogtrail keeps its version, or updating again would
  -- migrate it a second time.
  db.version = math.max(from, DB_VERSION)
end

---------------------------------------------------------------------------
-- Lifecycle
---------------------------------------------------------------------------
ns:RegisterEvent("ADDON_LOADED", function(_, loadedName)
  if loadedName ~= addonName then return end
  if type(MogtrailDB) ~= "table" then MogtrailDB = {} end
  migrate(MogtrailDB)
  applyDefaults(MogtrailDB, DEFAULTS)
  ns.db = MogtrailDB
  callModules("OnInitialize")
end)

ns:RegisterEvent("PLAYER_LOGIN", function()
  callModules("OnEnable")
end)

---------------------------------------------------------------------------
-- Public API (the only global table this addon creates)
---------------------------------------------------------------------------
Mogtrail = {
  version = ns.version,
  Toggle = function() ns.UI.MainFrame:Toggle() end,
  Show = function() ns.UI.MainFrame:Show() end,
  Hide = function() ns.UI.MainFrame:Hide() end,
}

-- Retail-style AddOn compartment menu (ignored by clients without it).
function Mogtrail_OnAddonCompartmentClick()
  Mogtrail.Toggle()
end
