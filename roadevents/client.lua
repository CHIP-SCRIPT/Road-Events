local activeRoadworks = {}
local spawnedObjects = {}
local blockedNodes = {}
local nearbyRoadwork = nil
local isClearing = false
local PlayerJob = nil

-- Check for emergency job
local function hasEmergencyJob()
    if not PlayerJob then return false end
    for _, job in ipairs(Config.EmergencyJobs) do
        if PlayerJob == job then
            return true
        end
    end
    return false
end

-- Request job data (ESX/QBCore)
CreateThread(function()
    if GetResourceState('es_extended') == 'started' then
        ESX = exports['es_extended']:getSharedObject()
        while not ESX.IsPlayerLoaded() do Wait(100) end
        local playerData = ESX.GetPlayerData()
        PlayerJob = playerData.job.name

        RegisterNetEvent('esx:setJob', function(job)
            PlayerJob = job.name
        end)
    end

    if GetResourceState('qb-core') == 'started' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local PlayerData = QBCore.Functions.GetPlayerData()
        PlayerJob = PlayerData.job.name

        RegisterNetEvent('QBCore:Client:OnJobUpdate', function(JobInfo)
            PlayerJob = JobInfo.name
        end)
    end
end)

-- Load models
local function loadModel(model)
    RequestModel(model)
    local timeout = 0
    while not HasModelLoaded(model) and timeout < 200 do
        Wait(10)
        timeout = timeout + 1
    end
    return HasModelLoaded(model)
end

-- Spawn roadwork objects
local function spawnRoadworkObjects(roadwork)
    local id = roadwork.id
    spawnedObjects[id] = {}
    local coords = roadwork.coords
    local heading = roadwork.heading

    loadModel(Config.RoadworkProps.cones.model)
    for _, machinery in ipairs(Config.RoadworkProps.machinery) do
        loadModel(machinery.model)
    end

    -- Cones
    for _, offset in ipairs(Config.RoadworkProps.cones.positions) do
        local x = coords.x + (offset.x * math.cos(math.rad(heading))) - (offset.y * math.sin(math.rad(heading)))
        local y = coords.y + (offset.x * math.sin(math.rad(heading))) + (offset.y * math.cos(math.rad(heading)))
        local z = coords.z + offset.z
        local obj = CreateObject(Config.RoadworkProps.cones.model, x, y, z, false, false, false)
        SetEntityHeading(obj, heading)
        FreezeEntityPosition(obj, true)
        table.insert(spawnedObjects[id], obj)
    end

    -- Machinery
    for _, machinery in ipairs(Config.RoadworkProps.machinery) do
        local x = coords.x + (machinery.x * math.cos(math.rad(heading))) - (machinery.y * math.sin(math.rad(heading)))
        local y = coords.y + (machinery.x * math.sin(math.rad(heading))) + (machinery.y * math.cos(math.rad(heading)))
        local z = coords.z + machinery.z
        local obj = CreateObject(machinery.model, x, y, z, false, false, false)
        SetEntityHeading(obj, heading)
        FreezeEntityPosition(obj, true)
        table.insert(spawnedObjects[id], obj)
    end

    blockedNodes[id] = AddRoadNodeSpeedZone(coords.x, coords.y, coords.z, roadwork.width, 0.0, false)
end

-- Remove roadwork objects
local function removeRoadworkObjects(id)
    if spawnedObjects[id] then
        for _, obj in ipairs(spawnedObjects[id]) do
            if DoesEntityExist(obj) then DeleteObject(obj) end
        end
        spawnedObjects[id] = nil
    end

    if blockedNodes[id] then
        RemoveRoadNodeSpeedZone(blockedNodes[id])
        blockedNodes[id] = nil
    end
end

-- Sync roadworks from server
RegisterNetEvent('roadworks:sync', function(roadworks)
    for id, _ in pairs(activeRoadworks) do
        if not roadworks[id] then removeRoadworkObjects(id) end
    end
    for id, roadwork in pairs(roadworks) do
        if not activeRoadworks[id] then spawnRoadworkObjects(roadwork) end
    end
    activeRoadworks = roadworks
end)

-- Update loop for nearby roadworks
CreateThread(function()
    TriggerServerEvent('roadworks:requestSync')
    while true do
        Wait(Config.UpdateInterval)
        local playerCoords = GetEntityCoords(PlayerPedId())
        local closestRoadwork, closestDistance = nil, 10.0
        for id, roadwork in pairs(activeRoadworks) do
            local distance = #(playerCoords - roadwork.coords)
            if distance < closestDistance then
                closestRoadwork = id
                closestDistance = distance
            end
        end
        nearbyRoadwork = closestRoadwork
    end
end)

-- Open Tablet Command
RegisterCommand('roadstablet', function()
    print('[Roadworks] Opening tablet...')

    local roadworkData = {}
    for id, roadwork in pairs(activeRoadworks) do
        table.insert(roadworkData, {
            id = id,
            x = roadwork.coords.x,
            y = roadwork.coords.y,
            z = roadwork.coords.z
        })
    end

    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(false)
    SendNUIMessage({
        action = 'openTablet',
        roadworks = roadworkData
    })
end, false)

-- Close Tablet Callback
RegisterNUICallback('closeTablet', function(_, cb)
    print('[Roadworks] Closing tablet')
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    cb('ok')
end)

-- Set Waypoint Callback
RegisterNUICallback('setWaypoint', function(data, cb)
    SetNewWaypoint(data.x, data.y)
    if lib and lib.notify then
        lib.notify({
            type = 'success',
            description = ('Waypoint set to roadwork #%s'):format(data.id)
        })
    else
        print(('Waypoint set to roadwork #%s'):format(data.id))
    end
    cb('ok')
end)

-- Clear Roadwork Command
RegisterCommand('roadeventclear', function()
    if isClearing then
        lib.notify({ type = 'error', description = 'Already clearing a roadwork site' })
        return
    end
    if not nearbyRoadwork then
        lib.notify({ type = 'error', description = 'No roadwork site nearby' })
        return
    end
    TriggerServerEvent('roadworks:startClear', nearbyRoadwork)
end, false)

-- Progress UI
RegisterNetEvent('roadworks:clearProgress', function(roadworkId)
    isClearing = true
    if lib.progressCircle({
        duration = Config.ClearTime,
        label = 'Clearing roadwork site...',
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'amb@world_human_hammering@male@base', clip = 'base' }
    }) then
        TriggerServerEvent('roadworks:completeClear', roadworkId)
    else
        lib.notify({ type = 'error', description = 'Roadwork clearing cancelled' })
    end
    isClearing = false
end)

-- Manual focus reset command
RegisterCommand('fixfocus', function()
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
    print('[Roadworks] Focus manually reset.')
end)

-- Cleanup on resource stop
AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    for id, _ in pairs(spawnedObjects) do
        removeRoadworkObjects(id)
    end
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(false)
end)