local _, ns = ...
local L = ns.L

----------------------------------------------------------------------
-- Look and layout
----------------------------------------------------------------------

local WIDTH, HEIGHT = 380, 620
local PAD = 14
local INNER = WIDTH - PAD * 2
local ROW_HEIGHT = 34
local MENU_ROW = 20
local WHITE = "Interface\\Buttons\\WHITE8X8"
local LOGO = "Interface\\AddOns\\HerbalismAssistant\\Media\\Logo"
ns.OPTIONS = {
    logo = LOGO,
    angle = 155,
    checks = {
        { "AUTO_OPEN", function() return ns.db.autoOpen end, function(v) ns.db.autoOpen = v end },
        { "TOOLTIP_OPTION", function() return ns.db.tooltip end, function(v) ns.db.tooltip = v end },
        { "OPT_NODES_MAP", function() return ns.db.nodesMap ~= false end, function(v) ns.SetNodeOption("nodesMap", v) end },
        { "OPT_NODES_MINIMAP", function() return ns.db.nodesMinimap ~= false end, function(v) ns.SetNodeOption("nodesMinimap", v) end },
        { "OPT_CAP_ALERT", function() return ns.db.capAlert ~= false end, function(v) ns.db.capAlert = v end },
    },
}
local QUESTION = "Interface\\Icons\\INV_Misc_QuestionMark"

-- Mine palette: dark slate stone with copper and gold accents.
local C = {
    bg         = { 0.060, 0.062, 0.070, 0.97 },
    border     = { 0.72, 0.46, 0.26, 1 },
    header     = { 0.090, 0.092, 0.105, 1 },
    card       = { 0.080, 0.082, 0.094, 0.92 },
    cardBorder = { 0.30, 0.28, 0.27, 1 },
    banner     = { 0.40, 0.24, 0.12, 0.95 },
    gold       = { 0.98, 0.84, 0.52 },
    text       = { 0.93, 0.92, 0.90 },
    muted      = { 0.70, 0.68, 0.66 },
    green      = { 0.42, 0.86, 0.40 },
    red        = { 0.93, 0.42, 0.35 },
    barBg      = { 0, 0, 0, 0.5 },
    skillBar   = { 0.85, 0.52, 0.27 },
    tabOn      = { 0.15, 0.14, 0.15, 1 },
    tabOff     = { 0.07, 0.07, 0.08, 1 },
}
for key, value in pairs(ns.THEME.colors) do
    C[key] = value
end

local frame
local ui = {}

----------------------------------------------------------------------
-- Building blocks
----------------------------------------------------------------------

local function Paint(f, bg, border)
    f:SetBackdrop({ bgFile = WHITE, edgeFile = WHITE, edgeSize = 1 })
    f:SetBackdropColor(unpack(bg))
    f:SetBackdropBorderColor(unpack(border or bg))
end

local function Box(parent, bg, border)
    local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    Paint(f, bg, border)
    return f
end

local function Text(parent, font, color, wrapWidth)
    local t = parent:CreateFontString(nil, "OVERLAY", font)
    ns.ThemeFont(t, font)
    t:SetJustifyH("LEFT")
    t:SetTextColor(unpack(color or C.text))
    if wrapWidth then
        t:SetWidth(wrapWidth)
        t:SetWordWrap(true)
    else
        t:SetWordWrap(false)
    end
    return t
end

local function Bar(parent, height, color)
    local bar = CreateFrame("StatusBar", nil, parent)
    bar:SetHeight(height)
    bar:SetStatusBarTexture(WHITE)
    bar:SetStatusBarColor(unpack(color))
    bar:SetMinMaxValues(0, 1)
    local bg = bar:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(unpack(C.barBg))
    return bar
end

-- An icon with a thin border, cropped like modern action buttons.
local function Icon(parent, size)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(size, size)
    local edge = holder:CreateTexture(nil, "BACKGROUND")
    edge:SetAllPoints()
    edge:SetColorTexture(unpack(C.cardBorder))
    local tex = holder:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", 1, -1)
    tex:SetPoint("BOTTOMRIGHT", -1, 1)
    tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    holder.texture = tex
    return holder
end

local function ShowTooltip(owner)
    if not owner.tipID then
        return
    end
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    if owner.tipKind == "item" then
        GameTooltip:SetItemByID(owner.tipID)
    else
        GameTooltip:SetSpellByID(owner.tipID)
    end
    GameTooltip:Show()
end

local function HideTooltip()
    GameTooltip:Hide()
end

-- Material row: icon, name, have / need, and a thin progress bar.
local function MaterialRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetSize(width, ROW_HEIGHT)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 26)
    row.icon:SetPoint("LEFT", 4, 0)

    row.count = Text(row, "GameFontHighlight")
    row.count:SetPoint("TOPRIGHT", -6, -5)
    row.count:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, 1)
    row.name:SetPoint("RIGHT", row.count, "LEFT", -8, 0)

    row.bar = Bar(row, 4, C.green)
    row.bar:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, 1)
    row.bar:SetPoint("RIGHT", row, "RIGHT", -6, 0)

    -- Small line under the name, used instead of the bar.
    row.sub = Text(row, "GameFontDisableSmall", C.muted)
    row.sub:SetPoint("BOTTOMLEFT", row.icon, "BOTTOMRIGHT", 8, -1)
    row.sub:SetPoint("RIGHT", row, "RIGHT", -6, 0)
    row.sub:SetWordWrap(false)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

