-- Detection: whether the game shows a route step as done. One function per
-- fact, each returning true, false, or nil for "cannot tell". A step whose
-- fact is nil shows the Done button.
--
-- Saved per character:
--   ns.charDB.bank[itemID]        how many of a pack item were in the bank
--                                 when it was last open
--   ns.charDB.discovered[areaID]  true once the discovery message named the area
--   ns.charDB.seen                what a step's doneWhen needs from the past:
--     professions[name]           the game listed the profession once
--     zones[name]                 the character was in the zone (pack zones only)
--     flightMaps[zone]            the flight map opened in that zone (pack zones only)
--     tooltips[itemID]            the item's tooltip showed while it was owned
--                                 (pack tooltip items only)

local addonName, ns = ...
local L = ns.L

local Detect = {}
ns.Detect = Detect

local EMPTY = {}

local turnedIn = {} -- quest ID -> true, from QUEST_TURNED_IN this session
local bankOpen = false
local runTimer
local running = false -- true during one run of the checks
local runBook -- the spellbook's names, read once per run (false: cannot read)
local runProfessions -- the profession list, read once per run (false: cannot read)
-- The spellbook and the profession list are read in a run of the checks (on
-- game events), outside combat. A run in a fight uses the last read and the
-- end of the fight starts a new run; between runs the last read stands.
local lastBook -- the spellbook's names at the last read (false: cannot read)
local lastProfessions -- the profession list at the last read (false: cannot read)
local checkAfterFight = false -- a run met a fight: run again when it ends

local SPELL_BOOK = "spell" -- the value of BOOKTYPE_SPELL: the player's own spells

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon ~= addonName then
        return
    end
    ns.charDB.bank = ns.charDB.bank or {}
    ns.charDB.discovered = ns.charDB.discovered or {}
    local seen = ns.charDB.seen or {}
    ns.charDB.seen = seen
    for _, key in ipairs({ "professions", "zones", "flightMaps", "tooltips" }) do
        seen[key] = seen[key] or {}
    end
end)

local function Plain(value)
    if ns.IsSecret(value) then
        return nil
    end
    return value
end

-- Calls a client function safely. Returns its first value, or nil when the
-- function is missing, fails or returns a secret.
local function Call(func, ...)
    if type(func) ~= "function" then
        return nil
    end
    local called, value = pcall(func, ...)
    if not called then
        return nil
    end
    return Plain(value)
end

-- true when any value is true, nil when none is true and one is nil, else false.
local function AnyOf(...)
    local unknown = false
    for index = 1, select("#", ...) do
        local value = select(index, ...)
        if value == true then
            return true
        elseif value == nil then
            unknown = true
        end
    end
    if unknown then
        return nil
    end
    return false
end

local function AsBoolean(value)
    if type(value) == "boolean" then
        return value
    end
    return nil
end

--------------------------------------------------------------------------------
-- Quests
--------------------------------------------------------------------------------

-- UNVERIFIED A19: C_QuestLog.IsQuestFlaggedCompleted(questID) returns true once
-- this character has turned the quest in.
local function IsFlaggedCompleted(questID)
    return AsBoolean(Call(C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted, questID))
end

function Detect.IsQuestTurnedIn(questID)
    if turnedIn[questID] then
        return true
    end
    return IsFlaggedCompleted(questID)
end

-- UNVERIFIED A19: C_QuestLog.IsOnQuest(questID) returns true while the quest is
-- in the quest log.
function Detect.IsQuestInLog(questID)
    return AsBoolean(Call(C_QuestLog and C_QuestLog.IsOnQuest, questID))
end

-- UNVERIFIED A19: C_QuestLog.IsComplete(questID) or C_QuestLog.ReadyForTurnIn
-- (questID) returns true when the objectives of a quest in the log are done.
function Detect.AreObjectivesComplete(questID)
    if not C_QuestLog then
        return nil
    end
    return AnyOf(AsBoolean(Call(C_QuestLog.IsComplete, questID)),
        AsBoolean(Call(C_QuestLog.ReadyForTurnIn, questID)))
