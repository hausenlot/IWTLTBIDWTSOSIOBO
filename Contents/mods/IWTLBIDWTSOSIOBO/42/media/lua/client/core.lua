require "ISUI/ISInventoryPane"

local WATCH_LIST_KEY = "LootThisWatchList"
local watchList = { ["Base.SheetMetal"] = true }
local HIGHLIGHT_COLOR = { r = 1.0, g = 0.65, b = 0.1 }
local refreshContainer = ISInventoryPane.refreshContainer
local renderDetails = ISInventoryPane.renderdetails

local function initializeWatchList()
    local data = ModData.getOrCreate(WATCH_LIST_KEY)
    if data.items == nil then
        data.items = watchList
    end
    watchList = data.items
end

Events.OnInitGlobalModData.Add(initializeWatchList)

local function toggleWatchedItem(_, fullType, item)
    initializeWatchList()
    if watchList[fullType] then
        watchList[fullType] = nil
    else
        watchList[fullType] = true
    end
    local container = item and item:getContainer()
    if container then
        container:setDrawDirty(true)
    end
end

local function addWatchListContextOptions(playerNum, context, items)
    local itemsByType = {}
    local fullTypes = {}

    for _, entry in ipairs(items) do
        if instanceof(entry, "InventoryItem") then
            local fullType = entry:getFullType()
            if itemsByType[fullType] == nil then
                itemsByType[fullType] = entry
                table.insert(fullTypes, fullType)
            end
        elseif type(entry) == "table" and entry.items then
            for _, item in ipairs(entry.items) do
                local fullType = item:getFullType()
                if itemsByType[fullType] == nil then
                    itemsByType[fullType] = item
                    table.insert(fullTypes, fullType)
                end
            end
        end
    end

    initializeWatchList()
    for _, fullType in ipairs(fullTypes) do
        local item = itemsByType[fullType]
        local label
        if watchList[fullType] then
            label = "Remove from Loot This"
        else
            label = "Add to Loot This"
        end
        if #fullTypes > 1 then
            label = label .. ": " .. item:getDisplayName()
        end
        context:addOption(label, nil, toggleWatchedItem, fullType, item)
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
