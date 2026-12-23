-- The Ready check view of the Prep tab: large icons for every checklist row,
-- lit when ready and dim when not, grouped in the order of Prep.LISTS, then
-- the enchants (ticked by the player), then the profession targets. A row is
-- ready only when the client said so or the player ticked it: a row the
-- client could not read shows "?" and "unknown" and is never lit. At the
-- bottom, the "Battleground ready" seal while every required row is ready;
-- otherwise the same place names what is missing.
-- UI\PrepTab.lua owns the page and calls Create and Refresh.

local addonName, ns = ...
local L = ns.L
local Style = ns.Style
local Widgets = ns.Widgets
local SIZES, SPACE, COLORS = Style.SIZES, Style.SPACE, Style.COLORS

ns.ReadyView = {}

local CELL_WIDTH, CELL_HEIGHT = SIZES.readyCellWidth, SIZES.readyCellHeight
local ICON = SIZES.iconLarge
local HEADER = SIZES.readyHeaderHeight
local SECONDS_PER_MINUTE = 60
local MISSING_NAMES = 3 -- open rows named before "+N"

local SEAL_ATLASES = { "UI-Achievement-Shield", "AchievementTitle", "honorsystem-icon-prestige-9" }
local SEAL_SOUNDS = { "READY_CHECK", "ACHIEVEMENT_MENU_OPEN" }

-- UNVERIFIED NEW: C_Spell.GetSpellTexture(spellID) returns the spell's icon.
-- Without it a buff is a square with the spell's name.
local function GetSpellIcon(spellID)
    if not (C_Spell and type(C_Spell.GetSpellTexture) == "function") then
        return nil
    end
    local called, icon = pcall(C_Spell.GetSpellTexture, spellID)
    if called and not ns.IsSecret(icon) and (type(icon) == "number" or type(icon) == "string") then
        return icon
    end
    return nil
end

-- UNVERIFIED UI06: one of SOUNDKIT.READY_CHECK or SOUNDKIT.ACHIEVEMENT_MENU_OPEN
-- is a sound kit ID that PlaySound plays. Never the alarm's sound. Played only
-- while the alarm sound setting is on; without either, no sound.
local function PlaySealSound()
    if not (ns.XPGuard.GetSettings().sound and type(PlaySound) == "function" and type(SOUNDKIT) == "table") then
        return
    end
    for _, key in ipairs(SEAL_SOUNDS) do
        local id = SOUNDKIT[key]
        if type(id) == "number" and not ns.IsSecret(id) then
            pcall(PlaySound, id, "Master")
            return
        end
    end
end

local function GetItemName(itemID)
    local info = ns.Packs.GetItemInfo(itemID)
    return info and info.name or L.ITEM_ID:format(itemID)
end

-- A short name for an open row, for the "missing" line.
local function NameRow(row)
    if row.list == "enchants" then
        return L.READY_ENCHANT_NAME:format(GetItemName(row.item))
    end
    local name, right = ns.PrepTab.Describe(row)
    return L.READY_MISSING_ROW:format(name, right)
end