end

--------------------------------------------------------------------------------
-- Items
--------------------------------------------------------------------------------

-- UNVERIFIED A20: C_Item.GetItemCount(itemID, includeBank) counts the bags, and
-- the bank too when includeBank is true and the bank was opened this session.
function Detect.CountItem(itemID, includeBank)
    local count = Call(C_Item and C_Item.GetItemCount, itemID, includeBank)
    if type(count) == "number" then
        return count
    end
    return nil
end

-- UNVERIFIED A20: C_Item.IsEquippedItem(itemID) returns true while the item is
-- worn.
local function IsEquipped(itemID)
    return AsBoolean(Call(C_Item and C_Item.IsEquippedItem, itemID))
end

-- Where the wanted number of an item is: "equipped", "bags", "bank", false
-- when it is not there, or nil when the client cannot tell.
function Detect.GetItemPlace(itemID, count)
    count = count or 1
    local equipped = IsEquipped(itemID)
    if equipped then
        return "equipped"
    end
    local bags = Detect.CountItem(itemID, false)
    if bags and bags >= count then
        return "bags"
    end
    local all = Detect.CountItem(itemID, true)
    local banked = ns.charDB.bank[itemID] or 0
    if (all and all >= count) or (bags or 0) + banked >= count then
        return "bank"
    end
    if equipped == nil and bags == nil and all == nil then
        return nil
    end
    return false
end

function Detect.HasItem(itemID, count)
    local place = Detect.GetItemPlace(itemID, count)
    if place == nil then
        return nil
    end
    return place ~= false
end

-- Every item the active pack names.
local function GetPackItems(pack)
    local items = {}
    for _, item in ipairs(pack.items or EMPTY) do
        items[item.id] = true
    end
    for _, step in ipairs(pack.steps or EMPTY) do
        if step.item then
            items[step.item] = true
        end
    end
    local prep = pack.prep or EMPTY
    for _, listName in ipairs({ "consumables", "ammo", "petFood" }) do
        for _, entry in ipairs(prep[listName] or EMPTY) do
            items[entry.item] = true
        end
    end
    return items
end

-- While the bank is open: the bank's share of every pack item.
local function RecordBank(pack)
    for itemID in pairs(GetPackItems(pack)) do
        local all, bags = Detect.CountItem(itemID, true), Detect.CountItem(itemID, false)
        if all and bags then
            local banked = all - bags
            ns.charDB.bank[itemID] = banked > 0 and banked or nil
        end
    end
end

--------------------------------------------------------------------------------
-- Areas, level, skill, standing
--------------------------------------------------------------------------------

-- true once the discovery message named the area, else nil: areas found
-- before the addon was installed cannot be detected.
function Detect.IsAreaDiscovered(areaID)
    if ns.charDB.discovered[areaID] then
        return true
    end
    return nil
end

function Detect.IsLevelReached(level)
    local current = Plain(UnitLevel("player"))
    if type(current) ~= "number" then
        return nil
    end
    return current >= level
end

-- The zone the character is in, as the game names it, or nil.
function Detect.GetZoneName()
    local zone = Call(GetZoneText)
    if type(zone) == "string" and zone ~= "" then
        return zone
    end
    return nil
end

-- UNVERIFIED A10: GetProfessions() returns the profession indexes, and
-- GetProfessionInfo(index) returns the name first, the rank third, the
-- highest rank the training allows fourth (UNVERIFIED NEW, the fourth value)
-- and the skill line seventh. Returns a list of { name, rank, maxRank, line },
-- or nil when the client cannot list the professions.
local function ReadProfessions()
    if type(GetProfessions) ~= "function" or type(GetProfessionInfo) ~= "function" then
        return nil
    end
    local called, first, second, third, fourth, fifth, sixth = pcall(GetProfessions)
    if not called then
        return nil
    end
    local list = {}
    for _, index in pairs({ first, second, third, fourth, fifth, sixth }) do
        if not ns.IsSecret(index) then
            local ok, name, _, rank, maxRank, _, _, line = pcall(GetProfessionInfo, index)
            name, rank, maxRank, line = Plain(name), Plain(rank), Plain(maxRank), Plain(line)
            if ok and type(name) == "string" then
                table.insert(list, {
                    name = name,
                    rank = type(rank) == "number" and rank or nil,
                    maxRank = type(maxRank) == "number" and maxRank or nil,
                    line = line,
                })
            end
        end
    end
    return list
