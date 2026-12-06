-- Short Stats: item tooltips write each Equip: (and Set:) stat bonus the way a
-- plain stat reads.
--   "Equip: Increases damage and healing done by magical spells and effects by up to 12."
--     -> "+12 Spell Power"
--   "Equip: Improves your chance to hit by 1.0%."          -> "+1% Hit"
--   "Equip: Increases healing done by up to 20 and damage done by up to 7 for all
--    magical spells and effects."                            -> "+20 Healing / +7 Spell Damage"
-- The line keeps its green Equip: color. Lines with a duration, a proc or a
-- cooldown keep their full wording.
-- /shortstats toggles it; hold Alt over an item to read the full wording.

local ADDON = ...
local PREFIX = "|cff0cd29fShort Stats|r "

local db

-- "12." (sentence end) -> 12, "1.0" -> 1, "1.50" -> 1.5
local function num(s)
  s = s:gsub("%.$", "")
  if s:find("%.") then s = s:gsub("0+$", ""):gsub("%.$", "") end
  return s
end

-- Each rule: a pattern on the lowercased bonus text and a function that writes
-- the short line from its captures. N is a number, with or without decimals.
local N = "([%d%.]+)"
local RULES = {
  { "^increases healing done by up to " .. N .. " and damage done by up to " .. N .. " for all magical spells and effects%.?$",
    function(h, d) return ("+%s Healing / +%s Spell Damage"):format(num(h), num(d)) end },
  { "^increases damage and healing done by magical spells and effects by up to " .. N .. "%.?$",
    function(a) return "+" .. num(a) .. " Spell Power" end },
  { "^increases healing done by spells and effects by up to " .. N .. "%.?$",
    function(a) return "+" .. num(a) .. " Healing" end },
  { "^increases damage done by (%a+) spells and effects by up to " .. N .. "%.?$",
    function(school, a) return ("+%s %s Spell Damage"):format(num(a), school:gsub("^%l", string.upper)) end },
  { "^increases damage done to (%a+) by magical spells and effects by up to " .. N .. "%.?$",
    function(kind, a) return ("+%s Spell Damage vs %s"):format(num(a), kind:gsub("^%l", string.upper)) end },
  { "^improves your chance to hit with spells by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Spell Hit" end },
  { "^improves your chance to hit with ranged weapons by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Ranged Hit" end },
  { "^improves your chance to hit by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Hit" end },
  { "^improves your chance to get a critical strike with spells by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Spell Crit" end },
  { "^improves your chance to get a critical strike with melee and ranged attacks by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Crit" end },
  { "^improves your chance to get a critical strike by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Crit" end },
  { "^increases your chance to dodge an attack by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Dodge" end },
  { "^increases your chance to parry an attack by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Parry" end },
  { "^increases your chance to block attacks with a shield by " .. N .. "%%%.?$",
    function(a) return "+" .. num(a) .. "% Block" end },
  { "^decreases your chance to (%a+) an attack by " .. N .. "%%%.?$",
    function(what, a) return ("-%s%% %s"):format(num(a), what:gsub("^%l", string.upper)) end },
  { "^increases the block value of your shield by " .. N .. "%.?$",
    function(a) return "+" .. num(a) .. " Block Value" end },
  { "^increased defense %+" .. N .. "%.?$",
    function(a) return "+" .. num(a) .. " Defense" end },
  { "^%+" .. N .. " ranged attack power%.?$",
    function(a) return "+" .. num(a) .. " Ranged Attack Power" end },
  { "^%+" .. N .. " attack power when fighting (%a+)%.?$",
    function(a, kind) return ("+%s Attack Power vs %s"):format(num(a), kind:gsub("^%l", string.upper)) end },
  { "^%+" .. N .. " attack power%.?$",
    function(a) return "+" .. num(a) .. " Attack Power" end },
  { "^restores " .. N .. " mana per 5 sec%.?$",
    function(a) return "+" .. num(a) .. " Mana per 5 sec" end },
  { "^restores " .. N .. " health per 5 sec%.?$",
    function(a) return "+" .. num(a) .. " Health per 5 sec" end },
  { "^restores " .. N .. " health every 5 sec%.?$",
    function(a) return "+" .. num(a) .. " Health per 5 sec" end },
  { "^decreases the magical resistances of your spell targets by " .. N .. "%.?$",
    function(a) return "+" .. num(a) .. " Spell Penetration" end },
  { "^increased ([%a%- ]+) %+" .. N .. "%.?$",
    function(skill, a) return ("+%s %s Skill"):format(num(a), skill:gsub("(%a)([%w]*)", function(f, r) return f:upper() .. r end)) end },
}

-- "Equip: ..." or "(2) Set: ..."; returns the kept prefix ("" or "(2) Set: ") and the bonus text.
local EQUIP = (ITEM_SPELL_TRIGGER_ONEQUIP or "Equip:")
local function Split(text)
  local body = text:match("^" .. EQUIP:gsub("%p", "%%%0") .. "%s*(.+)$")
  if body then return "", body end
  local set, rest = text:match("^(%(%d+%) [Ss]et:%s*)(.+)$")
  if set then return set, rest end
end

local function Shorten(text)
  local prefix, body = Split(text)
  if not body then return nil end
  -- Strip trailing color codes such as "|r" before matching.
  local lower = body:gsub("|r$", ""):gsub("|c%x%x%x%x%x%x%x%x", ""):lower()
  for _, rule in ipairs(RULES) do
    local a, b = lower:match(rule[1])
    if a then return prefix .. rule[2](a, b) end
  end
end

local function Process(tooltip)
  if not db or not db.enabled or IsAltKeyDown() then return end
  local name = tooltip.GetName and tooltip:GetName()
  if not name then return end
  local changed = false
  for i = 2, tooltip:NumLines() do
    local fs = _G[name .. "TextLeft" .. i]
    local text = fs and fs:GetText()
    if text then
      local short = Shorten(text)
      if short then
        fs:SetText(short)
        changed = true
      end
    end
  end
  if changed then tooltip:Show() end
end

local function Hook()
  if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
    TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, Process)
  else
    for _, tip in ipairs({ GameTooltip, ItemRefTooltip, ShoppingTooltip1, ShoppingTooltip2 }) do
      if tip and tip:HasScript("OnTooltipSetItem") then tip:HookScript("OnTooltipSetItem", Process) end
    end
  end
end

local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("MODIFIER_STATE_CHANGED")
events:SetScript("OnEvent", function(_, event, arg1)
  if event == "ADDON_LOADED" and arg1 == ADDON then
    ShortStatsDB = ShortStatsDB or {}
    db = ShortStatsDB
    if db.enabled == nil then db.enabled = true end
    Hook()
  elseif event == "MODIFIER_STATE_CHANGED" and (arg1 == "LALT" or arg1 == "RALT") then
    -- Redraw the hovered item so Alt switches between short and full wording.
    if GameTooltip:IsShown() and GameTooltip:GetItem() then
      local owner = GameTooltip:GetOwner()
      local onEnter = owner and owner:GetScript("OnEnter")
      if onEnter and owner:IsMouseOver() then onEnter(owner) end
    end
  end
end)

SLASH_SHORTSTATS1 = "/shortstats"
SlashCmdList.SHORTSTATS = function()
  db.enabled = not db.enabled
  print(PREFIX .. (db.enabled and "on: Equip: bonuses show as short stats." or "off: Equip: bonuses show the game's full wording."))
end
