--[[
  Mogtrail smoke tests. Run from the repository root:

      lua tests/run.lua

  Loads the real addon files against tests/mock_wow.lua, then drives the
  services and UI the way a player would.
]]
package.path = "./tests/?.lua;" .. package.path
local Mock = require("mock_wow")

local passed, failed = 0, 0
local function test(name, fn)
  local ok, err = xpcall(fn, debug.traceback)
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

local ns = Mock.LoadAddon(".", "Mogtrail")
Mock.FireEvent("ADDON_LOADED", "Mogtrail")
Mock.FireEvent("PLAYER_LOGIN")

test("saved variables get defaults", function()
  eq(type(MogtrailDB), "table", "MogtrailDB")
  eq(MogtrailDB.settings.learnSources, true, "learnSources")
  eq(MogtrailDB.ui.filters.myClass, true, "myClass filter")
  eq(ns.db, MogtrailDB, "ns.db")
end)

test("only declared globals are created", function()
  eq(type(Mogtrail), "table", "Mogtrail API")
  eq(type(Mogtrail.Toggle), "function", "Mogtrail.Toggle")
  eq(SLASH_MOGTRAIL1, "/mogtrail", "slash")
end)

test("query filters by class and text", function()
  local mine = ns.Outfits:Query("", { myClass = true })
  eq(#mine, 1, "warrior outfits")
  eq(mine[1].id, "d1-valor", "warrior outfit")

  local all = ns.Outfits:Query("", {})
  eq(#all, #ns.Data.Outfits, "all outfits")

  local byBoss = ns.Outfits:Query("rivendare", {})
  eq(#byBoss, #ns.Data.Outfits, "every D1 set has Rivendare legs")

  local byBossAndName = ns.Outfits:Query("  WILDHEART ", {})
  eq(#byBossAndName, 1, "case-insensitive trimmed search")

  eq(#ns.Outfits:Query("no such thing", {}), 0, "no results")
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

test("favorites sort first", function()
  ns.Outfits:ToggleFavorite("d1-dreadmist")
  local all = ns.Outfits:Query("", {})
  eq(all[1].id, "d1-dreadmist", "favorite first")
  eq(#ns.Outfits:Query("", { favorites = true }), 1, "favorites filter")
  ns.Outfits:ToggleFavorite("d1-dreadmist")
  eq(ns.Outfits:IsFavorite("d1-dreadmist"), false, "unfavorited")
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
  eq(ns.UI.OutfitList.selectedID, "d1-valor", "first class outfit selected")
  eq(ns.UI.ItemList.outfit.id, "d1-valor", "pieces pane shows it")
  local count = 0
  for _ in pairs(ns.UI.Preview:GetSlots()) do count = count + 1 end
  eq(count, 8, "all pieces tried on")
end)

test("search box filters the list and shows the empty state", function()
  local list = ns.UI.OutfitList
  list.search:SetText("zzz")
  list.search:RunScript("OnTextChanged", true)
  eq(#list.results, 0, "no results")
  eq(list.empty:IsShown(), true, "empty state visible")
  list:ClearFilters()
  list.search:RunScript("OnTextChanged", true)
  eq(#list.results, #ns.Data.Outfits, "filters cleared")
  eq(list.empty:IsShown(), false, "empty state hidden")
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
  ns.UI.ItemList:PromptSave()
  local popup = Mock.popups[#Mock.popups]
  eq(popup.which, "MOGTRAIL_SAVE_OUTFIT", "save popup")
  local dialog = StaticPopupDialogs.MOGTRAIL_SAVE_OUTFIT
  local fakePopup = { editBox = CreateFrame("EditBox") }
  dialog.OnShow(fakePopup)
  fakePopup.editBox:SetText("  Raid night  ")
  dialog.OnAccept(fakePopup)

  local custom = ns.db.customOutfits[1]
  eq(custom.name, "Raid night", "trimmed name")
  eq(#custom.items, 8, "items saved")
  eq(ns.UI.OutfitList.selectedID, custom.id, "new outfit selected")
  eq(ns.Outfits:Query("raid", { custom = true })[1].id, custom.id, "custom filter")

  ns.UI.ItemList:PromptDelete()
  local del = Mock.popups[#Mock.popups]
  eq(del.which, "MOGTRAIL_DELETE_OUTFIT", "delete popup")
  StaticPopupDialogs.MOGTRAIL_DELETE_OUTFIT.OnAccept(nil, del.data)
  eq(#ns.db.customOutfits, 0, "deleted")
  eq(ns.Outfits:Get(custom.id), nil, "gone from catalogue")
end)

test("unknown item IDs do not break the pieces pane", function()
  Mock.unknownItems[55555] = true
  ns.UI.ItemList:SetOutfit({ id = "broken", name = "Broken", items = { { id = 55555, slot = "HEAD" } } })
  eq(ns.Items:Get(55555), false, "marked invalid")
  local row = ns.UI.ItemList.list.rows[1]
  eq(row.name:GetText(), "Unknown item #55555", "row explains the problem")
  eq(row.source:GetText():find("Source unknown", 1, true) ~= nil, true, "no-source guidance shown")
end)

test("slash commands", function()
  local before = ns.db.settings.tooltipSources
  SlashCmdList.MOGTRAIL("tooltip")
  eq(ns.db.settings.tooltipSources, not before, "tooltip toggled")
  SlashCmdList.MOGTRAIL("forget")
  eq(Mock.popups[#Mock.popups].which, "MOGTRAIL_FORGET_SOURCES", "forget asks first")
  StaticPopupDialogs.MOGTRAIL_FORGET_SOURCES.OnAccept()
  eq(next(ns.db.learned), nil, "learned wiped")
  SlashCmdList.MOGTRAIL("nonsense") -- prints help, must not error
  SlashCmdList.MOGTRAIL("")
  eq(MogtrailMainFrame:IsShown(), false, "empty command toggles window")
end)

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
