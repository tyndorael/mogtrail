--[[
  Mogtrail - adds "where to get it" lines to every item tooltip in the
  game (bags, loot, chat links, auction house, other addons...).
]]
local _, ns = ...

local L, UI, Util = ns.L, ns.UI, ns.Util

local Tooltip = ns:NewModule("Tooltip")

local MAX_SOURCE_LINES = 3

local function addLines(tooltip, itemID)
  if not (ns.db and ns.db.settings.tooltipSources and itemID) then return end

  local sources = ns.Sources:Get(itemID)
  local outfits = ns.Outfits:GetOutfitsForItem(itemID)
  if #sources == 0 and #outfits == 0 then return end

  local brand = UI.COLORS.brand
  tooltip:AddLine(" ")
  tooltip:AddLine(L.TITLE, brand[1], brand[2], brand[3])

  for index = 1, math.min(#sources, MAX_SOURCE_LINES) do
    local entry = sources[index]
    local tag = entry.learned and L.SOURCE_SEEN or L.SOURCE_CLASSIC
    tooltip:AddLine(ns.Sources:Describe(entry) .. "  |cff9e9ea8(" .. tag .. ")|r", 1, 1, 1, true)
  end

  if #outfits > 0 then
    local names = {}
    for _, outfit in ipairs(outfits) do names[#names + 1] = outfit.name end
    local muted = UI.COLORS.muted
    tooltip:AddLine(L.PART_OF:format(table.concat(names, ", ")), muted[1], muted[2], muted[3], true)
  end
end

function Tooltip:OnEnable()
  -- Modern clients: one post-call for every item tooltip.
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
      if tooltip == GameTooltip or tooltip == ItemRefTooltip then
        local itemID = ns.Compat.Plain(data and data.id)
        ns.ItemSets:Observe(itemID) -- any item you look at can teach a set
        addLines(tooltip, itemID)
      end
    end)
    return
  end

  -- Older clients: OnTooltipSetItem can fire twice, so guard per item.
  local function hook(tooltip)
    tooltip:HookScript("OnTooltipSetItem", function(tip)
      local _, link = tip:GetItem()
      local itemID = Util.ItemIDFromLink(link)
      if itemID and tip.mogtrailItemID ~= itemID then
        tip.mogtrailItemID = itemID
        ns.ItemSets:Observe(itemID)
        addLines(tip, itemID)
      end
    end)
    tooltip:HookScript("OnTooltipCleared", function(tip)
      tip.mogtrailItemID = nil
    end)
  end
  hook(GameTooltip)
  hook(ItemRefTooltip)
end
