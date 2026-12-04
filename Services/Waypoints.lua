--[[
  Mogtrail - send the player to a source location.

  Preference order: TomTom (arrow) > built-in map pin > chat message.
]]
local _, ns = ...

local L, Util, Compat = ns.L, ns.Util, ns.Compat

local Waypoints = ns:NewModule("Waypoints")

function Waypoints:CanNavigate(entry)
  return entry ~= nil and entry.mapID ~= nil and entry.x ~= nil and entry.y ~= nil
end

local function useTomTom(entry, title)
  if not (Compat.IsAddOnLoaded("TomTom") and TomTom and TomTom.AddWaypoint) then
    return false
  end
  TomTom:AddWaypoint(entry.mapID, entry.x, entry.y, { title = title, persistent = false })
  return true
end

--- Navigates to `entry`; `title` labels the waypoint (usually item name).
function Waypoints:Navigate(entry, title)
  if not self:CanNavigate(entry) then return false end
  local coords = Util.FormatCoords(entry.x, entry.y)
  if entry.entrance then
    title = L.ENTRANCE_OF:format(entry.entrance)
  end

  if useTomTom(entry, title) or Compat.SetMapPin(entry.mapID, entry.x, entry.y) then
    Util.Print(L.WAYPOINT_SET, title, coords)
  else
    Util.Print(L.WAYPOINT_FALLBACK, entry.entrance and title or entry.npc or title, coords, entry.zone or "?")
  end
  return true
end
