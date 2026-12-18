-- In Demand Weekly
-- Knows which of Pix Xizzix's weekly "In Demand" quests is up this week (Booty
-- Bay, WoW Forever), which three dungeon bosses drop its items, and searches the
-- Looking For Group window for just those three dungeons.

local ADDON_NAME = ...
local ADDON_TITLE = "In Demand Weekly"

---------------------------------------------------------------------------
-- Style
---------------------------------------------------------------------------
local FONT = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
local ACCENT        = { 1.00, 0.49, 0.04 }
local GOOD          = { 0.35, 0.85, 0.40 }
local WARN          = { 0.95, 0.75, 0.25 }
local PANEL_BG      = { 0.06, 0.06, 0.07, 0.97 }
local PANEL_BORDER  = { 0, 0, 0, 1 }
local HEADER_BG     = { 0.10, 0.10, 0.12, 1 }
local WIDGET_BG     = { 0.13, 0.13, 0.15, 1 }
local WIDGET_HOVER  = { 0.19, 0.19, 0.22, 1 }
local WIDGET_BORDER = { 0.30, 0.30, 0.32, 1 }
local ROW_BG        = { 0.10, 0.10, 0.12, 1 }
local TEXT_MAIN     = { 0.92, 0.92, 0.92 }
local TEXT_DIM      = { 0.58, 0.58, 0.62 }
local ICON_PATH     = "Interface\\AddOns\\" .. ADDON_NAME .. "\\media\\icon"
local QUESTION_ICON = "Interface\\Icons\\INV_Misc_QuestionMark"

