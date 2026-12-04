--[[
  Mogtrail - player versus player sets. Schema: Data/Catalogue.lua.

  Found in game with /mogtrail scan (2026-12-03). Classes, slots and armor
  types come from Wowhead's Forever item tooltips; which sets look the same,
  from the client's appearance tables.

  Premier sets are Forever's: the blue ones cost Honor and Marks of Honor,
  the epic ones are the blue pieces upgraded as your rank rises
  (skill-capped.com, 2026-11-29). Several specs of a class share one look,
  but each is a set of its own to collect.

  The Classic rank sets are still in the client and nobody has said how to
  get them in Forever. Those that look like a Premier set are only listed in
  its `copies`; the others are "unannounced".
]]
local _, ns = ...

local Catalogue = ns.Data.Catalogue
local vendor = Catalogue.Source.vendor

local ALLIANCE = { name = "Alliance", city = "Stormwind City", arathi = "Samuel Hawke" }
local HORDE = { name = "Horde", city = "Orgrimmar", arathi = "Rutherford Twing" }

--- One PvP outfit; `pieces` lists item IDs in the order of `slots`, all sold
--- by `seller` in `zone` (nil: not known where they come from).
local function pvp(outfit, faction, slots, pieces, seller, zone)
  outfit.category = "pvp"
  outfit.tags = { "PvP", faction.name }
  outfit.items = {}
  for index, slot in ipairs(slots) do
    local source = seller and vendor(seller)
    if source then source.zone = zone end
    outfit.items[index] = { id = pieces[index], slot = slot, source = source }
  end
  return outfit
end

local SLOTS = { "HEAD", "SHOULDER", "CHEST", "HANDS", "LEGS", "FEET" }

local function premier(faction, outfit, pieces)
  return pvp(outfit, faction, SLOTS, pieces, "Armor Quartermaster", faction.city)
end

local function old(faction, outfit, pieces)
  outfit.status = "unannounced"
  return pvp(outfit, faction, SLOTS, pieces)
end

local ARATHI_SLOTS = { "SHOULDER", "WAIST", "FEET" }

--- Arathi Basin reputation sets (vendors from Classic).
local function arathi(faction, outfit, pieces)
  return pvp(outfit, faction, ARATHI_SLOTS, pieces, faction.arathi, "Arathi Highlands")
end