end

-- The profession list, read once per run of the checks. Every name it lists
-- is remembered, so a later check can tell that one was dropped.
local function ListProfessions()
    if running and runProfessions ~= nil then
        return runProfessions or nil
    end
    local list
    if running and InCombatLockdown() then
        checkAfterFight = true
        runProfessions = lastProfessions or false
        return runProfessions or nil
    end
    list = ReadProfessions()
    if not InCombatLockdown() then
        lastProfessions = list or false
    end
    if list and ns.charDB then
        for _, entry in ipairs(list) do
            ns.charDB.seen.professions[entry.name] = true
        end
    end
    if running then
        runProfessions = list or false
    end
    return list
end

-- Returns the rank and the name of the profession of a skill line, or nil.
function Detect.GetSkill(skillLine)
    for _, entry in ipairs(ListProfessions() or EMPTY) do
        if entry.line == skillLine and entry.rank then
            return entry.rank, entry.name
        end
    end
    return nil
end

-- The listed profession of that name (as the game names it), false when the
-- list does not have it, nil when the client cannot list the professions.
function Detect.FindProfession(name)
    local list = ListProfessions()
    if not list then
        return nil
    end
    for _, entry in ipairs(list) do
        if entry.name == name then
            return entry
        end
    end
    return false
end

-- UNVERIFIED A21: C_Reputation.GetFactionDataByID(factionID) returns a table
-- with the standing number in reaction and the faction's name in name.
-- Returns the standing and the name, or nil.
function Detect.GetStanding(factionID)
    local data = Call(C_Reputation and C_Reputation.GetFactionDataByID, factionID)
    if type(data) ~= "table" then
        return nil
    end
    local reaction, name = Plain(data.reaction), Plain(data.name)
    if type(reaction) ~= "number" then
        return nil, name
    end
    return reaction, name
end

--------------------------------------------------------------------------------
-- Spellbook and pet
--------------------------------------------------------------------------------

-- MEASURED in build 71619: the three functions below are missing there, so
-- ReadLinedSpellbook is the one that is used. They stay for other builds.
-- UNVERIFIED NEW: GetNumSpellTabs() returns the number of spellbook tabs,
-- GetSpellTabInfo(tab) returns a tab's offset third and its number of spells
-- fourth, and GetSpellBookItemName(slot, "spell") returns a spell's name.
local function ReadTabbedSpellbook(names)
    if type(GetNumSpellTabs) ~= "function" or type(GetSpellTabInfo) ~= "function"
        or type(GetSpellBookItemName) ~= "function" then
        return false
    end
    local tabs = Call(GetNumSpellTabs)
    if type(tabs) ~= "number" then
        return false
    end
    for tab = 1, tabs do
        local called, _, _, offset, count = pcall(GetSpellTabInfo, tab)
        offset, count = called and Plain(offset), called and Plain(count)
        if type(offset) == "number" and type(count) == "number" then
            for slot = offset + 1, offset + count do
                local name = Call(GetSpellBookItemName, slot, SPELL_BOOK)
                if type(name) == "string" then
                    names[name] = true
                end
            end
        end
    end
    return true
end

