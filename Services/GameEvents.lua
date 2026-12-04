--[[
  Mogtrail - yearly events: which one is on, which comes next, and which
  outfits belong to each (Data/Events.lua).
]]
local _, ns = ...

local Util = ns.Util

local GameEvents = ns:NewModule("GameEvents")

--- Current or next dates of an event: first day, last day ("YYYY-MM-DD")
--- and whether it is on today. Nil when no coming date is known.
function GameEvents:GetDates(event)
  local today = Util.Today()
  local ranges = event.dates or {}
  if event.yearly then
    local first, last = event.yearly[1], event.yearly[2]
    local year = tonumber(today:sub(1, 4))
    ranges = {}
    -- Last year's may still be on (Winter Veil ends in January).
    for start = year - 1, year + 1 do
      local ends = last < first and start + 1 or start
      ranges[#ranges + 1] = { start .. "-" .. first, ends .. "-" .. last }
    end
  end
  for _, range in ipairs(ranges) do
    if range[2] >= today then return range[1], range[2], range[1] <= today end
  end
  return nil
end

--- Every event: on now first, then the next to start; no known date last.
function GameEvents:List()
  local list = {}
  for index, event in ipairs(ns.Data.Events) do
    local from, to, active = self:GetDates(event)
    list[#list + 1] = { event = event, from = from, to = to, active = active or false, index = index }
  end
  table.sort(list, function(a, b)
    local fromA, fromB = a.from or "9999", b.from or "9999"
    if fromA ~= fromB then return fromA < fromB end
    return a.index < b.index
  end)
  return list
end

--- "own" when the outfit's clothes come from the event, "fits" when it only
--- goes with it by theme, nil otherwise. Clothes from one event are never
--- offered for another.
function GameEvents:GetMatch(outfit, eventKey)
  if outfit.events then
    for _, key in ipairs(outfit.events) do
      if key == eventKey then return "own" end
    end
    return nil
  end
  local event = ns.Data.EventsByKey[eventKey]
  for _, theme in ipairs(event and event.themes or {}) do
    if ns.Outfits:HasTheme(outfit, theme) then return "fits" end
  end
  return nil
end