local function Hex(c) return string.format("%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255) end
local function Color(c, text) return "|cff" .. Hex(c) .. text .. "|r" end

---------------------------------------------------------------------------
-- Game data
---------------------------------------------------------------------------
local PIX_NPC_ID = 227853
local PIX_NAME = "Pix Xizzix"

-- Every dungeon of level 50 and up. `keys`: words that name this dungeon (or
-- wing) in the Looking For Group list; `base`: a word that names the whole
-- dungeon when the list doesn't split it into wings.
local DUNGEONS = {
    { key = "ULD",    name = "Uldaman",               inst = 70,   levels = "41-51", boss = "Archaedas",                 keys = { "uldaman" } },
    { key = "ZF",     name = "Zul'Farrak",            inst = 209,  levels = "44-54", boss = "Chief Ukorz Sandscalp",     keys = { "zul'farrak", "zul'farak", "zulfarrak" } },
    { key = "MARA",   name = "Maraudon",              inst = 349,  levels = "46-55", boss = "Princess Theradras",        keys = { "maraudon" } },
    { key = "ALCAZ",  name = "Alcaz Prison",          inst = 2994, levels = "48-55",                                     keys = { "alcaz" } },
    { key = "ST",     name = "Sunken Temple",         inst = 109,  levels = "50-60", boss = "Shade of Eranikus",         keys = { "sunken temple", "atal'hakkar" } },
    { key = "BRD",    name = "Blackrock Depths",      inst = 230,  levels = "52-60", boss = "Emperor Dagran Thaurissan", keys = { "blackrock depths" } },
    { key = "DME",    name = "Dire Maul East",        inst = 429,  levels = "54-60", boss = "Alzzin the Wildshaper",     keys = { "dire maul - east", "dire maul east", "dire maul: east", "warpwood" }, base = "dire maul" },
    { key = "DMW",    name = "Dire Maul West",        inst = 429,  levels = "54-60", boss = "Prince Tortheldrin",        keys = { "dire maul - west", "dire maul west", "dire maul: west", "capital gardens" }, base = "dire maul" },
    { key = "DMN",    name = "Dire Maul North",       inst = 429,  levels = "54-60", boss = "King Gordok",               keys = { "dire maul - north", "dire maul north", "dire maul: north", "gordok commons" }, base = "dire maul" },
    { key = "LBRS",   name = "Lower Blackrock Spire", inst = 229,  levels = "55-60", boss = "Overlord Wyrmthalak",       keys = { "lower blackrock", "lower spire" }, base = "blackrock spire" },
    { key = "UBRS",   name = "Upper Blackrock Spire", inst = 229,  levels = "59-60", boss = "General Drakkisath",        keys = { "upper blackrock", "upper spire" }, base = "blackrock spire" },
    { key = "BMH",    name = "Blackmaw Hold",         inst = 2974, levels = "55-60",                                     keys = { "blackmaw" } },
    { key = "SCHOLO", name = "Scholomance",           inst = 289,  levels = "58-60", boss = "Darkmaster Gandling",       keys = { "scholomance" } },
    { key = "STRATL", name = "Stratholme Live",       inst = 329,  levels = "58-60", boss = "Balnazzar",                 keys = { "stratholme - live", "stratholme live", "stratholme: live", "main gate" }, base = "stratholme" },
    { key = "STRATU", name = "Stratholme Undead",     inst = 329,  levels = "58-60", boss = "Baron Rivendare",           keys = { "stratholme - undead", "stratholme undead", "stratholme: undead", "service entrance" }, base = "stratholme" },
    { key = "SHAPER", name = "The Shaper's Terrace",  inst = 3001, levels = "58-60",                                     keys = { "shaper's terrace", "shapers terrace" } },
}
local DUNGEON = {}
for _, d in ipairs(DUNGEONS) do DUNGEON[d.key] = d end

-- Pix's four known sets. `guess`: the dungeon is our best guess, not yet seen
-- dropping there (the addon learns the real one from loot).
local SETS = {
    { quest = 96075, title = "Blackrock Legal Records", items = {
        { id = 272017, name = "Nefarion's Remit",              dungeon = "UBRS" },
        { id = 272018, name = "Overseer's License",            dungeon = "LBRS" },
        { id = 272019, name = "Bronzebeard Wedding Contract",  dungeon = "BRD", guess = true },
    } },
    { quest = 96076, title = "Ancient Elven Curiosities", items = {
        { id = 272020, name = "Felvine Seed",                  dungeon = "DME" },
        { id = 272021, name = "Ancient Memento",               dungeon = "DMW" },
        { id = 272022, name = "Earthstone Diamond Pinky Ring", dungeon = "DMN" },
    } },
    { quest = 96087, items = {
        { id = 272023, name = "Headmaster's Records",          dungeon = "SCHOLO", guess = true },
        { id = 272024, name = "Grain Shipment Records",        dungeon = "STRATU", guess = true },
        { id = 272025, name = "Dathrohan's Correspondence",    dungeon = "STRATL", guess = true },
    } },
    { quest = 96088, title = "Titan Relics", items = {
        { id = 272026, name = "Ysera's Tear",                  dungeon = "ST", guess = true },
        { id = 272027, name = "Mark of Xavius" },
        { id = 272028, name = "Freya's Sigil" },
    } },
}
local SET_BY_QUEST, SET_BY_ITEM = {}, {}
for i, s in ipairs(SETS) do
    s.index = i
    SET_BY_QUEST[s.quest] = s
    for _, it in ipairs(s.items) do SET_BY_ITEM[it.id] = { set = s, item = it } end
end

---------------------------------------------------------------------------
-- Saved variables
---------------------------------------------------------------------------
local DEFAULTS = {
    showMinimap = true,
    minimapAngle = 200,
    shareGuild = true,
    shareParty = true,
    openOnAccept = true,
    skipDone = true,     -- leave out dungeons whose item you already have
    alertGroups = true,  -- sound and message when a new group appears for your dungeons
    showCard = true,     -- the Weekly Dungeon Filter card beside Looking For Group
    autoBlocked = false, -- the game refused a background search once: never try again
    welcomed = false,
    week = nil,          -- { quest, resetAt, source, title }
    history = {},        -- { { resetAt, quest }, ... } oldest first
    learned = {},        -- [itemID] = dungeon key or zone name where it was seen dropping
    titles = {},         -- [questID] = title seen in game
    unknownSets = {},    -- [questID] = { title, objectives = { text, ... } }
    accepted = {},       -- ["Name-Realm"] = { [questID] = reset time of the week it was taken }
    panelPos = nil,
}

local db
local initialized = false
local Print, Refresh

local function IsNumber(v) return type(v) == "number" and v == v and v ~= math.huge and v ~= -math.huge end
local function IsSecret(v) return issecretvalue ~= nil and issecretvalue(v) and true or false end

local function Sanitize()
    if type(InDemandWeeklyDB) ~= "table" then InDemandWeeklyDB = {} end
    db = InDemandWeeklyDB
    for _, k in ipairs({ "showMinimap", "shareGuild", "shareParty", "openOnAccept", "skipDone", "alertGroups", "showCard", "autoBlocked", "welcomed" }) do
        if type(db[k]) ~= "boolean" then db[k] = DEFAULTS[k] end
    end
    db.minimapAngle = IsNumber(db.minimapAngle) and (db.minimapAngle % 360) or DEFAULTS.minimapAngle
    for _, k in ipairs({ "history", "learned", "titles", "unknownSets", "accepted" }) do
        if type(db[k]) ~= "table" then db[k] = {} end
    end
    local w = db.week
    if type(w) ~= "table" or not IsNumber(w.quest) or not IsNumber(w.resetAt) then db.week = nil end
    local clean = {}
    for _, h in ipairs(db.history) do
        if type(h) == "table" and IsNumber(h.resetAt) and IsNumber(h.quest) then clean[#clean + 1] = h end
    end
    while #clean > 52 do table.remove(clean, 1) end
    db.history = clean
    for id, v in pairs(db.learned) do
        if not IsNumber(id) or type(v) ~= "string" then db.learned[id] = nil end
    end
    for id, v in pairs(db.titles) do
        if not IsNumber(id) or type(v) ~= "string" then db.titles[id] = nil end
    end
    for id, v in pairs(db.unknownSets) do
        if not IsNumber(id) or type(v) ~= "table" or type(v.title) ~= "string" then db.unknownSets[id] = nil end
    end
    local oldest = ((GetServerTime and GetServerTime()) or time()) - 90 * 86400
    for who, quests in pairs(db.accepted) do
        if type(who) ~= "string" or type(quests) ~= "table" then
            db.accepted[who] = nil
        else
            for id, r in pairs(quests) do
                if not IsNumber(id) or not IsNumber(r) or r < oldest then quests[id] = nil end
            end
        end
    end
    local p = db.panelPos
    if type(p) ~= "table" or type(p[1]) ~= "string" or not IsNumber(p[3]) or not IsNumber(p[4]) then db.panelPos = nil end
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
Print = function(msg) print(Color(ACCENT, ADDON_TITLE) .. ": " .. msg) end

local errorsShown = {}
local function Safe(where, fn, ...)
    local ok, err = pcall(fn, ...)
    if not ok and not errorsShown[where] then
        errorsShown[where] = true
        Print("error in " .. where .. " (shown once): " .. tostring(err))
    end
    return ok
end

local function Now() return (GetServerTime and GetServerTime()) or time() end

-- When this week's quests reset, as a server timestamp (nil if the game won't say).
local function NextReset()
    local fn = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset
    if not fn then return nil end
    local ok, secs = pcall(fn)
    if not ok or IsSecret(secs) or not IsNumber(secs) or secs <= 0 or secs > 8 * 86400 then return nil end
    -- Round to the minute so everyone's clock agrees on the same week.
    return math.floor((Now() + secs) / 60 + 0.5) * 60
end

local function SameWeek(a, b) return IsNumber(a) and IsNumber(b) and math.abs(a - b) < 3600 end

local function FormatDuration(secs)
    if not IsNumber(secs) or secs <= 0 then return "soon" end
    local d, h, m = math.floor(secs / 86400), math.floor(secs % 86400 / 3600), math.floor(secs % 3600 / 60)
    if d > 0 then return string.format("%dd %dh", d, h) end
    if h > 0 then return string.format("%dh %dm", h, m) end
    return string.format("%dm", math.max(1, m))
end

local function QuestTitle(questID)
    local s = SET_BY_QUEST[questID]
    if db.titles[questID] then return (db.titles[questID]:gsub("^In Demand%s*[-:]%s*", "")) end
    if s and s.title then return s.title end
    if db.unknownSets[questID] then return (db.unknownSets[questID].title:gsub("^In Demand%s*[-:]%s*", "")) end
    local fn = C_QuestLog and C_QuestLog.GetTitleForQuestID
    if fn then
        local ok, t = pcall(fn, questID)
        if ok and type(t) == "string" and t ~= "" and not IsSecret(t) then return (t:gsub("^In Demand%s*[-:]%s*", "")) end
    end
    return s and ("set " .. s.index) or ("quest " .. questID)
end

local function IsInDemandTitle(t)
    return type(t) == "string" and not IsSecret(t) and t:find("^In Demand") ~= nil
end

local function OnQuest(questID)
    local fn = C_QuestLog and C_QuestLog.IsOnQuest
    if not fn then return false end
    local ok, on = pcall(fn, questID)
    return ok and on == true
end

local function QuestDone(questID)
    local fn = (C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted) or IsQuestFlaggedCompleted
    if not fn then return false end
    local ok, done = pcall(fn, questID)
    return ok and done == true
end

local function ItemCount(itemID)
    local fn = (C_Item and C_Item.GetItemCount) or GetItemCount
    if not fn then return 0 end
    local ok, n = pcall(fn, itemID, true)
    return (ok and IsNumber(n)) and n or 0
end

local function ItemIcon(itemID)
    local fn = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
    if fn then
        local ok, icon = pcall(fn, itemID)
        if ok and icon then return icon end
    end
    return QUESTION_ICON
end

-- Where an item drops: { dungeon (table or nil), zone text, confirmed }
local function ItemSource(item)
    local learned = db.learned[item.id]
    if learned then
        if DUNGEON[learned] then return DUNGEON[learned], DUNGEON[learned].name, true end
        return nil, learned, true
    end
    if item.dungeon then return DUNGEON[item.dungeon], DUNGEON[item.dungeon].name, not item.guess end
    return nil, nil, false
end

---------------------------------------------------------------------------
-- This week's quest
---------------------------------------------------------------------------
local SOURCE_RANK = { manual = 4, log = 3, pix = 3, friend = 1 }
local Finder = {}
local Comms

local function CurrentWeek()
    local w = db.week
    if not w then return nil end
    local reset = NextReset()
    if reset then
        if SameWeek(w.resetAt, reset) then return w end
        return nil
    end
    -- No reset time from the game: trust what we have until its own reset passes.
    if Now() < w.resetAt then return w end
    return nil
end

local function AddHistory(questID, resetAt)
    for _, h in ipairs(db.history) do
        if SameWeek(h.resetAt, resetAt) then h.quest = questID; return end
    end
    db.history[#db.history + 1] = { resetAt = resetAt, quest = questID }
    table.sort(db.history, function(a, b) return a.resetAt < b.resetAt end)
    while #db.history > 52 do table.remove(db.history, 1) end
end

-- Record this week's quest. Returns true if it changed what we knew.
local function SetWeek(questID, source, who, resetAt)
    if not IsNumber(questID) then return false end
    resetAt = resetAt or NextReset() or (Now() + 7 * 86400)
    local cur = CurrentWeek()
    if cur and cur.quest == questID then
        if (SOURCE_RANK[source] or 0) > (SOURCE_RANK[cur.source] or 0) then
            cur.source, cur.who = source, who
        end
        return false
    end
    if cur and (SOURCE_RANK[cur.source] or 0) > (SOURCE_RANK[source] or 0) then return false end
    db.week = { quest = questID, resetAt = resetAt, source = source, who = who }
    AddHistory(questID, resetAt)
    if source ~= "friend" and Comms then Comms.Announce() end
    return true
end

-- The quest that followed this one the last time we saw it (a guess for next week).
local function PredictAfter(questID)
    local h = db.history
    for i = #h - 1, 1, -1 do
        if h[i].quest == questID and h[i + 1].quest ~= questID
            and h[i + 1].resetAt - h[i].resetAt < 8 * 86400 then
            return h[i + 1].quest
        end
    end
    return nil
end

local function LastWeek()
    local reset = NextReset() or Now()
    for i = #db.history, 1, -1 do
        local h = db.history[i]
        if h.resetAt < reset - 3600 then return h end
    end
    return nil
end

local function WeekItems(questID)
    local s = SET_BY_QUEST[questID]
    if s then return s.items end
    local u = db.unknownSets[questID]
    local items = {}
    if u and type(u.objectives) == "table" then
        for _, text in ipairs(u.objectives) do
            if type(text) == "string" then items[#items + 1] = { name = text } end
        end
    end
    return items
end

local function WeekDungeons(questID)
    local list, seen = {}, {}
    for _, item in ipairs(WeekItems(questID)) do
        if item.id then
            local d = ItemSource(item)
            if d and not seen[d.key] then seen[d.key] = true; list[#list + 1] = d end
        end
    end
    return list
end

-- In Demand quests in your quest log. One can be left over from an earlier
-- week (taken but not finished before the reset), so holding one says nothing
-- about what Pix offers this week.
local function LogQuests()
    local list, extra = {}, {}
    for _, s in ipairs(SETS) do
        if OnQuest(s.quest) then list[#list + 1] = s.quest end
    end
    for id in pairs(db.unknownSets) do
        if OnQuest(id) then extra[#extra + 1] = id end
    end
    table.sort(extra)
    for _, id in ipairs(extra) do list[#list + 1] = id end
    -- This week's set first, when you hold it.
    local w = CurrentWeek()
    if w then
        for i, id in ipairs(list) do
            if id == w.quest and i > 1 then table.remove(list, i); table.insert(list, 1, id); break end
        end
    end
    return list
end

local logPick = 1 -- which of several held In Demand quests is shown (the › button)

-- The quest the addon works from: the one in your quest log, whichever week
-- it's from (that's the one you can still hand in); otherwise this week's.
-- Returns questID, fromLog, this week's record.
-- Returns questID, fromLog, this week's record, how many you hold, which one.
local function ShownQuest()
    local w = CurrentWeek()
    local log = LogQuests()
    if #log > 0 then
        if logPick > #log then logPick = 1 end
        return log[logPick], true, w, #log, logPick
    end
    logPick = 1
    if w then return w.quest, false, w, 0, 0 end
    return nil, false, nil, 0, 0
end

local function NextLogQuest()
    logPick = logPick + 1
    if logPick > #LogQuests() then logPick = 1 end
    Finder.lastSearch = nil
    if Refresh then Refresh() end
end

local function LevelNote()
    local ok, level = pcall(UnitLevel, "player")
    if ok and IsNumber(level) and level > 0 and level < 60 then
        return "Pix's quest needs level 60 (you're " .. level .. ")."
    end
end

local function CharKey()
    local name = UnitName and UnitName("player") or "?"
    local realm = GetRealmName and GetRealmName() or "?"
    return tostring(name) .. "-" .. tostring(realm)
end

local function RememberAccepted(questID)
    local key = CharKey()
    db.accepted[key] = db.accepted[key] or {}
    db.accepted[key][questID] = NextReset() or (Now() + 7 * 86400)
end

-- Taken in an earlier week (and maybe handed in late, after the reset)?
local function TakenEarlier(questID)
    local rec = db.accepted[CharKey()]
    rec = rec and rec[questID]
    local reset = NextReset()
    return rec ~= nil and reset ~= nil and not SameWeek(rec, reset)
end

-- At login: a set turned in this week tells us the week (the flag clears at
-- the reset), unless it was a leftover from an earlier week. A quest merely
-- held in the log says nothing about this week.
local function ScanQuestLog()
    for _, s in ipairs(SETS) do
        if QuestDone(s.quest) and not TakenEarlier(s.quest) then SetWeek(s.quest, "log") return end
    end
    for id in pairs(db.unknownSets) do
        if QuestDone(id) and not TakenEarlier(id) then SetWeek(id, "log") return end
    end
end

local function LearnUnknownQuest(questID, title)
    if SET_BY_QUEST[questID] or not IsInDemandTitle(title) then return end
    local entry = db.unknownSets[questID] or { title = title }
    entry.title = title
    local fn = C_QuestLog and C_QuestLog.GetQuestObjectives
    if fn then
        local ok, objs = pcall(fn, questID)
        if ok and type(objs) == "table" and #objs > 0 then
            entry.objectives = {}
            for _, o in ipairs(objs) do
                if type(o) == "table" and type(o.text) == "string" and not IsSecret(o.text) then
                    entry.objectives[#entry.objectives + 1] = (o.text:gsub("^%d+/%d+%s*", ""))
                end
            end
        end
    end
    db.unknownSets[questID] = entry
end

local function OnQuestAccepted(questID)
    if IsSecret(questID) or not IsNumber(questID) then return end
    local title
    local fn = C_QuestLog and C_QuestLog.GetTitleForQuestID
    if fn then
        local ok, t = pcall(fn, questID)
        if ok and not IsSecret(t) then title = t end
    end
    if not SET_BY_QUEST[questID] and not IsInDemandTitle(title) then return end
    if title and IsInDemandTitle(title) then db.titles[questID] = title end
    LearnUnknownQuest(questID, title)
    RememberAccepted(questID)
    SetWeek(questID, "log")
    Print("this week's set is " .. Color(ACCENT, QuestTitle(questID)) .. ".")
    if db.openOnAccept and Refresh then Refresh(true) end
end

-- Pix's own window: whichever In Demand quest he offers is this week's.
local function IsPix()
    if not UnitGUID then return false end
    local ok, guid = pcall(UnitGUID, "npc")
    if not ok or IsSecret(guid) or type(guid) ~= "string" then
        local okName, name = pcall(UnitName, "npc")
        return okName and not IsSecret(name) and name == PIX_NAME
    end
    return guid:find("%-" .. PIX_NPC_ID .. "%-") ~= nil
end

local function SeenOffered(questID, title)
    if IsNumber(questID) and not IsSecret(questID) then
        if IsInDemandTitle(title) then db.titles[questID] = title end
        if SET_BY_QUEST[questID] or IsInDemandTitle(title) then
            if not SET_BY_QUEST[questID] then LearnUnknownQuest(questID, title) end
            if SetWeek(questID, "pix") then
                Print("Pix is asking for " .. Color(ACCENT, QuestTitle(questID)) .. " this week.")
            end
            return true
        end
    elseif IsInDemandTitle(title) then
        for _, s in ipairs(SETS) do
            if db.titles[s.quest] == title or (s.title and title:find(s.title, 1, true)) then
                return SeenOffered(s.quest, title)
            end
        end
        for id, u in pairs(db.unknownSets) do
            if u.title == title then return SeenOffered(id, title) end
        end
    end
    return false
end

local function ScanGossip()
    if not IsPix() then return end
    local g = C_GossipInfo
    for _, getter in ipairs({ g and g.GetAvailableQuests, g and g.GetActiveQuests }) do
        local ok, list = pcall(getter)
        if ok and type(list) == "table" then
            for _, q in ipairs(list) do
                if type(q) == "table" and SeenOffered(q.questID, q.title) then return end
            end
        end
    end
end

local function ScanQuestGreeting()
    if not IsPix() then return end
    if GetNumAvailableQuests and GetAvailableTitle then
        local ok, n = pcall(GetNumAvailableQuests)
        for i = 1, (ok and IsNumber(n)) and n or 0 do
            local okT, t = pcall(GetAvailableTitle, i)
            if okT and SeenOffered(nil, t) then return end
        end
    end
end

local function ScanQuestDetail()
    if not (GetQuestID and IsPix()) then return end
    local ok, id = pcall(GetQuestID)
    local okT, title = pcall(GetTitleText or function() end)
    SeenOffered(ok and id or nil, okT and title or nil)
end

---------------------------------------------------------------------------
-- Learning where items drop
---------------------------------------------------------------------------
local lastBoss, lastBossAt = nil, 0
local bagCounts = {}

local function CurrentDungeonKey()
    if not GetInstanceInfo then return nil end
    local ok, name, kind, _, _, _, _, _, instID = pcall(GetInstanceInfo)
    if not ok or IsSecret(instID) or kind ~= "party" then return nil end
    local matches = {}
    for _, d in ipairs(DUNGEONS) do
        if d.inst == instID then matches[#matches + 1] = d end
    end
    if #matches == 1 then return matches[1].key end
    -- A dungeon with wings: the boss killed just before the drop says which.
    if lastBoss and GetTime() - lastBossAt < 300 then
        for _, d in ipairs(matches) do
            if d.boss == lastBoss then return d.key end
        end
    end
    if #matches == 0 and type(name) == "string" and not IsSecret(name) and name ~= "" then return name end
    return nil
end

local function LearnDrop(itemID)
    if not SET_BY_ITEM[itemID] then return end
    local where = CurrentDungeonKey()
    if not where or db.learned[itemID] == where then return end
    db.learned[itemID] = where
    local it = SET_BY_ITEM[itemID].item
    Print("learned: " .. it.name .. " drops in " .. (DUNGEON[where] and DUNGEON[where].name or where) .. ".")
end

local function OnLootMessage(msg)
    if type(msg) ~= "string" or IsSecret(msg) then return end
    for id in msg:gmatch("item:(%d+)") do LearnDrop(tonumber(id)) end
end

local function CheckBags()
    for itemID in pairs(SET_BY_ITEM) do
        local n = ItemCount(itemID)
        if bagCounts[itemID] and n > bagCounts[itemID] then LearnDrop(itemID) end
        bagCounts[itemID] = n
    end
end

---------------------------------------------------------------------------
-- Sharing with guild and party
---------------------------------------------------------------------------
local PREFIX = "InDemandWk"
Comms = {}
local lastSent, lastAsk = {}, {}

local function Send(msg, channel)
    local fn = C_ChatInfo and C_ChatInfo.SendAddonMessage or SendAddonMessage
    if not fn then return end
    if channel == "GUILD" and not (db.shareGuild and IsInGuild and IsInGuild()) then return end
    if channel == "PARTY" and not (db.shareParty and IsInGroup and IsInGroup()) then return end
    if channel == "PARTY" and IsInRaid and IsInRaid() then channel = "RAID" end
    pcall(fn, PREFIX, msg, channel)
end

function Comms.Announce(channel)
    local w = CurrentWeek()
    if not w then return end
    local msg = "W:" .. w.quest .. ":" .. w.resetAt
    for _, ch in ipairs(channel and { channel } or { "GUILD", "PARTY" }) do
        if not lastSent[ch] or GetTime() - lastSent[ch] > 20 then
            lastSent[ch] = GetTime()
            Send(msg, ch)
        end
    end
end

function Comms.Ask(channel)
    if CurrentWeek() then return end
    if lastAsk[channel] and GetTime() - lastAsk[channel] < 60 then return end
    lastAsk[channel] = GetTime()
    Send("Q", channel)
end

function Comms.OnMessage(prefix, msg, channel, sender)
    if prefix ~= PREFIX or type(msg) ~= "string" or IsSecret(msg) then return end
    if type(sender) == "string" and UnitName then
        local me = UnitName("player")
        if sender == me or sender:match("^([^-]+)") == me then return end
    end
    if channel == "RAID" or channel == "INSTANCE_CHAT" then channel = "PARTY" end
    if msg == "Q" then
        if not CurrentWeek() then return end
        -- Everyone with the addon hears the question: answer after a short random
        -- wait, and not at all if someone else answers first.
        Comms.answered = false
        local wait = 1 + math.random() * 5
        C_Timer.After(wait, function()
            if not Comms.answered then Comms.Announce(channel) end
        end)
        return
    end
    local q, r = msg:match("^W:(%d+):(%d+)$")
    q, r = tonumber(q), tonumber(r)
    if not (q and r) then return end
    local cur = CurrentWeek()
    if cur and cur.quest == q then Comms.answered = true end
    -- Only In Demand quests, and only a reset still ahead of us.
    if not (SET_BY_QUEST[q] or db.unknownSets[q]) and not (q >= 90000 and q < 200000) then return end
    if r <= Now() or r > Now() + 8 * 86400 then return end
    local mine = NextReset()
    if mine and not SameWeek(mine, r) then return end
    local who = type(sender) == "string" and sender:match("^([^-]+)") or "a friend"
    if SetWeek(q, "friend", who, mine or r) then
        Print(who .. " says this week's set is " .. Color(ACCENT, QuestTitle(q)) .. ".")
        if Refresh then Refresh() end
    end
end

---------------------------------------------------------------------------
-- Looking For Group window
---------------------------------------------------------------------------
local activityCache

-- Activity IDs in the Looking For Group list for each of our dungeons.
function Finder.Activities()
    if activityCache then return activityCache end
    local api = C_LFGList
    if not (api and api.GetAvailableCategories and api.GetAvailableActivities and api.GetActivityInfoTable) then
        return nil
    end
    local byKey, any = {}, false
    local okC, cats = pcall(api.GetAvailableCategories)
    for _, cat in ipairs(okC and type(cats) == "table" and cats or {}) do
        local okA, acts = pcall(api.GetAvailableActivities, cat)
        for _, act in ipairs(okA and type(acts) == "table" and acts or {}) do
            local okI, info = pcall(api.GetActivityInfoTable, act)
            if okI and type(info) == "table" then
                any = true
                local text = string.lower((info.fullName or "") .. " | " .. (info.shortName or ""))
                local hit = {}
                for _, d in ipairs(DUNGEONS) do
                    for _, k in ipairs(d.keys) do
                        if text:find(k, 1, true) then hit[#hit + 1] = d; break end
                    end
                end
                if #hit == 0 then
                    for _, d in ipairs(DUNGEONS) do
                        if (d.base and text:find(d.base, 1, true)) or (IsNumber(info.mapID) and info.mapID == d.inst) then
                            hit[#hit + 1] = d
                        end
                    end
                end
                for _, d in ipairs(hit) do
                    byKey[d.key] = byKey[d.key] or { category = info.categoryID or cat, ids = {} }
                    table.insert(byKey[d.key].ids, act)
                end
            end
        end
    end
    if any then activityCache = byKey end
    return byKey
end

-- This week's dungeons as search targets: { dungeon, item, have } for each
-- item whose dungeon is known; `skipped`: dungeons left out because you're done.
function Finder.Targets()
    local q = ShownQuest()
    if not q then return nil end
    local done = QuestDone(q)
    local list, skipped, seen = {}, {}, {}
    for _, item in ipairs(WeekItems(q)) do
        local d = item.id and ItemSource(item)
        if d and not seen[d.key] then
            seen[d.key] = true
            local have = done or ItemCount(item.id) > 0
            if have and db.skipDone then
                skipped[#skipped + 1] = d.name
            else
                list[#list + 1] = d
            end
        end
    end
    return list, skipped, q
end

-- Activity IDs for the targets, all in one category (the game searches one at a time).
function Finder.Ids(targets)
    local acts = Finder.Activities() or {}
    local ids, category, found, missing = {}, nil, {}, {}
    for _, d in ipairs(targets) do
        local a = acts[d.key]
        if a and (not category or a.category == category) then
            category = category or a.category
            for _, id in ipairs(a.ids) do
                if not tContains(ids, id) then ids[#ids + 1] = id end
            end
            found[#found + 1] = d.name
        else
            missing[#missing + 1] = d.name
        end
    end
    return ids, category, found, missing
end

-- What's in the way of searching or listing, or nil plus the IDs.
local function Prepare(verb)
    if InCombatLockdown and InCombatLockdown() then return "can't " .. verb .. " during combat." end
    local targets, skipped, w = Finder.Targets()
    if not w then
        return "this week's set isn't known yet. Visit " .. PIX_NAME .. " in Booty Bay, or ask a guildmate who has the addon."
    end
    if not C_LFGList then return "the Looking For Group window isn't available on this client." end
    if #targets == 0 then
        if #skipped > 0 then
            return "you have every item this week, so there's nothing left to " .. verb .. ". Untick \"Skip dungeons I'm done with\" to " .. verb .. " anyway."
        end
        return "where this week's items drop isn't known yet, so there's nothing to " .. verb .. "."
    end
    activityCache = nil
    local ids, category, found, missing = Finder.Ids(targets)
    if #ids == 0 then
        return "none of this week's dungeons are in the Looking For Group list for you right now ("
            .. table.concat(missing, ", ") .. ")."
    end
    return nil, ids, category, found, missing
end

-- Search the Looking For Group list for this week's dungeons. Needs a click or
-- key press (the game only lets addons search in answer to one).
function Finder.Search()
    local problem, ids, category, found, missing = Prepare("search")
    if problem then Print(problem); return false end
    if not C_LFGList.Search then Print("the Looking For Group search isn't available on this client."); return false end
    local ok, err = pcall(C_LFGList.Search, category, 0, 0, nil, false, nil, ids)
    if not ok then
        Print("the game refused the search (" .. tostring(err) .. ").")
        return false
    end
    Finder.lastSearch = found
    Finder.watchIds = ids
    if #missing > 0 then Print("not in the Looking For Group list: " .. table.concat(missing, ", ") .. ".") end
    if Finder.button and Finder.button.UpdateLabel then Finder.button:UpdateLabel() end
    return true
end

-- Can this character post or change a listing right now?
local function CanList()
    if IsInGroup and IsInGroup() and UnitIsGroupLeader and not UnitIsGroupLeader("player") then
        return false, "Only your group leader can list the group."
    end
    return true
end

local function HasListing()
    local fn = C_LFGList and C_LFGList.HasActiveEntryInfo
    if not fn then return false end
    local ok, has = pcall(fn)
    return ok and has == true
end

-- List yourself (or your group) for this week's dungeons, or change your
-- listing to them. The game's listing has no title; its dungeons say it all.
function Finder.List()
    local problem, ids, _, found = Prepare("list")
    if problem then Print(problem); return false end
    local can, why = CanList()
    if not can then Print(why); return false end
    local fn = HasListing() and C_LFGList.UpdateListing or C_LFGList.CreateListing
    if not fn then Print("listing a group isn't available on this client."); return false end
    local info = { activityIDs = ids, newPlayerFriendly = false }
    if not HasListing() then
        -- The game asks for a play style; keep the one picked in its window, or "relaxed".
        local view = LFGListingFrame and LFGListingFrame.ActivityView
        local style = view and view.generalPlaystyle
        if not style and Enum and Enum.LFGEntryGeneralPlaystyle then style = Enum.LFGEntryGeneralPlaystyle.FunRelaxed end
        info.generalPlaystyle = style
    end
    local updating = HasListing()
    local ok, err = pcall(fn, info)
    if not ok then
        Print("the game refused the listing (" .. tostring(err) .. "). Use the Listing tab instead.")
        return false
    end
    Print((updating and "updated your listing to " or "listed you for ") .. table.concat(found, ", ") .. ".")
    if Finder.button and Finder.button.UpdateLabel then Finder.button:UpdateLabel() end
    return true
end

-- New groups for your dungeons: checked whenever search results arrive (yours,
-- the window's, or the quiet background search).
local seenResults, baselineDone, lastAlertSound = {}, false, 0

local function ResultIDs()
    local api = C_LFGList
    local getter = api and (api.GetSearchResults or api.GetFilteredSearchResults)
    if not getter then return {} end
    local ok, _, list = pcall(getter)
    return (ok and type(list) == "table") and list or {}
end

function Finder.CheckResults()
    if not db.alertGroups or not (C_LFGList and C_LFGList.GetSearchResultInfo) then return end
    local targets = Finder.Targets()
    if not targets or #targets == 0 then return end
    local acts = Finder.Activities() or {}
    local wanted = {}
    for _, d in ipairs(targets) do
        for _, id in ipairs(acts[d.key] and acts[d.key].ids or {}) do wanted[id] = d.name end
    end
    local me = UnitName and UnitName("player")
    local fresh = {}
    for _, rid in ipairs(ResultIDs()) do
        local ok, info = pcall(C_LFGList.GetSearchResultInfo, rid)
        if ok and type(info) == "table" and not info.isDelisted and not info.hasSelf then
            local leader = info.leaderName
            if IsSecret(leader) then leader = nil end
            local key = tostring(leader or rid)
            local dungeon
            for _, a in ipairs(type(info.activityIDs) == "table" and info.activityIDs or { info.activityID }) do
                if wanted[a] then dungeon = wanted[a]; break end
            end
            if dungeon and leader ~= me and not seenResults[key] then
                seenResults[key] = true
                fresh[#fresh + 1] = { leader = leader, dungeon = dungeon, size = info.numMembers }
            end
        end
    end
    if #fresh == 0 then baselineDone = true; return end
    local text
    if not baselineDone then
        baselineDone = true
        text = #fresh .. " group" .. (#fresh == 1 and "" or "s") .. " up for your weekly dungeons."
    else
        local g = fresh[1]
        text = "new group for " .. g.dungeon .. (g.leader and (": " .. g.leader:match("^[^-]+")) or "")
            .. (IsNumber(g.size) and (" (" .. g.size .. " in group)") or "")
            .. (#fresh > 1 and (", and " .. (#fresh - 1) .. " more") or "") .. "."
    end
    Print(text .. " Open Looking For Group to join.")
    if GetTime() - lastAlertSound > 10 then
        lastAlertSound = GetTime()
        if PlaySound and SOUNDKIT and SOUNDKIT.RAID_WARNING then pcall(PlaySound, SOUNDKIT.RAID_WARNING) end
        if RaidNotice_AddMessage and RaidWarningFrame and ChatTypeInfo and ChatTypeInfo.RAID_WARNING then
            pcall(RaidNotice_AddMessage, RaidWarningFrame, ADDON_TITLE .. ": " .. text, ChatTypeInfo.RAID_WARNING)
        end
    end
end

-- A quiet search every minute while you're out in the world with the window
-- closed, so alerts come without refreshing. If the game says addons may only
-- search on a click, it's never tried again and alerts come from your own searches.
local autoPending = false
function Finder.AutoSearch()
    if not db.alertGroups or db.autoBlocked then return end
    if InCombatLockdown and InCombatLockdown() then return end
    if IsInInstance and select(1, IsInInstance()) then return end
    if LFGParentFrame and LFGParentFrame:IsShown() then return end
    if not (C_LFGList and C_LFGList.Search) then return end
    if IsInRaid and IsInRaid() then return end
    if GetNumGroupMembers and IsInGroup and IsInGroup() and (GetNumGroupMembers() or 0) >= 5 then return end
    local problem, ids, category, found = Prepare("search")
    if problem then return end
    autoPending = true
    if pcall(C_LFGList.Search, category, 0, 0, nil, false, nil, ids) then Finder.lastSearch = found end
    C_Timer.After(1, function() autoPending = false end)
end

function Finder.OnBlocked(addon)
    if addon ~= ADDON_NAME or not autoPending then return end
    autoPending = false
    db.autoBlocked = true
    Print("the game only lets addons search on a click, so alerts will come when you search (the Weekly Dungeon Filter button or the game's own).")
end

---------------------------------------------------------------------------
-- Flat widgets
---------------------------------------------------------------------------
local function AddBackdrop(frame, bg, border)
    local b = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    b:SetAllPoints(frame)
    b:SetColorTexture(border[1], border[2], border[3], border[4] or 1)
    local f = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
    f:SetPoint("TOPLEFT", 1, -1)
    f:SetPoint("BOTTOMRIGHT", -1, 1)
    f:SetColorTexture(bg[1], bg[2], bg[3], bg[4] or 1)
    return f, b
end

local function Text(parent, size, color, justify)
    local fs = parent:CreateFontString(nil, "OVERLAY")
    fs:SetFont(FONT, size or 12, "")
    local c = color or TEXT_MAIN
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH(justify or "LEFT")
    return fs
end

local function ShowTooltip(owner, title, lines)
    GameTooltip:SetOwner(owner, "ANCHOR_RIGHT")
    GameTooltip:AddLine(title, ACCENT[1], ACCENT[2], ACCENT[3])
    for _, l in ipairs(lines or {}) do GameTooltip:AddLine(l, 1, 1, 1, true) end
    GameTooltip:Show()
end

local function Button(parent, label, width, onClick, tooltip)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(width, 22)
    local fill = AddBackdrop(b, WIDGET_BG, WIDGET_BORDER)
    b.label = Text(b, 12, TEXT_MAIN, "CENTER")
    b.label:SetPoint("CENTER")
    b.label:SetText(label)
    b:SetScript("OnEnter", function(self)
        if self:IsEnabled() then fill:SetColorTexture(WIDGET_HOVER[1], WIDGET_HOVER[2], WIDGET_HOVER[3], 1) end
        if tooltip then ShowTooltip(self, label, type(tooltip) == "function" and tooltip() or tooltip) end
    end)
    b:SetScript("OnLeave", function()
        fill:SetColorTexture(WIDGET_BG[1], WIDGET_BG[2], WIDGET_BG[3], 1)
        GameTooltip:Hide()
    end)
    b:SetScript("OnClick", function(self, ...) Safe("button", onClick, self, ...) end)
    function b:SetLabel(t) self.label:SetText(t) end
    -- Disabled: same solid button, dim text, so it reads as "not now" rather than broken.
    function b:SetUsable(on)
        self:SetEnabled(on)
        local c = on and TEXT_MAIN or { 0.42, 0.42, 0.45 }
        self.label:SetTextColor(c[1], c[2], c[3])
    end
    return b
end

local function Checkbox(parent, label, tip, get, set, width, size)
    local c = CreateFrame("Button", nil, parent)
    c:SetSize(width or 260, 20)
    local box = CreateFrame("Frame", nil, c)
    box:SetSize(14, 14)
    box:SetPoint("LEFT", 0, 0)
    AddBackdrop(box, WIDGET_BG, WIDGET_BORDER)
    local mark = box:CreateTexture(nil, "OVERLAY")
    mark:SetPoint("TOPLEFT", 3, -3)
    mark:SetPoint("BOTTOMRIGHT", -3, 3)
    mark:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 1)
    local t = Text(c, size or 12)
    t:SetPoint("LEFT", box, "RIGHT", 8, 0)
    t:SetPoint("RIGHT", c, "RIGHT", 0, 0)
    t:SetText(label)
    function c:Update() mark:SetShown(get() and true or false) end
    c:SetScript("OnClick", function(self) set(not get()); self:Update() end)
    c:SetScript("OnEnter", function(self) ShowTooltip(self, label, { tip }) end)
    c:SetScript("OnLeave", function() GameTooltip:Hide() end)
    c:Update()
    return c
end

---------------------------------------------------------------------------
-- Main panel
---------------------------------------------------------------------------
local panel
local PANEL_W, ROW_H = 380, 44

local function SavePanelPosition()
    local x, y = panel:GetLeft(), panel:GetTop()
    if not x or not y then return end
    local scale = panel:GetEffectiveScale() / UIParent:GetEffectiveScale()
    db.panelPos = { "TOPLEFT", "BOTTOMLEFT", x * scale, y * scale }
end

local function PlacePanel()
    panel:ClearAllPoints()
    local p = db.panelPos
    if p then
        panel:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    else
        panel:SetPoint("CENTER", UIParent, "CENTER", 0, 80)
    end
end

local function MakeItemRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(PANEL_W - 24, ROW_H - 4)
    AddBackdrop(r, ROW_BG, { 0.16, 0.16, 0.18, 1 })
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(30, 30)
    r.icon:SetPoint("LEFT", 6, 0)
    r.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    r.name = Text(r, 12)
    r.name:SetPoint("TOPLEFT", r.icon, "TOPRIGHT", 8, -1)
    r.name:SetPoint("RIGHT", r, "RIGHT", -70, 0)
    r.where = Text(r, 11, TEXT_DIM)
    r.where:SetPoint("BOTTOMLEFT", r.icon, "BOTTOMRIGHT", 8, 1)
    r.where:SetPoint("RIGHT", r, "RIGHT", -70, 0)
    r.status = Text(r, 12, TEXT_DIM, "RIGHT")
    r.status:SetPoint("RIGHT", -10, 0)
    r:EnableMouse(true)
    r:SetScript("OnEnter", function(self)
        if not self.item then return end
        local lines = {}
        local d, zone, confirmed = ItemSource(self.item)
        if d then
            lines[#lines + 1] = "Drops from " .. (d.boss or "the last boss") .. ", " .. d.name .. " (level " .. d.levels .. ")."
        elseif zone then
            lines[#lines + 1] = "Drops in " .. zone .. "."
        else
            lines[#lines + 1] = "Where it drops isn't known yet. The addon learns it when anyone near you loots one."
        end
        if (d or zone) and not confirmed then
            lines[#lines + 1] = Color(WARN, "A guess: not seen dropping there yet. Confirmed automatically when it drops.")
        end
        if self.item.id then lines[#lines + 1] = "In your bags: " .. ItemCount(self.item.id) end
        ShowTooltip(self, self.item.name, lines)
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end

local function MakeDungeonRow(parent)
    local r = CreateFrame("Frame", nil, parent)
    r:SetSize(PANEL_W - 24, 18)
    r.name = Text(r, 11)
    r.name:SetPoint("LEFT", 4, 0)
    r.name:SetWidth(150)
    r.levels = Text(r, 11, TEXT_DIM)
    r.levels:SetPoint("LEFT", 156, 0)
    r.boss = Text(r, 11, TEXT_DIM)
    r.boss:SetPoint("LEFT", 200, 0)
    r.boss:SetPoint("RIGHT", -4, 0)
    return r
end

local function CreatePanel()
    panel = CreateFrame("Frame", "InDemandWeeklyFrame", UIParent)
    panel:SetSize(PANEL_W, 260)
    panel:SetFrameStrata("MEDIUM")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:Hide()
    AddBackdrop(panel, PANEL_BG, PANEL_BORDER)
    tinsert(UISpecialFrames, "InDemandWeeklyFrame")

    local header = CreateFrame("Frame", nil, panel)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(26)
    local hb = header:CreateTexture(nil, "BACKGROUND")
    hb:SetAllPoints()
    hb:SetColorTexture(HEADER_BG[1], HEADER_BG[2], HEADER_BG[3], 1)
    header:EnableMouse(true)
    header:RegisterForDrag("LeftButton")
    header:SetScript("OnDragStart", function() panel:StartMoving() end)
    header:SetScript("OnDragStop", function() panel:StopMovingOrSizing(); SavePanelPosition(); PlacePanel() end)
    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(18, 18)
    logo:SetPoint("LEFT", 6, 0)
    logo:SetTexture(ICON_PATH)
    local title = Text(header, 13, ACCENT)
    title:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    title:SetText(ADDON_TITLE)

    local close = CreateFrame("Button", nil, header)
    close:SetSize(22, 22)
    close:SetPoint("RIGHT", -2, 0)
    local x = Text(close, 14, TEXT_DIM, "CENTER")
    x:SetPoint("CENTER")
    x:SetText("x")
    close:SetScript("OnEnter", function() x:SetTextColor(1, 1, 1) end)
    close:SetScript("OnLeave", function() x:SetTextColor(TEXT_DIM[1], TEXT_DIM[2], TEXT_DIM[3]) end)
    close:SetScript("OnClick", function() panel:Hide() end)

    -- Tabs: This week | All dungeons
    panel.tab = "week"
    local function Tab(label, key, anchor)
        local t = Button(header, label, 88, function() panel.tab = key; Refresh() end)
        t:SetHeight(18)
        t:SetPoint("RIGHT", anchor, "LEFT", -4, 0)
        t.key = key
        return t
    end
    panel.tabAll = Tab("All dungeons", "all", close)
    panel.tabWeek = Tab("This week", "week", panel.tabAll)

    panel.setName = Text(panel, 14)
    panel.setName:SetPoint("TOPLEFT", 12, -36)
    panel.setName:SetPoint("RIGHT", -12, 0)
    panel.source = Text(panel, 11, TEXT_DIM)
    panel.source:SetPoint("TOPLEFT", panel.setName, "BOTTOMLEFT", 0, -3)
    panel.source:SetPoint("RIGHT", -12, 0)

    panel.rows = {}
    for i = 1, 3 do
        local r = MakeItemRow(panel)
        r:SetPoint("TOPLEFT", 12, -72 - (i - 1) * ROW_H)
        panel.rows[i] = r
    end
    panel.note = Text(panel, 12, TEXT_DIM)
    panel.note:SetPoint("TOPLEFT", 12, -72)
    panel.note:SetPoint("RIGHT", -12, 0)
    panel.note:SetJustifyV("TOP")

    panel.dRows = {}
    local dh = CreateFrame("Frame", nil, panel)
    dh:SetSize(PANEL_W - 24, 16)
    dh:SetPoint("TOPLEFT", 12, -34)
    for _, col in ipairs({ { "Dungeon", 4 }, { "Level", 156 }, { "Last boss", 200 } }) do
        local t = Text(dh, 11, ACCENT)
        t:SetPoint("LEFT", col[2], 0)
        t:SetText(col[1])
    end
    panel.dHeader = dh
    for i = 1, #DUNGEONS do
        local r = MakeDungeonRow(panel)
        r:SetPoint("TOPLEFT", 12, -52 - (i - 1) * 18)
        panel.dRows[i] = r
    end

    panel.footer = Text(panel, 11, TEXT_DIM)
    panel.footer:SetPoint("BOTTOMLEFT", 12, 14)
    panel.footer:SetPoint("RIGHT", panel, "RIGHT", -132, 0)
    panel.find = Button(panel, "Find groups", 110, function()
        if Finder.Search() then Print("searching Looking For Group for this week's dungeons.") end
    end, function()
        local lines = { "Searches the Looking For Group list for this week's three dungeons." }
        if not (LFGParentFrame and LFGParentFrame:IsShown()) then
            lines[#lines + 1] = "Open the Looking For Group window (Browse tab) to see the results."
        end
        return lines
    end)
    panel.find:SetPoint("BOTTOMRIGHT", -12, 10)

    PlacePanel()
    panel:SetScript("OnShow", function() Refresh() end)
end

local function StatusFor(item, done)
    if done then return Color(GOOD, "turned in") end
    if not item.id then return "" end
    local n = ItemCount(item.id)
    if n > 0 then return Color(GOOD, "have it") end
    return Color(TEXT_DIM, "needed")
end

local function RefreshWeek()
    local q, fromLog, w = ShownQuest()
    for _, r in ipairs(panel.rows) do r:Hide() end
    panel.note:Hide()
    local height
    if q then
        local done = QuestDone(q)
        panel.setName:SetText(Color(ACCENT, QuestTitle(q)))
        local line
        if fromLog then
            line = "In your quest log"
            if not w then
                line = line .. "  ·  this week's set isn't known yet"
            elseif w.quest ~= q then
                line = line .. Color(WARN, " (from an earlier week)") .. "  ·  this week: " .. QuestTitle(w.quest)
            end
        else
            local src = ({ log = "from your quest log", pix = "seen at " .. PIX_NAME, manual = "set by you",
                friend = "from " .. tostring(w.who or "a friend") })[w.source] or ""
            line = (done and Color(GOOD, "Turned in this week") or "Not taken yet") .. "  ·  " .. src
        end
        local held = select(4, ShownQuest())
        if held > 1 then line = line .. "  ·  " .. held .. " In Demand quests: /idw next" end
        local lvl = LevelNote()
        if lvl and not fromLog then line = line .. "  ·  " .. Color(WARN, lvl) end
        panel.source:SetText(line)
        local items = WeekItems(q)
        for i, item in ipairs(items) do
            local r = panel.rows[i]
            if not r then break end
            r.item = item
            r.icon:SetTexture(item.id and ItemIcon(item.id) or QUESTION_ICON)
            r.name:SetText(item.name)
            local d, zone, confirmed = ItemSource(item)
            local where = d and ((d.boss or "Last boss") .. " · " .. d.name) or zone or "Dungeon not known yet"
            r.where:SetText(where .. ((d or zone) and not confirmed and Color(WARN, "  (guess)") or ""))
            r.status:SetText(StatusFor(item, done))
            r:Show()
        end
        height = 72 + math.max(1, math.min(3, #items)) * ROW_H + 40
        if #items == 0 then
            panel.note:SetText("Take the quest to see what it asks for.")
            panel.note:Show()
        end
    else
        panel.setName:SetText("This week's set isn't known yet")
        panel.source:SetText("")
        local lines = {
            "Talk to " .. PIX_NAME .. " in Booty Bay, or take his quest, and the addon remembers it until the weekly reset.",
            "Guildmates and party members with the addon share it automatically.",
        }
        local last = LastWeek()
        if last then
            lines[#lines + 1] = " "
            lines[#lines + 1] = "Last week: " .. QuestTitle(last.quest) .. "."
            local nxt = PredictAfter(last.quest)
            if nxt then lines[#lines + 1] = "Probably this week: " .. Color(WARN, QuestTitle(nxt)) .. " (it followed last time)." end
        end
        panel.note:SetText(table.concat(lines, "\n"))
        panel.note:Show()
        height = 72 + 110 + 40
    end
    local reset = NextReset() or (w and w.resetAt)
    panel.footer:SetText(reset and ("Weekly reset in " .. FormatDuration(reset - Now())) or "")
    panel.find:SetShown(q ~= nil)
    return height
end

local function RefreshAll()
    panel.setName:Hide(); panel.source:Hide(); panel.note:Hide()
    for _, r in ipairs(panel.rows) do r:Hide() end
    local q = ShownQuest()
    local inWeek = {}
    if q then for _, d in ipairs(WeekDungeons(q)) do inWeek[d.key] = true end end
    for i, d in ipairs(DUNGEONS) do
        local r = panel.dRows[i]
        local c = inWeek[d.key] and ACCENT or TEXT_MAIN
        r.name:SetText(Color(c, d.name))
        r.levels:SetText(d.levels)
        r.boss:SetText(d.boss or Color(TEXT_DIM, "not known yet"))
        r:Show()
    end
    panel.footer:SetText(q and Color(ACCENT, "Orange") .. ": your quest's dungeons" or "Every dungeon of level 50 and up")
    panel.find:SetShown(q ~= nil)
    return 52 + #DUNGEONS * 18 + 40
end

Refresh = function(open)
    if not initialized or not panel then return end
    -- The Looking For Group card updates even while this panel is closed.
    if Finder.button and Finder.button:IsVisible() then Safe("card", Finder.button.UpdateLabel, Finder.button) end
    if open then panel:Show() end
    if not panel:IsShown() then return end
    local week = panel.tab == "week"
    panel.setName:SetShown(week); panel.source:SetShown(week)
    panel.dHeader:SetShown(not week)
    for _, r in ipairs(panel.dRows) do r:SetShown(not week) end
    panel.tabWeek.label:SetTextColor(unpack(week and ACCENT or TEXT_DIM))
    panel.tabAll.label:SetTextColor(unpack(week and TEXT_DIM or ACCENT))
    local h = week and RefreshWeek() or RefreshAll()
    panel:SetHeight(h)
end

local function TogglePanel()
    if not panel then return end
    if panel:IsShown() then panel:Hide() else panel.tab = "week"; Refresh(true) end
end

---------------------------------------------------------------------------
-- Button on the Looking For Group window
---------------------------------------------------------------------------
-- Our own frame only: nothing of the game's window is moved, shown, hidden or
-- written to, so its secure code stays untainted.
local CARD_W, CARD_ROW, CARD_PAD = 240, 30, 10
local FinishCard -- defined with the card animation below

function Finder.Attach()
    if Finder.button or not LFGBrowseFrame then return end
    -- A small solid card to the right of the window, so nothing behind it shows through.
    local card = CreateFrame("Frame", nil, LFGBrowseFrame)
    card:SetSize(CARD_W, 150)
    card:SetFrameStrata("HIGH")
    card:SetPoint("TOPLEFT", LFGParentFrame or LFGBrowseFrame, "TOPRIGHT", 6, 0)
    card:EnableMouse(true)
    AddBackdrop(card, PANEL_BG, PANEL_BORDER)

    local head = CreateFrame("Frame", nil, card)
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(26)
    local hb = head:CreateTexture(nil, "BACKGROUND")
    hb:SetAllPoints()
    hb:SetColorTexture(HEADER_BG[1], HEADER_BG[2], HEADER_BG[3], 1)
    local logo = head:CreateTexture(nil, "ARTWORK")
    logo:SetSize(16, 16)
    logo:SetPoint("LEFT", 6, 0)
    logo:SetTexture(ICON_PATH)
    local title = Text(head, 13, ACCENT)
    title:SetPoint("LEFT", logo, "RIGHT", 6, 0)
    title:SetText("Weekly Dungeon Filter")

    local close = CreateFrame("Button", nil, head)
    close:SetSize(22, 22)
    close:SetPoint("RIGHT", -2, 0)
    local x = Text(close, 14, TEXT_DIM, "CENTER")
    x:SetPoint("CENTER")
    x:SetText("x")
    close:SetScript("OnEnter", function(self)
        x:SetTextColor(1, 1, 1)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Hide the Weekly Dungeon Filter", 1, 1, 1)
        GameTooltip:AddLine("A small icon stays in its place: click it to bring the card back.", TEXT_DIM[1], TEXT_DIM[2], TEXT_DIM[3], true)
        GameTooltip:Show()
    end)
    close:SetScript("OnLeave", function()
        x:SetTextColor(TEXT_DIM[1], TEXT_DIM[2], TEXT_DIM[3])
        GameTooltip:Hide()
    end)
    close:SetScript("OnClick", function()
        GameTooltip:Hide()
        db.showCard = false
        Finder.UpdateCard(true)
        Print("Weekly Dungeon Filter hidden. Click the small icon beside Looking For Group (or type /idw filter) to bring it back.")
    end)

    card.set = Text(card, 11, TEXT_DIM)
    card.set:SetPoint("TOPLEFT", 10, -34)
    card.set:SetPoint("RIGHT", -34, 0)
    card.nextQuest = Button(card, ">", 20, function() NextLogQuest() end,
        { "You hold more than one In Demand quest. Show the next one." })
    card.nextQuest:SetHeight(16)
    card.nextQuest:SetPoint("TOPRIGHT", -10, -31)

    card.rows = {}
    for i = 1, 3 do
        local r = CreateFrame("Frame", nil, card)
        r:SetSize(CARD_W - 20, CARD_ROW - 2)
        r:SetPoint("TOPLEFT", 10, -52 - (i - 1) * CARD_ROW)
        AddBackdrop(r, ROW_BG, { 0.16, 0.16, 0.18, 1 })
        r.mark = r:CreateTexture(nil, "ARTWORK")
        r.mark:SetSize(4, CARD_ROW - 8)
        r.mark:SetPoint("LEFT", 3, 0)
        r.name = Text(r, 12)
        r.name:SetPoint("TOPLEFT", 12, -3)
        r.name:SetPoint("RIGHT", -6, 0)
        r.sub = Text(r, 10, TEXT_DIM)
        r.sub:SetPoint("BOTTOMLEFT", 12, 3)
        r.sub:SetPoint("RIGHT", -6, 0)
        card.rows[i] = r
    end

    card.empty = Text(card, 11, TEXT_DIM)
    card.empty:SetPoint("TOPLEFT", 10, -36)
    card.empty:SetPoint("RIGHT", -10, 0)
    card.empty:SetText("This week's set isn't known yet.\n\nTalk to " .. PIX_NAME .. " in Booty Bay, or type /idw set 1-4.")

    card.search = Button(card, "Search these dungeons", CARD_W - 20, function()
        Finder.Search()
        card:UpdateLabel()
    end, { "Shows only groups for the dungeons above.", "The game's own Search button goes back to its normal filter." })
    card.search:SetHeight(24)

    card.list = Button(card, "List my group for these", CARD_W - 20, function()
        Finder.List()
        card:UpdateLabel()
    end, function()
        local lines = { "Lists you (or your group) in Looking For Group for the dungeons above, so others can find you." }
        if HasListing() then lines[1] = "Changes your current listing to the dungeons above." end
        local can, why = CanList()
        if not can then lines[#lines + 1] = Color(WARN, why) end
        lines[#lines + 1] = Color(TEXT_DIM, "Delist with the game's own button on the Listing tab.")
        return lines
    end)
    card.list:SetHeight(24)
    card.list:SetPoint("TOPLEFT", card.search, "BOTTOMLEFT", 0, -6)

    card.divider = card:CreateTexture(nil, "ARTWORK")
    card.divider:SetHeight(1)
    card.divider:SetColorTexture(0.22, 0.22, 0.25, 1)
    card.divider:SetPoint("TOPLEFT", card.list, "BOTTOMLEFT", 0, -10)
    card.divider:SetPoint("TOPRIGHT", card.list, "BOTTOMRIGHT", 0, -10)

    card.skip = Checkbox(card, "Skip dungeons I'm done with",
        "Leave out dungeons whose item you already have (or all of them once the quest is turned in).",
        function() return db.skipDone end, function(v) db.skipDone = v; Finder.lastSearch = nil; card:UpdateLabel() end,
        CARD_W - 2 * CARD_PAD, 11)
    card.skip:SetPoint("TOPLEFT", card.divider, "BOTTOMLEFT", 0, -8)
    card.alert = Checkbox(card, "Alert me about new groups",
        "A sound and a message when a new group appears for these dungeons, so you don't have to keep refreshing.",
        function() return db.alertGroups end, function(v) db.alertGroups = v end,
        CARD_W - 2 * CARD_PAD, 11)
    card.alert:SetPoint("TOPLEFT", card.skip, "BOTTOMLEFT", 0, -4)

    card.status = Text(card, 10, TEXT_DIM, "LEFT")
    card.status:SetPoint("TOPLEFT", card.alert, "BOTTOMLEFT", 0, -10)
    card.status:SetWidth(CARD_W - 2 * CARD_PAD)
    if card.status.SetWordWrap then card.status:SetWordWrap(true) end


    function card:UpdateLabel()
        local q, fromLog, w, held, pick = ShownQuest()
        for _, r in ipairs(self.rows) do r:Hide() end
        self.nextQuest:SetShown(held > 1)
        local controls = { self.search, self.list, self.skip, self.alert }
        if not q then
            self.set:SetText("")
            self.empty:Show()
            for _, c in ipairs(controls) do c:Hide() end
            self.status:SetText("")
            self:SetHeight(110)
            return
        end
        self.empty:Hide()
        for _, c in ipairs(controls) do c:Show() end
        self.skip:Update(); self.alert:Update()
        local done = QuestDone(q)
        local older = fromLog and w and w.quest ~= q
        self.set:SetText((fromLog and (held > 1 and ("Your quest " .. pick .. "/" .. held .. ": ") or "Your quest: ") or "This week: ") .. QuestTitle(q)
            .. (older and Color(WARN, " (older)") or "") .. (done and Color(GOOD, "  (turned in)") or ""))
        local unknown = 0
        for i, item in ipairs(WeekItems(q)) do
            local r = self.rows[i]
            if not r then break end
            local d, zone, confirmed = ItemSource(item)
            local have = done or (item.id and ItemCount(item.id) > 0)
            local c = have and GOOD or (d and ACCENT or TEXT_DIM)
            r.mark:SetColorTexture(c[1], c[2], c[3], 1)
            local dim = not d or (have and db.skipDone)
            if d then
                r.name:SetText(d.name .. ((not confirmed) and Color(WARN, " ?") or ""))
            else
                unknown = unknown + 1
                r.name:SetText(zone or "Dungeon not known yet")
            end
            local tc = dim and TEXT_DIM or TEXT_MAIN
            r.name:SetTextColor(tc[1], tc[2], tc[3])
            local note = ""
            if have then note = Color(GOOD, db.skipDone and "  - done, skipped" or "  - have it") end
            r.sub:SetText(item.name .. note)
            r:Show()
        end
        local n = math.min(3, #WeekItems(q))
        local targets = Finder.Targets() or {}
        self.search:ClearAllPoints()
        self.search:SetPoint("TOPLEFT", 10, -52 - n * CARD_ROW - 6)
        local canList, whyNot = CanList()
        self.search:SetUsable(#targets > 0)
        self.list:SetUsable(#targets > 0 and canList)
        self.list:SetLabel(HasListing() and "Update my listing to these" or "List my group for these")
        -- One short line (or two) under the options saying why things are the way they are.
        local notes = {}
        if Finder.lastSearch and #Finder.lastSearch > 0 then
            notes[#notes + 1] = Color(GOOD, "Filter on") .. ": showing " .. #Finder.lastSearch .. " dungeon" .. (#Finder.lastSearch == 1 and "" or "s") .. "."
        end
        if done and db.skipDone then
            notes[#notes + 1] = Color(GOOD, "Turned in. ") .. "Untick Skip to help others with these dungeons."
        elseif #targets == 0 and n > 0 and unknown < n then
            notes[#notes + 1] = Color(GOOD, "You have everything. ") .. "Untick Skip to search anyway."
        elseif not canList and #targets > 0 then
            notes[#notes + 1] = whyNot
        end
        if unknown > 0 then
            notes[#notes + 1] = unknown .. " unknown dungeon" .. (unknown == 1 and " isn't" or "s aren't") .. " searched yet."
        end
        local lvl = LevelNote()
        if lvl and not fromLog then notes[#notes + 1] = Color(WARN, lvl) end
        self.status:SetText(table.concat(notes, "\n"))
        local statusH = #notes > 0 and ((self.status.GetStringHeight and self.status:GetStringHeight() or 12) + 10) or 0
        -- rows, search, list, divider, two options, status, bottom padding
        self:SetHeight(52 + n * CARD_ROW + 6 + 24 + 6 + 24 + 10 + 1 + 8 + 20 + 4 + 20 + statusH + CARD_PAD)
    end
    card:SetScript("OnShow", function(self) Safe("card", self.UpdateLabel, self) end)
    -- The window closed mid-glide: settle where the setting says.
    card:SetScript("OnHide", function(self) if self.animDir then FinishCard(self) end end)
    local b = card
    -- The game's own search replaces ours: drop our "Showing" note.
    if hooksecurefunc and LFGBrowse_DoSearch then
        hooksecurefunc("LFGBrowse_DoSearch", function()
            Finder.lastSearch = nil
            if Finder.button then Finder.button:UpdateLabel() end
        end)
    end
    Finder.button = b

    -- While the card is closed, a small tab with the addon's icon sits where it
    -- was, so it's one click to bring it back.
    local tab = CreateFrame("Button", nil, LFGBrowseFrame)
    tab:SetSize(30, 30)
    tab:SetFrameStrata("HIGH")
    tab:SetPoint("TOPLEFT", LFGParentFrame or LFGBrowseFrame, "TOPRIGHT", 6, 0)
    AddBackdrop(tab, PANEL_BG, PANEL_BORDER)
    local ti = tab:CreateTexture(nil, "ARTWORK")
    ti:SetSize(20, 20)
    ti:SetPoint("CENTER")
    ti:SetTexture(ICON_PATH)
    local glow = tab:CreateTexture(nil, "HIGHLIGHT")
    glow:SetPoint("TOPLEFT", 1, -1)
    glow:SetPoint("BOTTOMRIGHT", -1, 1)
    glow:SetColorTexture(ACCENT[1], ACCENT[2], ACCENT[3], 0.2)
    tab:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("Weekly Dungeon Filter", ACCENT[1], ACCENT[2], ACCENT[3])
        GameTooltip:AddLine("Click to show it again.", 1, 1, 1)
        GameTooltip:Show()
    end)
    tab:SetScript("OnLeave", function() GameTooltip:Hide() end)
    tab:SetScript("OnClick", function()
        GameTooltip:Hide()
        db.showCard = true
        Finder.UpdateCard(true)
    end)
    Finder.reopen = tab

    b:UpdateLabel()
    Finder.UpdateCard()
end

-- Shows or hides the card to match the saved setting. The card is our own
-- frame, so hiding it never touches the game's window.
--
-- With animate, the card glides closed: it shrinks and fades toward its
-- top-left corner, where the small reopen icon sits, and grows back out of
-- it when opened. Progress runs from 0 (closed) to 1 (open), so reversing
-- half way (closing then opening quickly) carries on smoothly from where
-- it is.
local ANIM_TIME = 0.22
local ANIM_MIN_SCALE = 0.12 -- about the size of the reopen icon

local function SetCardProgress(card, p)
    card.animP = p
    local e = p * p * (3 - 2 * p) -- ease in and out
    card:SetScale(ANIM_MIN_SCALE + (1 - ANIM_MIN_SCALE) * e)
    card:SetAlpha(e)
end

FinishCard = function(card)
    card:SetScript("OnUpdate", nil)
    card.animDir = nil
    SetCardProgress(card, 1)
    card:SetShown(db.showCard)
    if Finder.reopen then
        Finder.reopen:SetAlpha(1)
        Finder.reopen:SetShown(not db.showCard)
    end
end

local function AnimateCard(card, elapsed)
    local p = (card.animP or 1) + card.animDir * (elapsed or 0) / ANIM_TIME
    if (card.animDir > 0 and p >= 1) or (card.animDir < 0 and p <= 0) then
        FinishCard(card)
        return
    end
    SetCardProgress(card, p)
end

function Finder.UpdateCard(animate)
    local card = Finder.button
    if not card then return end
    -- Only animate what the player can see; otherwise just snap.
    if not (animate and card.SetScale and LFGBrowseFrame and LFGBrowseFrame:IsVisible()) then
        FinishCard(card)
        return
    end
    if db.showCard then
        if not card:IsShown() then SetCardProgress(card, 0) end
        if Finder.reopen then Finder.reopen:Hide() end
        card:Show()
        card.animDir = 1
    else
        if not card:IsShown() then FinishCard(card); return end
        card.animDir = -1
    end
    card:SetScript("OnUpdate", function(self, elapsed) Safe("card animation", AnimateCard, self, elapsed) end)
end

---------------------------------------------------------------------------
-- Settings page (Esc > Options > AddOns)
---------------------------------------------------------------------------
local UpdateMinimapButton

local function CreateSettingsPage()
    local page = CreateFrame("Frame")
    page.name = ADDON_TITLE
    local t = Text(page, 16, ACCENT)
    t:SetPoint("TOPLEFT", 16, -16)
    t:SetText(ADDON_TITLE)
    local d = Text(page, 12, TEXT_DIM)
    d:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -8)
    d:SetWidth(520)
    d:SetText("Knows which of " .. PIX_NAME .. "'s weekly In Demand quests is up, which bosses drop its items, and searches the Looking For Group window for those dungeons. Type /idw.")
    local opts = {
        { "Show minimap button", "Left-click opens the panel; drag to move it.", "showMinimap", function() UpdateMinimapButton() end },
        { "Share with my guild", "Tell guildmates with the addon which set is up (and ask them when you don't know).", "shareGuild" },
        { "Share with my group", "Tell party and raid members with the addon which set is up.", "shareParty" },
        { "Open the panel when I take the quest", "Shows the three items and their dungeons as soon as you accept the quest.", "openOnAccept" },
        { "Skip dungeons I'm done with", "Searching and listing leave out dungeons whose item you already have.", "skipDone" },
        { "Alert me about new groups", "A sound and a message when a new group appears for this week's dungeons.", "alertGroups" },
        { "Show the Weekly Dungeon Filter", "The card beside the Looking For Group window. Its x hides it.", "showCard", function() Finder.UpdateCard(true) end },
    }
    local prev = d
    for _, o in ipairs(opts) do
        local c = Checkbox(page, o[1], o[2], function() return db[o[3]] end, function(v)
            db[o[3]] = v
            if o[4] then o[4]() end
        end)
        c:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, prev == d and -16 or -6)
        page:HookScript("OnShow", function() c:Update() end)
        prev = c
    end
    local open = Button(page, "Open panel", 120, function() TogglePanel() end)
    open:SetPoint("TOPLEFT", prev, "BOTTOMLEFT", 0, -16)
    if Settings and Settings.RegisterCanvasLayoutCategory then
        local category = Settings.RegisterCanvasLayoutCategory(page, ADDON_TITLE)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(page)
    end
end

---------------------------------------------------------------------------
-- Minimap button
---------------------------------------------------------------------------
local minimapButton

local function PositionMinimapButton()
    if not minimapButton then return end
    local a = math.rad(db.minimapAngle)
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(a) * 80, math.sin(a) * 80)
end

local function CreateMinimapButton()
    if not Minimap or minimapButton then return end
    local b = CreateFrame("Button", "InDemandWeeklyMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(20, 20)
    bg:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -5)
    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture(ICON_PATH)
    icon:SetTexCoord(0.06, 0.94, 0.06, 0.94)
    icon:SetSize(18, 18)
    icon:SetPoint("TOPLEFT", b, "TOPLEFT", 7, -6)
    b.icon = icon
    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    b:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            panel.tab = "all"; Refresh(true)
        else
            TogglePanel()
        end
    end)
    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = Minimap:GetEffectiveScale()
            if mx and cx then
                db.minimapAngle = math.deg(math.atan2(cy / scale - my, cx / scale - mx)) % 360
                PositionMinimapButton()
            end
        end)
    end)
    b:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(ADDON_TITLE, ACCENT[1], ACCENT[2], ACCENT[3])
        local q, fromLog = ShownQuest()
        if q then
            GameTooltip:AddLine((fromLog and "Your quest: " or "This week: ") .. QuestTitle(q)
                .. (QuestDone(q) and Color(GOOD, "  (turned in)") or ""), 1, 1, 1)
            for _, item in ipairs(WeekItems(q)) do
                local d, zone = ItemSource(item)
                GameTooltip:AddDoubleLine("  " .. item.name, d and d.name or zone or "?", 0.8, 0.8, 0.8, TEXT_DIM[1], TEXT_DIM[2], TEXT_DIM[3])
            end
        else
            GameTooltip:AddLine("This week's set isn't known yet.", TEXT_DIM[1], TEXT_DIM[2], TEXT_DIM[3])
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Left-click: this week", 1, 1, 1)
        GameTooltip:AddLine("Right-click: all level 50+ dungeons", 1, 1, 1)
        GameTooltip:AddLine("Drag: move this button", TEXT_DIM[1], TEXT_DIM[2], TEXT_DIM[3])
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    minimapButton = b
end

UpdateMinimapButton = function()
    if not minimapButton then return end
    if db.showMinimap then PositionMinimapButton(); minimapButton:Show() else minimapButton:Hide() end
end

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
local function PrintWeek()
    local q, fromLog, w = ShownQuest()
    if not q then
        Print("this week's set isn't known yet. Visit " .. PIX_NAME .. " in Booty Bay.")
        return
    end
    Print((fromLog and "your quest: " or "this week: ") .. Color(ACCENT, QuestTitle(q)) .. (QuestDone(q) and Color(GOOD, " (turned in)") or ""))
    if fromLog and w and w.quest ~= q then
        print("   (from an earlier week; this week Pix offers " .. QuestTitle(w.quest) .. ")")
    end
    for _, item in ipairs(WeekItems(q)) do
        local d, zone, confirmed = ItemSource(item)
        print("   " .. item.name .. " - " .. (d and ((d.boss or "last boss") .. ", " .. d.name) or zone or "dungeon not known")
            .. ((d or zone) and not confirmed and " (guess)" or ""))
    end
end

local function Help()
    Print("commands:")
    print("   /idw - show or hide the panel")
    print("   /idw week - print this week's set and its dungeons")
    print("   /idw dungeons - every dungeon of level 50 and up")
    print("   /idw find - search Looking For Group for this week's dungeons")
    print("   /idw list - list yourself or your group for this week's dungeons")
    print("   /idw filter - show or hide the Weekly Dungeon Filter beside Looking For Group")
    print("   /idw next - show your next In Demand quest, if you hold more than one")
    print("   /idw set 1-4 - say which set it is yourself (1 Blackrock, 2 Dire Maul, 3 and 4 the others)")
    print("   /idw share - tell your guild and group which set is up")
    print("   /idw forget - forget this week's set")
    print("   /idw minimap - show or hide the minimap button")
end

SLASH_INDEMANDWEEKLY1 = "/idw"
SLASH_INDEMANDWEEKLY2 = "/indemand"
SlashCmdList.INDEMANDWEEKLY = function(msg)
    if not initialized then Print("still loading, try again in a moment."); return end
    local cmd, arg = string.lower(strtrim(msg or "")):match("^(%S*)%s*(.-)$")
    if cmd == "" then
        TogglePanel()
    elseif cmd == "week" then
        PrintWeek()
    elseif cmd == "dungeons" or cmd == "all" then
        panel.tab = "all"; Refresh(true)
        local names = {}
        for _, d in ipairs(DUNGEONS) do names[#names + 1] = d.name .. " (" .. d.levels .. ")" end
        Print("level 50+ dungeons: " .. table.concat(names, ", ") .. ".")
    elseif cmd == "find" or cmd == "search" then
        if Finder.Search() then Print("searching Looking For Group for this week's dungeons.") end
    elseif cmd == "set" then
        local n = tonumber(arg)
        local s = n and SETS[n]
        if not s then Print("type /idw set 1, 2, 3 or 4."); return end
        db.week = nil
        SetWeek(s.quest, "manual")
        Print("this week's set is now " .. Color(ACCENT, QuestTitle(s.quest)) .. ".")
        Refresh(true)
    elseif cmd == "next" then
        if #LogQuests() > 1 then NextLogQuest(); PrintWeek() else Print("you hold one In Demand quest or none.") end
    elseif cmd == "list" then
        Finder.List()
    elseif cmd == "share" then
        lastSent = {}
        Comms.Announce()
        Print(CurrentWeek() and "shared with your guild and group." or "nothing to share yet.")
    elseif cmd == "forget" or cmd == "reset" then
        db.week = nil
        Print("forgot this week's set.")
        Refresh()
    elseif cmd == "filter" or cmd == "card" then
        db.showCard = not db.showCard
        Finder.UpdateCard(true)
        Print(db.showCard and "Weekly Dungeon Filter shown beside Looking For Group."
            or "Weekly Dungeon Filter hidden. Type /idw filter to bring it back.")
    elseif cmd == "minimap" then
        db.showMinimap = not db.showMinimap
        UpdateMinimapButton()
        Print(db.showMinimap and "minimap button shown." or "minimap button hidden. Type /idw minimap to bring it back.")
    else
        Help()
    end
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local events = CreateFrame("Frame")

local function TryRegister(event) pcall(events.RegisterEvent, events, event) end

local function Initialize()
    Sanitize()
    CreatePanel()
    CreateSettingsPage()
    CreateMinimapButton()
    UpdateMinimapButton()
    if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
        pcall(C_ChatInfo.RegisterAddonMessagePrefix, PREFIX)
    end
    for _, e in ipairs({ "QUEST_ACCEPTED", "QUEST_TURNED_IN", "QUEST_LOG_UPDATE", "GOSSIP_SHOW", "QUEST_GREETING",
        "QUEST_DETAIL", "CHAT_MSG_LOOT", "BAG_UPDATE_DELAYED", "ENCOUNTER_END", "CHAT_MSG_ADDON",
        "GROUP_ROSTER_UPDATE", "ADDON_LOADED", "PLAYER_ENTERING_WORLD", "LFG_LIST_SEARCH_RESULTS_RECEIVED",
        "LFG_LIST_SEARCH_RESULT_UPDATED", "LFG_LIST_ACTIVE_ENTRY_UPDATE", "ADDON_ACTION_BLOCKED",
        "ADDON_ACTION_FORBIDDEN" }) do
        TryRegister(e)
    end
    initialized = true
    Finder.Attach()
    for itemID in pairs(SET_BY_ITEM) do bagCounts[itemID] = ItemCount(itemID) end
    C_Timer.NewTicker(60, function() Safe("background search", Finder.AutoSearch) end)
    -- The quest log fills in a moment after login.
    C_Timer.After(3, function()
        Safe("login", function()
            ScanQuestLog()
            Comms.Ask("GUILD")
            if not db.welcomed then
                db.welcomed = true
                Print("type /idw to see this week's In Demand set. Open Looking For Group for the Weekly Dungeon Filter.")
            end
            Refresh()
        end)
    end)
end

local refreshPending, checkPending = false, false
local function RefreshSoon()
    if refreshPending then return end
    refreshPending = true
    C_Timer.After(0.3, function() refreshPending = false; Safe("refresh", Refresh) end)
end

local handlers = {
    QUEST_ACCEPTED = function(a, b) OnQuestAccepted(b or a) end,
    QUEST_TURNED_IN = function(questID)
        if not (SET_BY_QUEST[questID] or db.unknownSets[questID]) then return end
        if not TakenEarlier(questID) then SetWeek(questID, "log") end
        RefreshSoon()
    end,
    QUEST_LOG_UPDATE = function() RefreshSoon() end,
    GOSSIP_SHOW = function() ScanGossip(); RefreshSoon() end,
    QUEST_GREETING = function() ScanQuestGreeting(); RefreshSoon() end,
    QUEST_DETAIL = function() ScanQuestDetail(); RefreshSoon() end,
    CHAT_MSG_LOOT = function(msg) OnLootMessage(msg) end,
    BAG_UPDATE_DELAYED = function() CheckBags(); RefreshSoon() end,
    ENCOUNTER_END = function(_, name, _, _, success)
        if success == 1 and type(name) == "string" and not IsSecret(name) then
            lastBoss, lastBossAt = name, GetTime()
        end
    end,
    CHAT_MSG_ADDON = function(...) Comms.OnMessage(...) end,
    GROUP_ROSTER_UPDATE = function() Comms.Ask("PARTY"); Comms.Announce("PARTY"); RefreshSoon() end,
    LFG_LIST_SEARCH_RESULTS_RECEIVED = function()
        C_Timer.After(0.5, function() Safe("new groups", Finder.CheckResults) end)
    end,
    LFG_LIST_SEARCH_RESULT_UPDATED = function()
        if checkPending then return end
        checkPending = true
        C_Timer.After(2, function() checkPending = false; Safe("new groups", Finder.CheckResults) end)
    end,
    LFG_LIST_ACTIVE_ENTRY_UPDATE = function() RefreshSoon() end,
    ADDON_ACTION_BLOCKED = function(addon) Finder.OnBlocked(addon) end,
    ADDON_ACTION_FORBIDDEN = function(addon) Finder.OnBlocked(addon) end,
    ADDON_LOADED = function(name)
        if name == "Blizzard_GroupFinder_VanillaStyle" or LFGBrowseFrame then Finder.Attach() end
    end,
    PLAYER_ENTERING_WORLD = function() CheckBags() end,
}

events:SetScript("OnEvent", function(_, event, ...)
    if event == "PLAYER_LOGIN" then
        local ok, err = pcall(Initialize)
        if not ok then Print("failed to load: " .. tostring(err)) end
        return
    end
    if not initialized then return end
    local h = handlers[event]
    if h then Safe(event, h, ...) end
end)
events:RegisterEvent("PLAYER_LOGIN")
