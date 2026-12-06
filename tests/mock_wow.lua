--[[
  Minimal fake WoW client for running Mogtrail outside the game.

  It is NOT a faithful emulation: frames accept any method call, and only
  the behaviour Mogtrail relies on (scripts, sizes, text, checked state,
  visibility) is modelled. It exists to catch nil-access and logic errors
  in load order, saved variables, services and UI construction.
]]
local Mock = { events = {}, frames = {}, printed = {}, timers = {} }

function wipe(t) for k in pairs(t) do t[k] = nil end return t end
tinsert = table.insert
time = os.time
function strsplit(sep, text)
  local parts = {}
  for part in (text .. sep):gmatch("(.-)" .. sep:gsub("%p", "%%%0")) do parts[#parts + 1] = part end
  return unpack(parts)
end
-- Errors the addon reports instead of raising (event handlers, messages,
-- modules). run.lua fails the test that caused them.
Mock.errors = {}
function geterrorhandler()
  return function(err) table.insert(Mock.errors, debug.traceback(tostring(err), 2)) end
end

---------------------------------------------------------------------------
-- Frames
---------------------------------------------------------------------------
local FrameMethods = {}
local NOT_METHODS = { TitleText = true, Text = true, text = true, editBox = true, EditBox = true }
FrameMethods.__index = function(self, key)
  local method = FrameMethods[key]
  if method then return method end
  -- Template child keys (frame.TitleText, check.Text...) are absent here.
  if NOT_METHODS[key] or key:sub(1, 1) == "_" then return nil end
  -- Any other widget API call is accepted and ignored.
  return function() end
end

local function newFrame(kind, name, parent)
  local frame = setmetatable({
    _kind = kind, _name = name, _parent = parent, _scripts = {}, _hooks = {},
    _shown = true, _width = 0, _height = 0, _text = "", _checked = false,
    _value = 0, _min = 0, _max = 0, _enabled = true,
  }, FrameMethods)
  Mock.frames[#Mock.frames + 1] = frame
  return frame
end

function FrameMethods:SetScript(event, fn) self._scripts[event] = fn end
function FrameMethods:GetScript(event) return self._scripts[event] end
function FrameMethods:HookScript(event, fn)
  self._hooks[event] = self._hooks[event] or {}
  table.insert(self._hooks[event], fn)
end
function FrameMethods:RunScript(event, ...)
  if self._scripts[event] then self._scripts[event](self, ...) end
  for _, fn in ipairs(self._hooks[event] or {}) do fn(self, ...) end
end
function FrameMethods:Show()
  local was = self._shown
  self._shown = true
  if not was then self:RunScript("OnShow") end
end
function FrameMethods:Hide()
  local was = self._shown
  self._shown = false
  if was then self:RunScript("OnHide") end
end
function FrameMethods:SetShown(shown) if shown then self:Show() else self:Hide() end end
function FrameMethods:IsShown() return self._shown end
function FrameMethods:IsVisible()
  if not self._shown then return false end
  if self._parent and self._parent.IsVisible then return self._parent:IsVisible() end
  return true
end
function FrameMethods:SetSize(w, h) self._width, self._height = w, h end
function FrameMethods:SetWidth(w) self._width = w end
function FrameMethods:SetHeight(h) self._height = h end
function FrameMethods:GetWidth() return self._width > 0 and self._width or 300 end
function FrameMethods:GetHeight() return self._height > 0 and self._height or 400 end
function FrameMethods:GetCenter() return 100, 100 end
function FrameMethods:GetEffectiveScale() return 1 end
function FrameMethods:SetScale(scale) self._scale = scale end
function FrameMethods:GetScale() return self._scale or 1 end
function FrameMethods:SetFacing(facing) self._facing = facing end
function FrameMethods:GetName() return self._name end
function FrameMethods:GetParent() return self._parent end
function FrameMethods:SetText(text) self._text = text or "" end
function FrameMethods:GetText() return self._text end
function FrameMethods:Insert(text) self._text = self._text .. text end
function FrameMethods:GetStringWidth() return #self._text * 6 end
function FrameMethods:SetAlpha(alpha) self._alpha = alpha end
function FrameMethods:GetAlpha() return self._alpha or 1 end
function FrameMethods:LockHighlight() self._highlightLocked = true end
function FrameMethods:UnlockHighlight() self._highlightLocked = false end
function FrameMethods:SetChecked(checked) self._checked = checked and true or false end
function FrameMethods:GetChecked() return self._checked end
function FrameMethods:SetEnabled(enabled) self._enabled = enabled end
function FrameMethods:Enable() self._enabled = true end
function FrameMethods:Disable() self._enabled = false end
function FrameMethods:IsEnabled() return self._enabled end
function FrameMethods:SetMinMaxValues(min, max) self._min, self._max = min, max end
function FrameMethods:SetValue(value)
  value = math.max(self._min, math.min(self._max, value))
  if value ~= self._value then
    self._value = value
    self:RunScript("OnValueChanged", value)
  end
end
function FrameMethods:GetValue() return self._value end
function FrameMethods:CreateTexture() return newFrame("Texture", nil, self) end
function FrameMethods:CreateFontString() return newFrame("FontString", nil, self) end
function FrameMethods:CreateMaskTexture() return newFrame("MaskTexture", nil, self) end
function FrameMethods:AddMaskTexture(mask)
  self._masks = self._masks or {}
  table.insert(self._masks, mask)
end
function FrameMethods:RegisterEvent(event)
  Mock.events[event] = Mock.events[event] or {}
  table.insert(Mock.events[event], self)
end
function FrameMethods:GetItem() return nil, self._itemLink end
-- A path whose backslashes were lost ("InterfaceDialogFrame...") loads
-- nothing in game and fails silently there, so fail loudly here.
local function checkTexturePath(path)
  if type(path) == "string" and path:match("^Interface%a") then
    error("texture path lost its backslashes: " .. path, 3)
  end
end
function FrameMethods:SetTexture(path) checkTexturePath(path) self._texture = path end
function FrameMethods:GetTexture() return self._texture end
function FrameMethods:SetVertexColor(r, g, b, a) self._vertex = { r, g, b, a or 1 } end
function FrameMethods:GetVertexColor()
  local color = self._vertex or { 1, 1, 1, 1 }
  return color[1], color[2], color[3], color[4]
end
function FrameMethods:SetNormalTexture(path) checkTexturePath(path) end
function FrameMethods:SetCheckedTexture(path) checkTexturePath(path) end

-- DressUpModel: SetUnit loads asynchronously; TryOn before the load
-- finishes is dropped, like in the client. Mock.FinishModelLoad() ends it.
local ModelMethods = {}
function ModelMethods:SetUnit(unit)
  self._unit, self._loaded, self._worn, self._enchants = unit, false, {}, {}
  Mock.modelLoads = (Mock.modelLoads or 0) + 1
end
function ModelMethods:TryOn(link)
  if not self._loaded then return end
  local id, enchant = link:match("item:(%d+):?(%d*)")
  self._worn[tonumber(id)] = true
  self._enchants[tonumber(id)] = tonumber(enchant)
end
function ModelMethods:Undress() self._worn, self._enchants, self._dressed = {}, {}, false end
-- With Mock.dressFiresModelLoaded, Dress reloads the loaded model and fires
-- OnModelLoaded before returning, as the WoW Forever client does.
function ModelMethods:Dress()
  self._dressed = true
  Mock.dressCalls = (Mock.dressCalls or 0) + 1
  if Mock.dressFiresModelLoaded and self._loaded then self:RunScript("OnModelLoaded") end
end
function ModelMethods:HasScript(script) return script == "OnModelLoaded" end

function Mock.FinishModelLoad(model, fireScript)
  model._loaded = true
  if fireScript ~= false then model:RunScript("OnModelLoaded") end
end

function Mock.Worn(model)
  local count = 0
  for _ in pairs(model._worn or {}) do count = count + 1 end
  return count
end

function CreateFrame(kind, name, parent, _template)
  local frame = newFrame(kind, name, parent)
  frame._shown = not (kind == "Frame" and name ~= nil) -- named windows start hidden in practice
  if name then _G[name] = frame end
  if kind == "DressUpModel" then
    for method, fn in pairs(ModelMethods) do rawset(frame, method, fn) end
  end
  return frame
end

UIParent = newFrame("Frame", "UIParent")
Minimap = newFrame("Minimap", "Minimap")
DEFAULT_CHAT_FRAME = newFrame("ScrollingMessageFrame")
function DEFAULT_CHAT_FRAME:AddMessage(text) table.insert(Mock.printed, text) end
GameTooltip = newFrame("GameTooltip", "GameTooltip")
GameTooltip._lines = {}
function GameTooltip:AddLine(text) table.insert(self._lines, text) end
function GameTooltip:AddDoubleLine(left, right) table.insert(self._lines, left .. "\t" .. right) end
ItemRefTooltip = newFrame("GameTooltip", "ItemRefTooltip")
function GameTooltip_Hide() GameTooltip:Hide() end
UISpecialFrames = {}
StaticPopupDialogs = {}
SlashCmdList = {}
function Mixin(target, ...)
  for i = 1, select("#", ...) do
    for k, v in pairs((select(i, ...))) do target[k] = v end
  end
  return target
end
SOUNDKIT = setmetatable({}, { __index = function() return 0 end })
function PlaySound() end

---------------------------------------------------------------------------
-- Game API
---------------------------------------------------------------------------
Mock.collected = {}   -- [itemID] = true
Mock.bags = {}        -- [itemID] = count
Mock.unknownItems = {} -- [itemID] = true -> client rejects it

local function idOf(item)
  if type(item) == "number" then return item end
  return tonumber(tostring(item):match("item:(%d+)"))
end

Mock.equipLocs = {} -- [itemID] = "INVTYPE_..." overrides the default below

local SLOT_BY_RANGE = { "INVTYPE_HEAD", "INVTYPE_CHEST", "INVTYPE_LEGS" }
local function equipLocOf(itemID)
  if Mock.equipLocs[itemID] then return Mock.equipLocs[itemID] end
  if itemID == 99999 then return "INVTYPE_FINGER" end -- a ring: no appearance
  return SLOT_BY_RANGE[(itemID % 3) + 1]
end

Mock.itemSets = {} -- [itemID] = item set ID (GetItemInfo's 16th return)
Mock.itemNames = {} -- [itemID] = name; default "Item <id>"
Mock.itemArmor = {} -- [itemID] = armor subclass (1 cloth, 2 leather, 3 mail, 4 plate)
Mock.setNames = {} -- [setID] = item set name

function GetItemInfo(item)
  local id = idOf(item)
  if not id or Mock.unknownItems[id] then return nil end
  local link = ("|cffa335ee|Hitem:%d::::::::60:::::|h[Item %d]|h|r"):format(id, id)
  -- name, link, quality, ilvl, minLevel, type, subType, stack, equipLoc,
  -- icon, sellPrice, classID, subclassID, bindType, expansionID, setID
  return Mock.itemNames[id] or ("Item " .. id), link, 3, 60, 58, "Armor", "Plate", 1, equipLocOf(id), 1000 + id,
    0, 4, 4, 1, 0, Mock.itemSets[id]
end
function GetItemInfoInstant(item)
  local id = idOf(item)
  if not id then return nil end
  local subclass = Mock.itemArmor[id] -- armor subclass: 1 cloth .. 4 plate
  return id, "Armor", "Plate", equipLocOf(id), 1000 + id, subclass and 4, subclass
end
function GetItemCount(itemID) return Mock.bags[itemID] or 0 end
C_Item = {
  DoesItemExistByID = function(id) return not Mock.unknownItems[id] end,
  GetItemSetInfo = function(setID) return Mock.setNames[setID] end,
}
Item = {}
function Item:CreateFromItemID(id)
  return { ContinueOnItemLoad = function(_, callback) callback() end, id = id }
end

-- Timers run at once unless a test sets Mock.deferTimers; then
-- Mock.RunTimers() runs the queued ones.
Mock.timers = {}
C_Timer = {
  After = function(_, fn)
    if Mock.deferTimers then table.insert(Mock.timers, fn) else fn() end
  end,
}
function Mock.RunTimers()
  local queued = Mock.timers
  Mock.timers = {}
  for _, fn in ipairs(queued) do fn() end
end
C_TransmogCollection = {
  PlayerHasTransmogByItemInfo = function(link) return Mock.collected[idOf(link)] == true end,
}
C_EventUtils = { IsEventValid = function() return true end }
C_AddOns = {
  GetAddOnMetadata = function(_, field) return field == "Version" and "0.1.0-test" or nil end,
  IsAddOnLoaded = function() return false end,
}
Mock.waypoints = {}
Mock.position = { mapID = 1429, x = 0.42, y = 0.65 } -- the player, outdoors
C_Map = {
  GetBestMapForUnit = function() return Mock.position.mapID end,
  GetPlayerMapPosition = function()
    return { GetXY = function() return Mock.position.x, Mock.position.y end }
  end,
  CanSetUserWaypointOnMap = function() return true end,
  SetUserWaypoint = function(point) table.insert(Mock.waypoints, point) end,
}
UiMapPoint = { CreateFromCoordinates = function(mapID, x, y) return { mapID = mapID, x = x, y = y } end }
C_SuperTrack = { SetSuperTrackedUserWaypoint = function() end }
Mock.tooltipPostCalls = {}
TooltipDataProcessor = {
  AddTooltipPostCall = function(_, fn) table.insert(Mock.tooltipPostCalls, fn) end,
}
Enum = { TooltipDataType = { Item = 0 } }

function GetBuildInfo() return "1.16.0", "60000", "Nov 1 2026", 16001 end
function GetLocale() return "enUS" end
-- The game's date(); "today" is fixed so date-based tests never expire.
Mock.today = os.time({ year = 2026, month = 11, day = 27, hour = 12 })
function date(format, when) return os.date(format, when or Mock.today) end
Mock.playerClass = "WARRIOR" -- class token UnitClass("player") returns
function UnitClass()
  local token = Mock.playerClass
  return token:sub(1, 1) .. token:sub(2):lower(), token
end
-- Secret values, as unit APIs return them in Forever dungeons: Mock.Secret()
-- makes a proxy that errors on concatenation and indexing, keeps itself
-- through tostring (so table.concat fails as in game) and issecretvalue sees.
-- Lua 5.1 cannot make `proxy == "string"` error, so tests check state.
local secrets = setmetatable({}, { __mode = "k" })
function Mock.Secret()
  local proxy = newproxy(true)
  local meta = getmetatable(proxy)
  meta.__concat = function() error("attempt to concatenate a secret value", 2) end
  meta.__index = function() error("attempt to index a secret value", 2) end
  meta.__tostring = function(self) return self end
  secrets[proxy] = true
  return proxy
end
function issecretvalue(value) return secrets[value] == true end

Mock.units = {}
function UnitGUID(unit) return Mock.units[unit] and Mock.units[unit].guid end
function UnitName(unit) return Mock.units[unit] and Mock.units[unit].name end
function UnitIsPlayer(unit) return (Mock.units[unit] and Mock.units[unit].isPlayer) or false end
function UnitClassification(unit) return Mock.units[unit] and (Mock.units[unit].classification or "normal") end
Mock.zone, Mock.inInstance = "Elwynn Forest", false
function GetRealZoneText() return Mock.zone end
function IsInInstance()
  if not Mock.inInstance then return false, "none" end
  return true, Mock.instanceType or "party"
end
function GetInstanceInfo()
  if not Mock.inInstance then return GetRealZoneText(), "none", 0, "", 0, 0, false, 0 end
  return Mock.zone, Mock.instanceType or "party", 1, "Normal", 5, 0, false, Mock.instanceID or 0
end
Mock.clock = 1000
function GetTime() return Mock.clock end
function IsShiftKeyDown() return false end
function IsControlKeyDown() return false end
function HandleModifiedItemClick() return false end
function GetCursorPosition() return 0, 0 end
function GetCoinTextureString(copper) return copper .. "c" end

Mock.loot = {} -- { { link, guid } }
function GetNumLootItems() return #Mock.loot end
function GetLootSlotLink(slot) return Mock.loot[slot] and Mock.loot[slot].link end
function GetLootSourceInfo(slot) return Mock.loot[slot] and Mock.loot[slot].guid, 1 end
Mock.merchant = {}
function GetMerchantNumItems() return #Mock.merchant end
function GetMerchantItemLink(i) return Mock.merchant[i] and Mock.merchant[i].link end
C_MerchantFrame = { GetItemInfo = function(i) return { price = Mock.merchant[i].price } end }
Mock.questTitle = "The Test Quest"
Mock.questRewards = {} -- item links
function GetTitleText() return Mock.questTitle end
function GetNumQuestChoices() return 0 end
function GetNumQuestRewards() return #Mock.questRewards end
function GetQuestItemLink(kind, index) return kind == "reward" and Mock.questRewards[index] or nil end

ITEM_QUALITY_COLORS = setmetatable({}, {
  __index = function() return { r = 1, g = 1, b = 1, hex = "|cffffffff" } end,
})
LOCALIZED_CLASS_NAMES_MALE = setmetatable({}, { __index = function(_, k) return k:sub(1, 1) .. k:sub(2):lower() end })
RAID_CLASS_COLORS = setmetatable({}, {
  __index = function() return { r = 1, g = 1, b = 1, colorStr = "ffffffff" } end,
})
SAVE, CANCEL, DELETE, YES = "Save", "Cancel", "Delete", "Yes"

---------------------------------------------------------------------------
-- Helpers for tests
---------------------------------------------------------------------------
function Mock.FireEvent(event, ...)
  for _, frame in ipairs(Mock.events[event] or {}) do
    frame:RunScript("OnEvent", event, ...)
  end
end

function Mock.ItemLink(id)
  return (select(2, GetItemInfo(id)))
end

--- Loads every file listed in a .toc, passing (addonName, ns) like WoW.
function Mock.LoadAddon(root, tocName)
  local ns = {}
  for line in io.lines(root .. "/" .. tocName .. ".toc") do
    if line ~= "" and not line:match("^#") then
      local path = root .. "/" .. line:gsub("\\", "/")
      local chunk = assert(loadfile(path))
      chunk(tocName, ns)
    end
  end
  return ns
end

return Mock
