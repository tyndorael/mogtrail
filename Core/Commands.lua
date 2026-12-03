--[[
  Mogtrail - slash commands. Loaded last so every module exists.
]]
local _, ns = ...

local L, Util = ns.L, ns.Util

local function toggleSetting(key, label, onChange)
  local settings = ns.db.settings
  settings[key] = not settings[key]
  Util.Print(settings[key] and L.SETTING_ON or L.SETTING_OFF, label)
  if onChange then onChange() end
end

local COMMANDS = {
  [""] = function() ns.UI.MainFrame:Toggle() end,
  minimap = function()
    toggleSetting("showMinimapButton", L.OPT_MINIMAP, function()
      ns.UI.MinimapButton:UpdateVisibility()
    end)
  end,
  learn = function() toggleSetting("learnSources", L.OPT_LEARN) end,
  tooltip = function() toggleSetting("tooltipSources", L.OPT_TOOLTIP) end,
  forget = function()
    StaticPopup_Show("MOGTRAIL_FORGET_SOURCES")
  end,
  probe = function() ns.Diagnostics:PrintProbe() end,
  validate = function() ns.Diagnostics:PrintValidate() end,
  scan = function(argument)
    local ItemSets = ns.ItemSets
    if argument == "stop" then
      if not ItemSets:StopScan() then Util.Print(L.SCAN_NOT_RUNNING) end
    elseif not ItemSets:StartScan() then
      Util.Print(L.SCAN_RUNNING, ItemSets:ScanProgress() or 0)
    end
  end,
  help = function()
    for _, line in ipairs(L.HELP) do Util.Print(line) end
  end,
}

-- Forgetting learned data cannot be undone, so always confirm.
StaticPopupDialogs.MOGTRAIL_FORGET_SOURCES = {
  text = L.FORGET_PROMPT,
  button1 = YES,
  button2 = CANCEL,
  OnAccept = function()
    ns.Sources:ForgetAll()
    ns.ItemSets:ForgetAll()
    Util.Print(L.LEARNED_RESET)
  end,
  timeout = 0,
  whileDead = true,
  hideOnEscape = true,
  showAlert = true,
  preferredIndex = 3,
}

SLASH_MOGTRAIL1 = "/mogtrail"
SLASH_MOGTRAIL2 = "/mtrail"
SlashCmdList.MOGTRAIL = function(input)
  local command, argument = Util.Normalize(input):match("^(%S*)%s*(.-)$")
  local handler = COMMANDS[command] or COMMANDS.help
  handler(argument)
end