-- Short line under a herbalism item: bonus, level, where to get it.
local function GearSubText(entry, withSource)
    local parts = {}
    if entry.boost and entry.boost > 0 then
        parts[#parts + 1] = string.format(L["BOOST"], entry.boost)
    end
    if entry.enchanting then
        parts[#parts + 1] = string.format(L["ENCHANT_NOTE"], entry.enchanting)
    elseif entry.cooking then
        parts[#parts + 1] = string.format(L["COOKING_NOTE"], entry.cooking)
    end
    if entry.note then
        parts[#parts + 1] = L[entry.note]
    end
    if entry.min then
        parts[#parts + 1] = string.format(L["SKILL_NEEDED"], entry.min)
    elseif entry.level and entry.level > 1 then
        parts[#parts + 1] = string.format(L["CHAR_LEVEL"], entry.level)
    end
    if withSource then
        local where = ns.RecipeSourceText(entry.item, 1)
        if where then
            parts[#parts + 1] = (where:gsub("^%u", string.lower))
        end
    end
    return table.concat(parts, " - ")
end

-- A herbalism item: icon, name, owned count, and a short line under it.
local function FillGearRow(row, entry, sub)
    local owned = ns.OwnsItem(entry.item)
    local have = math.max(ns.GetItemCount(entry.item), owned and 1 or 0)
    row.icon.texture:SetTexture(ns.GetItemIcon(entry.item) or QUESTION)
    row.name:SetText(ns.GetItemName(entry.item) or L["LOADING"])
    row.tipKind, row.tipID = "item", entry.item
    row.count:SetText(tostring(have))
    row.count:SetTextColor(unpack(owned and C.green or C.red))
    row.bar:Hide()
    row.sub:SetText(sub or "")
    row.sub:Show()
    row:Show()
    return owned
end

-- Flat button with a hover highlight.
local function FlatButton(parent, width, height, label)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(width, height)
    Paint(b, C.tabOff, C.cardBorder)
    b.label = Text(b, "GameFontNormal", C.gold)
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    b:SetScript("OnEnter", function(self) self:SetBackdropColor(unpack(C.tabOn)) end)
    b:SetScript("OnLeave", function(self)
        if not self.selected then
            self:SetBackdropColor(unpack(C.tabOff))
        end
    end)
    return b
end

----------------------------------------------------------------------
-- Window shell: header, skill bar, rank banner, tabs
----------------------------------------------------------------------

-- Saved from the window's screen position, so it is right even when the
-- window was glued to the profession window before being moved.
local function SavePosition()
    local left, top = frame:GetLeft(), frame:GetTop()
    if left and top then
        ns.db.position = { "TOPLEFT", "BOTTOMLEFT", left, top }
    else
        local point, _, relativePoint, x, y = frame:GetPoint()
        ns.db.position = { point, relativePoint, x, y }
    end
end

local function RestorePosition()
    frame:ClearAllPoints()
    local pos = ns.db.position
    if pos then
        frame:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 300, 0)
    end
end

function ns.ResetPosition()
    ns.db.position = nil
    if frame then
        RestorePosition()
    end
end

local function BuildShell()
    frame = CreateFrame("Frame", "HerbalismAssistantFrame", UIParent, "BackdropTemplate")
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    Paint(frame, C.bg, C.border)
    ns.ThemeDecorate(frame)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        SavePosition()
    end)
    frame:Hide()

    -- Header
    local header = Box(frame, C.header, C.header)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(58)
    local line = header:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    line:SetColorTexture(unpack(C.border))

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(42, 42)
    logo:SetPoint("LEFT", 10, 0)
    logo:SetTexture(LOGO)

    ui.title = Text(header, "GameFontNormalLarge", C.gold)
    ui.title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
    ui.title:SetText(L["TITLE"])

    ui.subtitle = Text(header, "GameFontHighlightSmall", C.muted)
    ui.subtitle:SetPoint("TOPLEFT", ui.title, "BOTTOMLEFT", 0, -4)
    ui.subtitle:SetText(L["SUBTITLE"])

    local close = CreateFrame("Button", nil, header, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", 2, 2)
    close:SetScript("OnClick", function()
        ns.HideWindow()
    end)

    -- Skill bar
    ui.skillBar = Bar(frame, 18, C.skillBar)
    ui.skillBar:SetPoint("TOPLEFT", header, "BOTTOMLEFT", PAD - 1, -12)
    ui.skillBar:SetWidth(INNER)
    ui.skillText = Text(ui.skillBar, "GameFontHighlightSmall", C.text)
    ui.skillText:SetPoint("CENTER")
    -- A dark shadow keeps it readable over the filled part of the bar.
    ui.skillText:SetShadowColor(0, 0, 0, 1)
    ui.skillText:SetShadowOffset(1, -1)

    -- Rank banner (shown only when a new rank can be trained)
    ui.banner = Box(frame, C.banner, C.skillBar)
    ui.banner:SetWidth(INNER)
    ui.bannerText = Text(ui.banner, "GameFontNormal", C.gold, INNER - 16)
    ui.bannerText:SetPoint("TOPLEFT", 8, -7)

    -- Tabs
    ui.tabs = {}
    local tabWidth = (INNER - 18) / 4
    local labels = { step = L["TAB_STEP"], herbs = L["TAB_HERBS"], zone = L["TAB_ZONE"], gear = L["TAB_GEAR"] }
    local order = { "step", "herbs", "zone", "gear" }
    for i, key in ipairs(order) do
        local tab = FlatButton(frame, tabWidth, 26, labels[key])
        tab.key = key
        tab.underline = tab:CreateTexture(nil, "OVERLAY")
        tab.underline:SetPoint("BOTTOMLEFT", 1, 1)
        tab.underline:SetPoint("BOTTOMRIGHT", -1, 1)
        tab.underline:SetHeight(2)
        tab.underline:SetColorTexture(unpack(C.gold))
        tab:SetScript("OnClick", function(self)
            ns.SelectTab(self.key)
        end)
        ui.tabs[key] = tab
        if i > 1 then
            tab:SetPoint("LEFT", ui.tabs[order[i - 1]], "RIGHT", 6, 0)
        end
    end

    -- Pages share the space under the tabs.
    ui.pages = {}
    for _, key in ipairs(order) do
        local page = CreateFrame("Frame", nil, frame)
        page:SetPoint("TOPLEFT", ui.tabs.step, "BOTTOMLEFT", 0, -10)
        page:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -PAD, PAD)
        ui.pages[key] = page
    end
end

-- Place the tabs under the skill bar, or under the banner when it shows.
local function PlaceTabs(showBanner)
    ui.tabs.step:ClearAllPoints()
    if showBanner then
        ui.banner:ClearAllPoints()
        ui.banner:SetPoint("TOPLEFT", ui.skillBar, "BOTTOMLEFT", 0, -10)
        ui.banner:SetHeight(ui.bannerText:GetStringHeight() + 14)
        ui.banner:Show()
        ui.tabs.step:SetPoint("TOPLEFT", ui.banner, "BOTTOMLEFT", 0, -10)
    else
        ui.banner:Hide()
        ui.tabs.step:SetPoint("TOPLEFT", ui.skillBar, "BOTTOMLEFT", 0, -12)
    end
end

----------------------------------------------------------------------
-- Step page
----------------------------------------------------------------------

local function BuildStepPage()
    local page = ui.pages.step
    local width = INNER

    ui.message = Text(page, "GameFontHighlight", C.text, width)
    ui.message:SetPoint("TOPLEFT", 4, -4)

    -- Card: current step
    local card = Box(page, C.card, C.cardBorder)
    card:SetPoint("TOPLEFT")
    card:SetWidth(width)
    ui.stepCard = card

    ui.stepLabel = Text(card, "GameFontNormalSmall", C.gold)
    ui.stepLabel:SetPoint("TOPLEFT", 10, -9)

    local head = CreateFrame("Frame", nil, card)
    head:SetPoint("TOPLEFT", 10, -26)
    head:SetSize(width - 20, 40)
    head:EnableMouse(true)
    head:SetScript("OnEnter", ShowTooltip)
    head:SetScript("OnLeave", HideTooltip)
    ui.stepHead = head

    ui.stepIcon = Icon(head, 40)
    ui.stepIcon:SetPoint("TOPLEFT")
    ui.stepZones = Text(head, "GameFontHighlight", C.text, width - 70)
    ui.stepZones:SetPoint("TOPLEFT", ui.stepIcon, "TOPRIGHT", 10, -1)
    -- Under the zone text, which can take up to three lines.
    ui.pointsLeft = Text(head, "GameFontHighlightSmall", C.muted)
    ui.pointsLeft:SetPoint("TOPLEFT", ui.stepZones, "BOTTOMLEFT", 0, -3)

    ui.stepBar = Bar(card, 6, C.skillBar)
    ui.stepBar:SetWidth(width - 20)

    ui.stepInfo = Text(card, "GameFontHighlightSmall", C.muted, width - 20)
    ui.stepInfo:SetPoint("TOPLEFT", ui.stepBar, "BOTTOMLEFT", 0, -8)
    ui.stepInfo:SetSpacing(2)

    -- Card: knife and next upgrade
    local gear = Box(page, C.card, C.cardBorder)
    gear:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -10)
    gear:SetWidth(width)
    ui.gearCard = gear

    ui.gearLabel = Text(gear, "GameFontNormalSmall", C.gold)
    ui.gearLabel:SetPoint("TOPLEFT", 10, -9)
    ui.gearLabel:SetText(L["GEAR_CARD"])

    ui.gearRows = {}
    for i = 1, 2 do
        local row = MaterialRow(gear, width - 12)
        row:SetPoint("TOPLEFT", 6, -26 - (i - 1) * ROW_HEIGHT)
        ui.gearRows[i] = row
    end

    ui.whereNote = Text(gear, "GameFontHighlightSmall", C.text, width - 20)

    ui.nextStep = Text(page, "GameFontHighlightSmall", C.muted, width)
    ui.nextStep:SetPoint("TOPLEFT", gear, "BOTTOMLEFT", 2, -10)

    ui.credit = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.credit:SetPoint("BOTTOMLEFT", 2, 0)
    ui.credit:SetText(L["ROUTE_CREDIT"])
end

local function ShowOnlyMessage(text)
    ui.stepCard:Hide()
    ui.gearCard:Hide()
    ui.nextStep:Hide()
    ui.message:SetText(text)
    ui.message:Show()
end

local function RefreshGearCard(skill)
    local shown = {}
    local best = ns.BestOwnedGear()
    if best then
        shown[#shown + 1] = { best, L["YOUR_GEAR"] .. " - " .. GearSubText(best) }
    end
    local upgrade = ns.NextUpgrade()
    if upgrade then
        shown[#shown + 1] = { upgrade, L["NEXT_UPGRADE"] .. " - " .. GearSubText(upgrade) }
    end
    for i, row in ipairs(ui.gearRows) do
        local e = shown[i]
        if e then
            FillGearRow(row, e[1], e[2])
        else
            row:Hide()
        end
    end
    local y = 26 + #shown * ROW_HEIGHT + 6
    local where = {}
    for _, e in ipairs(shown) do
        if not ns.OwnsItem(e[1].item) then
            local text = ns.RecipeSourceText(e[1].item, 2)
            if text then
                where[#where + 1] = string.format(L["WHERE_LINE"], ns.GetItemName(e[1].item) or L["LOADING"],
                    (text:gsub("\n", " ; "):gsub("^%u", string.lower)))
            end
        end
    end
    if #where > 0 then
        ui.whereNote:ClearAllPoints()
        ui.whereNote:SetPoint("TOPLEFT", 10, -y)
        ui.whereNote:SetText(L["WHERE_TITLE"] .. "\n" .. table.concat(where, "\n"))
        ui.whereNote:Show()
        y = y + ui.whereNote:GetStringHeight() + 8
    else
        ui.whereNote:Hide()
    end
    ui.gearCard:SetHeight(y + 2)
    ui.gearCard:Show()
end

local function RefreshStepPage(skill, bonus)
    if not skill then
        ShowOnlyMessage(L["NOT_LEARNED"] .. "\n\n" .. L["NOT_LEARNED_HINT"])
        return
    end
    local index = ns.FindStepIndex(skill)
    if not index then
        ShowOnlyMessage(L["DONE"] .. "\n\n" .. L["DONE_HINT"])
        return
    end
    ui.message:Hide()

    local step = ns.STEPS[index]
    ui.stepLabel:SetText(string.format(L["CURRENT_STEP"], step.min, step.max))
    ui.stepIcon.texture:SetTexture(ns.GetItemIcon(step.herb) or ns.GetSpellIcon(ns.PROFESSION_SPELL) or QUESTION)
    local zones = ns.StepZones(step)
    if step.label then
        zones = L[step.label] .. (zones ~= "" and (" : " .. zones) or "")
    end
    ui.stepZones:SetText(zones)
    ui.stepHead.tipKind, ui.stepHead.tipID = "item", step.herb
    ui.pointsLeft:SetText(string.format(L["POINTS_LEFT"], step.max - math.max(skill, step.min)))

    -- The zone text can take several lines: the bar goes under the taller
    -- of the icon and the text with the points left.
    local headHeight = math.max(40, ui.stepZones:GetStringHeight() + 4 + ui.pointsLeft:GetStringHeight())
    ui.stepHead:SetHeight(headHeight)
    ui.stepBar:ClearAllPoints()
    ui.stepBar:SetPoint("TOPLEFT", ui.stepHead, "BOTTOMLEFT", 0, -10)
    ui.stepBar:SetValue((math.max(skill, step.min) - step.min) / (step.max - step.min))

    local effective = skill + (bonus or 0)
    local lines = {}
    if (bonus or 0) > 0 then
        lines[#lines + 1] = string.format(L["EFFECTIVE"], effective, skill, bonus)
    end
    local herbs = ns.StepHerbs(step, effective)
    if #herbs > 0 then
        lines[#lines + 1] = string.format(L["HERBS_NOW"], table.concat(herbs, ", "))
    else
        lines[#lines + 1] = L["HERBS_NONE"]
    end
    lines[#lines + 1] = L["ONE_POINT"]
    if step.note then
        lines[#lines + 1] = L[step.note]
    end
    if skill < 75 then
        lines[#lines + 1] = L["FIND_HERBS"]
    end
    if ns.IsTauren() then
        lines[#lines + 1] = L["NOTE_TAUREN"]
    end
    ui.stepInfo:SetText(table.concat(lines, "\n"))
    ui.stepCard:SetHeight(26 + headHeight + 10 + 6 + 8 + ui.stepInfo:GetStringHeight() + 12)
    ui.stepCard:Show()

    RefreshGearCard(skill)

    local nextStep = ns.STEPS[index + 1]
    if nextStep then
        local name = ns.StepZones(nextStep)
        if nextStep.label then
            name = (L[nextStep.label]:gsub("^%u", string.lower))
        end
        ui.nextStep:SetText(string.format(L["NEXT_STEP"], nextStep.min, nextStep.max, name))
        ui.nextStep:Show()
    else
        ui.nextStep:Hide()
    end
end

-- One material: icon, name, a text on the right, and detail lines under it.
local function CatchRow(parent, width)
    local row = CreateFrame("Frame", nil, parent)
    row:SetWidth(width)
    row:EnableMouse(true)

    local hover = row:CreateTexture(nil, "BACKGROUND")
    hover:SetAllPoints()
    hover:SetColorTexture(1, 1, 1, 0.05)
    hover:Hide()

    row.icon = Icon(row, 26)
    row.icon:SetPoint("TOPLEFT", 4, -4)

    row.share = Text(row, "GameFontHighlight", C.gold)
    row.share:SetPoint("TOPRIGHT", -6, -9)
    row.share:SetJustifyH("RIGHT")

    row.name = Text(row, "GameFontHighlight")
    row.name:SetPoint("TOPLEFT", row.icon, "TOPRIGHT", 8, -5)
    row.name:SetPoint("RIGHT", row.share, "LEFT", -8, 0)
    -- Long names go on two lines instead of being cut.
    row.name:SetWordWrap(true)
    row.name:SetMaxLines(2)

    row.detail = Text(row, "GameFontHighlightSmall", C.muted, width - 50)
    row.detail:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -6)
    row.detail:SetSpacing(2)

    row:SetScript("OnEnter", function(self)
        hover:Show()
        ShowTooltip(self)
    end)
    row:SetScript("OnLeave", function()
        hover:Hide()
        HideTooltip()
    end)
    return row
end

----------------------------------------------------------------------
-- Scrolling lists (materials, zone, gear)
----------------------------------------------------------------------

local function UpdateThumb(list)
    local scroll, child = list.scroll, list.child
    local visible = scroll:GetHeight()
    local total = child:GetHeight()
    if total <= visible then
        list.thumb:Hide()
        return
    end
    local thumbHeight = math.max(24, visible * visible / total)
    local offset = (visible - thumbHeight) * (scroll:GetVerticalScroll() / (total - visible))
    list.thumb:SetHeight(thumbHeight)
    list.thumb:ClearAllPoints()
    list.thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", 6, -offset)
    list.thumb:Show()
end

local function ScrollList(list, delta)
    local scroll = list.scroll
    local maxScroll = math.max(0, list.child:GetHeight() - scroll:GetHeight())
    local value = scroll:GetVerticalScroll() - delta * ROW_HEIGHT * 2
    scroll:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    UpdateThumb(list)
end

-- A card with a scroll area, from "top" pixels under the top of the page
-- down to 22 pixels above its bottom (room for a note).
local function ScrollCard(page, top)
    local list = { rows = {} }
    local card = Box(page, C.card, C.cardBorder)
    card:SetPoint("TOPLEFT", 0, -top)
    card:SetPoint("BOTTOMRIGHT", 0, 22)
    list.card = card

    local scroll = CreateFrame("ScrollFrame", nil, card)
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -10, 4)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(_, delta)
        ScrollList(list, delta)
    end)
    list.scroll = scroll

    local child = CreateFrame("Frame", nil, scroll)
    child:SetSize(INNER - 18, 1)
    scroll:SetScrollChild(child)
    list.child = child

    list.thumb = card:CreateTexture(nil, "OVERLAY")
    list.thumb:SetWidth(3)
    list.thumb:SetColorTexture(unpack(C.skillBar))

    list.empty = Text(child, "GameFontHighlight", C.muted, INNER - 30)
    list.empty:SetPoint("TOPLEFT", 8, -10)
    return list
end

-- Fills "list" with one row per entry: item icon, a name (the item's
-- unless "name" is given), a text on the right, and detail lines under it.
local function FillMaterialList(list, entries)
    local y = 0
    for i, e in ipairs(entries) do
        local row = list.rows[i]
        if not row then
            row = CatchRow(list.child, INNER - 18)
            list.rows[i] = row
        end
        row.icon.texture:SetTexture(ns.GetItemIcon(e.item) or QUESTION)
        row.name:SetText(e.name or ns.GetItemName(e.item) or L["LOADING"])
        row.share:SetText(e.right or "")
        row.share:SetTextColor(unpack(e.rightColor or C.gold))
        row.tipKind, row.tipID = "item", e.item
        local height = 34
        if #e.lines > 0 then
            row.detail:SetText(table.concat(e.lines, "\n"))
            row.detail:Show()
            height = math.max(height, 4 + 5 + row.name:GetStringHeight() + 6 + row.detail:GetStringHeight() + 8)
        else
            row.detail:SetText("")
            row.detail:Hide()
        end
        row:SetHeight(height)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -y)
        row:Show()
        y = y + height
    end
    for i = #entries + 1, #list.rows do
        list.rows[i]:Hide()
    end
    if #entries == 0 then
        list.empty:Show()
        y = 40
    else
        list.empty:Hide()
    end
    list.child:SetHeight(math.max(1, y))
    ScrollList(list, 0)
end

----------------------------------------------------------------------
-- Herbs page
----------------------------------------------------------------------

local function BuildHerbsPage()
    local page = ui.pages.herbs
    ui.herbsInfo = Text(page, "GameFontHighlightSmall", C.muted, INNER)
    ui.herbsInfo:SetPoint("TOPLEFT", 2, -2)
    ui.herbsInfo:SetText(L["HERBS_INFO"] .. " " .. L["DOUBLE_HERBS"])
    ui.herbsList = ScrollCard(page, 34)
    ui.herbsCredit = Text(page, "GameFontDisableSmall", C.muted, INNER)
    ui.herbsCredit:SetPoint("BOTTOMLEFT", 2, 2)
    ui.herbsCredit:SetText(L["HERBS_CREDIT"])
end

-- Detail lines of a herb: skill colors, what it gives, where it grows.
local function HerbLines(herb)
    local lines = {
        ns.ColorsText(herb),
        string.format(L["GIVES"], ns.LootText(herb, 6)),
    }
    lines[#lines + 1] = ns.LotusText(herb)
    if herb.grows then
        lines[#lines + 1] = string.format(L["GROWS"], L["GROWS_" .. strupper(herb.grows)])
    end
    if herb.note then
        lines[#lines + 1] = L[herb.note]
    end
    return lines
end

local function RefreshHerbsPage(effective)
    -- The list starts under the text, however many lines it takes.
    local top = math.max(34, math.ceil(ui.herbsInfo:GetStringHeight() or 0) + 8)
    ui.herbsList.card:SetPoint("TOPLEFT", 0, -top)
    local entries = {}
    for _, herb in ipairs(ns.HERBS) do
        local lines = HerbLines(herb)
        local zones = {}
        for _, z in ipairs(herb.zones) do
            local name = ns.ZoneName(z[1])
            if name and #zones < 4 then
                zones[#zones + 1] = z[2] > 0 and string.format(L["HERBS_COUNT"], name, z[2]) or name
            end
        end
        if #zones > 0 then
            lines[#lines + 1] = string.format(L["MOST_HERBS"], table.concat(zones, ", "))
        end
        local color = ns.HerbColor(herb, effective)
        entries[#entries + 1] = {
            item = herb.herb, name = ns.HerbName(herb), lines = lines,
            -- No color word while Herbalism isn't learned.
            right = (effective and effective > 0) and ns.ColorWord(color) or "", rightColor = C.text,
        }
    end
    FillMaterialList(ui.herbsList, entries)
end

----------------------------------------------------------------------
-- Zone page
----------------------------------------------------------------------

local function BuildZonePage()
    local page = ui.pages.zone
    local width = INNER

    -- Zone picker: a drop-down list of every zone with herb data.
    ui.zoneHere = FlatButton(page, 64, 26, L["ZONE_HERE"])
    ui.zoneHere:SetPoint("TOPRIGHT", 0, 0)
    ui.zoneHere:SetScript("OnClick", function()
        ns.zoneView = nil
        ui.zoneMenu:Hide()
        ns.Refresh()
    end)

    local drop = FlatButton(page, width - 70, 26, "")
    drop:SetPoint("TOPLEFT", 0, 0)
    drop.label:ClearAllPoints()
    drop.label:SetPoint("LEFT", 10, 0)
    drop.label:SetPoint("RIGHT", -26, 0)
    drop.label:SetJustifyH("LEFT")
    drop.label:SetWordWrap(false)
    drop.arrow = drop:CreateTexture(nil, "OVERLAY")
    drop.arrow:SetSize(16, 16)
    drop.arrow:SetPoint("RIGHT", -6, 0)
    drop.arrow:SetTexture("Interface\\Buttons\\Arrow-Down-Up")
    drop:SetScript("OnClick", function()
        if ui.zoneMenu:IsShown() then
            ui.zoneMenu:Hide()
        else
            ns.OpenZoneMenu()
        end
    end)
    ui.zoneDrop = drop

    -- The list itself, above everything else in the window.
    local menu = Box(page, C.menu or C.bg, C.border) -- opaque: the list covers the page
    menu:SetFrameStrata("DIALOG")
    menu:SetPoint("TOPLEFT", drop, "BOTTOMLEFT", 0, -2)
    menu:SetWidth(width - 70)
    menu:EnableMouse(true)
    menu:Hide()
    ui.zoneMenu = menu

    local menuScroll = CreateFrame("ScrollFrame", nil, menu)
    menuScroll:SetPoint("TOPLEFT", 4, -4)
    menuScroll:SetPoint("BOTTOMRIGHT", -8, 4)
    menuScroll:EnableMouseWheel(true)
    menuScroll:SetScript("OnMouseWheel", function(self, delta)
        local maxScroll = math.max(0, ui.zoneMenuChild:GetHeight() - self:GetHeight())
        local value = self:GetVerticalScroll() - delta * MENU_ROW * 3
        self:SetVerticalScroll(math.max(0, math.min(value, maxScroll)))
    end)
    ui.zoneMenuScroll = menuScroll

    local menuChild = CreateFrame("Frame", nil, menuScroll)
    menuChild:SetSize(width - 82, 1)
    menuScroll:SetScrollChild(menuChild)
    ui.zoneMenuChild = menuChild
    ui.zoneMenuRows = {}

    -- Closing the tab or the window closes the list too.
    page:SetScript("OnHide", function()
        menu:Hide()
    end)

    ui.zoneInfo = Text(page, "GameFontHighlightSmall", C.muted, width)
    ui.zoneInfo:SetPoint("TOPLEFT", ui.zoneDrop, "BOTTOMLEFT", 2, -8)

    ui.zoneList = ScrollCard(page, 60)
    ui.zoneList.empty:SetText(L["ZONE_NONE"])

    ui.zoneCredit = Text(page, "GameFontDisableSmall", C.muted, width)
    ui.zoneCredit:SetPoint("BOTTOMLEFT", 2, 2)
    ui.zoneCredit:SetText(L["HERBS_CREDIT"])
end

-- Fills and opens the zone list: every zone with herb data, sorted by
-- name, your zone marked, the zone on screen highlighted.
function ns.OpenZoneMenu()
    local here = ns.CurrentHerbZone()
    local current = ns.zoneView or here
    local list = ns.HerbZoneList()
    local width = ui.zoneMenuChild:GetWidth()
    for i, areaID in ipairs(list) do
        local row = ui.zoneMenuRows[i]
        if not row then
            row = CreateFrame("Button", nil, ui.zoneMenuChild)
            row:SetSize(width, MENU_ROW)
            row:SetPoint("TOPLEFT", 0, -(i - 1) * MENU_ROW)
            row.bg = row:CreateTexture(nil, "BACKGROUND")
            row.bg:SetAllPoints()
            row.bg:SetColorTexture(unpack(C.tabOn))
            row.hover = row:CreateTexture(nil, "BORDER")
            row.hover:SetAllPoints()
            row.hover:SetColorTexture(1, 1, 1, 0.08)
            row.hover:Hide()
            row.text = Text(row, "GameFontHighlight")
            row.text:SetPoint("LEFT", 6, 0)
            row.text:SetPoint("RIGHT", -6, 0)
            row:SetScript("OnEnter", function(self) self.hover:Show() end)
            row:SetScript("OnLeave", function(self) self.hover:Hide() end)
            row:SetScript("OnClick", function(self)
                ns.zoneView = (self.areaID ~= ns.CurrentHerbZone()) and self.areaID or nil
                ui.zoneMenu:Hide()
                ns.Refresh()
            end)
            ui.zoneMenuRows[i] = row
        end
        row.areaID = areaID
        local name = ns.ZoneName(areaID) or tostring(areaID)
        if areaID == here then
            name = name .. " " .. L["ZONE_YOURS"]
        end
        row.text:SetText(name)
        row.text:SetTextColor(unpack(areaID == current and C.gold or C.text))
        if areaID == current then
            row.bg:Show()
        else
            row.bg:Hide()
        end
        row:Show()
    end
    for i = #list + 1, #ui.zoneMenuRows do
        ui.zoneMenuRows[i]:Hide()
    end
    ui.zoneMenuChild:SetHeight(math.max(1, #list * MENU_ROW))
    local height = math.min(#list * MENU_ROW, 14 * MENU_ROW) + 8
    ui.zoneMenu:SetHeight(height)
    -- Start with the zone on screen in view.
    local index = 1
    for i, areaID in ipairs(list) do
        if areaID == current then
            index = i
        end
    end
    local maxScroll = math.max(0, #list * MENU_ROW - (height - 8))
    ui.zoneMenuScroll:SetVerticalScroll(math.max(0, math.min((index - 4) * MENU_ROW, maxScroll)))
    ui.zoneMenu:Show()
end

local function RefreshZonePage(effective)
    local here = ns.CurrentHerbZone()
    local areaID = ns.zoneView or here
    local data = areaID and ns.ZONE_HERBS[areaID]

    local name = areaID and ns.ZoneName(areaID)
    if not name then
        name = GetRealZoneText and GetRealZoneText() or ""
    end
    ui.zoneDrop.label:SetText(name)
    if ns.zoneView and ns.zoneView ~= here then
        ui.zoneHere:Show()
    else
        ui.zoneHere:Hide()
    end

    local entries = {}
    for _, entry in ipairs(data or {}) do
        local herb = ns.HERB_BY_KEY[entry[1]]
        if herb then
            local lines = HerbLines(herb)
            local color = ns.HerbColor(herb, effective)
            local name = ns.HerbName(herb)
            if entry[2] > 0 then
                name = string.format(L["HERBS_COUNT"], name, entry[2])
            end
            entries[#entries + 1] = {
                item = herb.herb, name = name, lines = lines,
                -- No color word while Herbalism isn't learned.
            right = (effective and effective > 0) and ns.ColorWord(color) or "", rightColor = C.text,
            }
        end
    end
    ui.zoneInfo:SetText(data and L["ZONE_INFO"] or "")
    FillMaterialList(ui.zoneList, entries)
end

----------------------------------------------------------------------
-- Gear page
----------------------------------------------------------------------

local function BuildGearPage()
    local page = ui.pages.gear

    ui.gearSummary = Text(page, "GameFontHighlight", C.text, INNER - 130)
    ui.gearSummary:SetPoint("TOPLEFT", 2, -4)

    ui.hideDone = FlatButton(page, 122, 22, "")
    ui.hideDone:SetPoint("TOPRIGHT", 0, 0)
    ui.hideDone:SetScript("OnClick", function()
        ns.db.hideDone = not ns.db.hideDone
        ns.Refresh()
    end)

    ui.gearStack = Text(page, "GameFontDisableSmall", C.muted, INNER)
    ui.gearStack:SetPoint("TOPLEFT", 2, -28)
    ui.gearStack:SetText(string.format(L["GEAR_STACK"], ns.MAX_BONUS))

    ui.gearList = ScrollCard(page, 58)
    ui.gearList.empty:SetText(L["GEAR_NOTHING"])

    ui.bankNote = Text(page, "GameFontDisableSmall", C.muted, INNER)
    ui.bankNote:SetPoint("BOTTOMLEFT", 2, 2)
    ui.bankNote:SetText(L["BANK_NOTE"])
end

local function RefreshGearPage()
    ui.hideDone.label:SetText(ns.db.hideDone and L["SHOW_ALL"] or L["HIDE_DONE"])
    local list = ns.GearList()
    local entries, owned = {}, 0
    for _, e in ipairs(list) do
        local has = ns.OwnsItem(e.item)
        if has then
            owned = owned + 1
        end
        if not (has and ns.db.hideDone) then
            local lines = {}
            local sub = GearSubText(e)
            if sub ~= "" then
                lines[1] = sub
            end
            local where = ns.RecipeSourceText(e.item)
            if where then
                lines[#lines + 1] = where
            end
            entries[#entries + 1] = {
                item = e.item, lines = lines,
                right = has and tostring(math.max(1, ns.GetItemCount(e.item))) or "0",
                rightColor = has and C.green or C.red,
            }
        end
    end
    ui.gearSummary:SetText(string.format(L["GEAR_SUMMARY"], owned, #list))
    FillMaterialList(ui.gearList, entries)
end

----------------------------------------------------------------------
-- Public functions
----------------------------------------------------------------------

function ns.CreateUI()
    if frame then
        return
    end
    BuildShell()
    BuildStepPage()
    BuildHerbsPage()
    BuildZonePage()
    BuildGearPage()
    RestorePosition()
end

function ns.SelectTab(key)
    if not ui.tabs[key] then
        key = "step"
    end
    ns.db.tab = key
    for tabKey, tab in pairs(ui.tabs) do
        local on = tabKey == key
        tab.selected = on
        tab:SetBackdropColor(unpack(on and C.tabOn or C.tabOff))
        tab.label:SetTextColor(unpack(on and C.gold or C.muted))
        if on then
            tab.underline:Show()
            ui.pages[tabKey]:Show()
        else
            tab.underline:Hide()
            ui.pages[tabKey]:Hide()
        end
    end
    ns.Refresh()
end

function ns.ShowWindow(tab)
    ns.CreateUI()
    ns.db.shown = true
    frame:Show()
    ns.SelectTab(tab or ns.db.tab or "step")
end

-- Opens the window glued to the right of another frame (the profession
-- window), or where the player last moved it. Returns true if this call
-- opened it.
function ns.ShowNextTo(anchor)
    ns.CreateUI()
    if frame:IsShown() or not anchor then
        return false
    end
    frame:ClearAllPoints()
    if ns.db.position then
        -- The player has moved the window: open it where they left it.
        RestorePosition()
    else
        frame:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 6, 0)
    end
    frame:Show()
    ns.SelectTab(ns.db.tab or "step")
    return true
end

function ns.HideAutoOpened()
    if frame then
        frame:Hide()
        RestorePosition()
    end
end

function ns.IsWindowShown()
    return frame ~= nil and frame:IsShown()
end

-- Hidden for a while because the profession window shows another
-- profession. Returns true if the window was on screen.
function ns.SuspendWindow()
    if frame and frame:IsShown() then
        frame:Hide()
        return true
    end
    return false
end

-- Shown again where it was, after SuspendWindow.
function ns.ResumeWindow()
    if frame then
        frame:Show()
        ns.Refresh()
    end
end

function ns.HideWindow()
    if frame then
        frame:Hide()
    end
    ns.db.shown = false
end

function ns.ToggleWindow()
    if frame and frame:IsShown() then
        ns.HideWindow()
    else
        ns.ShowWindow()
    end
end

function ns.Refresh()
    if not frame or not frame:IsShown() then
        return
    end

    local skill, maxSkill, bonus = ns.GetProfessionSkill()

    if skill then
        ui.skillBar:SetMinMaxValues(0, math.max(maxSkill, 1))
        ui.skillBar:SetValue(skill)
        ui.skillText:SetText(string.format(L["SKILL"], skill, maxSkill))
    else
        ui.skillBar:SetMinMaxValues(0, 1)
        ui.skillBar:SetValue(0)
        ui.skillText:SetText(L["NOT_LEARNED"])
    end

    local rank = skill and ns.NextRankHint(skill, maxSkill)
    if rank then
        local text = string.format(L["RANK_HINT"], L[rank.key], rank.max)
        local trainers = ns.TrainerText(2, rank.max <= 75)
        if trainers ~= "" then
            text = text .. "\n" .. string.format(L["TRAINERS"], trainers)
        end
        ui.bannerText:SetText(text)
    end
    PlaceTabs(rank ~= nil)

    local effective = skill and (skill + (bonus or 0)) or nil
    if ns.db.tab == "herbs" then
        RefreshHerbsPage(effective)
    elseif ns.db.tab == "zone" then
        RefreshZonePage(effective)
    elseif ns.db.tab == "gear" then
        RefreshGearPage()
    else
        RefreshStepPage(skill, bonus)
    end
end
