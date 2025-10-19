local activeRoadworks = {}
local roadworkIdCounter = 0

-- Generate a unique ID
local function generateRoadworkId()
    roadworkIdCounter = roadworkIdCounter + 1
    return roadworkIdCounter
end

-- Spawn a random roadwork event
local function spawnRoadwork()
    if #activeRoadworks >= Config.MaxActiveRoadworks then
        return
    end
    
    local availableLocations = {}
    for i, location in ipairs(Config.RoadworkLocations) do
        local isActive = false
        for _, roadwork in pairs(activeRoadworks) do
            if roadwork.locationIndex == i then
                isActive = true
                break
            end
        end
        if not isActive then
            table.insert(availableLocations, {index = i, data = location})
        end
    end
    
    if #availableLocations == 0 then
        return
    end
    
    local selected = availableLocations[math.random(#availableLocations)]
    local id = generateRoadworkId()
    
    activeRoadworks[id] = {
        id = id,
        locationIndex = selected.index,
        coords = vector3(selected.data.x, selected.data.y, selected.data.z),
        heading = selected.data.heading,
        width = selected.data.width,
        timestamp = os.time()
    }
    
    TriggerClientEvent('roadworks:sync', -1, activeRoadworks)
    print(('[Roadworks] Spawned roadwork #%d at location %d'):format(id, selected.index))
end

-- Remove a roadwork
local function removeRoadwork(id)
    if activeRoadworks[id] then
        activeRoadworks[id] = nil
        TriggerClientEvent('roadworks:sync', -1, activeRoadworks)
        print(('[Roadworks] Removed roadwork #%d'):format(id))
    end
end

-- Initialization on server start
CreateThread(function()
    Wait(5000) 
    
    -- Spawn initial roadworks
    for i = 1, math.min(2, Config.MaxActiveRoadworks) do
        spawnRoadwork()
        Wait(100)
    end
    
    -- Auto-spawn loop
    while true do
        Wait(Config.SpawnInterval)
        spawnRoadwork()
    end
end)

-- Sync to newly connected players
RegisterNetEvent('roadworks:requestSync', function()
    local source = source
    TriggerClientEvent('roadworks:sync', source, activeRoadworks)
end)

-- Handle roadwork clearing start
RegisterNetEvent('roadworks:startClear', function(roadworkId)
    local source = source
    local roadwork = activeRoadworks[roadworkId]
    
    if not roadwork then
        return
    end
    
    -- Verify player is close enough
    local playerPed = GetPlayerPed(source)
    local playerCoords = GetEntityCoords(playerPed)
    local distance = #(playerCoords - roadwork.coords)
    
    if distance > 10.0 then
        TriggerClientEvent('ox_lib:notify', source, {
            type = 'error',
            description = 'You are too far from the roadwork site'
        })
        return
    end
    
    TriggerClientEvent('roadworks:clearProgress', source, roadworkId)
end)

RegisterNetEvent('roadworks:completeClear', function(roadworkId)
    local source = source
    removeRoadwork(roadworkId)
    TriggerClientEvent('ox_lib:notify', source, {
        type = 'success',
        description = 'Roadwork cleared successfully'
    })
end)

-- Admin command to spawn roadwork
RegisterCommand('spawnroadwork', function(source, args, rawCommand)
    if source == 0 then
        spawnRoadwork()
        print('[Roadworks] Manually spawned roadwork')
    end
end, true)

RegisterCommand('clearallroadworks', function(source, args, rawCommand)
    if source == 0 then
        activeRoadworks = {}
        TriggerClientEvent('roadworks:sync', -1, activeRoadworks)
        print('[Roadworks] Cleared all roadworks')
    end
end, true)