function ns.ReadyView.Create(parent)
    local frame = CreateFrame("Frame", nil, parent)
    local wasReady -- nil until the first look after the view opens

    local counter = frame:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    counter:SetPoint("TOPLEFT", frame, "TOPLEFT", SPACE.xs, 0)
    counter:SetJustifyH("LEFT")
    Widgets.PaintText(counter, "title")

    -- The bottom: the seal, or the missing line.
    local bottom = CreateFrame("Frame", nil, frame)
    bottom:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 0, 0)
    bottom:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 0, 0)
    bottom:SetHeight(SIZES.readyBottomHeight)
    local missing = bottom:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
    missing:SetPoint("LEFT", bottom, "LEFT", SPACE.xs, 0)
    missing:SetPoint("RIGHT", bottom, "RIGHT", -SPACE.xs, 0)
    missing:SetJustifyH("LEFT")
    missing:SetWordWrap(false)

    local seal = CreateFrame("Frame", nil, bottom)
    seal:SetSize(SIZES.sealWidth, SIZES.sealHeight)
    seal:SetPoint("CENTER", bottom, "CENTER", 0, 0)
    seal:Hide()
    for _, side in ipairs({ { "TOPLEFT", "TOPRIGHT" }, { "BOTTOMLEFT", "BOTTOMRIGHT" },
        { "TOPLEFT", "BOTTOMLEFT" }, { "TOPRIGHT", "BOTTOMRIGHT" } }) do
        local edge = seal:CreateTexture(nil, "BORDER")
        edge:SetColorTexture(COLORS.good.r, COLORS.good.g, COLORS.good.b, 1)
        edge:SetPoint(side[1], seal, side[1], 0, 0)
        edge:SetPoint(side[2], seal, side[2], 0, 0)
        if side[2] == "BOTTOMLEFT" or side[1] == "TOPRIGHT" then
            edge:SetWidth(SIZES.roadEdge)
        else
            edge:SetHeight(SIZES.roadEdge)
        end
    end
    local sealArt = seal:CreateTexture(nil, "ARTWORK")
    sealArt:SetSize(SIZES.sealHeight, SIZES.sealHeight)
    sealArt:SetPoint("LEFT", seal, "LEFT", SPACE.xs, 0)
    local sealAtlas = Widgets.FindAtlas(SEAL_ATLASES)
    if sealAtlas and sealArt.SetAtlas then
        sealArt:SetAtlas(sealAtlas)
    else
        sealArt:Hide()
        sealAtlas = nil
    end
    local sealText = seal:CreateFontString(nil, "OVERLAY", Style.GetFont("large"))
    sealText:SetPoint("CENTER", seal, "CENTER", sealAtlas and SIZES.sealHeight / 2 or 0, 0)
    sealText:SetText(sealAtlas and L.READY_SEAL or L.READY_SEAL_MARKED)
    sealText:SetTextColor(COLORS.good.r, COLORS.good.g, COLORS.good.b)

    -- The groups scroll between the counter and the bottom.
    local area = Widgets.CreateScrollArea(frame, function()
        if frame:IsShown() then
            frame:Refresh()
        end
    end)
    local content
    if area then
        area:SetPoint("TOPLEFT", counter, "BOTTOMLEFT", -SPACE.xs, -SPACE.xs)
        area:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT", 0, 0)
        content = area.Child
    else
        content = CreateFrame("Frame", nil, frame)
        content:SetPoint("TOPLEFT", counter, "BOTTOMLEFT", -SPACE.xs, -SPACE.xs)
        content:SetPoint("BOTTOMRIGHT", bottom, "TOPRIGHT", 0, 0)
    end

    local headers, cells, lines = {}, {}, {}

    local function GetHeader(index)
        if not headers[index] then
            local header = CreateFrame("Frame", nil, content)
            header:SetHeight(HEADER)
            local band = header:CreateTexture(nil, "BACKGROUND")
            band:SetPoint("TOPLEFT", header, "TOPLEFT", 0, 0)
            band:SetPoint("BOTTOMRIGHT", header, "BOTTOMRIGHT", 0, 0)
            Widgets.PaintTexture(band, "headerBackground")
            header.Text = header:CreateFontString(nil, "OVERLAY", Style.FONTS.title)
            header.Text:SetPoint("LEFT", header, "LEFT", SPACE.xs, 0)
            Widgets.PaintText(header.Text, "title")
            headers[index] = header
        end
        return headers[index]
    end

    local function GetLine(index)
        if not lines[index] then
            local line = content:CreateFontString(nil, "OVERLAY", Style.FONTS.body)
            line:SetJustifyH("LEFT")
            lines[index] = line
        end
        return lines[index]
    end

    local function GetCell(index)
        if cells[index] then
            return cells[index]
        end
        local cell = CreateFrame("Frame", nil, content)
        cell:SetSize(CELL_WIDTH, CELL_HEIGHT)
        cell.Button = Widgets.CreateItemButton(cell, ICON)
        cell.Button:SetPoint("TOP", cell, "TOP", 0, 0)
        cell.Label = cell:CreateFontString(nil, "OVERLAY", Style.FONTS.small)
        cell.Label:SetPoint("TOP", cell.Button, "BOTTOM", 0, -SPACE.xxs)
        cell.Label:SetWidth(CELL_WIDTH)
        cell.Label:SetWordWrap(false)
        cells[index] = cell
        return cell
    end

    -- The tick of an enchant cell: a check box, or a small [x] / [ ] button.
    local function GetTick(cell)
        if cell.Tick == nil then
            local check = Widgets.CreateCheck(cell)
            if check then
                check:SetPoint("BOTTOMLEFT", cell.Button, "BOTTOMLEFT", -SPACE.xs, -SPACE.xs)
                cell.Tick, cell.TickIsCheck = check, true
            else
                local button = CreateFrame("Button", nil, cell, "UIPanelButtonTemplate")
                button:SetSize(SIZES.numberStepWidth + SPACE.m, SIZES.checkSize)
                button:SetPoint("BOTTOMLEFT", cell.Button, "BOTTOMLEFT", -SPACE.xs, -SPACE.xs)
                cell.Tick, cell.TickIsCheck = button, false
            end
            cell.Tick:SetScript("OnClick", function(self)
                if self.x9Item and not InCombatLockdown() then
                    ns.Prep.SetEnchantDone(self.x9Item, not self.x9Ticked)
                end
            end)
        end
        return cell.Tick
    end

    local function FillItemCell(cell, row)
        if cell.Tick then
            cell.Tick:Hide()
        end
        if row.have == nil then
            cell.Button:SetEmpty(L.READY_UNKNOWN_MARK)
            cell.Button:SetState("missing")
            cell.Label:SetText(L.UNKNOWN)
        else
            local info = ns.Packs.GetItemInfo(row.item)
            cell.Button:SetItem(row.item, info and ns.GearTab.GetQualityColor(info.quality))
            cell.Button:SetState(row.done and "owned" or "missing")
            cell.Label:SetText(L.READY_COUNT:format(row.have, row.wanted))
        end
        cell.Button:SetTooltipLines({ GetItemName(row.item), cell.Label:GetText() })
    end

    local function FillBuffCell(cell, row)
        if cell.Tick then
            cell.Tick:Hide()
        end
        local name = ns.Packs.GetSpellName(row.spell) or L.SPELL_ID:format(row.spell)
        if row.active == nil then
            cell.Button:SetEmpty(L.READY_UNKNOWN_MARK)
            cell.Button:SetState("missing")
            cell.Label:SetText(L.UNKNOWN)
        else
            local icon = GetSpellIcon(row.spell)
            cell.Button:SetEmpty(icon and "" or name, icon)
            cell.Button:SetState(row.done and "owned" or "missing")
            if not row.active then
                cell.Label:SetText(L.PREP_BUFF_OFF)
            elseif row.timeLeft then
                cell.Label:SetText(L.READY_MINUTES:format(math.ceil(row.timeLeft / SECONDS_PER_MINUTE)))
            else
                cell.Label:SetText(L.PREP_BUFF_ON)
            end
        end
        cell.Button:SetTooltipLines({ name, cell.Label:GetText() })
    end

    local function FillEnchantCell(cell, row)
        local info = ns.Packs.GetItemInfo(row.item)
        cell.Button:SetItem(row.item, info and ns.GearTab.GetQualityColor(info.quality))
        cell.Button:SetState(row.done and "owned" or "missing")
        local item = ns.Gear.FindItem(row.item)
        local enchantText = item and ns.Gear.GetEnchantText(item) or ""
        local tick = GetTick(cell)
        tick.x9Item, tick.x9Ticked = row.item, row.ticked
        if not row.collected then
            cell.Label:SetText(L.READY_ITEM_MISSING)
            tick:Hide()
        else
            cell.Label:SetText(row.ticked and L.READY_TICKED or enchantText)
            if cell.TickIsCheck then
                tick:SetChecked(row.ticked)
            else
                tick:SetText(row.ticked and L.WHATIF_TICK_ON or L.WHATIF_TICK_OFF)
            end
            tick:Show()
        end
        cell.Button:SetTooltipLines({ GetItemName(row.item), enchantText, cell.Label:GetText() })
    end

    -- Outside combat only (UI\PrepTab.lua refreshes after a fight and every
    -- 30 seconds while the tab is open).
    function frame:Refresh()
        if InCombatLockdown() then
            return
        end
        local width = area and area:GetContentWidth() or frame:GetWidth()
        if ns.IsSecret(width) or type(width) ~= "number" or width < CELL_WIDTH then
            width = SIZES.mainWindowWidth
        end
        local perLine = math.max(1, math.floor(width / CELL_WIDTH))
        local y, headerCount, cellCount, lineCount = 0, 0, 0, 0

        local function Group(title, rows, fill)
            if #rows == 0 then
                return
            end
            headerCount = headerCount + 1
            local header = GetHeader(headerCount)
            header:ClearAllPoints()
            header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            header:SetPoint("RIGHT", content, "RIGHT", 0, 0)
            header.Text:SetText(title)
            header:Show()
            y = y + HEADER + SPACE.xs
            for index, row in ipairs(rows) do
                cellCount = cellCount + 1
                local cell = GetCell(cellCount)
                local column = (index - 1) % perLine
                if index > 1 and column == 0 then
                    y = y + CELL_HEIGHT
                end
                cell:ClearAllPoints()
                cell:SetPoint("TOPLEFT", content, "TOPLEFT", column * CELL_WIDTH, -y)
                fill(cell, row)
                cell:Show()
            end
            y = y + CELL_HEIGHT + SPACE.l
        end

        for _, listName in ipairs(ns.Prep.LISTS) do
            local rows = ns.Prep.GetList(listName)
            local isBuff = listName == "buffs" or listName == "campBuffs"
            Group(L.PREP_LISTS[listName], rows, isBuff and FillBuffCell or FillItemCell)
        end
        Group(L.READY_ENCHANTS, ns.Prep.GetEnchants(), FillEnchantCell)

        local professions = ns.Prep.GetProfessions()
        if #professions > 0 then
            headerCount = headerCount + 1
            local header = GetHeader(headerCount)
            header:ClearAllPoints()
            header:SetPoint("TOPLEFT", content, "TOPLEFT", 0, -y)
            header:SetPoint("RIGHT", content, "RIGHT", 0, 0)
            header.Text:SetText(L.READY_PROFESSIONS)
            header:Show()
            y = y + HEADER + SPACE.xs
            for _, row in ipairs(professions) do
                lineCount = lineCount + 1
                local line = GetLine(lineCount)
                line:ClearAllPoints()
                line:SetPoint("TOPLEFT", content, "TOPLEFT", SPACE.xs, -y)
                local name = row.name or L.SKILL_LINE_ID:format(row.skillLine)
                local target = row.target and (row.rank and L.PREP_SKILL:format(row.rank, row.target, row.targetLevel)
                    or L.PREP_SKILL_TARGET:format(row.target, row.targetLevel)) or ""
                line:SetText(L.READY_PROFESSION:format(name, target))
                line:Show()
                y = y + SIZES.rowHeight
            end
        end

        for index = headerCount + 1, #headers do
            headers[index]:Hide()
        end
        for index = cellCount + 1, #cells do
            cells[index]:Hide()
        end
        for index = lineCount + 1, #lines do
            lines[index]:Hide()
        end
        if area then
            area:SetContentHeight(y)
        end

        -- The counter and the bottom.
        local readiness = ns.Prep.GetReadiness()
        local counterText = L.READY_COUNTER:format(readiness.ready, readiness.required)
        if readiness.unknown > 0 then
            counterText = counterText .. L.READY_UNKNOWN_COUNT:format(readiness.unknown)
        end
        counter:SetText(counterText)

        if readiness.allReady then
            missing:Hide()
            if not seal:IsShown() then
                seal:Show()
                -- Faded in, with its sound, only when it turns ready while the
                -- view is open.
                if wasReady == false then
                    Widgets.Fade(seal, 0, 1, Style.TIMING.seal)
                    PlaySealSound()
                end
            end
        else
            seal:Hide()
            local names = {}
            for index, row in ipairs(readiness.open) do
                if index > MISSING_NAMES then
                    table.insert(names, L.READY_MORE:format(#readiness.open - MISSING_NAMES))
                    break
                end
                table.insert(names, NameRow(row))
            end
            missing:SetText(#names > 0 and L.READY_MISSING:format(table.concat(names, L.LIST_SEPARATOR)) or "")
            missing:Show()
        end
        wasReady = readiness.allReady
    end

    frame:SetScript("OnShow", function()
        wasReady = nil
    end)
    return frame
end