-- Premier sets. Pieces: head, shoulder, chest, hands, legs, feet
Catalogue.Add {
  premier(ALLIANCE, { id = "pvp-381", name = "Lieutenant Commander's Sanctuary", class = "DRUID", armor = "LEATHER",
      itemSet = 381 },
    { 272733, 272732, 272730, 272709, 272731, 272705 }),
  premier(HORDE, { id = "pvp-382", name = "Champion's Sanctuary", class = "DRUID", armor = "LEATHER",
      itemSet = 382 },
    { 272471, 272469, 272472, 272614, 272470, 272462 }),
  premier(HORDE, { id = "pvp-539", name = "Champion's Refuge", class = "DRUID", armor = "LEATHER",
      itemSet = 539 },
    { 272641, 272642, 272626, 272464, 272627, 272606 }),
  premier(ALLIANCE, { id = "pvp-551", name = "Lieutenant Commander's Refuge", class = "DRUID", armor = "LEATHER",
      itemSet = 551 },
    { 273374, 273375, 273380, 273377, 273373, 273379 }),
  premier(HORDE, { id = "pvp-2080", name = "Champion's Wildhide", class = "DRUID", armor = "LEATHER",
      itemSet = 2080 },
    { 273386, 273387, 273384, 273382, 273385, 273383 }),
  premier(ALLIANCE, { id = "pvp-2081", name = "Lieutenant Commander's Wildhide", class = "DRUID", armor = "LEATHER",
      itemSet = 2081 },
    { 272669, 272670, 273371, 273368, 272656, 273370 }),
  premier(HORDE, { id = "pvp-361", name = "Champion's Pursuit", class = "HUNTER", armor = "MAIL",
      itemSet = 361, copies = { 543 } },
    { 272491, 272640, 272490, 272495, 272492, 272496 }),
  premier(ALLIANCE, { id = "pvp-362", name = "Lieutenant Commander's Pursuit", class = "HUNTER", armor = "MAIL",
      itemSet = 362 },
    { 272737, 272736, 272734, 272715, 272735, 272713 }),
  premier(ALLIANCE, { id = "pvp-343", name = "Lieutenant Commander's Regalia", class = "MAGE", armor = "CLOTH",
      itemSet = 343 },
    { 272725, 272724, 272722, 272703, 272723, 272701 }),
  premier(HORDE, { id = "pvp-546", name = "Champion's Regalia", class = "MAGE", armor = "CLOTH",
      itemSet = 546, copies = { 341, 542 } },
    { 272457, 272680, 272459, 272455, 272458, 272453 }),
  premier(ALLIANCE, { id = "pvp-401", name = "Lieutenant Commander's Aegis", class = "PALADIN", armor = "PLATE",
      itemSet = 401 },
    { 272854, 272855, 272852, 273363, 272853, 273365 }),
  premier(HORDE, { id = "pvp-2082", name = "Champion's Aegis", class = "PALADIN", armor = "PLATE",
      itemSet = 2082 },
    { 274246, 274247, 274244, 274256, 274245, 274258 }),
  premier(HORDE, { id = "pvp-2084", name = "Champion's Vindication", class = "PALADIN", armor = "PLATE",
      itemSet = 2084 },
    { 274231, 274233, 274230, 274227, 274232, 274226 }),
  premier(ALLIANCE, { id = "pvp-2086", name = "Lieutenant Commander's Vindication", class = "PALADIN", armor = "PLATE",
      itemSet = 2086 },
    { 272743, 272745, 272742, 272719, 272744, 272718 }),
  premier(ALLIANCE, { id = "pvp-344", name = "Lieutenant Commander's Raiment", class = "PRIEST", armor = "CLOTH",
      itemSet = 344 },
    { 272814, 272817, 272816, 272812, 272815, 272810 }),
  premier(HORDE, { id = "pvp-549", name = "Champion's Raiment", class = "PRIEST", armor = "CLOTH",
      itemSet = 549 },
    { 272562, 272565, 272564, 272569, 272563, 272568 }),
  premier(HORDE, { id = "pvp-2072", name = "Champion's Investiture", class = "PRIEST", armor = "CLOTH",
      itemSet = 2072 },
    { 272649, 272650, 272634, 272619, 272663, 272611 }),
  premier(ALLIANCE, { id = "pvp-2075", name = "Lieutenant Commander's Investiture", class = "PRIEST", armor = "CLOTH",
      itemSet = 2075 },
    { 272677, 272678, 273448, 273445, 273447, 273443 }),
  premier(ALLIANCE, { id = "pvp-348", name = "Lieutenant Commander's Vestments", class = "ROGUE", armor = "LEATHER",
      itemSet = 348, copies = { 548 } },
    { 272727, 272729, 272726, 272708, 272728, 272704 }),
  premier(HORDE, { id = "pvp-522", name = "Champion's Vestments", class = "ROGUE", armor = "LEATHER",
      itemSet = 522, copies = { 347 } },
    { 272474, 272475, 272473, 272467, 272476, 272608 }),
  premier(HORDE, { id = "pvp-301", name = "Champion's Earthshaker", class = "SHAMAN", armor = "MAIL",
      itemSet = 301, copies = { 538 } },
    { 272647, 272489, 272625, 272485, 272488, 272609 }),
  premier(ALLIANCE, { id = "pvp-2088", name = "Lieutenant Commander's Earthshaker", class = "SHAMAN", armor = "MAIL",
      itemSet = 2088 },
    { 274196, 274181, 274194, 274177, 274180, 274192 }),
  premier(HORDE, { id = "pvp-2090", name = "Champion's Wartide", class = "SHAMAN", armor = "MAIL",
      itemSet = 2090 },
    { 273356, 273360, 273357, 273358, 273359, 273355 }),
  premier(ALLIANCE, { id = "pvp-2092", name = "Lieutenant Commander's Wartide", class = "SHAMAN", armor = "MAIL",
      itemSet = 2092 },
    { 274218, 274222, 274219, 274220, 274221, 274217 }),
  premier(HORDE, { id = "pvp-2094", name = "Champion's Thunderfist", class = "SHAMAN", armor = "MAIL",
      itemSet = 2094 },
    { 272486, 272648, 272487, 272617, 272636, 272484 }),
  premier(ALLIANCE, { id = "pvp-2096", name = "Lieutenant Commander's Thunderfist", class = "SHAMAN", armor = "MAIL",
      itemSet = 2096 },
    { 274178, 274197, 274179, 274193, 274195, 274176 }),
  premier(HORDE, { id = "pvp-345", name = "Champion's Threads", class = "WARLOCK", armor = "CLOTH",
      itemSet = 345, copies = { 541 } },
    { 272643, 272549, 272548, 272553, 272630, 272552 }),
  premier(ALLIANCE, { id = "pvp-346", name = "Lieutenant Commander's Threads", class = "WARLOCK", armor = "CLOTH",
      itemSet = 346, copies = { 547 } },
    { 272671, 272801, 272800, 272796, 272657, 272794 }),
  premier(HORDE, { id = "pvp-281", name = "Champion's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 281, copies = { 537 } },
    { 272480, 272637, 272479, 272478, 272481, 272477 }),
  premier(ALLIANCE, { id = "pvp-282", name = "Lieutenant Commander's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 282 },
    { 272738, 272741, 272739, 272717, 272740, 272716 }),
}

-- Premier sets, epic
Catalogue.Add {
  premier(ALLIANCE, { id = "pvp-397", name = "Field Marshal's Sanctuary", class = "DRUID", armor = "LEATHER",
      itemSet = 397 },
    { 272760, 272758, 272761, 272757, 272759, 272768 }),
  premier(HORDE, { id = "pvp-398", name = "Warlord's Sanctuary", class = "DRUID", armor = "LEATHER",
      itemSet = 398 },
    { 272515, 272516, 272514, 272520, 272517, 272519 }),
  premier(HORDE, { id = "pvp-2076", name = "Warlord's Refuge", class = "DRUID", armor = "LEATHER",
      itemSet = 2076 },
    { 273414, 273415, 273413, 273419, 273416, 273418 }),
  premier(ALLIANCE, { id = "pvp-2077", name = "Field Marshal's Refuge", class = "DRUID", armor = "LEATHER",
      itemSet = 2077 },
    { 273402, 273400, 273403, 273399, 273401, 273404 }),
  premier(ALLIANCE, { id = "pvp-2078", name = "Field Marshal's Wildhide", class = "DRUID", armor = "LEATHER",
      itemSet = 2078 },
    { 273394, 273392, 273395, 273391, 273393, 273396 }),
  premier(HORDE, { id = "pvp-2079", name = "Warlord's Wildhide", class = "DRUID", armor = "LEATHER",
      itemSet = 2079 },
    { 273406, 273407, 273405, 273411, 273408, 273410 }),
  premier(ALLIANCE, { id = "pvp-395", name = "Field Marshal's Pursuit", class = "HUNTER", armor = "MAIL",
      itemSet = 395 },
    { 272774, 272777, 272775, 272772, 272776, 272771 }),
  premier(HORDE, { id = "pvp-396", name = "Warlord's Pursuit", class = "HUNTER", armor = "MAIL",
      itemSet = 396 },
    { 272531, 272533, 272530, 272536, 272532, 272534 }),
  premier(HORDE, { id = "pvp-387", name = "Warlord's Regalia", class = "MAGE", armor = "CLOTH",
      itemSet = 387 },
    { 272498, 272501, 272500, 272505, 272499, 272504 }),
  premier(ALLIANCE, { id = "pvp-388", name = "Field Marshal's Regalia", class = "MAGE", armor = "CLOTH",
      itemSet = 388 },
    { 272750, 272753, 272752, 272749, 272751, 272746 }),
  premier(ALLIANCE, { id = "pvp-402", name = "Field Marshal's Aegis", class = "PALADIN", armor = "PLATE",
      itemSet = 402, copies = { 544 } },
    { 273332, 273334, 273331, 273329, 273333, 273330 }),
  premier(HORDE, { id = "pvp-2083", name = "Warlord's Aegis", class = "PALADIN", armor = "PLATE",
      itemSet = 2083 },
    { 274253, 274255, 274252, 274250, 274254, 274251 }),
  premier(HORDE, { id = "pvp-2085", name = "Warlord's Vindication", class = "PALADIN", armor = "PLATE",
      itemSet = 2085 },
    { 274239, 274241, 274238, 274236, 274240, 274237 }),
  premier(ALLIANCE, { id = "pvp-2087", name = "Field Marshal's Vindication", class = "PALADIN", armor = "PLATE",
      itemSet = 2087 },
    { 272783, 272785, 272782, 272780, 272784, 272781 }),
  premier(ALLIANCE, { id = "pvp-389", name = "Field Marshal's Raiment", class = "PRIEST", armor = "CLOTH",
      itemSet = 389 },
    { 272818, 272820, 272821, 272824, 272819, 272823 }),
  premier(HORDE, { id = "pvp-390", name = "Warlord's Raiment", class = "PRIEST", armor = "CLOTH",
      itemSet = 390 },
    { 272575, 272574, 272576, 272572, 272577, 272570 }),
  premier(HORDE, { id = "pvp-2073", name = "Warlord's Investiture", class = "PRIEST", armor = "CLOTH",
      itemSet = 2073 },
    { 273434, 273433, 273435, 273431, 273436, 273429 }),
  premier(ALLIANCE, { id = "pvp-2074", name = "Field Marshal's Investiture", class = "PRIEST", armor = "CLOTH",
      itemSet = 2074 },
    { 273421, 273423, 273424, 273427, 273422, 273426 }),
  premier(HORDE, { id = "pvp-393", name = "Warlord's Vestments", class = "ROGUE", armor = "LEATHER",
      itemSet = 393 },
    { 272526, 272527, 272528, 272525, 272529, 272523 }),
  premier(ALLIANCE, { id = "pvp-394", name = "Field Marshal's Vestments", class = "ROGUE", armor = "LEATHER",
      itemSet = 394 },
    { 272764, 272766, 272762, 272763, 272765, 272755 }),
  premier(HORDE, { id = "pvp-386", name = "Warlord's Earthshaker", class = "SHAMAN", armor = "MAIL",
      itemSet = 386 },
    { 272543, 272545, 272542, 272539, 272544, 272538 }),
  premier(ALLIANCE, { id = "pvp-2089", name = "Field Marshal's Earthshaker", class = "SHAMAN", armor = "MAIL",
      itemSet = 2089 },
    { 274188, 274190, 274187, 274184, 274189, 274183 }),
  premier(HORDE, { id = "pvp-2091", name = "Warlord's Wartide", class = "SHAMAN", armor = "MAIL",
      itemSet = 2091 },
    { 273349, 273351, 273348, 273345, 273350, 273344 }),
  premier(ALLIANCE, { id = "pvp-2093", name = "Field Marshal's Wartide", class = "SHAMAN", armor = "MAIL",
      itemSet = 2093 },
    { 274211, 274213, 274210, 274207, 274212, 274206 }),
  premier(HORDE, { id = "pvp-2095", name = "Warlord's Thunderfist", class = "SHAMAN", armor = "MAIL",
      itemSet = 2095 },
    { 273341, 273343, 273340, 273337, 273342, 273336 }),
  premier(ALLIANCE, { id = "pvp-2097", name = "Field Marshal's Thunderfist", class = "SHAMAN", armor = "MAIL",
      itemSet = 2097 },
    { 274203, 274205, 274202, 274199, 274204, 274198 }),
  premier(HORDE, { id = "pvp-391", name = "Warlord's Threads", class = "WARLOCK", armor = "CLOTH",
      itemSet = 391 },
    { 272559, 272558, 272560, 272556, 272561, 272554 }),
  premier(ALLIANCE, { id = "pvp-392", name = "Field Marshal's Threads", class = "WARLOCK", armor = "CLOTH",
      itemSet = 392 },
    { 272802, 272804, 272805, 272808, 272803, 272807 }),
  premier(HORDE, { id = "pvp-383", name = "Warlord's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 383 },
    { 272507, 272509, 272506, 272513, 272508, 272510 }),
  premier(ALLIANCE, { id = "pvp-384", name = "Field Marshal's Battlegear", class = "WARRIOR", armor = "PLATE",
      itemSet = 384 },
    { 272787, 272789, 272786, 272793, 272788, 272792 }),
}

-- Classic rank sets with a look of their own
Catalogue.Add {
  old(ALLIANCE, { id = "pvp-550", name = "Lieutenant Commander's Pursuance", class = "HUNTER", armor = "MAIL",
      itemSet = 550 },
    { 23306, 23307, 23292, 23279, 23293, 23278 }),
  old(HORDE, { id = "pvp-342", name = "Champion's Raiment", class = "PRIEST", armor = "CLOTH",
      itemSet = 342, copies = { 540 } },
    { 17610, 17613, 17612, 17617, 17611, 17616 }),
  old(ALLIANCE, { id = "pvp-545", name = "Lieutenant Commander's Battlearmor", class = "WARRIOR", armor = "PLATE",
      itemSet = 545 },
    { 23314, 23315, 23300, 23286, 23301, 23287 }),
}

-- Arathi Basin. Pieces: shoulder, waist, feet
Catalogue.Add {
  arathi(ALLIANCE, { id = "pvp-467", name = "The Highlander's Resolution", armor = "PLATE",
      itemSet = 467 },
    { 20057, 20041, 20048 }),
  arathi(ALLIANCE, { id = "pvp-468", name = "The Highlander's Resolve", armor = "PLATE",
      itemSet = 468 },
    { 20058, 20042, 20049 }),
  arathi(ALLIANCE, { id = "pvp-469", name = "The Highlander's Determination", armor = "MAIL",
      itemSet = 469 },
    { 20055, 20043, 20050 }),
  arathi(ALLIANCE, { id = "pvp-470", name = "The Highlander's Fortitude", armor = "MAIL",
      itemSet = 470 },
    { 20056, 20044, 20051 }),
  arathi(ALLIANCE, { id = "pvp-471", name = "The Highlander's Purpose", armor = "LEATHER",
      itemSet = 471 },
    { 20059, 20045, 20052 }),
  arathi(ALLIANCE, { id = "pvp-472", name = "The Highlander's Will", armor = "LEATHER",
      itemSet = 472 },
    { 20060, 20046, 20053 }),
  arathi(ALLIANCE, { id = "pvp-473", name = "The Highlander's Intent", armor = "CLOTH",
      itemSet = 473 },
    { 20061, 20047, 20054 }),
  arathi(HORDE, { id = "pvp-483", name = "The Defiler's Determination", armor = "MAIL",
      itemSet = 483 },
    { 20158, 20150, 20154 }),
  arathi(HORDE, { id = "pvp-484", name = "The Defiler's Fortitude", armor = "MAIL",
      itemSet = 484 },
    { 20203, 20195, 20199 }),
  arathi(HORDE, { id = "pvp-485", name = "The Defiler's Intent", armor = "CLOTH",
      itemSet = 485 },
    { 20176, 20163, 20159 }),
  arathi(HORDE, { id = "pvp-486", name = "The Defiler's Purpose", armor = "LEATHER",
      itemSet = 486 },
    { 20194, 20190, 20186 }),
  arathi(HORDE, { id = "pvp-487", name = "The Defiler's Resolution", armor = "PLATE",
      itemSet = 487 },
    { 20212, 20204, 20208 }),
  arathi(HORDE, { id = "pvp-488", name = "The Defiler's Will", armor = "LEATHER",
      itemSet = 488 },
    { 20175, 20171, 20167 }),
}
