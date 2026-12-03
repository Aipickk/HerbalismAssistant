local _, ns = ...
local L = ns.L

-- What NodeMap.lua records for Herbalism: every herb node, recognised by
-- its object number (Herbs.lua) or by its name in the tooltip. Pins have
-- the herb's icon and a border in its color for the player's skill.

local BY_OBJECT = {}
for _, herb in ipairs(ns.HERBS) do
    for _, id in ipairs(herb.objects or {}) do
        BY_OBJECT[id] = herb.key
    end
end

local function Hex(code)
    local r = tonumber(code:sub(3, 4), 16) or 0
    local g = tonumber(code:sub(5, 6), 16) or 0
    local b = tonumber(code:sub(7, 8), 16) or 0
    return r / 255, g / 255, b / 255
end

local function PlayerSkill()
    local ok, skill, _, bonus = pcall(ns.GetProfessionSkill)
    if ok and skill then
        return skill + (bonus or 0)
    end
    return nil
end

ns.NODEMAP = {
    dbKey = "nodes",
    merge = 12,
    optMap = "nodesMap",
    optMinimap = "nodesMinimap",
    keyFromObject = function(id)
        return BY_OBJECT[id]
    end,
    keyFromName = function(title)
        return ns.HerbKeyFromName(title)
    end,
    lootCheck = function(key, items)
        local herb = ns.HERB_BY_KEY[key]
        if not herb then
            return false
        end
        if items[herb.herb] then
            return true
        end
        for _, entry in ipairs(herb.loot or {}) do
            if items[entry[1]] then
                return true
            end
        end
        return false
    end,
    info = function(key)
        local herb = ns.HERB_BY_KEY[key]
        if not herb then
            return key, nil, 0, 0, 0
        end
        local color = ns.HerbColor(herb, PlayerSkill())
        local r, g, b = Hex(ns.COLOR_CODES[color] or "ff000000")
        return ns.HerbName(herb), ns.GetItemIcon(herb.herb), r, g, b
    end,
    extraLines = function(tooltip, key)
        local herb = ns.HERB_BY_KEY[key]
        local skill = PlayerSkill()
        if herb and skill then
            tooltip:AddLine(string.format(L["TIP_SKILL"], herb.skill, ns.ColorWord(ns.HerbColor(herb, skill)), skill), 0.82, 0.70, 0.45)
        end
    end,
    onRecord = function()
        if ns.CheckRankCap then
            ns.CheckRankCap(true)
        end
    end,
}