-- MEASURED in build 71619: the functions exist. What they return is not
-- measured yet, so a training step always keeps its Done button and says so
-- (Detect.GetDoneHint).
-- UNVERIFIED NEW: C_SpellBook.GetNumSpellBookSkillLines() returns the number of
-- spellbook lines, C_SpellBook.GetSpellBookSkillLineInfo(line) returns a table
-- with itemIndexOffset and numSpellBookItems, and
-- C_SpellBook.GetSpellBookItemName(slot, Enum.SpellBookSpellBank.Player)
-- returns a spell's name.
local function ReadLinedSpellbook(names)
    local book = C_SpellBook
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player
    if not (book and type(book.GetNumSpellBookSkillLines) == "function"
        and type(book.GetSpellBookSkillLineInfo) == "function"
        and type(book.GetSpellBookItemName) == "function" and bank ~= nil) then
        return false
    end
    local lines = Call(book.GetNumSpellBookSkillLines)
    if type(lines) ~= "number" then
        return false
    end
    for line = 1, lines do
        local info = Call(book.GetSpellBookSkillLineInfo, line)
        local offset = type(info) == "table" and Plain(info.itemIndexOffset)
        local count = type(info) == "table" and Plain(info.numSpellBookItems)
        if type(offset) == "number" and type(count) == "number" then
            for slot = offset + 1, offset + count do
                local name = Call(book.GetSpellBookItemName, slot, bank)
                if type(name) == "string" then
                    names[name] = true
                end
            end
        end
    end
    return true
end

-- Reads the spellbook, outside combat only (in a fight: the last read, and a
-- run after it). The spellbook, never the action bars.
local function ReadSpellbook()
    if InCombatLockdown() then
        checkAfterFight = true
        return lastBook
    end
    local names = {}
    local read = ReadTabbedSpellbook(names) or ReadLinedSpellbook(names)
    -- Every character knows something, so a book without a single name was not
    -- really read.
    lastBook = read and next(names) ~= nil and names or false
    return lastBook
end

-- name -> true for every spell in the player's spellbook, as the game names
-- it, or nil when the client cannot list the spellbook. Read once per run of
-- the checks; between runs, the last read (the first call before any run
-- reads it, outside combat).
function Detect.GetSpellbookNames()
    if running then
        if runBook == nil then
            runBook = ReadSpellbook() or false
        end
        return runBook or nil
    end
    if lastBook == nil then
        ReadSpellbook()
    end
    return lastBook or nil
end

-- true once the spellbook has every name, else nil: not yet, or the client
-- cannot tell (a name that differs from the game's never matches, so the
-- Done button stays as a backup).
function Detect.KnowsSpells(spellNames)
    if type(spellNames) ~= "table" or #spellNames == 0 then
        return nil
    end
    local book = Detect.GetSpellbookNames()
    if not book then
        return nil
    end
    for _, name in ipairs(spellNames) do
        if not book[name] then
            return nil
        end
    end
    return true
end

