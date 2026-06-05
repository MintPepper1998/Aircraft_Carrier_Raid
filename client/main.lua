local activeNPCs = {}
local isRaidActive = false
local computerHacked = false
local nextSpawnTime = 0

-- Setup Relationship Group
CreateThread(function()
    AddRelationshipGroup("carrier_guards")
    SetRelationshipBetweenGroups(0, GetHashKey("carrier_guards"), GetHashKey("carrier_guards"))
    SetRelationshipBetweenGroups(5, GetHashKey("carrier_guards"), GetHashKey("PLAYER"))
    SetRelationshipBetweenGroups(5, GetHashKey("PLAYER"), GetHashKey("carrier_guards"))
end)

-- Spawn the starter ped
CreateThread(function()
    lib.requestModel(Config.StartPed.model)
    local ped = CreatePed(4, Config.StartPed.model, Config.StartPed.coords.x, Config.StartPed.coords.y, Config.StartPed.coords.z - 1.0, Config.StartPed.coords.w, false, true)
    FreezeEntityPosition(ped, true)
    SetEntityInvincible(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    
    exports.ox_target:addLocalEntity(ped, {
        {
            name = 'start_carrier_raid',
            icon = 'fa-solid fa-skull',
            label = 'Start Aircraft Carrier Raid ($'..Config.StartCost..')',
            onSelect = function()
                lib.callback('qbx_carrier_raid:server:startRaid', false, function(success)
                    if success then
                        lib.notify({
                            title = 'Raid Started', 
                            description = 'You have paid $'..Config.StartCost..'.\nInstructions: Loot the 4 containers, hack the laptop in the captain\'s cabin to unlock the cabinet, and clear the loot!', 
                            type = 'success',
                            duration = 10000
                        })
                        SetNewWaypoint(Config.CarrierCenter.x, Config.CarrierCenter.y)
                    else
                        lib.notify({title = 'Cannot Start Raid', description = 'You lack the funds, or the raid is on cooldown/active.', type = 'error'})
                    end
                end)
            end,
            canInteract = function(entity, distance, coords, name, bone)
                return not isRaidActive
            end
        }
    })
end)

-- Ambient Perimeter Defense & NPC Spawner
CreateThread(function()
    while true do
        Wait(2000)
        local ped = cache.ped
        local pos = GetEntityCoords(ped)
        local dist = #(pos - Config.CarrierCenter)
        
        -- If player is near the carrier (either raid active or ambient defense)
        if dist < Config.CarrierRadius and not computerHacked then
            -- Clean up dead NPCs from the list
            for i = #activeNPCs, 1, -1 do
                if IsEntityDead(activeNPCs[i]) then
                    table.remove(activeNPCs, i)
                end
            end
            
            -- Spawn new NPCs if under limit and cooldown is over
            if #activeNPCs < Config.MaxNPCs and GetGameTimer() >= nextSpawnTime then
                local spawnCount = Config.MaxNPCs - #activeNPCs
                
                if spawnCount >= 10 then
                    spawnCount = 10
                    nextSpawnTime = GetGameTimer() + (5 * 60 * 1000) -- 5 min cooldown
                elseif spawnCount > 0 then
                    nextSpawnTime = GetGameTimer() + (2 * 60 * 1000) -- 2 min cooldown
                end
                
                local rpgAlive = false
                for _, ped in ipairs(activeNPCs) do
                    if GetSelectedPedWeapon(ped) == `WEAPON_RPG` then
                        rpgAlive = true
                        break
                    end
                end
                
                for i = 1, spawnCount do
                    local spawnPoint = Config.NPCSpawns[math.random(1, #Config.NPCSpawns)]
                    
                    local model = Config.NPCModels[math.random(1, #Config.NPCModels)]
                    local weapon = Config.NPCWeapons[math.random(1, #Config.NPCWeapons)]
                    
                    if not rpgAlive and i == 1 then
                        weapon = `WEAPON_RPG`
                        rpgAlive = true
                    end
                    
                    lib.requestModel(model)
                    local npc = CreatePed(4, model, spawnPoint.x, spawnPoint.y, spawnPoint.z, 0.0, true, true)
                    
                    SetPedRelationshipGroupHash(npc, GetHashKey("carrier_guards"))
                    SetPedArmour(npc, Config.NPCArmor)
                    SetEntityMaxHealth(npc, Config.NPCHc)
                    SetEntityHealth(npc, Config.NPCHc)
                    GiveWeaponToPed(npc, weapon, 500, false, true)
                    
                    -- Make NPC hostile to players
                    SetPedCombatAttributes(npc, 46, true)
                    SetPedCombatAbility(npc, 100)
                    SetPedCombatMovement(npc, 2)
                    SetPedCombatRange(npc, 2)
                    
                    -- Target the player
                    TaskCombatPed(npc, cache.ped, 0, 16)
                    
                    table.insert(activeNPCs, npc)
                end
            end
        else
            -- If player leaves the area, wait longer
            Wait(5000)
        end
    end
end)

-- Setup ox_target for Loot Containers
CreateThread(function()
    for i, container in ipairs(Config.Containers) do
        exports.ox_target:addBoxZone({
            coords = container.coords,
            size = container.size,
            rotation = 0,
            debug = false,
            options = {
                {
                    name = 'loot_' .. container.id,
                    icon = 'fa-solid fa-box',
                    label = 'Search ' .. container.label,
                    onSelect = function()
                        if not isRaidActive then
                            lib.notify({title = 'Error', description = 'You must start the raid first.', type = 'error'})
                            return
                        end
                        if lib.progressCircle({
                            duration = 5000,
                            position = 'bottom',
                            useWhileDead = false,
                            canCancel = true,
                            disable = { move = true, combat = true },
                            anim = {
                                dict = 'amb@prop_human_bum_bin@idle_b',
                                clip = 'idle_d'
                            }
                        }) then
                            TriggerServerEvent('qbx_carrier_raid:server:lootContainer', container.id)
                        end
                    end
                }
            }
        })
    end
    
    -- Computer Target
    exports.ox_target:addBoxZone({
        coords = Config.Computer.coords,
        size = Config.Computer.size,
        rotation = 0,
        options = {
            {
                name = 'hack_computer',
                icon = 'fa-solid fa-laptop-code',
                label = 'Hack Terminal (Requires Trojan USB)',
                onSelect = function()
                    if not isRaidActive then return end
                    
                    lib.callback('qbx_carrier_raid:server:hasTrojanUSB', false, function(hasItem)
                        if not hasItem then
                            lib.notify({title = 'Missing Item', description = 'You need a trojan_usb to hack this.', type = 'error'})
                            return
                        end
                        
                        -- Play hacking animation
                        TaskStartScenarioInPlace(cache.ped, "WORLD_HUMAN_STAND_MOBILE", 0, true)
                        
                        -- Try ps-ui Scrambler first, fallback to ox_lib skillCheck
                        local hasPsUi = GetResourceState('ps-ui') == 'started'
                        
                        if hasPsUi then
                            exports['ps-ui']:Scrambler(function(success)
                                ClearPedTasks(cache.ped)
                                if success then
                                    computerHacked = true
                                    TriggerServerEvent('qbx_carrier_raid:server:setComputerHacked')
                                    lib.notify({title = 'Hack Successful', description = 'Captain\'s cabinet unlocked. All spawning ceased.', type = 'success'})
                                else
                                    lib.notify({title = 'Hack Failed', description = 'You failed to breach the system.', type = 'error'})
                                end
                            end, "numeric", 30, 0)
                        else
                            -- Fallback: ox_lib skillCheck (3 rounds, medium difficulty)
                            local success = lib.skillCheck({'medium', 'medium', 'hard'}, {'w', 'a', 's', 'd'})
                            ClearPedTasks(cache.ped)
                            if success then
                                computerHacked = true
                                TriggerServerEvent('qbx_carrier_raid:server:setComputerHacked')
                                lib.notify({title = 'Hack Successful', description = 'Captain\'s cabinet unlocked. All spawning ceased.', type = 'success'})
                            else
                                lib.notify({title = 'Hack Failed', description = 'You failed to breach the system.', type = 'error'})
                            end
                        end
                    end)
                end
            }
        }
    })
    
    -- Safe Target
    exports.ox_target:addBoxZone({
        coords = Config.Safe.coords,
        size = Config.Safe.size,
        rotation = 0,
        options = {
            {
                name = 'loot_safe',
                icon = 'fa-solid fa-vault',
                label = 'Open Captain\'s Safe',
                onSelect = function()
                    if not isRaidActive then return end
                    if not computerHacked then
                        lib.notify({title = 'Locked', description = 'You need to hack the terminal first.', type = 'error'})
                        return
                    end
                    if lib.progressCircle({
                        duration = 10000,
                        position = 'bottom',
                        useWhileDead = false,
                        canCancel = true,
                        disable = { move = true, combat = true },
                        anim = {
                            dict = 'amb@prop_human_bum_bin@idle_b',
                            clip = 'idle_d'
                        }
                    }) then
                        TriggerServerEvent('qbx_carrier_raid:server:lootSafe')
                    end
                end
            }
        }
    })
end)

-- Sync active state from server
RegisterNetEvent('qbx_carrier_raid:client:syncState', function(state)
    isRaidActive = state
    if not isRaidActive then
        computerHacked = false
    end
end)
