local addonName, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Small wrappers so the addon works with both the modern C_ APIs and
-- the older global functions.
----------------------------------------------------------------------

function ns.GetSpellName(spellID)
    if C_Spell and C_Spell.GetSpellName then
        return C_Spell.GetSpellName(spellID)
    elseif GetSpellInfo then
        return (GetSpellInfo(spellID))
    end
end

function ns.GetSpellIcon(spellID)
    if C_Spell and C_Spell.GetSpellTexture then
        return C_Spell.GetSpellTexture(spellID)
    elseif GetSpellTexture then
        return GetSpellTexture(spellID)
    end
end

-- Item names can be missing until the client has loaded them. In that
-- case we ask the server for the data and return nil; the window refreshes
-- when the data arrives (GET_ITEM_INFO_RECEIVED or ITEM_DATA_LOAD_RESULT,
-- depending on the client), and also retries by itself every second for a
-- while in case neither event comes.
local waiting, retries = false, 0

local function WaitForItems()
    if waiting or retries >= 30 then
        return
    end
    waiting = true
    C_Timer.After(1, function()
        waiting = false
        retries = retries + 1
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

function ns.OnItemDataReceived()
    retries = 0
end

function ns.GetItemName(itemID)
    local name
    if C_Item and C_Item.GetItemNameByID then
        name = C_Item.GetItemNameByID(itemID)
    end
    if not name and GetItemInfo then
        -- On older clients this call also asks the server for the item.
        name = GetItemInfo(itemID)
    end
    if not name then
        if C_Item and C_Item.RequestLoadItemDataByID then
            C_Item.RequestLoadItemDataByID(itemID)
        end
        WaitForItems()
    end
    return name
end

function ns.GetItemIcon(itemID)
    if C_Item and C_Item.GetItemIconByID then
        return C_Item.GetItemIconByID(itemID)
    elseif GetItemIcon then
        return GetItemIcon(itemID)
    end
end

-- Count in bags and bank (the bank only counts once it has been opened).
function ns.GetItemCount(itemID)
    if C_Item and C_Item.GetItemCount then
        return C_Item.GetItemCount(itemID, true) or 0
    elseif GetItemCount then
        return GetItemCount(itemID, true) or 0
    end
    return 0
end

----------------------------------------------------------------------
-- Herbalism skill
----------------------------------------------------------------------

-- Returns skill, maxSkill, bonus (from gear), or nil if
-- Herbalism is not learned.
function ns.GetProfessionSkill()
    if GetProfessions and GetProfessionInfo then
        local list = { GetProfessions() }
        for i = 1, select("#", GetProfessions()) do
            local index = list[i]
            if index then
                local _, _, rank, maxRank, _, _, skillLine, modifier = GetProfessionInfo(index)
                if skillLine == ns.SKILL_LINE then
                    return rank, maxRank, modifier or 0
                end
            end
        end
    end

    -- Skill list (also used when GetProfessions does not list Herbalism):
    -- match the localized name.
    if GetNumSkillLines and GetSkillLineInfo then
        local wanted = ns.GetSpellName(ns.PROFESSION_SPELL)
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank, _, modifier, maxRank = GetSkillLineInfo(i)
            if not isHeader and wanted and name == wanted then
                return rank, maxRank, modifier or 0
            end
        end
    end
    return nil
end

----------------------------------------------------------------------
-- Herbalism rules (no UI here, so they can be tested on their own)
----------------------------------------------------------------------

-- Skill in any profession, by skill line and the spell that names it.
local function SkillByLine(skillLine, spellID)
    if GetProfessions and GetProfessionInfo then
        local list = { GetProfessions() }
        for i = 1, select("#", GetProfessions()) do
            local index = list[i]
            if index then
                local _, _, rank, _, _, _, line = GetProfessionInfo(index)
                if line == skillLine then
                    return rank
                end
            end
        end
    end
    if GetNumSkillLines and GetSkillLineInfo then
        local wanted = ns.GetSpellName(spellID)
        for i = 1, GetNumSkillLines() do
            local name, isHeader, _, rank = GetSkillLineInfo(i)
            if not isHeader and wanted and name == wanted then
                return rank
            end
        end
    end
    return nil
end
ns.SkillByLine = SkillByLine

-- Herb kinds by key.
ns.HERB_BY_KEY = {}
for _, v in ipairs(ns.HERBS) do
    ns.HERB_BY_KEY[v.key] = v
end

-- Color of a herb for this skill: "red" (too high), "orange", "yellow",
-- "green" or "gray". Yellow at +25, green at +65, gray at +100.
-- Herbs that need 1 change color at 25, 65 and 100 (Wowhead guide).
local function ColorBase(herb)
    return herb.skill <= 1 and 0 or herb.skill
end

function ns.HerbColor(herb, skill)
    local base = ColorBase(herb)
    if not skill or skill < herb.skill then
        return "red"
    elseif skill < base + 25 then
        return "orange"
    elseif skill < base + 65 then
        return "yellow"
    elseif skill < base + 100 then
        return "green"
    end
    return "gray"
end

local COLOR_CODES = {
    red = "ffff3b30", orange = "ffff8040", yellow = "ffffd100", green = "ff40c040", gray = "ff9d9d9d",
}
ns.COLOR_CODES = COLOR_CODES

-- "orange" in its own color.
function ns.ColorWord(color)
    return "|c" .. COLOR_CODES[color] .. ns.L["COLOR_" .. strupper(color)] .. "|r"
end

-- "Herbalism 125 · yellow 150 · green 190 · gray 225", without the colors
-- that would need more than 300.
function ns.ColorsText(herb)
    local L = ns.L
    local parts = { string.format(L["COLORS_SKILL"], herb.skill) }
    local steps = { { 25, "COLOR_YELLOW" }, { 65, "COLOR_GREEN" }, { 100, "COLOR_GRAY" } }
    for _, s in ipairs(steps) do
        local at = ColorBase(herb) + s[1]
        if at <= ns.MAX_SKILL then
            parts[#parts + 1] = L[s[2]] .. " " .. at
        end
    end
    return table.concat(parts, " · ")
end

-- Herb name in the player's language: the French name of the few herbs
-- whose node name is not their herb's name (Locales/HerbNamesFR.lua), the
-- name of the herb item from the game (it is also the node's name), or the
-- English name.
function ns.HerbName(herb)
    local title = ns.HERB_TITLES and ns.HERB_TITLES[herb.key]
    if title then
        return title
    end
    if herb.same then
        local name = ns.GetItemName(herb.herb)
        if name then
            return name
        end
    end
    return herb.name
end

-- Herb kind of a node from the name on its tooltip: English and French
-- names from the data, then the names of the herb items in the player's
-- language (a herb node has the name of its herb).
function ns.HerbKeyFromName(title)
    local key = ns.HERB_NAMES[title]
    if key then
        return key
    end
    for _, herb in ipairs(ns.HERBS) do
        if herb.same and ns.GetItemName(herb.herb) == title then
            return herb.key
        end
    end
    return nil
end

-- Index of the step to work on at this skill, or nil once at 300.
function ns.FindStepIndex(skill)
    for i, step in ipairs(ns.STEPS) do
        if skill < step.max then
            return i
        end
    end
    return nil
end

local function Faction()
    local faction = UnitFactionGroup and UnitFactionGroup("player")
    if faction == "Alliance" then
        return "A"
    elseif faction == "Horde" then
        return "H"
    end
    return nil
end
ns.Faction = Faction

local function SideOK(side)
    local mine = Faction()
    return not side or side == "AH" or not mine or side == mine
end
ns.SideOK = SideOK

-- Area IDs of a step for the player's faction.
function ns.StepZoneIDs(step)
    local mine = Faction()
    local ids = {}
    local function Add(list)
        for _, id in ipairs(list or {}) do
            ids[#ids + 1] = id
        end
    end
    if mine then
        Add(step.zones[mine])
    else
        Add(step.zones.A)
        Add(step.zones.H)
    end
    Add(step.zones.N)
    return ids
end

local function JoinOr(names)
    if #names <= 1 then
        return names[1] or ""
    end
    return table.concat(names, ", ", 1, #names - 1) .. ns.L["OR"] .. names[#names]
end

-- Zone names of a step for the player's faction: "Zone, Zone or Zone".
function ns.StepZones(step)
    local names = {}
    for _, id in ipairs(ns.StepZoneIDs(step)) do
        local name = ns.ZoneName(id)
        if name then
            names[#names + 1] = name
        end
    end
    return JoinOr(names)
end

-- Herbs of the step zones that give points at this skill (not red, not
-- gray), best color first: "Kingsblood (yellow), Liferoot (green)".
function ns.StepHerbs(step, skill)
    local order = { orange = 1, yellow = 2, green = 3 }
    local found = {}
    for _, zone in ipairs(ns.StepZoneIDs(step)) do
        for _, entry in ipairs(ns.ZONE_HERBS[zone] or {}) do
            local herb = ns.HERB_BY_KEY[entry[1]]
            local color = herb and ns.HerbColor(herb, skill)
            if herb and order[color] then
                found[herb.key] = found[herb.key] or { herb = herb, color = color, count = 0 }
                found[herb.key].count = found[herb.key].count + entry[2]
            end
        end
    end
    local list = {}
    for _, f in pairs(found) do
        list[#list + 1] = f
    end
    table.sort(list, function(a, b)
        if order[a.color] ~= order[b.color] then
            return order[a.color] < order[b.color]
        end
        return a.count > b.count
    end)
    local parts = {}
    for _, f in ipairs(list) do
        parts[#parts + 1] = string.format("%s (%s)", ns.HerbName(f.herb), ns.ColorWord(f.color))
    end
    return parts
end

-- Up to "max" Herbalism trainers of the player's faction: "Name (Zone)".
-- Junior trainers only count when "junior" is true (they teach Apprentice).
function ns.TrainerText(max, junior)
    local parts = {}
    for _, t in ipairs(ns.TRAINERS) do
        if SideOK(t[3]) and (junior or not t[4]) and #parts < (max or 3) then
            local zone = ns.ZoneName(t[2])
            local name = ns.LocName(t[1])
            parts[#parts + 1] = zone and string.format("%s (%s)", name, zone) or name
        end
    end
    return table.concat(parts, ns.L["OR"])
end

-- The next rank to train, once the skill allows it.
function ns.NextRankHint(skill, maxSkill)
    if maxSkill >= ns.MAX_SKILL then
        return nil
    end
    for _, rank in ipairs(ns.RANKS) do
        if rank.max > maxSkill then
            if skill >= rank.learnAt then
                return rank
            end
            return nil
        end
    end
    return nil
end

-- Share as text: "72%" or "2.5%".
function ns.ShareText(tenths)
    local number
    if tenths >= 100 then
        number = tostring(math.floor(tenths / 10 + 0.5))
    else
        number = string.format("%.1f", tenths / 10):gsub("%.", ns.L["DECIMAL"])
    end
    return string.format(ns.L["PERCENT"], number)
end

-- What a herb gives: "Liferoot, Rosecap 9.5%, Unusual Herb Seeds 1.1%"
-- (the herb without a percentage when it is almost always there).
function ns.LootText(herb, max)
    local parts = {}
    for _, l in ipairs(herb.loot) do
        if #parts >= (max or 99) then
            break
        end
        local name = ns.GetItemName(l[1]) or ns.L["LOADING"]
        if l[2] >= 950 then
            parts[#parts + 1] = name
        else
            parts[#parts + 1] = name .. " " .. ns.ShareText(l[2])
        end
    end
    return table.concat(parts, ", ")
end

-- "Bonus: 1 to 3% chance of an extra Black Lotus", or nil.
function ns.LotusText(herb)
    if not herb.lotus then
        return nil
    end
    return string.format(ns.L["BONUS_LOTUS"], ns.GetItemName(ns.BLACK_LOTUS) or ns.L["LOADING"])
end

-- Area ID of the zone the player is in, if we have herb data for it.
function ns.CurrentHerbZone()
    local names = {}
    if GetRealZoneText then
        names[#names + 1] = GetRealZoneText()
    end
    if GetZoneText then
        names[#names + 1] = GetZoneText()
    end
    if C_Map and C_Map.GetBestMapForUnit and C_Map.GetMapInfo then
        local mapID = C_Map.GetBestMapForUnit("player")
        local guard = 0
        while mapID and guard < 4 do
            local info = C_Map.GetMapInfo(mapID)
            if not info then
                break
            end
            names[#names + 1] = info.name
            mapID = info.parentMapID
            guard = guard + 1
        end
    end
    for _, name in ipairs(names) do
        if name and name ~= "" then
            for areaID in pairs(ns.ZONE_HERBS) do
                if ns.ZoneName(areaID) == name then
                    return areaID
                end
            end
        end
    end
    return nil
end

-- Zones with herb data, sorted by name in the player's language.
function ns.HerbZoneList()
    local list = {}
    for areaID in pairs(ns.ZONE_HERBS) do
        if ns.ZoneName(areaID) then
            list[#list + 1] = areaID
        end
    end
    table.sort(list, function(a, b)
        return ns.ZoneName(a) < ns.ZoneName(b)
    end)
    return list
end

----------------------------------------------------------------------
-- Gear
----------------------------------------------------------------------

local function IsEquipped(itemID)
    local check = (C_Item and C_Item.IsEquippedItem) or IsEquippedItem
    return check and check(itemID) or false
end

function ns.OwnsItem(itemID)
    return ns.GetItemCount(itemID) > 0 or IsEquipped(itemID)
end

-- True for a Tauren (racial Cultivation, changed in Forever).
function ns.IsTauren()
    if not UnitRace then
        return false
    end
    local _, raceFile = UnitRace("player")
    return raceFile == "Tauren"
end

-- Herbalism bonus item the player wears (best one), or nil.
function ns.BestOwnedGear()
    local best
    for _, e in ipairs(ns.HERB_ITEMS) do
        if e.kind == "gear" and ns.OwnsItem(e.item) and (not best or e.boost > best.boost) then
            best = e
        end
    end
    return best
end

-- Best Herbalism bonus item the player does not own yet and can get soon
-- (their faction, up to 3 levels above theirs), better than what they
-- already wear in that slot.
function ns.NextUpgrade()
    local level = UnitLevel and UnitLevel("player") or 60
    local have = {}
    for _, e in ipairs(ns.HERB_ITEMS) do
        if e.kind == "gear" and ns.OwnsItem(e.item) then
            have[e.slot] = math.max(have[e.slot] or 0, e.boost)
        end
    end
    local best
    for _, e in ipairs(ns.HERB_ITEMS) do
        if e.kind == "gear" and e.boost > (have[e.slot] or 0) and SideOK(e.side)
            and not ns.OwnsItem(e.item) and e.level <= level + 3
            and (not best or e.boost > best.boost) then
            best = e
        end
    end
    return best
end

-- Every herbalism item the player's faction can get.
function ns.GearList()
    local list = {}
    for _, e in ipairs(ns.HERB_ITEMS) do
        if SideOK(e.side) then
            list[#list + 1] = e
        end
    end
    return list
end

----------------------------------------------------------------------
-- Opening next to the profession window, on its Herbalism tab
----------------------------------------------------------------------

local function ProfessionFrame()
    return _G.ProfessionsFrame or _G.TradeSkillFrame
end

local function IsOurProfessionOpen()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            if info.professionID == ns.SKILL_LINE or info.skillLineID == ns.SKILL_LINE then
                return true
            end
            local name = ns.GetSpellName(ns.PROFESSION_SPELL)
            if name and info.professionName == name then
                return true
            end
            return false
        end
    end
    if GetTradeSkillLine then
        local name = GetTradeSkillLine()
        return name ~= nil and name == ns.GetSpellName(ns.PROFESSION_SPELL)
    end
    return false
end

-- Nothing keeps the window open once the profession window closes.
function ns.KeepAfterProfession()
    return false
end

local tradeOpened = false
local watcher, seenOpen, lastKey, suspended

-- Which profession the profession window shows (nil while it loads).
local function CurrentProfessionKey()
    if C_TradeSkillUI and C_TradeSkillUI.GetBaseProfessionInfo then
        local info = C_TradeSkillUI.GetBaseProfessionInfo()
        if info then
            return info.professionID or info.skillLineID or info.professionName
        end
    end
    if GetTradeSkillLine then
        return GetTradeSkillLine()
    end
    return nil
end

local function StopWatching()
    if watcher then
        watcher:Cancel()
        watcher = nil
    end
    seenOpen, lastKey = false, nil
end

local function OnProfessionClosed()
    if tradeOpened and ns.HideAutoOpened then
        ns.HideAutoOpened()
    end
    tradeOpened = false
    -- Closing the profession window closes the assistants with it. A
    -- window hidden for another profession stays closed, unless something
    -- else still wants it open.
    if suspended and ns.KeepAfterProfession and ns.KeepAfterProfession() and ns.ResumeWindow then
        ns.ResumeWindow()
    end
    suspended = false
    StopWatching()
end

-- A window already on screen for our profession (opened by hand, or
-- shown again on its tab) now follows the profession window and closes
-- with it.
local function Adopt()
    if not (ns.KeepAfterProfession and ns.KeepAfterProfession()) then
        tradeOpened = true
    end
end

-- The profession window can switch from one profession to another with
-- its own tabs without closing. So while it is open, only the assistant of
-- the profession it shows stays on screen: ours opens next to it (or where
-- the player moved it) on our tab, and for any other tab the copy we
-- opened closes, while a window the player opened himself (minimap
-- button, command) is hidden until our tab comes back. Closing the
-- profession window closes the assistants with it. This runs only when the
-- shown profession changes, so the player can still open our window by
-- hand on another tab.
local function SyncWithProfession()
    local anchor = ProfessionFrame()
    local shown = anchor and anchor:IsShown()
    if not shown then
        if seenOpen then
            OnProfessionClosed()
        end
        return
    end
    seenOpen = true
    local key = CurrentProfessionKey()
    if key == nil or key == lastKey then
        return
    end
    lastKey = key
    if IsOurProfessionOpen() then
        if suspended then
            if ns.ResumeWindow then
                ns.ResumeWindow()
            end
            suspended = false
            Adopt()
        elseif ns.db.autoOpen and not tradeOpened then
            if ns.IsWindowShown and ns.IsWindowShown() then
                Adopt()
            elseif ns.ShowNextTo then
                tradeOpened = ns.ShowNextTo(anchor)
            end
        end
    elseif tradeOpened then
        if ns.HideAutoOpened then
            ns.HideAutoOpened()
        end
        tradeOpened = false
    elseif ns.SuspendWindow and ns.SuspendWindow() then
        suspended = true
    end
end

local function OnProfessionShown()
    SyncWithProfession()
    if not watcher and C_Timer and C_Timer.NewTicker then
        watcher = C_Timer.NewTicker(0.25, SyncWithProfession)
    end
end

----------------------------------------------------------------------
-- Saved settings
----------------------------------------------------------------------

local defaults = {
    shown = true,
    tab = "step",
    hideDone = false,
    autoOpen = true,
    tooltip = true,
}

local function InitDB()
    HerbalismAssistantDB = HerbalismAssistantDB or {}
    for key, value in pairs(defaults) do
        if HerbalismAssistantDB[key] == nil then
            HerbalismAssistantDB[key] = value
        end
    end
    ns.db = HerbalismAssistantDB
end

----------------------------------------------------------------------
-- Chat output
----------------------------------------------------------------------

function ns.Print(text)
    DEFAULT_CHAT_FRAME:AddMessage("|cff8fd06a" .. L["TITLE"] .. "|r: " .. text)
end

----------------------------------------------------------------------
-- Events
----------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
local refreshQueued = false

-- Many events can fire at once (looting, gathering); refresh once.
function ns.QueueRefresh()
    if refreshQueued then
        return
    end
    refreshQueued = true
    C_Timer.After(0.2, function()
        refreshQueued = false
        if ns.Refresh then
            ns.Refresh()
        end
    end)
end

-- Some events do not exist in every client; skip those quietly.
local function SafeRegister(event)
    pcall(eventFrame.RegisterEvent, eventFrame, event)
end

eventFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        ns.OnItemDataReceived()
        ns.QueueRefresh()
        return
    end
    if event == "TRADE_SKILL_SHOW" then
        C_Timer.After(0, OnProfessionShown)
        ns.QueueRefresh()
        return
    elseif event == "TRADE_SKILL_CLOSE" then
        OnProfessionClosed()
        return
    end
    if event == "ADDON_LOADED" and arg1 == addonName then
        InitDB()
        if ns.SetupTooltip then
            ns.SetupTooltip()
        end
    elseif event == "PLAYER_LOGIN" then
        ns.CreateUI()
        if ns.db.shown then
            ns.ShowWindow()
        end
    else
        ns.QueueRefresh()
    end
end)

eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
SafeRegister("SKILL_LINES_CHANGED")
SafeRegister("CHAT_MSG_SKILL")
SafeRegister("BAG_UPDATE_DELAYED")
SafeRegister("BANKFRAME_OPENED")
SafeRegister("GET_ITEM_INFO_RECEIVED")
SafeRegister("ITEM_DATA_LOAD_RESULT")
SafeRegister("PLAYER_LEVEL_UP")
SafeRegister("PLAYER_EQUIPMENT_CHANGED")
SafeRegister("TRADE_SKILL_SHOW")
SafeRegister("TRADE_SKILL_CLOSE")
SafeRegister("ZONE_CHANGED_NEW_AREA")

----------------------------------------------------------------------
-- Slash commands and addon compartment
----------------------------------------------------------------------

SLASH_HERBALISMASSISTANT1 = "/herb"
SLASH_HERBALISMASSISTANT2 = "/herbo"
SLASH_HERBALISMASSISTANT3 = "/herboristerie"
SlashCmdList["HERBALISMASSISTANT"] = function(msg)
    msg = strlower(strtrim(msg or ""))
    if msg == "herbs" or msg == "herbes" or msg == "plants" or msg == "plantes" then
        ns.ShowWindow("herbs")
    elseif msg == "here" or msg == "ici" or msg == "zone" then
        ns.ShowWindow("zone")
    elseif msg == "gear" or msg == "equipement" or msg == "équipement" then
        ns.ShowWindow("gear")
    elseif msg == "tooltip" or msg == "infobulle" then
        ns.db.tooltip = not ns.db.tooltip
        ns.Print(ns.db.tooltip and L["TOOLTIP_ON"] or L["TOOLTIP_OFF"])
    elseif msg == "reset" then
        ns.ResetPosition()
        if ns.ResetNewsPosition then
            ns.ResetNewsPosition()
        end
        ns.Print(L["RESET_DONE"])
    elseif msg == "minimap" or msg == "minicarte" then
        local m = ns.db.minimap or {}
        ns.SetMinimapButtonShown(m.hide == true)
    elseif msg == "map" or msg == "carte" then
        local show = not (ns.db.nodesMap ~= false or ns.db.nodesMinimap ~= false)
        ns.SetNodeOption("nodesMap", show)
        ns.SetNodeOption("nodesMinimap", show)
        ns.Print(show and L["NODES_ON"] or L["NODES_OFF"])
    elseif msg == "clear" or msg == "effacer" then
        ns.ClearNodes()
        ns.Print(L["NODES_CLEARED"])
    elseif msg == "news" or msg == "nouveautes" or msg == "nouveautés" then
        ns.ToggleNews()
    elseif msg == "help" or msg == "aide" or msg == "?" then
        ns.Print(L["HELP"])
    else
        ns.ToggleWindow()
    end
end

function HerbalismAssistant_OnAddonCompartmentClick()
    ns.ToggleWindow()
end
