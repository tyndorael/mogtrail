--[[
  Mogtrail - small pure helpers shared by services and UI.
]]
local _, ns = ...

local Util = {}
ns.Util = Util

Util.BRAND_HEX = "fff5b53f" -- saffron, as UI.COLORS.brand

function Util.Colorize(text, hex)
  return "|c" .. hex .. tostring(text) .. "|r"
end

function Util.Print(message, ...)
  if select("#", ...) > 0 then
    message = message:format(...)
  end
  DEFAULT_CHAT_FRAME:AddMessage(Util.Colorize("Mogtrail", Util.BRAND_HEX) .. ": " .. message)
end

function Util.Trim(text)
  text = (text or ""):gsub("^%s+", "")
  text = text:gsub("%s+$", "")
  return text
end

--- Lower-cased, trimmed text for case-insensitive search.
function Util.Normalize(text)
  return Util.Trim(text):lower()
end

--- Plain (non-pattern) substring match on an already normalized needle.
function Util.Matches(haystack, needle)
  return haystack ~= nil and haystack:lower():find(needle, 1, true) ~= nil
end

--- True when two names are the same place. The client calls a dungeon
--- "Deadmines" or "The Deadmines" depending on who asks, so "The" is ignored.
function Util.SamePlace(a, b)
  if not (a and b) then return false end
  return (a:lower():gsub("^the ", "")) == (b:lower():gsub("^the ", ""))
end

--- Item ID in a link; nil for anything else, secrets included.
function Util.ItemIDFromLink(link)
  link = ns.Compat.Plain(link)
  if type(link) ~= "string" then return nil end
  local itemID = link:match("item:(%d+)")
  return itemID and tonumber(itemID)
end

function Util.ClassName(classToken)
  if not classToken then return nil end
  return (LOCALIZED_CLASS_NAMES_MALE and LOCALIZED_CLASS_NAMES_MALE[classToken]) or classToken
end

--- Class name wrapped in its class colour.
function Util.ClassText(classToken)
  local name = Util.ClassName(classToken)
  local color = RAID_CLASS_COLORS and RAID_CLASS_COLORS[classToken]
  if not (name and color) then return name end
  local hex = color.colorStr or ("ff%02x%02x%02x"):format(color.r * 255, color.g * 255, color.b * 255)
  return Util.Colorize(name, hex)
end

function Util.FormatCoords(x, y)
  return ("%.1f, %.1f"):format(x * 100, y * 100)
end

function Util.FormatMoney(copper)
  if not copper or copper <= 0 then return nil end
  if GetCoinTextureString then
    return GetCoinTextureString(copper)
  end
  return ("%dg %ds %dc"):format(copper / 10000, (copper / 100) % 100, copper % 100)
end

--- Today's date as "YYYY-MM-DD", comparable as a string.
function Util.Today()
  return date("%Y-%m-%d")
end

--- "2026-12-15" as "Dec 15".
function Util.ShortDate(day)
  local year, month, dayOfMonth = day:match("^(%d+)-(%d+)-(%d+)$")
  year, month, dayOfMonth = tonumber(year), tonumber(month), tonumber(dayOfMonth)
  return date("%b", time({ year = year, month = month, day = dayOfMonth, hour = 12 })) .. " " .. dayOfMonth
end

function Util.PlayerClass()
  local _, classToken = UnitClass("player")
  return classToken
end
