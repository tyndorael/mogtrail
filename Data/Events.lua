--[[
  Mogtrail - yearly events: ways to browse outfits by holiday.

  Schema
  ------
  { key = "winterveil", name = L.EVENT_WINTERVEIL, icon = "Interface\\Icons\\...",
    yearly = { "12-15", "01-02" },                 -- first and last day, every year
    dates  = { { "2027-02-02", "2027-02-16" } },   -- or one entry per known year
    themes = { "winter" } }                        -- outfits that go with it

  Clothes from the event opt in with `events = { "winterveil" }` on the
  outfit. Dates come from the Forever client's holiday table as published by
  foreverdb.net/events and endgametools.com (read 2026-12-03). Holidays that
  move each year list only the years the client has; add the next one when
  it is known. Nothing is guessed: without a coming date the event says so.
]]
local _, ns = ...

local L = ns.L

local function event(key, icon, data)
  data.key, data.name, data.icon = key, L["EVENT_" .. key:upper()], "Interface\\Icons\\" .. icon
  return data
end

ns.Data.Events = {
  event("winterveil", "INV_Holiday_Christmas_Present_01", {
    yearly = { "12-15", "01-02" }, themes = { "winter" },
  }),
  event("lunar", "INV_Misc_Lantern_01", {
    dates = { { "2027-02-02", "2027-02-16" } }, themes = { "festive", "noble" },
  }),
  event("love", "INV_ValentinesCard01", {
    yearly = { "02-11", "02-16" }, themes = { "romance" },
  }),
  event("noblegarden", "INV_Egg_01", { -- sources agree on the start only
    dates = { { "2027-03-29", "2027-03-30" } }, themes = { "romance", "summer" },
  }),
  event("midsummer", "Spell_Fire_Fire", {
    yearly = { "06-21", "07-05" }, themes = { "fire", "summer" },
  }),
  event("harvest", "INV_Misc_Food_12", {
    dates = { { "2027-09-11", "2027-09-18" } }, themes = { "autumn" },
  }),
  event("hallowsend", "INV_Misc_Bag_28_Halloween", {
    yearly = { "10-18", "11-02" }, themes = { "spooky" },
  }),
}

-- [key] = event, for lookups.
ns.Data.EventsByKey = {}
for _, entry in ipairs(ns.Data.Events) do
  ns.Data.EventsByKey[entry.key] = entry
end
