--[[
  Mogtrail smoke tests. Run from the repository root:

      tests/.lua51/bin/lua tests/run.lua

  They need Lua 5.1, like the game; build it once with tests/setup-lua51.sh.

  Loads the real addon files against tests/mock_wow.lua, then drives the
  services and UI the way a player would.
]]
-- WoW runs Lua 5.1. Newer Lua hides real bugs (it lacks unpack and
-- math.atan2, and formats numbers differently), so refuse to run on it.
if _VERSION ~= "Lua 5.1" then
  io.stderr:write(("These tests must run on Lua 5.1, the version WoW uses (this is %s).\n"):format(_VERSION)
    .. "Build it once:  sh tests/setup-lua51.sh\n"
    .. "Then run:       tests/.lua51/bin/lua tests/run.lua\n")
  os.exit(1)
end

package.path = "./tests/?.lua;" .. package.path
local Mock = require("mock_wow")

local passed, failed = 0, 0
local function test(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
  if ok and #Mock.errors > 0 then ok, err = false, table.concat(Mock.errors, "\n") end
  wipe(Mock.errors)
  if ok then
    passed = passed + 1
    print("  ok   " .. name)
  else
    failed = failed + 1
    print("  FAIL " .. name .. "\n" .. tostring(err))
  end
end
local function eq(actual, expected, label)
  if actual ~= expected then
    error(("%s: expected %s, got %s"):format(label or "value", tostring(expected), tostring(actual)), 2)
  end
end

print("Mogtrail smoke tests")

-- Everything that exists before the addon loads, to catch leaked globals.
local function keysOf(t)
  local keys = {}
  for key in pairs(t) do keys[key] = true end
  return keys
end
local globalsBefore = keysOf(_G)
local popupsBefore = keysOf(StaticPopupDialogs)
local slashBefore = keysOf(SlashCmdList)

local ns = Mock.LoadAddon(".", "Mogtrail")
Mock.FireEvent("ADDON_LOADED", "Mogtrail")
Mock.FireEvent("PLAYER_LOGIN")

test("the addon loads without errors", function() end) -- test() checks Mock.errors

-- Every real theme has outfits, so the empty-theme states get one no
-- outfit uses.
local EMPTY_THEME = "emptytest"
do
  local theme = { key = EMPTY_THEME, group = "style", name = "Empty Test Theme",
                  icon = "Interface\\Icons\\INV_Misc_QuestionMark" }
  table.insert(ns.Data.Themes, theme)
  ns.Data.ThemesByKey[EMPTY_THEME] = theme
end

test("saved variables get defaults", function()
  eq(type(MogtrailDB), "table", "MogtrailDB")
  eq(MogtrailDB.settings.learnSources, true, "learnSources")
  eq(MogtrailDB.ui.filters.myClass, true, "myClass filter")
  eq(ns.db, MogtrailDB, "ns.db")
end)

test("public API and slash command are exposed", function()
  eq(type(Mogtrail), "table", "Mogtrail API")
  eq(type(Mogtrail.Toggle), "function", "Mogtrail.Toggle")
  eq(SLASH_MOGTRAIL1, "/mogtrail", "slash")
end)

-- Expected counts come from the data, so the tests survive new outfits.
local function countOutfits(predicate)
  local count = 0
  for _, outfit in ipairs(ns.Data.Outfits) do
    if predicate(outfit) then count = count + 1 end
  end
  return count
end
local function withTheme(key)
  return countOutfits(function(outfit)
    for _, theme in ipairs(outfit.themes or {}) do
      if theme == key then return true end
    end
    return false
  end)
end
local function withArmor(armor)
  return countOutfits(function(outfit) return outfit.armor == armor end)
end
local function inCategory(category)
  return countOutfits(function(outfit) return outfit.category == category end)
end
local D1 = countOutfits(function(outfit) return outfit.tags[1] == "Dungeon Set 1" end)
local HYJAL = countOutfits(function(outfit) return outfit.instance == "HYJAL" end)
-- Outfits with a piece from instance `key`, optionally of one armor type.
local function fromPlace(key, armor)
  return countOutfits(function(outfit)
    if armor and outfit.armor ~= armor then return false end
    if outfit.instance == key then return true end
    for _, item in ipairs(outfit.items) do
      for _, where in ipairs(item.source and item.source.instances or {}) do
        if where == key then return true end
      end
    end
    return false
  end)
end
-- Sets lists everything but suggested looks, with a header per category
-- (per category and armor type for crafted and world).
local SETS = #ns.Data.Outfits - inCategory("look")
local function setsHeaderCount()
  local seen, count = {}, 0
  for _, outfit in ipairs(ns.Data.Outfits) do
    local key = outfit.category
    if key == "crafted" or key == "world" then key = key .. tostring(outfit.armor) end
    if key ~= "look" and not seen[key] then
      seen[key] = true
      count = count + 1
    end
  end
  return count
end

test("query filters by class and text", function()
  local mine = ns.Outfits:Query("", { myClass = true })
  -- No item has an armor subclass in the mock yet, so mixed looks all pass.
  local wearable = countOutfits(function(outfit)
    return (outfit.class == nil or outfit.class == "WARRIOR") and (outfit.armor == nil or outfit.armor == "PLATE")
  end)
  eq(#mine, wearable, "warrior and any-class plate outfits")
  for _, outfit in ipairs(mine) do eq(outfit.class == nil or outfit.class == "WARRIOR", true, outfit.id) end
  eq(D1, 9, "one Dungeon Set 1 outfit per class")

  local all = ns.Outfits:Query("", {})
  eq(#all, #ns.Data.Outfits, "all outfits")

  local byBoss = ns.Outfits:Query("rivendare", {})
  eq(#byBoss, D1, "every D1 set has Rivendare legs")
  eq(#ns.Outfits:Query("anthion's parting words", {}), 9, "quest names are searchable")

  local byBossAndName = ns.Outfits:Query("  WILDHEART ", {})
  eq(#byBossAndName, 1, "case-insensitive trimmed search")

  eq(#ns.Outfits:Query("no such thing", {}), 0, "no results")
end)

test("the catalogue, instances and themes are consistent", function()
  local Catalogue = ns.Data.Catalogue
  local function set(list)
    local result = {}
    for _, value in ipairs(list) do result[value] = true end
    return result
  end
  local categories, armors = set(Catalogue.CATEGORIES), set(Catalogue.ARMOR)
  local statuses, kinds = set(Catalogue.STATUSES), set(Catalogue.SOURCE_KINDS)
  local classes = set(Catalogue.CLASSES)
  local instances, themes = ns.Data.Instances, ns.Data.ThemesByKey

  local seenThemes = {}
  for _, theme in ipairs(ns.Data.Themes) do
    assert(not seenThemes[theme.key], "duplicate theme " .. theme.key)
    seenThemes[theme.key] = true
    assert(theme.group == "season" or theme.group == "style" or theme.group == "element", "theme group " .. theme.key)
    assert(not theme.name:find("^THEME_"), "theme name missing from Locales: " .. theme.key)
  end

  for key, place in pairs(instances) do
    assert(type(place.name) == "string", "instance name " .. key)
    assert(place.kind == "dungeon" or place.kind == "raid", "instance kind " .. key)
    assert(place.origin == "classic" or place.origin == "forever", "instance origin " .. key)
    assert(place.status == nil or statuses[place.status], "instance status " .. key)
    local entrance = place.entrance
    assert(entrance == nil or (entrance.mapID and entrance.x < 1 and entrance.y < 1 and entrance.zone),
      "entrance " .. key)
    assert(place.opens == nil or place.opens:match("^%d%d%d%d%-%d%d%-%d%d$"), "instance opens date " .. key)
  end

  local seenIDs, seenSets = {}, {}
  for _, outfit in ipairs(ns.Data.Outfits) do
    for _, setID in ipairs({ outfit.itemSet, unpack(outfit.copies or {}) }) do
      assert(not seenSets[setID], "item set " .. setID .. " is listed twice")
      seenSets[setID] = true
    end
    local id = tostring(outfit.id)
    assert(type(outfit.id) == "string" and not seenIDs[id], "missing or duplicate outfit id " .. id)
    seenIDs[id] = true
    assert(type(outfit.name) == "string", "name " .. id)
    assert(outfit.class == nil or classes[outfit.class], "class " .. id)
    assert(categories[outfit.category], "category " .. id)
    assert(outfit.armor == nil or armors[outfit.armor], "armor " .. id)
    assert(outfit.status == nil or statuses[outfit.status], "status " .. id)
    assert(outfit.instance == nil or instances[outfit.instance], "instance " .. id)
    assert(outfit.itemSet == nil or type(outfit.itemSet) == "number", "itemSet " .. id)
    assert(not ns.L[("CATEGORY_" .. outfit.category):upper()]:find("^CATEGORY_"), "category label " .. id)
    for _, key in ipairs(outfit.themes or {}) do
      assert(themes[key], "unknown theme " .. key .. " in " .. id)
    end
    assert(#outfit.items > 0, "no items in " .. id)
    local slots = {}
    for _, item in ipairs(outfit.items) do
      local where = id .. " item " .. tostring(item.id)
      assert(type(item.id) == "number", "item id in " .. id)
      assert(ns.Data.Slots.INFO[item.slot], "slot of " .. where)
      assert(not slots[item.slot], "two items in slot " .. tostring(item.slot) .. " of " .. id)
      slots[item.slot] = true
      if item.source then
        assert(kinds[item.source.kind], "source kind of " .. where)
        for _, key in ipairs(item.source.instances or {}) do
          assert(instances[key], "unknown instance " .. key .. " in " .. where)
        end
      end
    end
  end
end)

test("source helpers resolve instance keys", function()
  local Source = ns.Data.Catalogue.Source
  local boss = Source.boss("Baron Rivendare", "STRAT")
  eq(boss.instance, "STRAT", "instance key")
  eq(boss.zone, "Stratholme", "zone text from the instance")
  local trash = Source.trash("STRAT", "LBRS")
  eq(#trash.instances, 2, "every instance kept")
  eq(trash.zone, "Stratholme, Lower Blackrock Spire", "zone text lists them all")
  eq(Source.trash("NOPE").zone, "NOPE", "unknown key shows as itself")
  eq(Source.vendor("Someone").zone, nil, "no place, no zone")
end)

test("query filters by category, armor, theme and place", function()
  eq(#ns.Outfits:Query("", { category = "dungeon" }), inCategory("dungeon"), "dungeon sets")
  eq(#ns.Outfits:Query("", { category = "raid" }), inCategory("raid"), "raid sets")
  eq(#ns.Outfits:Query("", { armor = "PLATE" }), withArmor("PLATE"), "plate sets")

  local holy = ns.Outfits:Query("", { theme = "holy" })
  eq(#holy, withTheme("holy"), "holy sets")
  eq(holy[1].name < holy[2].name, true, "sorted by name")

  eq(#ns.Outfits:Query("", { instance = "SCHOLO" }), fromPlace("SCHOLO"), "outfits with a Scholomance piece")
  eq(#ns.Outfits:Query("", { instance = "LBRS", armor = "CLOTH" }), fromPlace("LBRS", "CLOTH"), "cloth from LBRS")
  eq(#ns.Outfits:Query("", { instance = "HYJAL" }), HYJAL, "Hyjal Tier 1")
  eq(#ns.Outfits:Query("", { category = "raid", theme = "knight", armor = "MAIL" }), 0, "filters combine")

  eq(#ns.Outfits:Query("holy", {}), withTheme("holy"), "theme names are searchable")
  eq(#ns.Outfits:Query("dungeon", {}), inCategory("dungeon"), "category names are searchable")

  local places = ns.Outfits:GetPlaces(ns.Outfits:Get("d1-valor"))
  eq(table.concat(places, ","), "LBRS,SCHOLO,STRAT,UBRS", "valor's places, by name")
end)

test("theme and place counts, the mine filter and place status", function()
  local Outfits = ns.Outfits
  local themes = Outfits:ThemeCounts({})
  eq(themes.holy, withTheme("holy"), "holy")
  eq(themes.knight, withTheme("knight"), "knight")
  eq(themes.beach, withTheme("beach"), "beach looks")
  eq(themes.desert, withTheme("desert"), "desert")
  eq(themes[EMPTY_THEME], nil, "a theme no outfit uses has no count")
  local places = Outfits:PlaceCounts({ armor = "CLOTH" })
  eq(places.SCHOLO, fromPlace("SCHOLO", "CLOTH"), "cloth sets with a Scholomance piece")
  eq(places.HYJAL, 4, "cloth Tier 1: mage, warlock, two priest sets")

  eq(#Outfits:Query("", { mine = true }), 0, "nothing starred or saved")
  Outfits:ToggleFavorite("d1-magister")
  eq(#Outfits:Query("", { mine = true }), 1, "a favorite is mine")
  Outfits:ToggleFavorite("d1-magister")
  eq(#Outfits:Query("", { builtIn = true }), #ns.Data.Outfits, "built-in only")

  eq(Outfits:GetPlaceStatus("SCHOLO"), "live", "open dungeon")
  eq(Outfits:GetPlaceStatus("ONYXIA"), "upcoming", "opens 2026-12-09")
  eq(Outfits:GetPlaceStatus("NAXX"), "unannounced", "classic raid")
end)

test("outfit status comes from the outfit or its instance", function()
  local Outfits = ns.Outfits
  eq(Outfits:GetStatus(Outfits:Get("d1-valor")), "live", "no instance: live")
  eq(Outfits:GetStatus({ instance = "HYJAL", items = {} }), "upcoming", "Hyjal opens 2026-12-09")
  eq(Outfits:GetStatus({ instance = "MC", items = {} }), "unannounced", "Molten Core not announced")
  eq(Outfits:GetStatus({ instance = "HYJAL", status = "live", items = {} }), "live", "outfit status wins")

  local saved = Mock.today
  Mock.today = os.time({ year = 2026, month = 12, day = 9, hour = 12 })
  eq(Outfits:GetStatus({ instance = "HYJAL", items = {} }), "live", "open on the day")
  Mock.today = saved

  local custom = Outfits:SaveCustom("Status test", { HEAD = 16731 })
  custom.status = "upcoming"
  local ok, err = pcall(function()
    local shown = Outfits:Query("status test", {})
    eq(#shown, 1, "shown by default")
    eq(#Outfits:Query("status test", { hideUnavailable = true }), 0, "hidden when unavailable")
  end)
  Outfits:DeleteCustom(custom.id)
  assert(ok, err)
end)

test("collection status and missing filter", function()
  local valor = ns.Outfits:Get("d1-valor")
  for _, item in ipairs(valor.items) do Mock.collected[item.id] = true end
  eq(ns.Collection:GetStatus(16731), ns.Collection.COLLECTED, "collected")
  Mock.bags[16674] = 1
  eq(ns.Collection:GetStatus(16674), ns.Collection.OWNED, "owned")
  eq(ns.Collection:GetStatus(16677), ns.Collection.MISSING, "missing")
  local collected, total = ns.Collection:GetProgress(valor.items)
  eq(collected, 8, "collected count")
  eq(total, 8, "total")
  local missing = ns.Outfits:Query("", { missing = true })
  eq(#missing, #ns.Data.Outfits - 1, "complete outfits hidden by missing filter")
end)

test("pieces: every known piece for one slot, once each", function()
  local chests = {}
  for _, outfit in ipairs(ns.Data.Outfits) do
    for _, item in ipairs(outfit.items) do
      if item.slot == "CHEST" then chests[item.id] = true end
    end
  end
  local expected, collected = 0, 0
  for itemID in pairs(chests) do
    expected = expected + 1
    if Mock.collected[itemID] then collected = collected + 1 end
  end

  local pieces = ns.Outfits:Pieces("", { slot = "CHEST" })
  eq(#pieces, expected, "every chest once")
  for _, piece in ipairs(pieces) do eq(piece.slot, "CHEST", "slot of " .. piece.id) end
  eq(ns.Outfits:PieceCounts({}).CHEST, expected, "count per slot")

  local cloth = ns.Outfits:Pieces("", { slot = "CHEST", armor = "CLOTH" })
  eq(#cloth > 0 and #cloth < expected, true, "armor filter narrows")
  for _, piece in ipairs(cloth) do eq(piece.armor, "CLOTH", "cloth " .. piece.id) end

  eq(collected > 0, true, "the valor chest was marked collected earlier")
  eq(#ns.Outfits:Pieces("", { slot = "CHEST", missing = true }), expected - collected, "missing: per piece")

  local valor = ns.Outfits:Pieces("valor", { slot = "CHEST" })
  eq(#valor, 1, "outfit names are searchable")
  eq(valor[1].id, 16730, "the valor breastplate")
  eq(#ns.Outfits:Pieces("item 16730", { slot = "CHEST" }), 1, "item names are searchable")
end)

-- Seen in game 2026-12-03: a mage with My class on was shown leather and
-- plate world sets and pieces, which a mage cannot transmog.
test("my class hides armor the class cannot transmog", function()
  local function armorOf(outfitID, subclass)
    for _, item in ipairs(ns.Outfits:Get(outfitID).items) do Mock.itemArmor[item.id] = subclass end
  end
  local function ids(list)
    local set = {}
    for _, entry in ipairs(list) do set[entry.id] = true end
    return set
  end
  local ok, err = pcall(function()
    Mock.playerClass = "MAGE"
    armorOf("look-icebound-warden", 3)  -- all mail: nothing for a mage
    Mock.itemArmor[10763] = 4           -- Coldbringer's Court: plate helm...
    Mock.itemArmor[10762] = 1           -- ...and a cloth robe
    local shown = ids(ns.Outfits:Query("", { myClass = true }))
    for _, outfit in ipairs(ns.Outfits:Query("", { myClass = true })) do
      eq(outfit.armor == nil or outfit.armor == "CLOTH", true, "cloth or mixed: " .. outfit.id)
      eq(outfit.class == nil or outfit.class == "MAGE", true, "mage or any class: " .. outfit.id)
    end
    eq(shown["d1-magister"], true, "the mage set")
    eq(shown["world-abjurer"], true, "cloth world sets")
    eq(shown["world-archer"], nil, "no leather world sets")
    eq(shown["world-alabaster"], nil, "no plate world sets")
    eq(shown["look-icebound-warden"], nil, "a look with no cloth piece is hidden")
    eq(shown["look-coldbringer"], nil, "a cloth robe does not let its plate helm through")

    local heads = ids(ns.Outfits:Pieces("", { slot = "HEAD", myClass = true }))
    eq(heads[10763], nil, "its plate helm is not a mage's piece")
    eq(heads[ns.Outfits:Get("d1-magister").items[1].id], true, "the magister crown is")
    eq(#ns.Outfits:Pieces("", { slot = "HEAD", myClass = true }) < #ns.Outfits:Pieces("", { slot = "HEAD" }),
      true, "fewer heads with the filter")

    Mock.playerClass = "WARRIOR"
    shown = ids(ns.Outfits:Query("", { myClass = true }))
    eq(shown["world-alabaster"], true, "a warrior sees plate")
    eq(shown["d1-magister"], nil, "not the mage set")
    eq(shown["look-icebound-warden"], nil, "nor a mail look without plate")
  end)
  Mock.playerClass = "WARRIOR"
  wipe(Mock.itemArmor)
  assert(ok, err)
end)

test("favorites sort first", function()
  ns.Outfits:ToggleFavorite("d1-dreadmist")
  local all = ns.Outfits:Query("", {})
  eq(all[1].id, "d1-dreadmist", "favorite first")
  eq(#ns.Outfits:Query("", { favorites = true }), 1, "favorites filter")
  ns.Outfits:ToggleFavorite("d1-dreadmist")
  eq(ns.Outfits:IsFavorite("d1-dreadmist"), false, "unfavorited")
end)

test("raid and quest sets describe their sources and status", function()
  local manaflare = ns.Outfits:Get("t1-manaflare")
  eq(ns.Outfits:GetStatus(manaflare), "upcoming", "Hyjal opens 2026-12-09")
  eq(ns.Sources:Describe(ns.Sources:Get(280455)[1]), "Boss drop · Hyjal Summit", "boss not known yet")
  eq(ns.Sources:Describe(ns.Sources:Get(21999)[1]), "Quest reward: Saving the Best for Last", "D2 helm quest")
  eq(ns.Outfits:Get("t1-justice-armor").tags[1], "Tier 1 (Holy)", "spec in the first tag")
  eq(ns.Sources:Describe(ns.Sources:Get(12427)[1]), "Crafted (Blacksmithing)", "crafted set")
  eq(ns.Sources:Describe(ns.Sources:Get(17723)[1]), "Crafted (Tailoring 190)", "crafted with skill")
  eq(ns.Sources:Describe(ns.Sources:Get(21524)[1]), "World drop · Feast of Winter Veil", "world drop note")
  eq(ns.Sources:Describe(ns.Sources:Get(14637)[1]), "Boss drop · Scholomance", "any Scholomance boss")
  eq(#ns.Sources:Get(10045), 1, "a piece in three looks lists its source once")
end)

test("declared sources are labelled as classic data", function()
  local sources = ns.Sources:Get(16731)
  eq(#sources, 1, "one declared source")
  eq(sources[1].learned, nil, "not learned")
  eq(ns.Sources:Describe(sources[1]), "Drops from Darkmaster Gandling · Scholomance", "describe")
  eq(ns.Sources:GetLocatable(16731), nil, "no coords for declared")
end)

test("looting records a learned source that wins over declared data", function()
  Mock.inInstance = true
  Mock.zone = "Scholomance"
  local guid = "Creature-0-1-2-3-1853-00001"
  Mock.units.target = { guid = guid, name = "Darkmaster Gandling" }
  Mock.loot = { { link = Mock.ItemLink(16731), guid = guid } }
  Mock.FireEvent("LOOT_READY")
  Mock.FireEvent("LOOT_READY") -- auto-loot double fire must not double count
  Mock.FireEvent("LOOT_CLOSED")

  local sources = ns.Sources:Get(16731)
  eq(#sources, 2, "learned + declared")
  eq(sources[1].learned, true, "learned first")
  eq(sources[1].count, 1, "counted once per loot window")
  eq(sources[1].npc, "Darkmaster Gandling", "npc name")
  eq(sources[1].npcID, 1853, "npc id")
  eq(sources[1].x, nil, "no coords inside instances")
end)

local function loot(itemID, guid)
  Mock.loot = { { link = Mock.ItemLink(itemID), guid = guid } }
  Mock.FireEvent("LOOT_READY")
  Mock.FireEvent("LOOT_CLOSED")
end

local function learnedEntries(itemID)
  local list = {}
  for _, entry in pairs(ns.db.learned[itemID] or {}) do list[#list + 1] = entry end
  return list
end

test("trash mobs are labelled trash and merge into one entry per zone", function()
  Mock.inInstance, Mock.zone = true, "Stratholme"
  local monk = "Creature-0-1-2-3-10398-00001"
  Mock.units = { target = { guid = monk, name = "Thuzadin Shadowcaster" } }
  loot(16736, monk)
  loot(16736, "Creature-0-1-2-3-10399-00002") -- another mob, not targeted

  local entries = learnedEntries(16736)
  eq(#entries, 1, "one trash entry")
  eq(entries[1].kind, "trash", "kind")
  eq(entries[1].npc, nil, "no mob name")
  eq(entries[1].count, 2, "both kills counted")
  eq(ns.Sources:Describe(entries[1]), "Trash drop · Stratholme", "describe trash")
end)

-- Seen in a Forever dungeon 2026-11-28: UnitGUID/UnitName returned secrets
-- while looting and at a quest giver (Sources.lua:161 and :242 errors).
test("secret unit values are skipped, not compared or stored", function()
  Mock.inInstance, Mock.zone = true, "Stratholme"
  local mob = "Creature-0-1-2-3-10400-00006"
  Mock.units = {
    target = { guid = Mock.Secret(), name = Mock.Secret(), classification = Mock.Secret() },
    boss1 = { guid = Mock.Secret(), name = Mock.Secret() },
  }
  Mock.FireEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
  Mock.FireEvent("ENCOUNTER_END", 1, Mock.Secret(), 1, 5, 1)
  loot(20013, mob)
  local entries = learnedEntries(20013)
  eq(#entries, 1, "loot still recorded")
  eq(entries[1].kind, "trash", "unreadable creature is trash")

  Mock.units = { npc = { guid = Mock.Secret(), name = Mock.Secret() } }
  Mock.questRewards = { Mock.ItemLink(20014) }
  Mock.FireEvent("QUEST_COMPLETE")
  entries = learnedEntries(20014)
  eq(#entries, 1, "quest reward recorded")
  eq(entries[1].quest, "The Test Quest", "quest name kept")
  eq(entries[1].npc, nil, "secret giver name dropped")

  Mock.merchant = { { link = Mock.ItemLink(20015), price = 5 } }
  Mock.FireEvent("MERCHANT_SHOW")
  entries = learnedEntries(20015)
  eq(#entries, 1, "vendor item recorded")
  eq(entries[1].npc, nil, "secret vendor name dropped")
  eq(entries[1].npcID, nil, "secret vendor GUID dropped")
  Mock.units, Mock.questRewards, Mock.merchant = {}, {}, {}
end)

test("encounter boss units are named even when not targeted", function()
  local baron = "Creature-0-1-2-3-10440-00003"
  Mock.units = { boss1 = { guid = baron, name = "Baron Rivendare" } }
  Mock.FireEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
  Mock.units = {} -- boss dead, nothing targeted while looting
  loot(20010, baron)

  local entries = learnedEntries(20010)
  eq(entries[1].kind, "boss", "kind")
  eq(entries[1].npc, "Baron Rivendare", "name from boss unit")
  eq(entries[1].npcID, 10440, "npc id")
end)

test("a killed encounter's name marks the looted corpse as a boss", function()
  Mock.FireEvent("ENCOUNTER_END", 1, "Ramstein the Gorger", 1, 5, 1)
  local ramstein = "Creature-0-1-2-3-10439-00004"
  Mock.units = { target = { guid = ramstein, name = "Ramstein the Gorger" } }
  loot(20011, ramstein)
  eq(learnedEntries(20011)[1].kind, "boss", "boss by encounter name")
  eq(learnedEntries(20011)[1].npc, "Ramstein the Gorger", "name")
end)

test("named rares in the open world are recorded by name", function()
  Mock.inInstance, Mock.zone = false, "Western Plaguelands"
  local rare = "Creature-0-1-2-3-1847-00005"
  Mock.units = { target = { guid = rare, name = "Foulmane", classification = "rare" } }
  loot(20012, rare)
  local entry = learnedEntries(20012)[1]
  eq(entry.kind, "boss", "kind")
  eq(entry.npc, "Foulmane", "rare name")
  eq(entry.x, 0.42, "open-world coords")
  Mock.units = {}
end)

test("rings and other non-transmog items are ignored", function()
  Mock.loot = { { link = Mock.ItemLink(99999), guid = "Creature-0-1-2-3-99-1" } }
  Mock.FireEvent("LOOT_READY")
  Mock.FireEvent("LOOT_CLOSED")
  eq(ns.db.learned[99999], nil, "ring not recorded")
end)

test("vendors record price and coordinates; map waypoint works", function()
  Mock.inInstance = false
  Mock.zone = "Stormwind City"
  Mock.units.npc = { guid = "Creature-0-1-2-3-5000-1", name = "Test Vendor" }
  Mock.merchant = { { link = Mock.ItemLink(20000), price = 12345 } }
  Mock.FireEvent("MERCHANT_SHOW")
  local entry = ns.Sources:GetLocatable(20000)
  assert(entry, "vendor entry with coords")
  eq(entry.kind, "vendor", "kind")
  eq(entry.price, 12345, "price")
  eq(ns.Sources:Describe(entry), "Sold by Test Vendor · Stormwind City · 42.0, 65.0  12345c", "describe vendor")
  eq(ns.Waypoints:Navigate(entry, "Item 20000"), true, "navigate")
  eq(#Mock.waypoints, 1, "map pin set")

  -- Clients without C_MerchantFrame have the global function.
  local merchantFrame = C_MerchantFrame
  C_MerchantFrame = nil
  GetMerchantItemInfo = function() return "x", 1, 77 end
  local price = ns.Compat.GetMerchantItemPrice(1)
  C_MerchantFrame, GetMerchantItemInfo = merchantFrame, nil
  eq(price, 77, "price from the older API")
end)

test("a quest shared by a player keeps neither their name nor the position", function()
  Mock.inInstance, Mock.zone = false, "Westfall"
  Mock.units = { npc = { guid = "Player-1-0ABC", name = "Someone", isPlayer = true } }
  Mock.questRewards = { Mock.ItemLink(20030) }
  Mock.FireEvent("QUEST_DETAIL")
  local key, entry = next(ns.db.learned[20030])
  eq(entry.quest, "The Test Quest", "the quest is still a source")
  eq(entry.npc, nil, "no player name")
  eq(key:find("Someone", 1, true), nil, "nor in the key")
  eq(entry.x or entry.mapID or entry.zone, nil, "no position")

  Mock.units = { npc = { guid = "Creature-0-1-2-3-5001-1", name = "Quest Giver" } }
  Mock.questRewards = { Mock.ItemLink(20031) }
  Mock.FireEvent("QUEST_DETAIL")
  entry = learnedEntries(20031)[1]
  eq(entry.npc, "Quest Giver", "an NPC's name is kept")
  eq(entry.zone, "Westfall", "and the place")
  Mock.units, Mock.questRewards = {}, {}
end)

test("one failing handler does not stop the others, and is reported", function()
  local reached = 0
  ns:RegisterEvent("MOGTRAIL_TEST_EVENT", function() error("broken handler") end)
  ns:RegisterEvent("MOGTRAIL_TEST_EVENT", function(_, _, last) reached = reached + last end)
  Mock.FireEvent("MOGTRAIL_TEST_EVENT", nil, 1) -- arguments after a nil arrive too
  ns:On("TEST_MESSAGE", function() error("broken listener") end)
  ns:On("TEST_MESSAGE", function(_, last) reached = reached + last end)
  ns:Fire("TEST_MESSAGE", nil, 1)
  eq(reached, 2, "the second handler and listener ran")
  eq(#Mock.errors, 2, "both errors reported")
  wipe(Mock.errors)
end)

test("secret links, items and places are skipped everywhere", function()
  local function count(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
  end
  local sets, entrances = count(ns.db.learnedSets), count(ns.db.entrances)
  eq(ns.Util.ItemIDFromLink(Mock.Secret()), nil, "no item ID from a secret link")
  eq(ns.ItemSets:Observe(Mock.Secret()), false, "a secret item ID teaches nothing")
  GameTooltip._lines = {}
  Mock.tooltipPostCalls[1](GameTooltip, { id = Mock.Secret() })
  eq(#GameTooltip._lines, 0, "no tooltip lines")

  Mock.inInstance = false
  ns.Entrances:Sample()
  Mock.inInstance, Mock.zone = true, Mock.Secret()
  Mock.FireEvent("PLAYER_ENTERING_WORLD", false, false)
  Mock.inInstance, Mock.zone = false, "Elwynn Forest"
  eq(count(ns.db.entrances), entrances, "no entrance under a secret name")

  local x = Mock.position.x
  Mock.position.x = Mock.Secret()
  local _, secretX = ns.Compat.GetPlayerMapPosition()
  Mock.position.x = x
  eq(secretX, nil, "secret coordinates are dropped")
  eq(count(ns.db.learnedSets), sets, "no sets learned")
end)

test("unnamed dungeon loot is shown as the boss the catalogue knows", function()
  Mock.inInstance, Mock.zone, Mock.units = true, "Scholomance", {}
  ns.db.learned[16731] = nil
  loot(16731, "Creature-0-1-2-3-1853-00009") -- Darkmaster Gandling, who cannot be read
  eq(learnedEntries(16731)[1].kind, "trash", "stored as recorded")
  local source = ns.Sources:Get(16731)[1]
  eq(source.learned, true, "the learned entry")
  eq(source.kind, "boss", "shown as a boss")
  eq(source.npc, "Darkmaster Gandling", "with the name")

  ns.db.learned[16731] = nil
  Mock.zone = "Stratholme"
  loot(16731, "Creature-0-1-2-3-1-00010")
  eq(ns.Sources:Get(16731)[1].kind, "trash", "not in another dungeon")
  ns.db.learned[16731] = nil
  Mock.inInstance, Mock.zone = false, "Elwynn Forest"
end)

test("a dungeon's entrance is found with or without its The", function()
  ns.db.entrances.Deadmines = { a = { mapID = 1415, x = 0.4, y = 0.8, count = 1, lastSeen = 1 } }
  local key
  for instanceKey, place in pairs(ns.Data.Instances) do
    if place.name == "The Deadmines" then key = instanceKey end
  end
  local learned = ns.db.entrances.Deadmines.a
  eq(ns.Entrances:Get(key), learned, "found by its key")
  eq(ns.Entrances:Get("The Deadmines"), learned, "and by its zone")
  eq(ns.Entrances:Get("Gnomeregan"), nil, "other dungeons have none")
  ns.db.entrances.Deadmines = nil

  local shipped = ns.Data.Instances[key].entrance
  eq(ns.Entrances:Get(key), shipped, "before walking in: the one Mogtrail ships with")
  eq(ns.Entrances:Get("Deadmines"), shipped, "by name too")
  eq(ns.Entrances:GetTarget(key).mapID, 1415, "and it can be navigated to")
end)

test("opening a dungeon shows its entrance on the map", function()
  local list, items = ns.UI.OutfitList, ns.UI.ItemList
  ns.UI.MainFrame:Show()
  ns.db.entrances.Scholomance = { a = { mapID = 1422, x = 0.69, y = 0.73, count = 1, lastSeen = 1 } }
  list:SetMode("places")
  list:Open("SCHOLO")
  local map = items.sourceMap
  eq(map:IsShown(), true, "map shown")
  eq(map.entry.entrance, "Scholomance", "at the entrance")
  items:ShowSource({ id = 16731 })
  items:ShowSource(nil)
  eq(map.entry.entrance, "Scholomance", "and back there after hovering a piece")
  ns.db.entrances.Scholomance = nil
  items:Refresh(true)
  eq(map.entry, false, "entrance not known")
  eq(map.message:GetText(), ns.L.MAP_NO_ENTRANCE, "says how to learn it")
  list:Open(nil)
  eq(items.placeFocus, nil, "closing the dungeon lets go of it")
  list:SetMode("sets")
  ns.UI.MainFrame:Hide()
end)

test("the world map does not open in combat", function()
  local opened = 0
  WorldMapFrame, OpenWorldMap = {}, function() opened = opened + 1 end
  InCombatLockdown = function() return true end
  eq(ns.Compat.OpenWorldMap(1429), false, "refused in combat")
  InCombatLockdown = function() return false end
  eq(ns.Compat.OpenWorldMap(1429), true, "opens out of combat")
  WorldMapFrame, OpenWorldMap, InCombatLockdown = nil, nil, nil
  eq(opened, 1, "opened once")
end)

-- Loads a second copy of the addon on `db`, as after a /reload, and puts
-- the first one back. Returns the copy's namespace.
local function reloadWith(db)
  local names = {
    "Mogtrail", "MogtrailDB", "Mogtrail_OnAddonCompartmentClick", "MogtrailMinimapButton", "MogtrailMainFrame",
  }
  local saved = {}
  for _, name in ipairs(names) do saved[name] = _G[name] end
  local events, postCalls, slash = Mock.events, Mock.tooltipPostCalls, SlashCmdList.MOGTRAIL
  Mock.events, Mock.tooltipPostCalls = {}, {}
  MogtrailDB = db
  local copy = Mock.LoadAddon(".", "Mogtrail")
  Mock.FireEvent("ADDON_LOADED", "Mogtrail")
  Mock.FireEvent("PLAYER_LOGIN")
  Mock.events, Mock.tooltipPostCalls, SlashCmdList.MOGTRAIL = events, postCalls, slash
  for _, name in ipairs(names) do _G[name] = saved[name] end
  return copy
end

test("damaged saved data is repaired, not fatal", function()
  local copy = reloadWith({
    version = 2,
    settings = { minimapAngle = "north" },
    learnedSets = { [9999] = { name = "No items" } },
    customOutfits = {
      { id = "custom-3" },
      "not a look",
      { id = "custom-1", name = "Good", items = { { id = 16731, slot = "HEAD" }, { slot = "CHEST" }, 7 } },
    },
  })
  eq(copy.db.settings.minimapAngle, 215, "a wrong type gets its default")
  eq(copy.db.learnedSets[9999], nil, "a set without pieces is dropped")
  local looks = copy.db.customOutfits
  eq(#looks, 2, "only what is not a look is dropped")
  eq(looks[1].name, "My outfit", "a missing name is filled in")
  eq(#looks[1].items, 0, "and missing pieces")
  eq(#looks[2].items, 1, "readable pieces are kept")
  eq(#copy.Outfits:Query("", {}) > 100, true, "the outfits are listed")

  eq(type(reloadWith("garbage").db.settings), "table", "data that is not a table starts over")
end)

test("data from a newer version keeps its version number", function()
  eq(reloadWith({ version = 99 }).db.version, 99, "version kept")
end)

test("updating removes player names stored as quest givers", function()
  local copy = reloadWith({
    version = 1,
    learned = {
      [20040] = { ["quest:Someone:Westfall"] = { kind = "quest", quest = "Shared", npc = "Someone" } },
      [20041] = {
        ["quest:Marshal Gryan:Westfall"] = { kind = "quest", quest = "Real", npc = "Marshal Gryan" },
        ["vendor:5:Westfall"] = { kind = "vendor", npc = "Vendor", npcID = 5 },
      },
    },
  })
  eq(copy.db.version, 2, "migrated")
  eq(copy.db.learned[20040], nil, "the player's name is gone")
  eq(copy.db.learned[20041]["quest:Marshal Gryan:Westfall"] ~= nil, true, "NPC givers stay")
  eq(copy.db.learned[20041]["vendor:5:Westfall"] ~= nil, true, "so do vendors")
end)

test("a learned set the catalogue now has is listed once", function()
  local copy = reloadWith({
    learnedSets = {
      [189] = { name = "Battlegear of Valor", items = { HEAD = 16731 } },
      [9998] = { name = "Still New", items = { HEAD = 300002 } },
    },
    favorites = { ["set-189"] = true },
  })
  eq(copy.Outfits:Get("set-189"), nil, "no second copy")
  eq(copy.Outfits:Get("set-9998") ~= nil, true, "other learned sets stay")
  eq(copy.Outfits:IsFavorite("d1-valor"), true, "its favorite moves to the catalogue's")
end)

test("learning can be turned off", function()
  ns.db.settings.learnSources = false
  Mock.merchant = { { link = Mock.ItemLink(20003), price = 1 } }
  Mock.FireEvent("MERCHANT_SHOW")
  eq(ns.db.learned[20003], nil, "not recorded while off")
  ns.db.settings.learnSources = true
end)

test("tooltip post-call adds source lines", function()
  eq(#Mock.tooltipPostCalls, 1, "post-call registered")
  GameTooltip._lines = {}
  Mock.tooltipPostCalls[1](GameTooltip, { id = 16731 })
  local text = table.concat(GameTooltip._lines, "\n")
  assert(text:find("Darkmaster Gandling", 1, true), "source line present:\n" .. text)
  assert(text:find("Battlegear of Valor", 1, true), "outfit line present:\n" .. text)

  GameTooltip._lines = {}
  Mock.tooltipPostCalls[1](GameTooltip, { id = 424242 })
  eq(#GameTooltip._lines, 0, "unrelated item untouched")
end)

test("window opens, selects an outfit and fills the preview", function()
  Mogtrail.Toggle()
  local frame = MogtrailMainFrame
  assert(frame and frame:IsShown(), "window shown")
  eq(UISpecialFrames[1], "MogtrailMainFrame", "Esc closes window")
  -- The top outfit row (dungeons first, then by name) is selected.
  local top
  for _, entry in ipairs(ns.UI.OutfitList.entries) do
    if entry.kind == "outfit" then top = entry.outfit break end
  end
  eq(ns.UI.OutfitList.selectedID, top.id, "top outfit selected")
  eq(top.class == nil or top.class == "WARRIOR", true, "wearable by the player")
  eq(ns.UI.ItemList.outfit.id, top.id, "pieces pane shows it")
  local count = 0
  for _ in pairs(ns.UI.Preview:GetSlots()) do count = count + 1 end
  eq(count, #top.items, "all pieces tried on")
end)

test("search box filters the list and shows the empty state", function()
  local list = ns.UI.OutfitList
  list.search:SetText("zzz")
  list.search:RunScript("OnTextChanged", true)
  eq(#list.results, 0, "no results")
  eq(list.empty:IsShown(), true, "empty state visible")
  list:ClearFilters()
  list.search:RunScript("OnTextChanged", true)
  eq(#list.results, SETS, "filters cleared")
  eq(list.empty:IsShown(), false, "empty state hidden")
end)

local function findEntry(list, kind, key)
  for index, entry in ipairs(list.entries) do
    local entryKey = entry.key or entry.slot or (entry.theme and entry.theme.key)
      or (entry.outfit and entry.outfit.id) or (entry.piece and entry.piece.id)
    if entry.kind == kind and entryKey == key then return entry, index end
  end
  return nil
end

local function countKind(list, kind)
  local count = 0
  for _, entry in ipairs(list.entries) do
    if entry.kind == kind then count = count + 1 end
  end
  return count
end

test("sets mode groups outfits by category and groups fold", function()
  local list = ns.UI.OutfitList
  list:SetMode("sets")
  eq(list.tabs.sets._highlightLocked, true, "sets tab highlighted")
  eq(list.tabs.themes._highlightLocked, false, "other tabs not")
  local header = list.entries[1]
  eq(header.kind, "header", "group header first")
  eq(header.key, "sets:dungeon", "dungeon group")
  eq(header.count, inCategory("dungeon"), "count in the header")
  eq(#list.entries, SETS + setsHeaderCount(), "a header per group and every set")
  eq(list.list.rows[1].heading:GetText(), "-  Dungeon", "header row text")

  list:Activate(header)
  eq(ns.db.ui.collapsed["sets:dungeon"], true, "fold saved")
  eq(#list.entries, SETS - inCategory("dungeon") + setsHeaderCount(), "folded group shows only its header")
  eq(#list.results, SETS, "results still counted")
  eq(list.list.rows[1].heading:GetText(), "+  Dungeon", "folded marker")
  list:Activate(list.entries[1])
  eq(ns.db.ui.collapsed["sets:dungeon"], nil, "unfolded")
  eq(#list.entries, SETS + setsHeaderCount(), "sets back")
end)

test("sets splits world and crafted by armor, and shows looks only in a search", function()
  local list = ns.UI.OutfitList
  list:SetMode("sets")
  local headers = {}
  for _, entry in ipairs(list.entries) do
    if entry.kind == "header" then headers[entry.key] = entry end
  end
  eq(headers["sets:world"], nil, "no single world group")
  eq(headers["sets:look"], nil, "no looks")
  eq(headers["sets:world:CLOTH"].label, "World · Cloth", "label")
  eq(headers["sets:world:CLOTH"].count, countOutfits(function(outfit)
    return outfit.category == "world" and outfit.armor == "CLOTH"
  end), "cloth world sets")

  list.query = "goldshire farmhand"
  list:Refresh()
  eq(#list.results, 1, "a search still finds a look")
  eq(list.entries[1].key, "sets:look", "in its own group")
  list.query = ""
  list:Refresh()
end)

test("the armor button cycles armor types; right-click resets", function()
  local list = ns.UI.OutfitList
  local button = list.armorButton
  eq(button:GetText(), "Armor: Any", "starts at any")
  button:RunScript("OnClick", "LeftButton")
  eq(ns.db.ui.filters.armor, "CLOTH", "first armor type")
  eq(#list.results, withArmor("CLOTH"), "cloth sets")
  eq(button:GetText(), "Armor: Cloth", "label follows")
  for _ = 1, 3 do button:RunScript("OnClick", "LeftButton") end
  eq(ns.db.ui.filters.armor, "PLATE", "last armor type")
  eq(#list.results, withArmor("PLATE"), "plate sets")
  button:RunScript("OnClick", "LeftButton")
  eq(ns.db.ui.filters.armor, nil, "wraps to any")
  button:RunScript("OnClick", "LeftButton")
  button:RunScript("OnClick", "RightButton")
  eq(ns.db.ui.filters.armor, nil, "right-click resets")
  eq(#list.results, SETS, "every set again")
end)

test("themes mode lists theme tiles and opens one", function()
  local list = ns.UI.OutfitList
  local L = ns.L
  list:SetMode("themes")
  eq(ns.db.ui.browse.mode, "themes", "mode saved")
  eq(list.search.hint:GetText(), L.SEARCH_THEMES, "placeholder follows the mode")
  eq(countKind(list, "theme"), #ns.Data.Themes, "every theme listed")
  eq(countKind(list, "header"), 3, "seasons, styles, elements")
  eq(list.count:GetText(), L.THEME_COUNT:format(#ns.Data.Themes), "theme count")
  eq(findEntry(list, "theme", "holy").count, withTheme("holy"), "holy count")
  eq(findEntry(list, "theme", "beach").count, withTheme("beach"), "beach looks")
  eq(findEntry(list, "theme", EMPTY_THEME).count, 0, "an unused theme has none")
  eq(#list.results, 0, "no outfits at the root")

  list.query = "hol" -- Holy and Scholar
  list:Refresh()
  eq(countKind(list, "theme"), 2, "search filters themes")
  eq(findEntry(list, "theme", "scholar") ~= nil, true, "matches inside words too")
  list.query = "zzz"
  list:Refresh()
  eq(list.empty:IsShown(), true, "no theme matches")
  eq(list.empty.text:GetText(), L.EMPTY_THEMES_SEARCH, "says so")
  list.emptyAction()
  eq(list.query, "", "action clears the search")

  list:Activate(findEntry(list, "theme", "holy"))
  eq(ns.db.ui.browse.theme, "holy", "theme opened")
  eq(list.entries[1].kind, "back", "back row first")
  eq(#list.results, withTheme("holy"), "holy outfits")
  eq(list.search.hint:GetText(), L.SEARCH_PLACEHOLDER, "searching outfits now")
  list:Activate(list.entries[1])
  eq(ns.db.ui.browse.theme, nil, "back to the themes")

  list:Open(EMPTY_THEME)
  eq(list.empty:IsShown(), true, "empty theme")
  eq(list.empty.text:GetText(), L.EMPTY_THEME, "explains")
  list.emptyAction()
  eq(ns.db.ui.browse.theme, nil, "empty state goes back")
end)

test("every event is valid and has outfits", function()
  local seen = {}
  local function day(text) return text:match("^%d%d%d%d%-%d%d%-%d%d$") end
  for _, event in ipairs(ns.Data.Events) do
    assert(not seen[event.key], "duplicate event " .. event.key)
    seen[event.key] = true
    assert(not event.name:find("^EVENT_"), "event name missing from Locales: " .. event.key)
    assert(event.yearly or event.dates, "no dates for " .. event.key)
    for _, text in ipairs(event.yearly or {}) do assert(text:match("^%d%d%-%d%d$"), "yearly day of " .. event.key) end
    for _, range in ipairs(event.dates or {}) do
      assert(day(range[1]) and day(range[2]) and range[1] <= range[2], "dates of " .. event.key)
    end
    for _, key in ipairs(event.themes) do assert(ns.Data.ThemesByKey[key], "theme " .. key .. " of " .. event.key) end
    assert((ns.Outfits:EventCounts({})[event.key] or 0) > 0, "no outfits for " .. event.key)
  end
  for _, outfit in ipairs(ns.Data.Outfits) do
    for _, key in ipairs(outfit.events or {}) do assert(seen[key], "unknown event " .. key .. " in " .. outfit.id) end
  end
end)

test("events know when they are on, across the new year too", function()
  local GameEvents, events = ns.GameEvents, ns.Data.EventsByKey
  local saved = Mock.today
  local function on(year, month, dayOfMonth)
    Mock.today = os.time({ year = year, month = month, day = dayOfMonth, hour = 12 })
  end
  local function dates(key)
    local from, to, active = GameEvents:GetDates(events[key])
    return ("%s %s %s"):format(tostring(from), tostring(to), tostring(active))
  end
  local ok, err = pcall(function()
    on(2026, 12, 3)
    eq(dates("winterveil"), "2026-12-15 2027-01-02 false", "coming up")
    eq(GameEvents:List()[1].event.key, "winterveil", "next one first")
    on(2027, 1, 2)
    eq(dates("winterveil"), "2026-12-15 2027-01-02 true", "still on in January")
    on(2027, 1, 3)
    eq(dates("winterveil"), "2027-12-15 2028-01-02 false", "then next December")
    eq(GameEvents:List()[1].event.key, "lunar", "Lunar Festival is next")
    on(2027, 2, 12)
    eq(dates("lunar"), "2027-02-02 2027-02-16 true", "a listed year")
    on(2027, 2, 17)
    eq(dates("lunar"), "nil nil nil", "no later year known")
    local list = GameEvents:List()
    eq(list[#list].event.key, "lunar", "no date: last")
  end)
  Mock.today = saved
  assert(ok, err)
end)

test("events mode lists the next event first and opens one", function()
  local list, L = ns.UI.OutfitList, ns.L
  local saved = Mock.today
  local ok, err = pcall(function()
    list:SetMode("events")
    eq(countKind(list, "event"), #ns.Data.Events, "every event listed")
    eq(list.search.hint:GetText(), L.SEARCH_EVENTS, "searching events")
    eq(list.entries[1].event.key, "winterveil", "the next one first")
    eq(list.list.rows[1].sub:GetText(), "Starts Dec 15", "says when")
    Mock.today = os.time({ year = 2026, month = 12, day = 20, hour = 12 })
    list:Refresh()
    eq(list.list.rows[1].sub:GetText():find("On until Jan 2", 1, true) ~= nil, true, "says it is on")

    list.query = "zzz"
    list:Refresh()
    eq(list.empty.text:GetText(), L.EMPTY_EVENTS_SEARCH, "no event matches")
    list.emptyAction()

    local count = list.entries[1].count
    list:Activate(list.entries[1])
    eq(ns.db.ui.browse.event, "winterveil", "event opened")
    eq(#list.results, count, "its outfits")
    eq(list.entries[1].kind, "back", "back row first")
    eq(list.entries[2].key, "events:own", "the event's own clothes first")
    eq(list.entries[2].count, 4, "Winter Veil clothes")
    local shown = {}
    for _, outfit in ipairs(list.results) do shown[outfit.id] = true end
    eq(shown["look-snowbound-trapper"], true, "winter looks go with it")
    eq(shown["holiday-lunar-dress"], nil, "clothes from another event do not")
    list:Activate(list.entries[1])
    eq(ns.db.ui.browse.event, nil, "back to the events")
  end)
  Mock.today = saved
  list:SetMode("sets")
  assert(ok, err)
end)

test("a tile the filters empty says how many they hide, not 'no outfits yet'", function()
  local list, L = ns.UI.OutfitList, ns.L
  local filters = ns.db.ui.filters
  local before, collectedBefore = filters.missing, {}
  for id, value in pairs(Mock.collected) do collectedBefore[id] = value end
  local beachLooks = withTheme("beach")
  local ok, err = pcall(function()
    -- Every beach piece collected, and "Missing pieces" on: no beach look left.
    for _, outfit in ipairs(ns.Data.Outfits) do
      for _, key in ipairs(outfit.themes or {}) do
        if key == "beach" then
          for _, item in ipairs(outfit.items) do Mock.collected[item.id] = true end
        end
      end
    end
    filters.missing = true
    list:SetMode("themes")
    local beach = findEntry(list, "theme", "beach")
    eq(beach.count, 0, "the filter leaves no beach look")
    eq(beach.hidden, beachLooks, "but counts the ones it hides")
    eq(findEntry(list, "theme", EMPTY_THEME).hidden, 0, "an unused theme really has none")

    local beachRow, emptyRow
    for _, row in ipairs(list.list.rows) do
      if row.entry == beach then beachRow = row end
      if row.entry and row.entry.theme and row.entry.theme.key == EMPTY_THEME then emptyRow = row end
    end
    assert(beachRow, "beach tile on screen")
    eq(beachRow.sub:GetText(), L.TILE_ALL_HIDDEN:format(beachLooks), "says the filters hide them")
    if emptyRow then eq(emptyRow.sub:GetText(), L.NO_OUTFITS_YET, "an empty theme still says so") end

    filters.missing = false
    list:Refresh()
    eq(findEntry(list, "theme", "beach").hidden, 0, "nothing hidden without the filter")
  end)
  filters.missing = before
  wipe(Mock.collected)
  for id, value in pairs(collectedBefore) do Mock.collected[id] = value end
  list:SetMode("sets")
  assert(ok, err)
end)

test("places mode lists instances and dims pieces from elsewhere", function()
  local list = ns.UI.OutfitList
  list:SetMode("places")
  local total = 0
  for _ in pairs(ns.Data.Instances) do total = total + 1 end
  eq(countKind(list, "place"), total, "every instance listed")
  eq(list.entries[1].key, "places:dungeon", "dungeons first")
  eq(list.entries[2].key, "HALL_OF_THANES", "lowest level first, then by name")
  eq(findEntry(list, "place", "STRAT").count, fromPlace("STRAT"), "outfits with a Stratholme piece")
  eq(findEntry(list, "place", "HYJAL").count, HYJAL, "Hyjal Tier 1")

  ns.db.ui.filters.hideUnavailable = true
  list:Refresh()
  eq(findEntry(list, "place", "HYJAL"), nil, "not open yet: hidden")
  eq(findEntry(list, "place", "NAXX"), nil, "not announced: hidden")
  eq(findEntry(list, "place", "STRAT") ~= nil, true, "open dungeons stay")
  ns.db.ui.filters.hideUnavailable = false

  list.query = "plaguelands"
  list:Refresh()
  eq(countKind(list, "place"), 3, "search matches zones: Scholomance, Stratholme, Naxxramas")

  list:Open("STRAT")
  eq(list.query, "", "opening clears the search")
  eq(#list.results, fromPlace("STRAT"), "outfits with a Stratholme piece")
  eq(ns.UI.ItemList.placeFocus, "STRAT", "pieces pane focuses the place")
  list:Select("d1-valor")
  local alphaBySlot = {}
  for _, row in ipairs(ns.UI.ItemList.list.rows) do
    if row:IsShown() then alphaBySlot[row.item.slot] = row:GetAlpha() end
  end
  eq(alphaBySlot.LEGS, 1, "Rivendare's legs come from Stratholme")
  eq(alphaBySlot.HEAD < 1, true, "Gandling's helm is dimmed")

  list:SetMode("sets")
  eq(ns.UI.ItemList.placeFocus, nil, "no focus outside places")
end)

test("mine mode shows favorites and explains when empty", function()
  local list = ns.UI.OutfitList
  list:SetMode("mine")
  eq(#list.results, 0, "nothing yet")
  eq(list.empty:IsShown(), true, "empty state")
  eq(list.empty.text:GetText(), ns.L.EMPTY_MINE, "says how to get some")
  list.emptyAction()
  eq(ns.db.ui.browse.mode, "sets", "button opens sets")

  ns.Outfits:ToggleFavorite("d1-devout")
  list:SetMode("mine")
  eq(#list.results, 1, "the favorite")
  eq(list.empty:IsShown(), false, "no empty state")
  ns.Outfits:ToggleFavorite("d1-devout")
  list:SetMode("sets")
end)

test("pieces mode lists slots and tries pieces on one by one", function()
  local list = ns.UI.OutfitList
  local L = ns.L
  local preview = ns.UI.Preview
  -- The mock model only dresses once loaded; earlier tests never loaded it.
  Mock.FinishModelLoad(preview.model)
  list:SetMode("pieces")
  eq(list.tabs.pieces._highlightLocked, true, "pieces tab highlighted")
  eq(preview:IsEmpty(), true, "starts from a bare character")
  eq(preview.model._dressed, false, "the player's own gear is off")
  eq(preview.undressButton:IsEnabled(), false, "the undress toggle waits")
  eq(countKind(list, "slot"), #ns.Data.Slots.ORDER, "a tile per slot")
  eq(list.search.hint:GetText(), L.SEARCH_SLOTS, "searching slots")
  local chest = findEntry(list, "slot", "CHEST")
  eq(chest.count, ns.Outfits:PieceCounts(list:QueryFilters()).CHEST, "chest count")

  list:Activate(chest)
  eq(ns.db.ui.browse.slot, "CHEST", "slot opened")
  eq(list.entries[1].kind, "back", "back row first")
  eq(#list.pieces, chest.count, "every chest listed")
  eq(list.search.hint:GetText(), L.SEARCH_PIECES, "searching pieces now")

  local entry = list.entries[2]
  local piece = entry.piece
  list:Activate(entry)
  eq(preview:Has("CHEST", piece.id), true, "click tries it on")
  eq(list.list.rows[2].selected:IsShown(), true, "row shows it is on")
  list:Activate(entry)
  eq(preview:Has("CHEST", piece.id), false, "click again takes it off")
  eq(list.list.rows[2].selected:IsShown(), false, "row shows it is off")

  preview:SetItem("HEAD", 16731)
  list:Activate(entry)
  eq(preview:Has("CHEST", piece.id), true, "the clicked piece is on")
  eq(preview:Has("HEAD", 16731), false, "alone: everything else comes off")
  eq(preview.model._dressed, false, "still no own gear")

  ns.db.ui.mixMode = true
  preview:SetItem("HEAD", 16731)
  list:Activate(list.entries[3])
  eq(preview:Has("CHEST", list.entries[3].piece.id), true, "another chest replaces the first")
  eq(preview:Has("HEAD", 16731), true, "with Mix & match the other pieces stay")
  ns.db.ui.mixMode = false

  list.list.rows[2]:RunScript("OnEnter")
  eq(ns.UI.ItemList.hoveredItem, piece, "the source map follows the hovered piece")
  list.list.rows[2]:RunScript("OnLeave")
  eq(ns.UI.ItemList.hoveredItem, nil, "and lets go")

  list:Activate(list.entries[1])
  eq(ns.db.ui.browse.slot, nil, "back to the slots")
  list:SetMode("sets")
  eq(preview.model._dressed, true, "own gear back outside Pieces")
  eq(preview.undressButton:IsEnabled(), true, "undress toggle back")
end)

test("enchants mode shows a glow on the previewed, worn or sample weapon", function()
  local list, preview, L = ns.UI.OutfitList, ns.UI.Preview, ns.L
  local model, samples = preview.model, ns.Data.SampleWeapons
  local function glowEntry(id)
    for _, entry in ipairs(list.entries) do
      if entry.kind == "enchant" and entry.glow.id == id then return entry end
    end
  end
  local OWN, PREVIEWED = 700001, 700002
  Mock.equipLocs[samples.oneHanded], Mock.equipLocs[samples.twoHanded] = "INVTYPE_WEAPONMAINHAND", "INVTYPE_2HWEAPON"
  Mock.equipLocs[OWN], Mock.equipLocs[PREVIEWED] = "INVTYPE_WEAPON", "INVTYPE_WEAPON"
  Mock.FinishModelLoad(model)
  local ok, err = pcall(function()
    preview:SetOutfit({})
    list:SetMode("enchants")
    eq(list.filterChecks.myClass:IsShown(), false, "outfit filters hidden")
    eq(list.weaponButton:IsShown(), true, "weapon type button instead")
    eq(list.search.hint:GetText(), L.SEARCH_ENCHANTS, "searching enchants")
    eq(glowEntry(1896), nil, "Superior Impact is for two-handed weapons")

    local crusader = glowEntry(1900)
    list:Activate(crusader)
    eq(model._enchants[samples.oneHanded], 1900, "no weapon: the glow is on a sample")
    eq(preview:IsEmpty(), true, "the sample is not part of the look")

    GetInventoryItemID = function(_, slot) return slot == 16 and OWN or nil end
    preview:Render()
    eq(model._enchants[OWN], 1900, "on the player's own weapon")
    preview:SetItem("MAINHAND", PREVIEWED)
    eq(model._enchants[PREVIEWED], 1900, "on the previewed weapon")
    eq(model._worn[OWN], nil, "and only there")

    list:ToggleWeaponKind()
    eq(model._enchants[samples.twoHanded], 1900, "two-handed: a weapon of that type")
    eq(model._worn[PREVIEWED], nil, "the one-handed one steps aside")
    list:Activate(glowEntry(1896))
    eq(model._enchants[samples.twoHanded], 1896, "another glow replaces it")
    list:ToggleWeaponKind()
    eq(preview.glow, false, "one-handed weapons cannot have it: off")
    eq(model._worn[PREVIEWED], true, "previewed weapon back, without a glow")
    eq(model._enchants[PREVIEWED], nil, "no glow")

    list.query = "healing"
    list:Refresh()
    eq(#list.entries, 3, "search finds enchants that share a glow")
    eq(list.entries[3].glow.id, 1900, "Healing Power glows like Crusader")
    list:Activate(list.entries[3])
    list:Activate(list.entries[3])
    eq(preview.glow, false, "clicking again takes it off")
    list:Activate(list.entries[3])
    list:SetMode("sets")
    eq(preview.glow, false, "leaving the view takes it off")
    eq(list.filterChecks.myClass:IsShown(), true, "filters back")
    eq(list.weaponButton:IsShown(), false, "weapon type button gone")
  end)
  GetInventoryItemID = nil
  ns.db.ui.browse.twoHanded = nil
  preview:SetOutfit({})
  list:SetMode("sets")
  assert(ok, err)

  local seen = {}
  for _, glow in ipairs(ns.Data.Enchants) do
    eq(seen[glow.id], nil, "listed once: " .. glow.id)
    seen[glow.id] = true
    assert(#glow.names + #(glow.twoHanded or {}) > 0, "no names: " .. glow.id)
  end
end)

test("enchants: the glow goes on a weapon chosen from the player's own", function()
  local list, preview, L = ns.UI.OutfitList, ns.UI.Preview, ns.L
  local model = preview.model
  -- 710001-710006: two collected swords, one in the bags, one missing, a
  -- collected staff and a collected off-hand blade.
  for id = 710001, 710004 do Mock.equipLocs[id] = "INVTYPE_WEAPON" end
  Mock.equipLocs[710005], Mock.equipLocs[710006] = "INVTYPE_2HWEAPON", "INVTYPE_WEAPONOFFHAND"
  Mock.collected[710001], Mock.collected[710002], Mock.bags[710003] = true, true, 1
  Mock.collected[710005], Mock.collected[710006] = true, true
  Mock.itemNames[710001], Mock.itemNames[710002], Mock.itemNames[710003] = "Zeal Blade", "Ash Sword", "Moon Dirk"
  Mock.deferTimers = true
  Mock.FinishModelLoad(model)
  local ok, err = pcall(function()
    ns.Weapons:Load(710001, 714010) -- two steps
    preview:SetOutfit({})
    list:SetMode("enchants")
    eq(list.entries[1].kind, "weapon", "the weapon shown comes first")
    list:Activate(list.entries[1])
    eq(list.search.hint:GetText(), L.SEARCH_WEAPONS, "searching weapons")
    eq(list.empty.text:GetText(), L.WEAPONS_LOADING:format(0), "says it is looking")
    Mock.RunTimers()
    eq(list.empty.text:GetText(), L.WEAPONS_LOADING:format(99), "and how far it is")
    Mock.RunTimers()
    eq(list.empty:IsShown(), false, "done")
    eq(#list.pieces, 3, "collected and carried main-hand weapons")
    eq(list.pieces[1].id, 710002, "by name")

    list:Activate(list.entries[2])
    eq(model._worn[710002], true, "shown even without a glow")
    preview:SetWeapon("oneHanded", 1900)
    eq(model._enchants[710002], 1900, "with the glow")
    list:Activate(list.entries[3])
    eq(model._enchants[710003], 1900, "another weapon keeps the glow")
    eq(model._worn[710002], nil, "in place of the first")
    eq(list.list.rows[3].selected:IsShown(), true, "row shows it is chosen")
    eq(preview:IsEmpty(), true, "not part of the look")

    list:ToggleWeaponKind()
    eq(#list.pieces, 1, "two-handed weapons")
    eq(list.pieces[1].id, 710005, "the staff")
    list:ToggleWeaponKind()
    eq(preview:GlowWeapon(), 710003, "each type remembers its weapon")

    list.query = "nothing like it"
    list:Refresh()
    eq(list.empty.text:GetText(), L.EMPTY_WEAPONS_SEARCH, "empty search says so")
    list.emptyAction()
    Mock.collected[710004] = true
    ns:Fire("COLLECTION_CHANGED")
    list:Refresh()
    eq(#list.pieces, 4, "follows the collection")

    list:Activate(findEntry(list, "choice", 710003))
    eq(ns.db.ui.glowWeapon.oneHanded, nil, "clicking again lets go of it")
    list:Activate(list.entries[1])
    eq(list.entries[1].kind, "weapon", "back to the enchants")
  end)
  Mock.deferTimers = false
  Mock.RunTimers()
  wipe(ns.db.ui.glowWeapon)
  ns.db.ui.browse.twoHanded = nil
  list:SetMode("sets")
  for id = 710001, 710006 do
    Mock.equipLocs[id], Mock.collected[id], Mock.bags[id], Mock.itemNames[id] = nil, nil, nil, nil
  end
  assert(ok, err)
end)

test("mix & match keeps pieces from the previous outfit", function()
  ns.db.ui.mixMode = true
  ns.UI.OutfitList:Select("d1-valor")
  ns.UI.OutfitList:Select("d1-magister") -- same slots: replaced, not added
  ns.UI.Preview:RemoveItem("HEAD")
  ns.UI.OutfitList:Select("d1-valor")
  eq(ns.UI.Preview:GetSlots().HEAD, 16731, "valor helm back")
  ns.db.ui.mixMode = false
  ns.UI.OutfitList:Select("d1-magister")
  eq(ns.UI.Preview:GetSlots().HEAD, 16686, "magister crown replaces")
end)

test("save look creates a custom outfit; delete removes it", function()
  local Dialog = ns.UI.Dialog
  ns.UI.ItemList:PromptSave()
  eq(Dialog:OpenKey(), "save", "save dialog")
  eq(Dialog.frame:IsShown(), true, "shown")
  eq(Dialog.frame.input:IsShown(), true, "with a name field")
  eq(Dialog.frame.alert:IsShown(), false, "no warning: saving is harmless")
  Dialog.frame.input:SetText("  Raid night  ")
  Dialog.frame.input:RunScript("OnEnterPressed") -- Enter saves
  eq(Dialog:OpenKey(), nil, "closed after saving")
  eq(Dialog.frame:IsShown(), false, "hidden")

  local custom = ns.db.customOutfits[1]
  eq(custom.name, "Raid night", "trimmed name")
  eq(#custom.items, 8, "items saved")
  eq(ns.UI.OutfitList.selectedID, custom.id, "new outfit selected")
  eq(ns.db.ui.browse.mode, "mine", "shown under Mine")
  eq(ns.Outfits:Query("raid", { custom = true })[1].id, custom.id, "custom filter")

  ns.UI.ItemList:PromptDelete()
  eq(Dialog:OpenKey(), "delete", "delete asks first")
  eq(Dialog.frame.alert:IsShown(), true, "with a warning")
  eq(Dialog.frame.input:IsShown(), false, "and no text field")
  eq(Dialog.frame.text:GetText():find("Raid night", 1, true) ~= nil, true, "names the outfit")
  Dialog.frame:RunScript("OnKeyDown", "ESCAPE")
  eq(Dialog:OpenKey(), nil, "Esc cancels")
  eq(#ns.db.customOutfits, 1, "nothing deleted on cancel")

  ns.UI.ItemList:PromptDelete()
  Dialog.frame.accept:RunScript("OnClick")
  eq(#ns.db.customOutfits, 0, "deleted")
  eq(ns.Outfits:Get(custom.id), nil, "gone from catalogue")
end)

local function previewCount()
  local count = 0
  for _ in pairs(ns.UI.Preview:GetSlots()) do count = count + 1 end
  return count
end

-- Simulates closing and reopening the window, with the model still loading.
local function reopenPreview()
  local model = ns.UI.Preview.model
  Mock.deferTimers = true
  model:RunScript("OnHide")
  model:RunScript("OnShow")
  return model
end

test("the preview tries pieces on once the model has loaded", function()
  local preview = ns.UI.Preview
  local model = reopenPreview()
  local loads = Mock.modelLoads
  eq(Mock.Worn(model), 0, "pieces sent before the load are dropped")
  Mock.FinishModelLoad(model)
  eq(Mock.Worn(model), previewCount(), "every piece on after the load")

  ns.UI.OutfitList:Select("d1-valor")
  eq(Mock.modelLoads, loads, "selecting an outfit does not reload the model")
  eq(model._worn[16731], true, "valor helm on the model")
  preview:RemoveItem("HEAD")
  eq(model._worn[16731], nil, "removed piece taken off")

  ns.db.ui.undressed = true
  preview:Render()
  eq(model._dressed, false, "undressed keeps the player's gear off")
  ns.db.ui.undressed = false
  preview:Render()
  eq(model._dressed, true, "player's gear back")

  Mock.RunTimers() -- the load fallback is stale by now and must do nothing
  Mock.deferTimers = false
end)

test("the preview stops waiting when OnModelLoaded never fires", function()
  local model = reopenPreview()
  Mock.FinishModelLoad(model, false) -- loaded from cache, no script call
  eq(ns.UI.Preview.modelReady, false, "still waiting")
  Mock.RunTimers()
  eq(ns.UI.Preview.modelReady, true, "fallback marks the model ready")
  eq(Mock.Worn(model), previewCount(), "every piece on")
  Mock.deferTimers = false
end)

test("the preview does not loop when Dress fires OnModelLoaded (Forever)", function()
  local preview = ns.UI.Preview
  Mock.dressFiresModelLoaded = true
  local model = reopenPreview()
  local ok, err = pcall(function()
    Mock.FinishModelLoad(model)
    local before = Mock.dressCalls
    ns.UI.OutfitList:Select("d1-valor")
    eq(Mock.dressCalls - before, 1, "one Dress per outfit change")
  end)
  Mock.dressFiresModelLoaded = false
  Mock.RunTimers()
  Mock.deferTimers = false
  assert(ok, err)
  eq(preview.applying, false, "guard released")
  eq(preview.modelReady, true, "model ready")
  eq(model._worn[16731], true, "valor helm on the model")
  eq(Mock.Worn(model), previewCount(), "every piece on")
end)

test("unknown item IDs do not break the pieces pane", function()
  Mock.unknownItems[55555] = true
  ns.UI.ItemList:SetOutfit({ id = "broken", name = "Broken", items = { { id = 55555, slot = "HEAD" } } })
  eq(ns.Items:Get(55555), false, "marked invalid")
  local row = ns.UI.ItemList.list.rows[1]
  eq(row.name:GetText(), "Unknown item #55555", "row explains the problem")
  eq(row.source:GetText():find("Source unknown", 1, true) ~= nil, true, "no-source guidance shown")

  -- A piece of a raid that is not open yet is often not in the client.
  Mock.unknownItems[55556] = true
  ns.UI.ItemList:SetOutfit({
    id = "early", name = "Early", instance = "HYJAL", items = { { id = 55556, slot = "HEAD" } },
  })
  eq(row.name:GetText(), ns.L.ITEM_NOT_RELEASED, "not released yet, not broken")
end)

test("slash commands", function()
  local before = ns.db.settings.tooltipSources
  SlashCmdList.MOGTRAIL("tooltip")
  eq(ns.db.settings.tooltipSources, not before, "tooltip toggled")
  SlashCmdList.MOGTRAIL("forget")
  eq(ns.UI.Dialog:OpenKey(), "forget", "forget asks first")
  ns.UI.Dialog.frame.cancel:RunScript("OnClick")
  eq(ns.UI.Dialog:OpenKey(), nil, "cancel closes it")
  ns.db.entrances.Somewhere = {}
  ns.db.diagnostics.probe = {}
  SlashCmdList.MOGTRAIL("forget")
  ns.UI.Dialog:Accept()
  eq(next(ns.db.learned), nil, "learned wiped")
  eq(next(ns.db.entrances), nil, "entrances wiped")
  eq(next(ns.db.diagnostics), nil, "saved reports wiped")
  SlashCmdList.MOGTRAIL("nonsense") -- prints help, must not error
  SlashCmdList.MOGTRAIL("")
  eq(MogtrailMainFrame:IsShown(), false, "empty command toggles window")
end)

test("a piece that never loads is not asked for forever", function()
  local list, Compat = ns.UI.OutfitList, ns.Compat
  local getInfo, create, refresh = Compat.GetItemInfo, Item.CreateFromItemID, list.Refresh
  local dead, refreshes = 720001, 0
  Compat.GetItemInfo = function(item) if item ~= dead then return getInfo(item) end end
  function Item:CreateFromItemID() return { ContinueOnItemLoad = function() end } end
  ns.UI.MainFrame:Show()
  list.Refresh = function() refreshes = refreshes + 1 end -- would ask again
  Mock.deferTimers = true
  local ok, err = pcall(function()
    list:LoadPieceNames({ { id = dead } })
    for _ = 1, 5 do Mock.RunTimers() end
  end)
  Mock.deferTimers = false
  Mock.RunTimers()
  Compat.GetItemInfo, Item.CreateFromItemID, list.Refresh = getInfo, create, refresh
  ns.UI.MainFrame:Hide()
  assert(ok, err)
  eq(refreshes, 0, "no refresh when nothing arrived")
end)

test("typing searches once, after a pause", function()
  local list = ns.UI.OutfitList
  ns.UI.MainFrame:Show()
  local refresh, refreshes = list.Refresh, 0
  list.Refresh = function(...) refreshes = refreshes + 1 return refresh(...) end
  Mock.deferTimers = true
  for _, text in ipairs({ "v", "va", "val" }) do
    list.search:SetText(text)
    list.search:RunScript("OnTextChanged")
  end
  eq(refreshes, 0, "nothing while typing")
  Mock.deferTimers = false
  Mock.RunTimers()
  eq(refreshes, 1, "one search")
  eq(list.query, "val", "for what was typed")
  list.Refresh = refresh
  list:ClearSearch()
  list:Refresh()
  ns.UI.MainFrame:Hide()
end)

test("dragging the minimap button moves it around the minimap", function()
  local button = MogtrailMinimapButton
  button:RunScript("OnDragStart")
  button:RunScript("OnUpdate") -- cursor at 0,0; minimap centre at 100,100
  button:RunScript("OnDragStop")
  eq(ns.db.settings.minimapAngle, 225, "angle toward the bottom-left")
  eq(button:GetScript("OnUpdate"), nil, "drag stopped")
end)

test("the minimap icon is masked round and fits inside the ring", function()
  local button = MogtrailMinimapButton
  eq(button.icon._masks and button.icon._masks[1], button.iconMask, "round mask on the icon")
  eq(button.iconMask ~= nil, true, "mask created")
  eq(button.icon._width <= 18 and button.icon._width > 0, true, "icon smaller than the ring's opening")
  eq(button.background._width >= button.icon._width, true, "dark disc behind the whole icon")
end)

local function resultFor(results, key)
  for _, result in ipairs(results) do
    if result.key == key then return result end
  end
  error("no probe result for " .. key, 2)
end

test("the expected interface number matches Mogtrail.toc", function()
  local interface
  for line in io.lines("Mogtrail.toc") do
    interface = interface or tonumber(line:match("^## Interface:%s*(%d+)"))
  end
  eq(interface, ns.Diagnostics.EXPECTED_INTERFACE, "toc interface")
end)

test("probe reports what the client lacks and saves it", function()
  local results = ns.Diagnostics:Probe()
  eq(resultFor(results, "build").ok, true, "build matches the toc")
  eq(resultFor(results, "collection").ok, true, "collection API in the mock")
  eq(resultFor(results, "sets").ok, false, "no sets API in the mock")
  eq(resultFor(results, "catalogue").ok, nil, "cross-check skipped without sets")
  eq(resultFor(results, "mapArt").ok, false, "no map art API in the mock")
  eq(resultFor(results, "journal").ok, false, "no encounter journal in the mock")
  eq(resultFor(results, "instances").ok, false, "no journal instances")
  eq(resultFor(results, "entrances").ok, false, "no entrances")
  eq(resultFor(results, "events").ok, true, "every event valid in the mock")
  eq(ns.db.diagnostics.probe.results, results, "results saved")
  eq(ns.db.diagnostics.sets, nil, "no sets saved")
  eq(ns.db.diagnostics.instances, nil, "no instances saved")
  eq(ns.db.diagnostics.entrances, nil, "no entrances saved")
end)

test("probe saves the journal's instances and entrances", function()
  local tier
  EJ_GetNumTiers = function() return 2 end
  EJ_SelectTier = function(index) tier = index end
  EJ_GetInstanceByIndex = function(index, isRaid)
    local list = {
      [1] = { dungeons = { { 1, "Hall of Thanes" }, { 2, "Scholomance" } }, raids = {} },
      [2] = { dungeons = {}, raids = { { 3, "Hyjal Summit" } } },
    }
    local entry = list[tier][isRaid and "raids" or "dungeons"][index]
    if entry then return entry[1], entry[2] end
  end
  -- Player on Elwynn (1429) under Eastern Kingdoms (1415) under Azeroth (947).
  C_Map.GetMapInfo = function(mapID)
    local parents = { [1429] = 1415, [1415] = 947, [947] = 0 }
    return { mapID = mapID, parentMapID = parents[mapID] }
  end
  C_Map.GetMapChildrenInfo = function(mapID)
    if mapID ~= 947 then return {} end
    return {
      { mapID = 1415, name = "Eastern Kingdoms", mapType = 2 },
      { mapID = 1422, name = "Western Plaguelands", mapType = 3 },
      { mapID = 1429, name = "Elwynn Forest", mapType = 3 },
    }
  end
  C_EncounterJournal = {
    GetDungeonEntrancesForMap = function(mapID)
      if mapID == 1415 then error("continent maps are skipped") end
      if mapID ~= 1422 then return {} end
      return { { name = "Scholomance", journalInstanceID = 2, position = { x = 0.69, y = 0.73 } } }
    end,
  }

  local ok, err = pcall(function()
    local results = ns.Diagnostics:Probe()
    eq(resultFor(results, "instances").ok, true, "instances found")
    eq(resultFor(results, "entrances").ok, true, "entrances found")
    local instances = ns.db.diagnostics.instances
    eq(#instances, 3, "every tier, dungeons and raids")
    eq(instances[3].name, "Hyjal Summit", "raid from tier 2")
    eq(instances[3].raid, true, "raid flag")
    local entrances = ns.db.diagnostics.entrances
    eq(#entrances, 1, "one entrance")
    eq(entrances[1].zone, "Western Plaguelands", "zone of the entrance")
    eq(entrances[1].mapID, 1422, "map of the entrance")
    eq(entrances[1].x, 0.69, "x")
    eq(entrances[1].journalInstanceID, 2, "journal instance")
  end)
  EJ_GetNumTiers, EJ_SelectTier, EJ_GetInstanceByIndex, C_EncounterJournal = nil, nil, nil, nil
  C_Map.GetMapInfo, C_Map.GetMapChildrenInfo = nil, nil
  assert(ok, err)
end)

test("probe reads every transmog set and its items", function()
  -- In this fake, source ID = item ID + 100000.
  C_TransmogSets = {
    GetAllSets = function()
      return {
        { setID = 189, name = "Battlegear of Valor", label = "Dungeon Set 1", classMask = 1 },
        { setID = 2098, name = "Manaflare Regalia", classMask = 128 },
      }
    end,
    GetAllSourceIDs = function(setID)
      if setID == 189 then return { 116731, 116733 } end
      return {}
    end,
    GetSetsContainingSourceID = function(sourceID)
      return sourceID == 116731 and { 189 } or {}
    end,
    GetSetInfo = function(setID) return { name = setID == 189 and "Battlegear of Valor" or "?" } end,
  }
  C_TransmogCollection.GetSourceInfo = function(sourceID) return { itemID = sourceID - 100000 } end
  C_TransmogCollection.GetItemInfo = function(itemID) return itemID + 200000, itemID + 100000 end
  C_Map.GetMapInfo = function() return { name = "Elwynn Forest" } end
  C_Map.GetMapArtLayers = function() return { {} } end
  C_Map.GetMapArtLayerTextures = function() return { 1, 2, 3, 4 } end

  local ok, err = pcall(function()
    local results = ns.Diagnostics:Probe()
    eq(resultFor(results, "sets").ok, true, "sets API found")
    eq(resultFor(results, "catalogue").ok, true, "valor helm is in a client set")
    eq(resultFor(results, "catalogue").detail:find("Battlegear of Valor", 1, true) ~= nil, true, "set named")
    eq(resultFor(results, "mapArt").ok, true, "map tiles found")

    local sets = ns.db.diagnostics.sets
    eq(#sets, 2, "every set saved")
    eq(sets[1].setID, 189, "set id")
    eq(sets[1].label, "Dungeon Set 1", "set label kept")
    eq(#sets[1].items, 2, "items of the first set")
    eq(sets[1].items[1], 16731, "item id from source id")
    eq(#sets[2].items, 0, "a set without sources has no items")

    -- Clients without GetAllSourceIDs: fall back to primary appearances.
    C_TransmogSets.GetAllSourceIDs = nil
    C_TransmogSets.GetSetPrimaryAppearances = function(setID)
      return setID == 189 and { { appearanceID = 116730, collected = false } } or {}
    end
    ns.Diagnostics:Probe()
    eq(ns.db.diagnostics.sets[1].items[1], 16730, "item from primary appearances")
  end)
  C_TransmogSets = nil
  C_TransmogCollection.GetSourceInfo = nil
  C_TransmogCollection.GetItemInfo = nil
  C_Map.GetMapInfo, C_Map.GetMapArtLayers, C_Map.GetMapArtLayerTextures = nil, nil, nil
  assert(ok, err)
end)

test("validate flags missing items, wrong slots, appearances and item sets", function()
  local EQUIP_LOC = {
    HEAD = "INVTYPE_HEAD", SHOULDER = "INVTYPE_SHOULDER", BACK = "INVTYPE_CLOAK",
    CHEST = "INVTYPE_CHEST", SHIRT = "INVTYPE_BODY", TABARD = "INVTYPE_TABARD",
    WRIST = "INVTYPE_WRIST", HANDS = "INVTYPE_HAND", WAIST = "INVTYPE_WAIST",
    LEGS = "INVTYPE_LEGS", FEET = "INVTYPE_FEET", MAINHAND = "INVTYPE_WEAPON",
    OFFHAND = "INVTYPE_SHIELD", RANGED = "INVTYPE_RANGED",
  }
  local total = 0
  for _, outfit in ipairs(ns.Data.Outfits) do
    for _, item in ipairs(outfit.items) do
      Mock.equipLocs[item.id] = EQUIP_LOC[item.slot]
      -- The client gives an item its set wherever the catalogue uses it
      -- (looks reuse set pieces), so a set-less outfit does not clear it.
      if outfit.itemSet then Mock.itemSets[item.id] = outfit.itemSet end
      Mock.itemNames[item.id] = item.name
      total = total + 1
    end
  end

  local function validate()
    local result
    ns.Diagnostics:Validate(function(report) result = report end)
    assert(result, "validate finished")
    return result
  end

  local ok, err = pcall(function()
    local report = validate()
    eq(report.checked, total, "every built-in piece checked")
    eq(report.outfits, #ns.Data.Outfits, "every built-in outfit")
    eq(report.unchecked, 0, "every piece loaded")
    eq(report.notReleased, 0, "every piece is in the client")
    eq(#report.problems, 0, "clean catalogue")

    Mock.unknownItems[16731] = true          -- valor helm
    Mock.equipLocs[16733] = "INVTYPE_LEGS"   -- valor shoulders
    C_TransmogCollection.GetItemInfo = function(itemID)
      if itemID == 16730 then return nil end -- valor chest
      return 1, 2
    end
    Mock.itemSets[16735] = nil               -- valor bracers: in no set
    Mock.itemSets[16737] = 999               -- valor gloves: another set
    Mock.unknownItems[280455] = true         -- Hyjal helm: raid not open yet
    Mock.itemNames[4332] = "Bright Blue Shirt" -- a look piece with the wrong name
    Mock.itemArmor[280058] = 4                 -- a "Mail" outfit piece the client calls plate
    Mock.itemArmor[275006] = 4                 -- plate in a Plate outfit: fine
    report = validate()
    eq(#report.problems, 7, "seven problems")
    eq(report.problems[6].itemID, 280058, "wrong armor type reported")
    eq(report.problems[6].problem, "catalogue says Mail, client says Plate", "names both armor types")
    eq(report.problems[7].itemID, 4332, "wrong name reported")
    eq(report.problems[7].problem:find("Bright Blue Shirt", 1, true) ~= nil, true, "says what the client calls it")
    eq(report.notReleased, 1, "the Hyjal helm is counted, not a problem")
    eq(report.problems[1].itemID, 16731, "missing item first")
    eq(report.problems[1].problem, ns.L.VALIDATE_MISSING, "missing item")
    eq(report.problems[2].itemID, 16733, "wrong slot second")
    eq(report.problems[2].problem:find("Legs", 1, true) ~= nil, true, "says the real slot")
    eq(report.problems[3].itemID, 16730, "no appearance third")
    eq(report.problems[4].itemID, 16735, "bracers not in the set")
    eq(report.problems[4].problem:find(ns.L.VALIDATE_NO_SET, 1, true) ~= nil, true, "says no item set")
    eq(report.problems[5].itemID, 16737, "gloves in another set")
    eq(report.problems[5].problem:find("999", 1, true) ~= nil, true, "names the client's set")
    eq(ns.db.diagnostics.validate, report, "report saved")

    local printed = #Mock.printed
    SlashCmdList.MOGTRAIL("validate")
    eq(#Mock.printed, printed + 11, "loading, summary, seven problems, not released, saved note")
    SlashCmdList.MOGTRAIL("probe")
    eq(Mock.printed[#Mock.printed]:find("SavedVariables", 1, true) ~= nil, true, "probe ends with the saved note")
  end)
  Mock.unknownItems[16731] = nil
  Mock.unknownItems[280455] = nil
  wipe(Mock.equipLocs)
  wipe(Mock.itemSets)
  wipe(Mock.itemNames)
  wipe(Mock.itemArmor)
  C_TransmogCollection.GetItemInfo = nil
  assert(ok, err)
end)

-- Leaves the instance, stands at (x, y) on Eastern Plaguelands and walks
-- into `instance` `delay` seconds after the last position sample.
local function walkIn(x, y, options)
  options = options or {}
  Mock.inInstance, Mock.zone = false, "Eastern Plaguelands"
  Mock.FireEvent("PLAYER_ENTERING_WORLD", false, false)
  Mock.position = { mapID = 1423, x = x, y = y }
  Mock.clock = Mock.clock + 10
  ns.Entrances:Sample()
  Mock.clock = Mock.clock + (options.delay or 1)
  Mock.inInstance, Mock.zone = true, options.instance or "Stratholme"
  Mock.instanceType, Mock.instanceID = options.type, 329
  Mock.FireEvent("PLAYER_ENTERING_WORLD", false, options.reload or false)
  Mock.instanceType = nil
end

local function spotCount(instanceName)
  local count = 0
  for _ in pairs(ns.db.entrances[instanceName] or {}) do count = count + 1 end
  return count
end

local function resetPlace()
  Mock.inInstance, Mock.zone, Mock.instanceID = false, "Elwynn Forest", nil
  Mock.position = { mapID = 1429, x = 0.42, y = 0.65 }
end

test("walking into a dungeon learns its entrance", function()
  local Entrances = ns.Entrances
  local ok, err = pcall(function()
    walkIn(0.31, 0.15)
    local spot = Entrances:Get("STRAT")
    assert(spot, "entrance learned")
    eq(spot.mapID, 1423, "map")
    eq(spot.x, 0.31, "x")
    eq(spot.zone, "Eastern Plaguelands", "zone")
    eq(spot.count, 1, "count")
    eq(spot.instanceID, 329, "instance id")
    eq(Entrances:Get("Stratholme"), spot, "found by name too")

    walkIn(0.312, 0.152) -- the same portal again
    eq(spotCount("Stratholme"), 1, "same spot")
    eq(spot.count, 2, "counted twice")
    eq(math.abs(spot.x - 0.311) < 1e-9, true, "position averaged")

    walkIn(0.80, 0.80) -- e.g. summoned in from elsewhere
    eq(spotCount("Stratholme"), 2, "a second spot")
    eq(Entrances:Get("STRAT"), spot, "the most-used spot wins")

    walkIn(0.5, 0.5, { delay = 30 })
    walkIn(0.6, 0.6, { reload = true })
    eq(spotCount("Stratholme"), 2, "stale samples and reloads record nothing")
    walkIn(0.7, 0.7, { instance = "Warsong Gulch", type = "pvp" })
    eq(ns.db.entrances["Warsong Gulch"], nil, "battlegrounds are not recorded")

    for i = 1, 5 do
      walkIn(i / 10, 0.1, { instance = "Scholomance" })
    end
    eq(spotCount("Scholomance"), 4, "at most four spots")
    eq(ns.db.entrances.Scholomance["1423:25:5"] ~= nil, true, "the newest spot is kept")
  end)
  resetPlace()
  assert(ok, err)
end)

test("the Map button uses a learned entrance for dungeon drops", function()
  local locatable = ns.Sources:GetLocatable(16725) -- lightforge boots, Balnazzar, Stratholme
  assert(locatable, "located through the Stratholme entrance")
  eq(locatable.entrance, "Stratholme", "entrance name")
  eq(locatable.mapID, 1423, "entrance map")
  eq(locatable.npc, "Balnazzar", "boss kept")
  eq(ns.Sources:GetLocatable(16733), nil, "no Upper Blackrock Spire entrance learned")

  local waypoints = #Mock.waypoints
  ns.Waypoints:Navigate(locatable, "Lightforge Boots")
  eq(#Mock.waypoints, waypoints + 1, "waypoint set")
  eq(Mock.printed[#Mock.printed]:find("Stratholme entrance", 1, true) ~= nil, true, "says it is the entrance")

  -- A learned in-instance source (no coords, zone = instance) works too.
  ns.db.learned[20999] = { ["trash::Stratholme"] = { kind = "trash", zone = "Stratholme", learned = true, count = 1 } }
  eq(ns.Sources:GetLocatable(20999).entrance, "Stratholme", "learned source inside the instance")
  ns.db.learned[20999] = nil
end)

test("the source map shows where a piece comes from", function()
  local ItemList = ns.UI.ItemList
  local map = ItemList.sourceMap
  -- A 1002x668 zone in 256-pixel tiles: 4 columns, 3 rows.
  C_Map.GetMapArtLayers = function()
    return { { layerWidth = 1002, layerHeight = 668, tileWidth = 256, tileHeight = 256 } }
  end
  C_Map.GetMapArtLayerTextures = function()
    local tiles = {}
    for index = 1, 12 do tiles[index] = 5000 + index end
    return tiles
  end

  local ok, err = pcall(function()
    ns.UI.OutfitList:Select("d1-valor")
    eq(map:IsShown(), true, "shown for an outfit")
    -- Valor's helm drops in Scholomance, whose entrance was learned above.
    eq(map.entry.entrance, "Scholomance", "first piece with a position")
    eq(map.entry.mapID, 1423, "entrance map")
    eq(map.tileCount, 12, "every tile drawn")
    eq(map.message:IsShown(), false, "no message")
    -- The art area is 300x132 in the mock; the zone is fitted and centered.
    local scale = math.min(300 / 1002, 132 / 668)
    local offsetX = (300 - 1002 * scale) / 2
    eq(math.abs(map.pinX - (offsetX + map.entry.x * 1002 * scale)) < 1e-6, true, "pin at the entrance")
    eq(map.label:GetText():find("Scholomance entrance", 1, true) ~= nil, true, "label says what")

    local legsRow
    for _, row in ipairs(ItemList.list.rows) do
      if row:IsShown() and row.item.slot == "LEGS" then legsRow = row end
    end
    legsRow:RunScript("OnEnter")
    eq(map.entry.entrance, "Stratholme", "hovered piece: Rivendare's legs")
    legsRow:RunScript("OnLeave")
    eq(map.entry.entrance, "Scholomance", "back to the outfit's first piece")

    local waypoints = #Mock.waypoints
    map:RunScript("OnClick")
    eq(#Mock.waypoints, waypoints + 1, "click sets a waypoint")
    eq(Mock.waypoints[#Mock.waypoints].mapID, 1423, "on the entrance's map")

    ItemList:ShowSource({ id = 16733, slot = "SHOULDER" }) -- Upper Blackrock Spire: no entrance known
    eq(map.entry, false, "no position")
    eq(map.message:GetText(), ns.L.MAP_NO_POSITION, "says how to get one")
    eq(map.tileCount, 0, "no tiles")
    -- Its tooltip title is a function that returns nil here: no tooltip, no error.
    GameTooltip:SetText("before")
    map:RunScript("OnEnter")
    eq(GameTooltip:GetText(), "before", "no tooltip without a position")
  end)
  C_Map.GetMapArtLayers, C_Map.GetMapArtLayerTextures = nil, nil
  assert(ok, err)

  ItemList:ShowSource(nil)
  eq(map.message:GetText(), ns.L.MAP_NO_ART, "no map art: says so")
  eq(map.entry ~= nil, true, "the line and the click stay")
  ItemList:SetOutfit(nil)
  eq(map:IsShown(), false, "hidden without an outfit")
end)

test("pieces of sets the catalogue lacks are learned as Discovered outfits", function()
  local ItemSets = ns.ItemSets
  -- A set the guides have not published: 9001, three items, two heads.
  Mock.itemSets[300001], Mock.itemSets[300002], Mock.itemSets[300003] = 9001, 9001, 9001
  Mock.equipLocs[300001], Mock.equipLocs[300002], Mock.equipLocs[300003] =
    "INVTYPE_HEAD", "INVTYPE_CHEST", "INVTYPE_HEAD"
  Mock.itemArmor[300001] = 3
  Mock.setNames[9001] = "Krol'dok Battlegear"

  local ok, err = pcall(function()
    eq(ItemSets:Observe(300001), true, "first piece learned")
    local outfit = ns.Outfits:Get("set-9001")
    assert(outfit, "discovered outfit")
    eq(outfit.name, "Krol'dok Battlegear", "set name from the client")
    eq(outfit.category, "discovered", "category")
    eq(outfit.armor, "MAIL", "armor from the item")
    eq(#outfit.items, 1, "one piece so far")
    eq(ItemSets:Observe(300001), false, "seen again: nothing new")

    Mock.loot = { { link = Mock.ItemLink(300002), guid = "Creature-0-1-2-3-4-5" } }
    Mock.FireEvent("LOOT_READY")
    Mock.FireEvent("LOOT_CLOSED")
    outfit = ns.Outfits:Get("set-9001")
    eq(#outfit.items, 2, "chest learned from loot")
    eq(outfit.items[1].slot, "HEAD", "pieces sorted by slot")
    eq(ItemSets:Observe(300003), false, "a second head does not replace the first")
    eq(#ns.Outfits:Query("", { category = "discovered" }), 1, "listed under Discovered")
    eq(ns.Outfits:GetOutfitsForItem(300002)[1].id, "set-9001", "tooltips can name the set")

    Mock.itemSets[16731] = 189
    eq(ItemSets:Observe(16731), false, "sets in the catalogue are not learned again")
    Mock.itemSets[300004], Mock.equipLocs[300004] = 1778, "INVTYPE_HEAD"
    eq(ItemSets:Observe(300004), false, "nor are copies of them")

    -- No name yet: a placeholder, then the real name once the client has it.
    Mock.itemSets[300010] = 9002
    ItemSets:Observe(300010)
    eq(ns.Outfits:Get("set-9002").name, "Item set 9002", "placeholder name")
    Mock.setNames[9002] = "Late Name"
    eq(ItemSets:Observe(300010), true, "the name counts as news")
    eq(ns.Outfits:Get("set-9002").name, "Late Name", "real name")

    -- Tooltips, bags and worn gear teach sets too.
    Mock.itemSets[300020], Mock.itemSets[300021], Mock.itemSets[300022] = 9003, 9004, 9005
    Mock.tooltipPostCalls[1](GameTooltip, { id = 300020 })
    eq(ns.Outfits:Get("set-9003") ~= nil, true, "from a tooltip")
    local Compat = ns.Compat
    local numSlots, itemInBag = Compat.GetContainerNumSlots, Compat.GetContainerItemID
    Compat.GetContainerNumSlots = function(bag) return bag == 0 and 1 or 0 end
    Compat.GetContainerItemID = function() return 300021 end
    GetInventoryItemID = function(_, slot) return slot == 1 and 300022 or nil end
    local scanned, scanErr = pcall(ItemSets.Scan, ItemSets)
    Compat.GetContainerNumSlots, Compat.GetContainerItemID = numSlots, itemInBag
    GetInventoryItemID = nil
    assert(scanned, scanErr)
    eq(ns.Outfits:Get("set-9004") ~= nil, true, "from the bags")
    eq(ns.Outfits:Get("set-9005") ~= nil, true, "from worn gear")

    ns.db.settings.learnSources = false
    Mock.itemSets[300030] = 9006
    eq(ItemSets:Observe(300030), false, "learning off: nothing recorded")
    ns.db.settings.learnSources = true

    SlashCmdList.MOGTRAIL("forget")
    ns.UI.Dialog:Accept()
    eq(next(ns.db.learnedSets), nil, "forget clears learned sets")
    eq(ns.Outfits:Get("set-9001"), nil, "and their outfits")
  end)
  wipe(Mock.itemSets)
  wipe(Mock.equipLocs)
  wipe(Mock.itemArmor)
  wipe(Mock.setNames)
  Mock.loot = {}
  ns.db.settings.learnSources = true
  assert(ok, err)
end)

local function printedSince(mark, text)
  for i = mark + 1, #Mock.printed do
    if Mock.printed[i]:find(text, 1, true) then return true end
  end
  return false
end

test("/mogtrail scan learns every set in an ID range at once", function()
  local ItemSets = ns.ItemSets
  -- 400001-400010: two pieces of set 9101, one of 9102 (slow to load), one
  -- of a catalogue set, a ring (not wearable for transmog) and one item the
  -- server never answers.
  Mock.itemSets[400001], Mock.itemSets[400002], Mock.itemSets[400003] = 9101, 9101, 9102
  Mock.itemSets[400004] = 189
  Mock.equipLocs[400001], Mock.equipLocs[400002] = "INVTYPE_HEAD", "INVTYPE_CHEST"
  Mock.equipLocs[400005] = "INVTYPE_FINGER"
  Mock.setNames[9101] = "Scanned Battlegear"
  Mock.unknownItems[400003], Mock.unknownItems[400007] = true, true
  Mock.deferTimers = true
  ns.db.settings.learnSources = false -- asked for, so it runs anyway

  local ok, err = pcall(function()
    local mark = #Mock.printed
    eq(ItemSets:StartScan(400001, 400010), true, "scan starts")
    eq(ItemSets:StartScan(400001, 400010), false, "only one scan at a time")
    SlashCmdList.MOGTRAIL("scan")
    eq(printedSince(mark, "already running"), true, "the command says it is running")

    Mock.RunTimers() -- step 1: walk the IDs locally
    eq(printedSince(mark, "Found 9 wearable items"), true, "the ring is left out")
    Mock.RunTimers() -- step 2: load them
    eq(printedSince(mark, "Scan 77% done, 1 new sets"), true, "progress every 10%")
    eq(ns.Outfits:Get("set-9101") ~= nil, true, "sets show up while it runs")
    Mock.unknownItems[400003] = nil -- the server answers later
    for _ = 1, 100 do
      if not ItemSets:ScanProgress() then break end
      Mock.RunTimers()
    end
    eq(ItemSets:ScanProgress(), nil, "scan finished")

    local outfit = ns.Outfits:Get("set-9101")
    assert(outfit, "set 9101 learned")
    eq(outfit.name, "Scanned Battlegear", "with its name")
    eq(#outfit.items, 2, "both pieces")
    eq(ns.Outfits:Get("set-9102") ~= nil, true, "a slow item is waited for")
    eq(ns.db.learnedSets[189], nil, "catalogue sets are not learned")

    local result = ns.db.diagnostics.scan
    eq(result.done, true, "report saved as done")
    eq(result.candidates, 9, "wearable items")
    eq(result.inSets, 4, "items in sets")
    eq(result.newSets, 2, "new sets")
    eq(result.failed, 1, "the item that never loaded")
    eq(printedSince(mark, "Scan done"), true, "says when done")
    eq(printedSince(mark, "Sets > Discovered"), true, "and where to look")

    -- Stopping keeps what was found and saves a partial report.
    mark = #Mock.printed
    SlashCmdList.MOGTRAIL("scan stop")
    eq(printedSince(mark, "No scan is running"), true, "nothing to stop")
    ItemSets:StartScan(400001, 400010)
    SlashCmdList.MOGTRAIL("Scan Stop")
    eq(ItemSets:ScanProgress(), nil, "stopped")
    eq(ns.db.diagnostics.scan.done, false, "partial report")
    Mock.RunTimers()
    eq(ItemSets:ScanProgress(), nil, "a stopped scan does not come back")
    eq(ns.Outfits:Get("set-9101") ~= nil, true, "learned sets kept")

    ItemSets:StartScan(400001, 400010)
    ItemSets:ForgetAll()
    eq(ItemSets:ScanProgress(), nil, "forget stops a scan")
  end)
  Mock.deferTimers = false
  Mock.RunTimers()
  ns.ItemSets:ForgetAll()
  wipe(Mock.itemSets)
  wipe(Mock.equipLocs)
  wipe(Mock.setNames)
  Mock.unknownItems[400003], Mock.unknownItems[400007] = nil, nil
  ns.db.settings.learnSources = true
  assert(ok, err)
end)

test("the Options button starts the scan, shows progress and stops it", function()
  local options, ItemSets = ns.UI.Options, ns.ItemSets
  local button = options.scanButton
  Mock.deferTimers = true -- the default range is far too big to run here
  local ok, err = pcall(function()
    eq(button:GetText(), ns.L.OPT_SCAN, "idle label")
    button:RunScript("OnClick")
    eq(ItemSets:ScanProgress(), 0, "click starts a scan")
    eq(button:GetText(), "Stop finding sets (0%)", "running label")
    button:RunScript("OnClick")
    eq(ItemSets:ScanProgress(), nil, "second click stops it")
    eq(button:GetText(), ns.L.OPT_SCAN, "idle again")

    SlashCmdList.MOGTRAIL("scan") -- the command updates the button too
    eq(button:GetText(), "Stop finding sets (0%)", "label follows /mogtrail scan")
    ItemSets:ForgetAll()
    eq(button:GetText(), ns.L.OPT_SCAN, "forget resets the label")
  end)
  ItemSets:StopScan()
  Mock.deferTimers = false
  Mock.RunTimers()
  assert(ok, err)
end)

local L = ns.L

test("the window remembers where it was moved, its size and scale", function()
  local frame, options = MogtrailMainFrame, ns.UI.Options
  local window = ns.db.ui.window
  rawset(frame, "GetPoint", function() return "TOPLEFT", UIParent, "BOTTOMLEFT", 40, 700 end)
  frame:SetSize(1100, 650)
  frame:RunScript("OnDragStop")
  eq(window.point, "TOPLEFT", "point saved")
  eq(window.relativePoint, "BOTTOMLEFT", "relative point saved")
  eq(window.x, 40, "x saved")
  eq(window.y, 700, "y saved")
  eq(window.width, 1100, "width saved on move")

  frame:SetSize(1200, 700)
  frame.resizeGrip:RunScript("OnMouseDown", "LeftButton")
  frame.resizeGrip:RunScript("OnMouseUp", "LeftButton")
  eq(window.width, 1200, "width saved on resize")
  eq(window.height, 700, "height saved on resize")

  local function percent() return math.floor(frame:GetScale() * 100 + 0.5) end
  options:Toggle()
  eq(options.scaleValue:GetText(), "100%", "scale shown")
  options.scaleUp:RunScript("OnClick")
  eq(percent(), 105, "one step bigger")
  eq(options.scaleValue:GetText(), "105%", "label follows")
  for _ = 1, 20 do options.scaleUp:RunScript("OnClick") end
  eq(percent(), 130, "capped at 130%")
  for _ = 1, 30 do options.scaleDown:RunScript("OnClick") end
  eq(percent(), 70, "floored at 70%")

  options.resetWindow:RunScript("OnClick")
  eq(next(window), nil, "saved geometry forgotten")
  eq(percent(), 100, "default scale")
  eq(frame:GetWidth(), 1110, "default width")
  eq(options.scaleValue:GetText(), "100%", "label reset")
  options:Toggle()
  rawset(frame, "GetPoint", nil)
end)

test("the header tabs switch modes and the header shows collection progress", function()
  local MainFrame, list = ns.UI.MainFrame, ns.UI.OutfitList
  local before = ns.db.ui.browse.mode
  local ok, err = pcall(function()
    list.tabs.themes:RunScript("OnClick")
    eq(ns.db.ui.browse.mode, "themes", "tab click opens the mode")
    eq(list.heading:GetText(), "Themes", "the pane heading names it")
    eq(list.tabs.themes._highlightLocked, true, "open tab marked")
    eq(list.tabs.sets._highlightLocked, false, "others not")
    eq(list.tabs.themes.selected:IsShown(), true, "as a saffron pill")
    eq(list.tabs.sets.selected:IsShown(), false, "the others plain")

    local optionsFrame = ns.UI.Options.frame
    MainFrame.header.options:RunScript("OnClick")
    eq(optionsFrame:IsShown(), true, "Options opens from the header")
    MainFrame.header.options:RunScript("OnClick")
    eq(optionsFrame:IsShown(), false, "and closes again")

    MainFrame:UpdateProgress()
    local header = MainFrame.header
    local collected, total = header.progress:GetText():match("^(%d+) / (%d+) pieces")
    collected, total = tonumber(collected), tonumber(total)
    assert(collected and total and total > 0, "progress text: " .. header.progress:GetText())
    local live, count = {}, 0
    for _, outfit in ipairs(ns.Outfits:All()) do
      for _, item in ipairs((outfit.custom or ns.Outfits:GetStatus(outfit) ~= "live") and {} or outfit.items) do
        if not live[item.id] then live[item.id], count = true, count + 1 end
      end
    end
    eq(live[22418], nil, "Naxxramas pieces are not counted")
    eq(tonumber(total), count, "only pieces that can be had today")
    assert(collected > 0, "pieces collected in earlier tests count")
    eq(header.bar:GetValue(), collected / total, "bar matches the text")
    if collected * 100 < total then
      eq(header.progress:GetText():find("(<1%)", 1, true) ~= nil, true, "a few pieces read <1%, not 0%")
    end

    Mock.collected[16731] = nil -- a Valor piece collected earlier
    MainFrame:UpdateProgress()
    eq(header.progress:GetText():match("^(%d+)"), tostring(collected - 1), "follows the collection")
    Mock.collected[16731] = true

    local api = C_TransmogCollection
    C_TransmogCollection = nil
    MainFrame:UpdateProgress()
    C_TransmogCollection = api
    eq(header.progress:GetText(), ns.L.HEADER_NO_TRACKING, "says when the client cannot tell")
    eq(header.bar:GetValue(), 0, "and the ring is empty")
  end)
  list:SetMode(before)
  assert(ok, err)
end)

test("Telar widgets: filter chips, rounded shapes and shipped media", function()
  local UI, list = ns.UI, ns.UI.OutfitList

  -- A chip answers like a checkbox and shows its state with a tick too.
  local chip = list.filterChecks.myClass
  local was = ns.db.ui.filters.myClass
  chip:SetChecked(true)
  eq(chip.tick:IsShown(), true, "on: tick shown")
  chip:SetChecked(false)
  eq(chip.tick:IsShown(), false, "off: tick hidden")
  chip:SetChecked(true) -- the client flips it before OnClick
  chip:RunScript("OnClick")
  eq(ns.db.ui.filters.myClass, true, "a click sets the filter")
  chip:SetChecked(was)
  chip:RunScript("OnClick")
  eq(ns.db.ui.filters.myClass, was, "and back")

  -- Button text lives on the button's own label (the client's button text
  -- drew nothing), and an "auto" button follows it.
  local frame = CreateFrame("Frame")
  local button = UI.CreateButton(frame, "Save look", "auto")
  eq(button.label:GetText(), "Save look", "label shows the text")
  eq(button:GetText(), "Save look", "and the button answers with it")
  button:SetText("A much longer label")
  eq(button.label:GetText(), "A much longer label", "SetText reaches the label")
  eq(button:GetWidth() > 100, true, "auto width follows the label")

  -- Shapes: seven textures, fourteen with an edge, corners from the disc.
  local plain = UI.CreateShape(frame, { radius = 8 })
  eq(#plain.fill, 7, "corners and bands")
  eq(#plain.edge, 0, "no edge asked")
  local edged = UI.CreateShape(frame, { radius = 8, edge = UI.COLORS.border })
  eq(#edged.fill + #edged.edge, 14, "an edge doubles it")
  eq(plain.fill[1]:GetTexture(), "Interface\\AddOns\\Mogtrail\\Media\\Textures\\Circle", "corner path intact")
  plain:Hide()
  eq(plain:IsShown(), false, "hides as one")
  eq(plain.fill[7]:IsShown(), false, "every part")

  -- Every texture and font the UI names ships with the addon.
  local function shipped(path)
    local file = path:gsub("^Interface\\AddOns\\Mogtrail\\", ""):gsub("\\", "/")
    if not file:find("%.%a+$") then file = file .. ".tga" end
    local handle = io.open(file, "rb")
    if handle then handle:close() end
    return handle ~= nil
  end
  local textures = {
    "circle", "weave", "collected", "owned", "missing", "upcoming", "unannounced", "rotate", "back",
  }
  for _, key in ipairs(textures) do
    eq(shipped(UI.ICONS[key]), true, "texture " .. key)
  end
  for role, path in pairs(UI.FONTS) do
    eq(shipped(path), true, "font " .. role)
  end
  eq(UI.OWN_FONTS, true, "English client uses the shipped fonts")
end)

test("hovering an outfit lists every piece and whether it is collected", function()
  local valor = ns.Outfits:Get("d1-valor") -- every piece collected earlier
  local row = ns.UI.OutfitList.list.rows[1]
  local saved = row.entry
  row.entry = { kind = "outfit", outfit = valor }
  GameTooltip._lines = {}
  row:RunScript("OnEnter")
  eq(GameTooltip:GetText(), valor.name, "outfit name as title")
  local pieces, collected = 0, 0
  for _, line in ipairs(GameTooltip._lines) do
    if line:find("\t", 1, true) then
      pieces = pieces + 1
      if line:find(ns.UI.ICONS.collected .. ":0|t", 1, true) then collected = collected + 1 end
    end
  end
  eq(pieces, #valor.items, "a line per piece, with its status")
  eq(collected, #valor.items, "collected pieces marked")
  local progress = false
  for _, line in ipairs(GameTooltip._lines) do
    if line == L.PROGRESS_LONG:format(#valor.items, #valor.items) then progress = true end
  end
  eq(progress, true, "progress line")
  row:RunScript("OnLeave")
  row.entry = saved
  ns.UI.OutfitList.list:Render()
end)

test("the count says how many outfits the filters hide; a click clears them", function()
  local list = ns.UI.OutfitList
  list:SetMode("sets")
  list:ClearFilters()
  eq(list.countButton.hidden, 0, "nothing hidden")
  eq(list.count:GetText(), L.OUTFIT_COUNT:format(#list.results), "plain count")

  list.search:SetText("e")
  list.search:RunScript("OnTextChanged", true)
  local found = #list.results
  local myClass = list.filterChecks.myClass
  myClass:SetChecked(true)
  myClass:RunScript("OnClick")
  local hidden = found - #list.results
  assert(hidden > 0, "my class should hide some sets")
  eq(list.countButton.hidden, hidden, "hidden counted within the search")
  eq(list.count:GetText(), L.COUNT_HIDDEN:format(L.OUTFIT_COUNT:format(#list.results), hidden), "label says so")

  list.countButton:RunScript("OnEnter")
  eq(GameTooltip:GetText(), L.HIDDEN_TITLE:format(hidden), "tooltip names the hidden count")
  eq(list:ActiveFiltersText():find(L.FILTER_MY_CLASS, 1, true) ~= nil, true, "and the filter that is on")
  list.countButton:RunScript("OnLeave")

  list.countButton:RunScript("OnClick")
  eq(ns.db.ui.filters.myClass, false, "filters off")
  eq(myClass:GetChecked(), false, "checkbox follows")
  eq(list.search:GetText(), "e", "search kept")
  eq(#list.results, found, "every match back")
  eq(list.countButton.hidden, 0, "nothing hidden now")
  list:ClearFilters()
end)

test("labels in our fonts are set again when the window shows", function()
  -- In game, labels set once stayed blank until set again (2026-12-05).
  local MainFrame = ns.UI.MainFrame
  local label = MainFrame.header.options.label
  local before = label:GetText()
  local sets = 0
  label.SetText = function(self, text)
    sets = sets + 1
    self._text = text or ""
  end
  MainFrame:Hide()
  MainFrame:Show()
  label.SetText = nil -- back to the mock's
  eq(sets >= 2, true, "Options label set again on show")
  eq(label:GetText(), before, "and keeps its text")
  eq(ns.UI.RepaintText() > 20, true, "every label in our fonts is known")
end)

test("rotate buttons turn the model a step, and keep turning while held", function()
  local preview = ns.UI.Preview
  preview:ResetView()
  preview.rotateRight:RunScript("OnMouseDown", "LeftButton")
  local stepped = preview.facing
  eq(stepped > 0, true, "a click turns one step")
  local arrow = preview.rotateRight.arrow
  eq(arrow:GetTexture(), ns.UI.ICONS.rotate, "Telar arrow, not the game's")
  eq(select(1, arrow:GetVertexColor()), ns.UI.COLORS.onAccent[1], "the arrow darkens on saffron while held")
  eq(preview.rotateRight.shape.fill[1]:GetVertexColor(), ns.UI.COLORS.accent[1], "the button turns saffron")
  preview.model:RunScript("OnUpdate", 0.5)
  eq(preview.facing > stepped, true, "holding keeps turning")
  eq(preview.model._facing, preview.facing, "the model follows")
  preview.rotateRight:RunScript("OnMouseUp", "LeftButton")
  eq(select(1, arrow:GetVertexColor()), ns.UI.COLORS.textSoft[1], "and lightens again on release")
  local stopped = preview.facing
  preview.model:RunScript("OnUpdate", 0.5)
  eq(preview.facing, stopped, "letting go stops")
  preview.rotateLeft:RunScript("OnMouseDown", "LeftButton")
  preview.rotateLeft:RunScript("OnMouseUp", "LeftButton")
  eq(preview.facing < stopped, true, "left turns back")
  preview:ResetView()
end)

-- Reviewed 2026-12-06: the armor chip on Plate still listed looks with
-- cloth, and the client files cloaks as cloth.
test("a cloak is no cloth, and the armor filter never shows another type", function()
  local Outfits, Compat = ns.Outfits, ns.Compat
  local plate, mixed, cloth
  local ok, err = pcall(function()
    Mock.itemArmor[910001], Mock.itemArmor[910002] = 4, 4
    Mock.itemArmor[910003], Mock.equipLocs[910003] = 1, "INVTYPE_CLOAK"
    Mock.itemArmor[910011], Mock.itemArmor[910012] = 4, 1
    plate = Outfits:SaveCustom("Plate look", { HEAD = 910001, CHEST = 910002, BACK = 910003 })
    mixed = Outfits:SaveCustom("Mixed look", { HEAD = 910011, CHEST = 910012 })
    cloth = Outfits:SaveCustom("Cloth look", { CHEST = 910012, BACK = 910003 })
    plate.class, mixed.class, cloth.class = nil, nil, nil -- saved by a warrior; any class here
    local function ids(list)
      local set = {}
      for _, entry in ipairs(list) do set[entry.id] = true end
      return set
    end

    eq(Compat.GetArmorType(910003), nil, "a cloak has no armor type")
    eq(Compat.GetArmorType(910001), "PLATE", "a plate helm has")

    local platePick = ids(Outfits:Query("", { custom = true, armor = "PLATE" }))
    eq(platePick[plate.id], true, "all plate (and a cloak): plate")
    eq(platePick[mixed.id], nil, "plate and cloth: not plate")
    local clothPick = ids(Outfits:Query("", { custom = true, armor = "CLOTH" }))
    eq(clothPick[plate.id], nil, "its cloak does not make it cloth")
    eq(clothPick[mixed.id], nil, "nor is the mixed look cloth")

    Mock.playerClass = "MAGE"
    local mage = ids(Outfits:Query("", { custom = true, myClass = true }))
    eq(mage[plate.id], nil, "a plate look with a cloak is not a mage's")
    eq(mage[mixed.id], nil, "nor one with a plate helm over a cloth robe")
    eq(mage[cloth.id], true, "a cloth robe and a cloak are")
    Mock.playerClass = "WARRIOR"

    local cloaks = ids(Outfits:Pieces("", { slot = "BACK", armor = "CLOTH" }))
    eq(cloaks[910003], true, "cloaks pass any armor type")
    eq(Outfits:Pieces("", { slot = "BACK", armor = "PLATE" })[1].armor, nil, "and are labelled with none")
    local plateHeads = ids(Outfits:Pieces("", { slot = "HEAD", armor = "PLATE" }))
    eq(plateHeads[910011], true, "a mixed look's plate helm is a plate piece")
    eq(ids(Outfits:Pieces("", { slot = "HEAD", armor = "CLOTH" }))[910011], nil, "and not a cloth one")
    eq(ids(Outfits:Pieces("", { slot = "CHEST", armor = "CLOTH" }))[910012], true, "its robe is")
  end)
  Mock.playerClass = "WARRIOR"
  if plate then Outfits:DeleteCustom(plate.id) end
  if mixed then Outfits:DeleteCustom(mixed.id) end
  if cloth then Outfits:DeleteCustom(cloth.id) end
  wipe(Mock.itemArmor)
  Mock.equipLocs[910003] = nil
  assert(ok, err)
end)

test("the pieces pane and preview only show an outfit the list shows", function()
  local list, items, preview, MainFrame = ns.UI.OutfitList, ns.UI.ItemList, ns.UI.Preview, ns.UI.MainFrame
  local Dialog = ns.UI.Dialog
  local ok, err = pcall(function()
    MainFrame:Show()
    ns.db.ui.mixMode = false
    ns.db.ui.browse.theme = nil
    list:SetMode("sets")
    list:ClearFilters()

    list:Select("d1-valor") -- plate
    eq(items.outfit.id, "d1-valor", "pieces pane shows it")
    list:CycleArmor() -- cloth
    eq(list.selectedID, nil, "a cloth filter lets the plate set go")
    eq(items.outfit, nil, "the pieces pane too")
    eq(preview:IsEmpty(), true, "and the preview")
    eq(preview.title:GetText(), "", "no title left")
    list:CycleArmor(true)

    ns.db.ui.mixMode = true
    list:Select("d1-valor")
    list:CycleArmor()
    eq(list.selectedID, nil, "with Mix & match the selection goes too...")
    eq(preview:GetSlots().HEAD, 16731, "...but the pieces stay on")
    list:CycleArmor(true)
    ns.db.ui.mixMode = false

    list:Select("d1-valor")
    list:ToggleGroup("sets:dungeon")
    eq(list.selectedID, "d1-valor", "folding its group keeps it")
    list:ToggleGroup("sets:dungeon")
    list:SetMode("themes")
    eq(list.selectedID, nil, "theme tiles list no outfit: nothing selected")
    eq(items.outfit, nil, "and the pieces pane is empty")

    list:SetMode("pieces")
    list:Open("HEAD")
    list:TogglePiece(list.pieces[1])
    eq(preview:IsEmpty(), false, "a piece on")
    list:SetMode("sets")
    eq(preview:IsEmpty(), true, "leaving Pieces takes it off")
    ns.db.ui.browse.slot = nil

    MainFrame:Hide()
    MainFrame:Show()
    eq(list.selectedID ~= nil, true, "reopening selects the first listed")

    -- Saving a look the filters would hide in Mine turns them off.
    list:CycleArmor() -- cloth: the plate look would be hidden
    list:Select("d1-valor")
    ns.UI.ItemList:PromptSave()
    Dialog.frame.input:SetText("Hidden by filters")
    Dialog.frame.input:RunScript("OnEnterPressed")
    local custom = ns.db.customOutfits[1]
    eq(custom.name, "Hidden by filters", "saved")
    eq(ns.db.ui.browse.mode, "mine", "shown under Mine")
    eq(ns.db.ui.filters.armor, nil, "the armor filter went off")
    eq(list.selectedID, custom.id, "selected")
    eq(items.outfit.id, custom.id, "in the pieces pane")
    ns.Outfits:DeleteCustom(custom.id)
  end)
  ns.db.ui.mixMode = false
  list:ClearFilters()
  list:SetMode("sets")
  MainFrame:Hide()
  assert(ok, err)
end)

-- Runs last, once every file has loaded and the window and minimap button exist.
test("only declared globals are created", function()
  local declared = {
    Mogtrail = true, MogtrailDB = true, Mogtrail_OnAddonCompartmentClick = true,
    SLASH_MOGTRAIL1 = true, SLASH_MOGTRAIL2 = true,
    BINDING_HEADER_MOGTRAIL = true, BINDING_NAME_MOGTRAIL_TOGGLE = true,
    -- Named frames: Esc-to-close (UISpecialFrames) and minimap button
    -- collectors need a frame name.
    MogtrailMainFrame = true, MogtrailMinimapButton = true,
  }
  for key in pairs(_G) do
    if not globalsBefore[key] then
      assert(declared[key], "undeclared global: " .. tostring(key))
    end
  end
  for key in pairs(declared) do
    assert(_G[key] ~= nil, "declared global missing: " .. key)
  end

  for key in pairs(StaticPopupDialogs) do
    if not popupsBefore[key] then
      assert(tostring(key):match("^MOGTRAIL_"), "popup without MOGTRAIL_ prefix: " .. tostring(key))
    end
  end
  for key in pairs(SlashCmdList) do
    if not slashBefore[key] then
      eq(key, "MOGTRAIL", "slash command key")
    end
  end
end)

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
