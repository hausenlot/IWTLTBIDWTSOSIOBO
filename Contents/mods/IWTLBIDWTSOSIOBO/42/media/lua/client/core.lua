require "ISUI/ISInventoryPane"

local WATCH_LIST_FILE = "watchlist.txt"
local HIGHLIGHT_COLOR = { r = 1.0, g = 0.65, b = 0.1 }
local refreshContainer = ISInventoryPane.refreshContainer
local renderDetails = ISInventoryPane.renderdetails

local watchList = {}
local watchListLoaded = false

local function loadWatchList()
    if watchListLoaded then return end

    local storage = getModStorage()
    if not storage then return end

    if storage:exists(WATCH_LIST_FILE) then
        local reader = storage:reader(WATCH_LIST_FILE)
        if not reader then return end

        local line = reader:readLine()
        while line do
            line = line:gsub("%s+", "")
            if line ~= "" then
                watchList[line] = true
            end
            line = reader:readLine()
        end
        reader:close()
    end

    watchListLoaded = true
end

local function saveWatchList()
    if not watchListLoaded then return end

    local storage = getModStorage()
    local writer = storage and storage:writer(WATCH_LIST_FILE)
    if not writer then return end

    for key in pairs(watchList) do
        writer:write(key .. "\n")
    end
    writer:close()
end

Events.OnGameStart.Add(loadWatchList)

local function setWatched(_, selected, watched)
    loadWatchList()
    for _, item in ipairs(selected) do
        watchList[item:getFullType()] = watched

        local container = item:getContainer()
        if container then
            container:setDrawDirty(true)
        end
    end
    saveWatchList()
end

local function addWatchListContextOptions(playerNum, context, items)
    local selected = {}
    for _, entry in ipairs(items) do
        if instanceof(entry, "InventoryItem") then
            table.insert(selected, entry)
        elseif type(entry) == "table" and entry.items then
            for _, item in ipairs(entry.items) do
                table.insert(selected, item)
            end
        end
    end

    loadWatchList()
    local canAdd = false
    local canRemove = false
    for _, item in ipairs(selected) do
        if watchList[item:getFullType()] then
            canRemove = true
        else
            canAdd = true
        end
    end
    
    if canAdd then
        context:addOption("Add to Loot This", nil, setWatched, selected, true)
    end
    if canRemove then
        context:addOption("Remove from Loot This", nil, setWatched, selected, nil)
    end
end

Events.OnFillInventoryObjectContextMenu.Add(addWatchListContextOptions)

function ISInventoryPane:refreshContainer(...)
    refreshContainer(self, ...)

    local watchedEntries = {}
    local watchedGroups = {}
    local otherGroups = {}

    for _, group in ipairs(self.itemslist) do
        local groupWatched = false
        for _, item in ipairs(group.items) do
            if watchList[item:getFullType()] then
                watchedEntries[item] = true
                groupWatched = true
            end
        end

        if groupWatched then
            watchedEntries[group] = true
            table.insert(watchedGroups, group)
        else
            table.insert(otherGroups, group)
        end
    end

    self.lootThisWatchedEntries = watchedEntries

    if #watchedGroups > 0 then
        table.wipe(self.itemslist)
        for _, group in ipairs(watchedGroups) do
            table.insert(self.itemslist, group)
        end
        for _, group in ipairs(otherGroups) do
            table.insert(self.itemslist, group)
        end
    end
end

function ISInventoryPane:renderdetails(doDragged)
    renderDetails(self, doDragged)

    if doDragged then
        return
    end

    local watchedEntries = self.lootThisWatchedEntries
    if not watchedEntries then
        return
    end

    local yScroll = self:getYScroll()
    local firstIndex = math.max(1, math.floor(-yScroll / self.itemHgt) + 1)
    local lastIndex = math.min(#self.items, math.ceil((self.height - self.headerHgt - yScroll) / self.itemHgt))

    for index = firstIndex, lastIndex do
        local entry = self.items[index]
        if watchedEntries[entry] then
            local rowTop = self.headerHgt + (index - 1) * self.itemHgt + yScroll
            local top = math.max(self.headerHgt, rowTop)
            local bottom = math.min(self.height, rowTop + self.itemHgt)
            self:drawRect(0, top, 4, bottom - top, 0.95, HIGHLIGHT_COLOR.r, HIGHLIGHT_COLOR.g, HIGHLIGHT_COLOR.b)
        end
    end
end
