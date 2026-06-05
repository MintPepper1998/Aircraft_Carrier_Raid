local isRaidActive = false
local lastRaidTime = 0
local lootedContainers = {}
local safeLooted = false

lib.callback.register('qbx_carrier_raid:server:startRaid', function(source)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    local currentTime = os.time() * 1000
    
    if isRaidActive then return false end
    if (currentTime - lastRaidTime) < Config.RaidCooldown then return false end
    
    -- Check and remove money
    if Player.Functions.GetMoney('cash') >= Config.StartCost then
        Player.Functions.RemoveMoney('cash', Config.StartCost, "carrier-raid-start")
    elseif Player.Functions.GetMoney('bank') >= Config.StartCost then
        Player.Functions.RemoveMoney('bank', Config.StartCost, "carrier-raid-start")
    else
        return false -- Not enough money
    end
    
    isRaidActive = true
    lootedContainers = {}
    safeLooted = false
    
    TriggerClientEvent('qbx_carrier_raid:client:syncState', -1, isRaidActive)
    
    -- Announce to server (optional)
    -- TriggerClientEvent('chat:addMessage', -1, { args = { "System", "An attack on the aircraft carrier has begun!" }})
    
    return true
end)

local function checkRaidComplete()
    local allContainersLooted = true
    for _, container in ipairs(Config.Containers) do
        if not lootedContainers[container.id] then
            allContainersLooted = false
            break
        end
    end
    
    if allContainersLooted and safeLooted then
        isRaidActive = false
        lastRaidTime = os.time() * 1000
        TriggerClientEvent('qbx_carrier_raid:client:syncState', -1, isRaidActive)
        -- Announce completion
        -- TriggerClientEvent('chat:addMessage', -1, { args = { "System", "The aircraft carrier raid has been completed." }})
    end
end

RegisterNetEvent('qbx_carrier_raid:server:lootContainer', function(containerId)
    local src = source
    if not isRaidActive then return end
    if lootedContainers[containerId] then
        TriggerClientEvent('ox_lib:notify', src, {title = 'Empty', description = 'This container is already empty.', type = 'error'})
        return
    end
    
    lootedContainers[containerId] = true
    
    -- Give loot using qbx_core
    local Player = exports.qbx_core:GetPlayer(src)
    
    if containerId == "container_3" then
        -- Random weapon logic for container 3
        local randomWep = Config.LootPool.container_3[math.random(1, #Config.LootPool.container_3)]
        Player.Functions.AddItem(randomWep, 1)
        TriggerClientEvent('ox_lib:notify', src, {title = 'Looted', description = 'You found: ' .. randomWep, type = 'success'})
    else
        for _, loot in ipairs(Config.LootPool[containerId]) do
            Player.Functions.AddItem(loot.item, loot.amount)
            TriggerClientEvent('ox_lib:notify', src, {title = 'Looted', description = 'You found: ' .. loot.item .. ' x' .. loot.amount, type = 'success'})
        end
    end
    
    checkRaidComplete()
end)

RegisterNetEvent('qbx_carrier_raid:server:setComputerHacked', function()
    -- Start the 1 hour cooldown now that the hack is complete
    lastRaidTime = os.time() * 1000
end)

RegisterNetEvent('qbx_carrier_raid:server:lootSafe', function()
    local src = source
    if not isRaidActive then return end
    if safeLooted then
        TriggerClientEvent('ox_lib:notify', src, {title = 'Empty', description = 'The safe is already empty.', type = 'error'})
        return
    end
    
    safeLooted = true
    
    local Player = exports.qbx_core:GetPlayer(src)
    Player.Functions.AddMoney('cash', Config.LootPool.safe.moneyAmount, "carrier-raid-safe")
    TriggerClientEvent('ox_lib:notify', src, {title = 'Looted', description = 'You found $'..Config.LootPool.safe.moneyAmount, type = 'success'})
    
    checkRaidComplete()
end)

lib.callback.register('qbx_carrier_raid:server:hasTrojanUSB', function(source)
    local src = source
    local Player = exports.qbx_core:GetPlayer(src)
    local item = Player.Functions.GetItemByName("trojan_usb")
    return item ~= nil
end)