-- What a step lists to get, each with its state, or nil for a step that lists
-- nothing: a training step's spells (its ranks are listed too, never checked:
-- a rank has the spell's name) or a doneWhen's learned professions. Reads only
-- what the last run of the checks read (on game events, outside combat).
--   kind      "spells" or "professions"
--   items     list of { text, state }: state "known", "open", "unknown" (the
--             game cannot tell) or "unchecked" (a rank)
--   known     how many items are known; ranks are not counted
--   total     how many items are counted
--   readable  false when the game cannot tell (every counted item "unknown")
function Detect.GetProgress(step)
    local names, kind, has
    if step.type == "train" and type(step.spells) == "table" and #step.spells > 0 then
        names, kind = step.spells, "spells"
        local book = Detect.GetSpellbookNames()
        has = book and function(name)
            return book[name] == true
        end
    elseif type(step.doneWhen) == "table" and type(step.doneWhen.learned) == "table"
        and #step.doneWhen.learned > 0 then
        names, kind = step.doneWhen.learned, "professions"
        if lastProfessions == nil and not InCombatLockdown() then
            ListProfessions()
        end
        local list = lastProfessions
        has = list and function(name)
            for _, entry in ipairs(list) do
                if entry.name == name then
                    return true
                end
            end
            return false
        end
    else
        return nil
    end
    local progress = { kind = kind, items = {}, known = 0, total = #names, readable = has ~= nil }
    for _, name in ipairs(names) do
        local state = "unknown"
        if has then
            state = has(name) and "known" or "open"
        end
        if state == "known" then
            progress.known = progress.known + 1
        end
        table.insert(progress.items, { text = name, state = state })
    end
    if kind == "spells" and type(step.ranks) == "table" then
        for _, rank in ipairs(step.ranks) do
            table.insert(progress.items, { text = rank, state = "unchecked" })
        end
    end
    return progress
end

-- UNVERIFIED NEW: UnitExists("pet") returns true while the character's pet
-- is out. true then, else nil: no pet out is not proof of no pet.
function Detect.HasPet()
    if AsBoolean(Call(UnitExists, "pet")) then
        return true
    end
    return nil
end

--------------------------------------------------------------------------------
-- doneWhen: evidence for steps their type cannot detect
--------------------------------------------------------------------------------

-- Each rule returns true on evidence, else nil ("not yet, or cannot tell"),
-- never false: the Done button stays as the backup.
local DONE_WHEN_RULES = {
    -- Every profession of the list is listed by the game.
    learned = function(names)
        for _, name in ipairs(names) do
            if not Detect.FindProfession(name) then
                return nil
            end
        end
        return #names > 0 or nil
    end,
    -- The character had the profession (the game listed it once), and now the
    -- game lists other professions but not this one. An empty list is not
    -- evidence: it may only not be loaded yet.
    dropped = function(name)
        local list = ListProfessions()
        if not (list and #list > 0 and ns.charDB.seen.professions[name]) then
            return nil
        end
        return Detect.FindProfession(name) == false or nil
    end,
    -- The profession's rank, and its highest rank (the training taken), reach
    -- the values.
    profession = function(name, rules)
        local entry = Detect.FindProfession(name)
        if not entry then
            return nil
        end
        if rules.rank and not (entry.rank and entry.rank >= rules.rank) then
            return nil
        end
        if rules.maxRank and not (entry.maxRank and entry.maxRank >= rules.maxRank) then
            return nil
        end
        return true
    end,
    rank = function()
        return true -- read with profession
    end,
    maxRank = function()
        return true -- read with profession
    end,
    -- The character is in the zone now, or was once since the pack named it.
    -- With flightMap, the flight map must also have opened there.
    zone = function(name, rules)
        local seen = ns.charDB.seen
        if not (seen.zones[name] or Detect.GetZoneName() == name) then
            return nil
        end
        if rules.flightMap and not seen.flightMaps[name] then
            return nil
        end
        return true
    end,
    flightMap = function()
        return true -- read with zone
    end,
    level = function(level)
        return Detect.IsLevelReached(level) or nil
    end,
    -- The item's tooltip showed while the character owned it.
    tooltip = function(itemID)
        return ns.charDB.seen.tooltips[itemID] or nil
    end,
}

-- true when every rule of the step's doneWhen holds, else nil.
function Detect.IsDoneWhenMet(rules)
    if type(rules) ~= "table" or next(rules) == nil then
        return nil
    end
    for key, value in pairs(rules) do
        local rule = DONE_WHEN_RULES[key]
        if not (rule and rule(value, rules)) then
            return nil
        end
    end
    return true
end

-- name -> true for every value of one doneWhen key in the active pack, so
-- only what the pack asks about is remembered.
local function GetDoneWhenValues(key)
    local values = {}
    local pack = ns.Packs.GetActive()
    for _, step in ipairs(pack and pack.steps or EMPTY) do
        local value = type(step.doneWhen) == "table" and step.doneWhen[key]
        if value ~= nil and value ~= false then
            values[value] = true
        end
    end
    return values
end

-- Remembers the zone the character is in, when the pack names it.
local function RecordZone()
    local zone = ns.charDB and Detect.GetZoneName()
    if zone and GetDoneWhenValues("zone")[zone] then
        ns.charDB.seen.zones[zone] = true
    end
    return zone
end

--------------------------------------------------------------------------------
-- Steps
--------------------------------------------------------------------------------

local function IsItemStepDone(step)
    if not step.item then
        return nil
    end
    return Detect.HasItem(step.item, step.count)
end

local DONE_BY_TYPE = {
    quest = function(step)
        local action = step.action or "turnin"
        local turned = Detect.IsQuestTurnedIn(step.quest)
        if action == "accept" then
            return AnyOf(turned, Detect.IsQuestInLog(step.quest))
        elseif action == "complete" then
            return AnyOf(turned, Detect.AreObjectivesComplete(step.quest))
        end
        return turned
    end,
    item = IsItemStepDone,
    dungeon = IsItemStepDone,
    craft = IsItemStepDone,
    buy = IsItemStepDone,
    explore = function(step)
        return step.area and Detect.IsAreaDiscovered(step.area) or nil
    end,
    level = function(step)
        return step.level and Detect.IsLevelReached(step.level)
    end,
    skill = function(step)
        local rank = step.skillLine and Detect.GetSkill(step.skillLine)
        if not rank then
            return nil
        end
        return rank >= (step.skill or 0)
    end,
    reputation = function(step)
        local reaction = step.faction and Detect.GetStanding(step.faction)
        if not reaction then
            return nil
        end
        return reaction >= (step.standing or 0)
    end,
    -- Training and taming are true once the game shows them, else nil, so
    -- the Done button stays as a backup.
    train = function(step)
        return Detect.KnowsSpells(step.spells)
    end,
    tame = function()
        return Detect.HasPet()
    end,
}

-- true, false, or nil when the step needs the Done button. A step is done
-- when its type's rule or its doneWhen holds.
function Detect.IsStepDone(step)
    if step.manual then
        return nil
    end
    local check = DONE_BY_TYPE[step.type]
    local result = check and check(step) -- nil for a note
    if result ~= true and step.doneWhen and Detect.IsDoneWhenMet(step.doneWhen) then
        return true
    end
    return result
end

-- Why an open step may need the Done button, in one sentence, or nil: for a
-- training step (is the spellbook readable or not) and an area (only the
-- game's message at the moment of discovery is seen).
function Detect.GetDoneHint(step)
    if step.type == "train" then
        return Detect.GetSpellbookNames() and L.DONE_HINT_TRAIN or L.DONE_HINT_TRAIN_UNREADABLE
    elseif step.type == "explore" then
        return L.DONE_HINT_EXPLORE
    end
    return nil
end

-- Marks every step the game shows as done, skipped or not.
local function Run()
    runTimer = nil
    local pack = ns.Packs.GetActive()
    if not pack then
        return
    end
    if bankOpen then
        RecordBank(pack)
    end
    RecordZone()
    running, runBook, runProfessions = true, nil, nil
    ListProfessions() -- remembers every listed profession, also when no step asks
    for _, step in ipairs(pack.steps or EMPTY) do
        if not ns.Route.GetRecord(step).done and Detect.IsStepDone(step) == true then
            ns.Route.EditRecord(step).done = true
        end
    end
    running, runBook, runProfessions = false, nil, nil
    ns.Route.NotifyChange()
end

-- Several events in one frame cause one run, on the next frame.
function Detect.Schedule()
    if runTimer then
        return
    end
    if C_Timer and C_Timer.NewTicker then
        runTimer = C_Timer.NewTicker(0, Run, 1)
    else
        Run()
    end
end

--------------------------------------------------------------------------------
-- Events
--------------------------------------------------------------------------------

-- The discovery message names an area: every explore step of that area is
-- discovered.
local function OnDiscovery(text)
    local area = ns.Log.MatchDiscovery(text)
    local pack = ns.Packs.GetActive()
    if not (area and pack) then
        return
    end
    for _, step in ipairs(pack.steps or EMPTY) do
        if step.type == "explore" and step.area and ns.Packs.GetAreaName(step.area) == area then
            ns.charDB.discovered[step.area] = true
        end
    end
    Detect.Schedule()
end

-- UNVERIFIED NEW: BANKFRAME_CLOSED fires when the bank window closes.
local function OnBankClosed(handler)
    pcall(ns.On, "BANKFRAME_CLOSED", handler)
end

-- UNVERIFIED NEW: SPELLS_CHANGED and LEARNED_SPELL_IN_TAB (MEASURED: missing in
-- build 71619, SPELLS_CHANGED exists there) fire when the spellbook changes, UNIT_PET when a pet comes or goes. Without them the
-- training and taming steps are seen at the next check another event starts.
for _, event in ipairs({ "SPELLS_CHANGED", "LEARNED_SPELL_IN_TAB", "UNIT_PET" }) do
    pcall(ns.On, event, Detect.Schedule)
end

-- UNVERIFIED NEW: TAXIMAP_OPENED fires when a flight master's map opens;
-- SKILL_LINES_CHANGED when a profession is learned, dropped or gains a rank.
-- Without the first, a doneWhen with flightMap is never met (Done stays);
-- without the second, professions are seen at the next check another event
-- starts (logging in, levelling, bags).
pcall(ns.On, "TAXIMAP_OPENED", function()
    local zone = RecordZone()
    if zone and GetDoneWhenValues("zone")[zone] then
        ns.charDB.seen.flightMaps[zone] = true
    end
    Detect.Schedule()
end)
pcall(ns.On, "SKILL_LINES_CHANGED", Detect.Schedule)
ns.On("ZONE_CHANGED_NEW_AREA", function()
    RecordZone()
    Detect.Schedule()
end)

-- UNVERIFIED A14 (as the Gear tab's tooltip line): TooltipDataProcessor
-- .AddTooltipPostCall(Enum.TooltipDataType.Item, callback) calls callback
-- (tooltip, data) after an item tooltip is built, with the item ID in data.id.
-- A pack tooltip item seen while owned is remembered. Without it, a doneWhen
-- with tooltip is never met (Done stays).
local function WatchItemTooltips()
    if not (TooltipDataProcessor and type(TooltipDataProcessor.AddTooltipPostCall) == "function"
        and Enum and Enum.TooltipDataType and Enum.TooltipDataType.Item) then
        return
    end
    pcall(TooltipDataProcessor.AddTooltipPostCall, Enum.TooltipDataType.Item, function(_, data)
        pcall(function()
            local itemID = type(data) == "table" and Plain(data.id)
            if type(itemID) ~= "number" or not ns.charDB or ns.charDB.seen.tooltips[itemID] then
                return
            end
            if GetDoneWhenValues("tooltip")[itemID] and Detect.HasItem(itemID) then
                ns.charDB.seen.tooltips[itemID] = true
                Detect.Schedule()
            end
        end)
    end)
end

ns.On("ADDON_LOADED", function(_, loadedAddon)
    if loadedAddon == addonName then
        WatchItemTooltips()
    end
end)
ns.XPGuard.OnEnterWorld(Detect.Schedule)
-- A run that met a fight reads the spellbook and the professions again after it.
ns.On("PLAYER_REGEN_ENABLED", function()
    if checkAfterFight then
        checkAfterFight = false
        Detect.Schedule()
    end
end)
ns.On("QUEST_TURNED_IN", function(_, questID)
    questID = Plain(questID)
    if questID then
        turnedIn[questID] = true
    end
    Detect.Schedule()
end)
for _, event in ipairs({ "QUEST_ACCEPTED", "QUEST_REMOVED", "QUEST_LOG_UPDATE", "BAG_UPDATE_DELAYED",
    "PLAYER_EQUIPMENT_CHANGED", "PLAYER_LEVEL_UP" }) do
    ns.On(event, Detect.Schedule)
end
ns.On("UI_INFO_MESSAGE", function(_, _, text)
    OnDiscovery(text)
end)
ns.On("BANKFRAME_OPENED", function()
    bankOpen = true
    Detect.Schedule()
end)
OnBankClosed(function()
    bankOpen = false
    Detect.Schedule()
end)
