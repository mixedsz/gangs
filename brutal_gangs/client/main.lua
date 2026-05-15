-- ============================================================
--  BRUTAL GANGS  |  client/main.lua
-- ============================================================

InMenu        = false
MyJob         = nil
MyGang        = nil
HQBlips       = {}
HQZones       = {}
GraffitiProps = {}
GangClothes   = {}
SpawnedGarageId = nil

-- Invitation state
InvitationActive = false

-- Graffiti / cleaning mode
GraffitiMode  = false
CleaningMode  = false

-- Coords edit mode
CoordsEditMode  = false
CoordsEditKey   = nil
CoordsEditIndex = nil
CoordsEditType  = nil

-- ============================================================
--  NOTIFY
-- ============================================================

RegisterNetEvent('brutal_gangs:client:notify')
AddEventHandler('brutal_gangs:client:notify', function(title, text, time, ntype)
    notification(title, text, time, ntype)
end)

-- ============================================================
--  PLAYER LOADED
-- ============================================================

AddEventHandler(LoadedEvent, function(...)
    Citizen.SetTimeout(2000, function()
        TriggerServerEvent('brutal_gangs:server:GetGraffitiData')
    end)
end)

-- ============================================================
--  HQ SETUP / TEARDOWN
-- ============================================================

RegisterNetEvent('brutal_gangs:client:SetupHQ')
AddEventHandler('brutal_gangs:client:SetupHQ', function(jobName, hqKey, coords)
    MyJob = jobName
    -- Clear old blips / zones
    RemoveAllHQBlips()
    RemoveAllHQZones()

    local hqCfg = Config.HQS[hqKey]
    if not hqCfg then return end

    -- HQ blip
    if Config.HQBlip.use then
        local mid = hqCfg.MiddlePoint
        local blip = AddBlipForCoord(mid.x, mid.y, mid.z)
        SetBlipSprite(blip, Config.HQBlip.sprite)
        SetBlipColour(blip, Config.HQBlip.color)
        SetBlipScale(blip, Config.HQBlip.size)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Config.Locales.Blips.HQ)
        EndTextCommandSetBlipName(blip)
        HQBlips[#HQBlips+1] = blip
    end

    -- Interaction zones
    CreateInteractionZones(jobName, hqKey, coords)
end)

RegisterNetEvent('brutal_gangs:client:RemoveHQ')
AddEventHandler('brutal_gangs:client:RemoveHQ', function()
    MyJob = nil
    RemoveAllHQBlips()
    RemoveAllHQZones()
end)

function RemoveAllHQBlips()
    for _, b in ipairs(HQBlips) do if DoesBlipExist(b) then RemoveBlip(b) end end
    HQBlips = {}
end

function RemoveAllHQZones()
    HQZones = {}
end

function CreateInteractionZones(jobName, hqKey, coords)
    HQZones = {}

    -- Helper to add a zone entry
    local function addZones(zoneList, interactType)
        if not zoneList then return end
        for i, c in ipairs(zoneList) do
            if c.open then
                -- Garage has 'open' (where player stands) and 'spawn' coords
                HQZones[#HQZones+1] = {coords=c.open, type=interactType, index=i, spawnCoords=c.spawn}
            else
                HQZones[#HQZones+1] = {coords=c, type=interactType, index=i}
            end
        end
    end

    local hqCoords = coords or {}
    local hqCfg    = Config.HQS[hqKey]
    local dc       = hqCfg and hqCfg.DefaultCoords or {}

    addZones(hqCoords.Cloakrooms    or dc.Cloakrooms,    'cloakroom')
    addZones(hqCoords.Stashes       or dc.Stashes,       'stash')
    addZones(hqCoords.BalanceManages or dc.BalanceManages,'balance')
    addZones(hqCoords.Garages       or dc.Garages,       'garage')
end

-- Main HQ interaction loop
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(0)
        if #HQZones == 0 then Citizen.Wait(1000) goto continue end

        local ped    = PlayerPedId()
        local myPos  = GetEntityCoords(ped)
        local inZone = false

        for _, zone in ipairs(HQZones) do
            local zc   = zone.coords
            local dist = #(myPos - vector3(zc.x, zc.y, zc.z))

            if dist < 2.5 then
                inZone = true
                local textIdx = ({cloakroom=1, stash=2, garage=3, balance=6})[zone.type] or 2
                if Config.Texts[textIdx] then
                    TextUIFunction('open', Config.Texts[textIdx][1])
                end

                -- Draw marker
                DrawMarker(Config.Marker.marker,
                    zc.x, zc.y, zc.z - 1.0,
                    0, 0, 0,
                    0, 0, 0,
                    Config.Marker.size[1], Config.Marker.size[2], Config.Marker.size[3],
                    Config.Marker.rgb[1], Config.Marker.rgb[2], Config.Marker.rgb[3], 100,
                    Config.Marker.bobUpAndDown, Config.Marker.rotate,
                    2, false, nil, nil, false)

                if IsControlJustReleased(0, 38) then  -- E key
                    TextUIFunction('hide', '')
                    if zone.type == 'cloakroom' then
                        TriggerServerEvent('brutal_gangs:server:OpenCloakroomMenu')
                    elseif zone.type == 'stash' then
                        local job = GetPlayerJobDatas()
                        local lc  = Config.Levels[0]  -- fallback
                        InventoryOpenFunction('stash', job.name, lc.stash.size)
                    elseif zone.type == 'garage' then
                        TriggerServerEvent('brutal_gangs:server:OpenGarageMenu')
                    elseif zone.type == 'balance' then
                        TriggerServerEvent('brutal_gangs:server:OpenBalanceMenu')
                    elseif zone.type == 'safe' then
                        local job = GetPlayerJobDatas()
                        InventoryOpenFunction('safe', job.name, 20)
                    end
                end
                break
            end
        end

        if not inZone then TextUIFunction('hide', '') end

        ::continue::
    end
end)

-- ============================================================
--  COMMANDS
-- ============================================================

if Config.Commands.GangMenu.Control ~= '' then
    RegisterKeyMapping(Config.Commands.GangMenu.Command,
        Config.Commands.GangMenu.Suggestion,
        'keyboard',
        Config.Commands.GangMenu.Control)
end

RegisterCommand(Config.Commands.GangMenu.Command, function()
    if InMenu then return end
    if not MyJob then
        notification('Gangs', Config.Notify[68][2], 5000, 'error'); return
    end
    TriggerServerEvent('brutal_gangs:server:OpenGangMenu', 'open')
end, false)

if Config.Graffiti.Use then
    RegisterCommand(Config.Commands.CreateGraffiti.Command, function()
        if not MyJob then return end
        if not PlayerHasItem_(Config.Commands.CreateGraffiti.Item) then
            notification('Gangs', Config.Notify[47][2], 5000, 'error'); return
        end
        if IsPedInAnyVehicle(PlayerPedId(), false) then
            notification('Gangs', Config.Notify[48][2], 5000, 'error'); return
        end
        StartGraffitiMode()
    end, false)

    RegisterCommand(Config.Commands.CleanGraffiti.Command, function()
        if not MyJob then return end
        if not PlayerHasItem_(Config.Commands.CleanGraffiti.Item) then
            notification('Gangs', Config.Notify[47][2], 5000, 'error'); return
        end
        StartCleaningMode()
    end, false)
end

-- ============================================================
--  GANG MENU  (NUI bridge)
-- ============================================================

RegisterNetEvent('brutal_gangs:client:OpenGangMenu')
AddEventHandler('brutal_gangs:client:OpenGangMenu', function(data)
    OpenMenuUtil()
    SendNUIMessage({action = 'OpenGangMenu', unpack = nil})
    -- merge all fields
    local msg = {action = 'OpenGangMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:UpdateGangMenu')
AddEventHandler('brutal_gangs:client:UpdateGangMenu', function(gangTable)
    SendNUIMessage({action = 'OpenGangMenu', gangtable = gangTable, type = 'update'})
end)

RegisterNetEvent('brutal_gangs:client:UpdateBalance')
AddEventHandler('brutal_gangs:client:UpdateBalance', function(balance)
    SendNUIMessage({action = 'OpenBalanceMenu', balance = balance,
        currencyforms = {balance=Config.MoneyForm, rep=Config.Locales.ReputationForm}})
end)

-- ============================================================
--  NUI CALLBACKS
-- ============================================================

RegisterNUICallback('UseButton', function(data, cb)
    local act = data.action

    if act == 'close' then
        InMenu = false
        SetNuiFocus(false, false)
        EnableMinimap()
        cb('ok')

    elseif act == 'spawnvehicle' then
        cb('ok')
        TriggerServerEvent('brutal_gangs:server:SpawnVehicle', data.plate)

    elseif act == 'cloakroom' then
        cb('ok')
        local skinIndex = (data.skin or 0) + 1
        local outfit    = GangClothes[skinIndex]
        if outfit and outfit.skin then
            setPlayerSkin(outfit)
        else
            OpenDressingMenu()
        end

    elseif act == 'balance' then
        cb('ok')
        TriggerServerEvent('brutal_gangs:server:UseButton', data)

    elseif act == 'place_graffiti' then
        cb('ok')
        InMenu = false
        SetNuiFocus(false, false)
        StartGraffitiMode()

    elseif act == 'clean_graffiti' then
        cb('ok')
        InMenu = false
        SetNuiFocus(false, false)
        StartCleaningMode()

    elseif act == 'marker' then
        cb('ok')
        if InMenu then
            InMenu = false
            SetNuiFocus(false, false)
        end
        TriggerServerEvent('brutal_gangs:server:UseButton', data)

    elseif act == 'starttask' or act == 'startexternaltask' then
        cb('ok')
        InMenu = false
        SetNuiFocus(false, false)
        TriggerServerEvent('brutal_gangs:server:UseButton', data)

    else
        -- All other actions go straight to server
        cb('ok')
        TriggerServerEvent('brutal_gangs:server:UseButton', data)
    end
end)

RegisterNUICallback('TriggerCallback', function(data, cb)
    -- Route to server, which responds via brutal_gangs:client:CallbackResult
    local cbId = tostring(math.random(100000, 999999))
    PendingCallbacks = PendingCallbacks or {}
    PendingCallbacks[cbId] = cb
    TriggerServerEvent('brutal_gangs:server:TriggerCallback', data.name, data, cbId)
end)

PendingCallbacks = {}

RegisterNetEvent('brutal_gangs:client:CallbackResult')
AddEventHandler('brutal_gangs:client:CallbackResult', function(cbId, result)
    if PendingCallbacks[cbId] then
        PendingCallbacks[cbId](result)
        PendingCallbacks[cbId] = nil
    end
end)

-- ============================================================
--  GARAGE MENU
-- ============================================================

RegisterNetEvent('brutal_gangs:client:OpenGarageMenu')
AddEventHandler('brutal_gangs:client:OpenGarageMenu', function(data)
    OpenMenuUtil()
    local msg = {action = 'OpenGarageMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:SpawnVehicle')
AddEventHandler('brutal_gangs:client:SpawnVehicle', function(vehicleData)
    local props  = vehicleData.vehicleProps
    local sc     = vehicleData.spawnCoords
    SpawnedGarageId = vehicleData.garage_id

    if not props or not sc then return end

    local model = GetHashKey(props.model or '')
    if model == 0 then return end

    RequestModel(model)
    local t = 0
    while not HasModelLoaded(model) and t < 5000 do
        Citizen.Wait(100); t = t + 100
    end
    if not HasModelLoaded(model) then return end

    local veh = CreateVehicle(model, sc.x, sc.y, sc.z, sc.w or 0.0, true, false)
    SetVehiclePropertiesFunction(veh, props)
    SetModelAsNoLongerNeeded(model)

    TriggerEvent('brutal_gangs:client:utils:CreateVehicle', veh)
end)

-- Store vehicle back into garage
RegisterNetEvent('brutal_gangs:client:StoreVehicleInGarage')
AddEventHandler('brutal_gangs:client:StoreVehicleInGarage', function(garageSc)
    local ped   = PlayerPedId()
    local myPos = GetEntityCoords(ped)

    if #(myPos - vector3(garageSc.x, garageSc.y, garageSc.z)) > 10.0 then
        notification('Gangs', Config.Notify[29][2], 5000, 'error'); return
    end

    if not IsPedInAnyVehicle(ped, false) then
        notification('Gangs', Config.Notify[64][2], 5000, 'error'); return
    end

    local veh   = GetVehiclePedIsIn(ped, false)
    local plate = GetVehicleNumberPlateText(veh)
    local props = GetVehiclePropertiesFunction(veh)

    if not IsVehicleEmpty(veh) then
        notification('Gangs', Config.Notify[63][2], 5000, 'error'); return
    end

    TriggerEvent('brutal_gangs:client:utils:DeleteVehicle', veh)
    TriggerServerEvent('brutal_gangs:server:StoreVehicle', plate, props, SpawnedGarageId)
    SpawnedGarageId = nil
end)

-- ============================================================
--  BALANCE MENU
-- ============================================================

RegisterNetEvent('brutal_gangs:client:OpenBalanceMenu')
AddEventHandler('brutal_gangs:client:OpenBalanceMenu', function(data)
    OpenMenuUtil()
    local msg = {action = 'OpenBalanceMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

-- ============================================================
--  CLOAKROOM MENU
-- ============================================================

RegisterNetEvent('brutal_gangs:client:OpenCloakroomMenu')
AddEventHandler('brutal_gangs:client:OpenCloakroomMenu', function(data)
    GangClothes = data.table or {}
    if #GangClothes == 0 then
        OpenDressingMenu(); return
    end
    OpenMenuUtil()
    local msg = {action = 'OpenCloakroomMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

-- ============================================================
--  ADMIN EDIT GANGS MENU
-- ============================================================

RegisterNetEvent('brutal_gangs:client:OpenEditGangsMenu')
AddEventHandler('brutal_gangs:client:OpenEditGangsMenu', function(data)
    OpenMenuUtil()
    local msg = {action = 'OpenEditGangsMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

-- ============================================================
--  INVITATION
-- ============================================================

RegisterNetEvent('brutal_gangs:client:ShowInvitation')
AddEventHandler('brutal_gangs:client:ShowInvitation', function(jobLabel)
    InvitationActive = true
    SendNUIMessage({action = 'OpenInvitationPanel', job = jobLabel})

    -- Y = accept (control 246), N = decline (control 249)
    Citizen.CreateThread(function()
        local deadline = GetGameTimer() + 30000
        while InvitationActive and GetGameTimer() < deadline do
            Citizen.Wait(0)
            DisableControlAction(0, 246, true) -- Y
            DisableControlAction(0, 249, true) -- N
            if IsDisabledControlJustReleased(0, 246) then
                -- Accept
                InvitationActive = false
                SendNUIMessage({action = 'HideInvitationPanel'})
                TriggerServerEvent('brutal_gangs:server:AcceptInvite')
                break
            elseif IsDisabledControlJustReleased(0, 249) then
                -- Decline
                InvitationActive = false
                SendNUIMessage({action = 'HideInvitationPanel'})
                TriggerServerEvent('brutal_gangs:server:DeclineInvite')
                break
            end
        end
        -- Expired
        if InvitationActive then
            InvitationActive = false
            SendNUIMessage({action = 'HideInvitationPanel'})
            TriggerServerEvent('brutal_gangs:server:DeclineInvite')
        end
    end)
end)

-- ============================================================
--  RAID / SCOUT HUD
-- ============================================================

RegisterNetEvent('brutal_gangs:client:OpenRaidMenu')
AddEventHandler('brutal_gangs:client:OpenRaidMenu', function(data)
    local msg = {action = 'OpenRaidMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:UpdateRaidMenu')
AddEventHandler('brutal_gangs:client:UpdateRaidMenu', function(data)
    local msg = {action = 'OpenRaidMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:HideRaidMenu')
AddEventHandler('brutal_gangs:client:HideRaidMenu', function()
    SendNUIMessage({action = 'HideRaidMenu'})
end)

RegisterNetEvent('brutal_gangs:client:OpenScoutingMenu')
AddEventHandler('brutal_gangs:client:OpenScoutingMenu', function(data)
    local msg = {action = 'OpenScoutingMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:UpdateScoutingMenu')
AddEventHandler('brutal_gangs:client:UpdateScoutingMenu', function(data)
    local msg = {action = 'OpenScoutingMenu'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:HideScoutingMenu')
AddEventHandler('brutal_gangs:client:HideScoutingMenu', function()
    SendNUIMessage({action = 'HideScoutingMenu'})
end)

-- Report to server when inside enemy HQ zone (raid / scout)
Citizen.CreateThread(function()
    while true do
        Citizen.Wait(5000)
        if not MyJob then goto cont end

        local ped   = PlayerPedId()
        local myPos = GetEntityCoords(ped)

        -- Check all gangs' HQ middle points
        for hqKey, hqCfg in pairs(Config.HQS) do
            local mid  = hqCfg.MiddlePoint
            local dist = #(myPos - vector3(mid.x, mid.y, mid.z))
            if dist < 150.0 then
                -- Find gang that owns this HQ
                -- Server-side ActiveScouts/ActiveRaids determine if this matters
                TriggerServerEvent('brutal_gangs:server:ReportInScoutZone', dist < 80.0)
                TriggerServerEvent('brutal_gangs:server:ReportInRaidZone',  dist < 80.0, true)
                break
            end
        end
        ::cont::
    end
end)

-- ============================================================
--  TASK END / TIMER PANELS
-- ============================================================

RegisterNetEvent('brutal_gangs:client:ShowTaskEnd')
AddEventHandler('brutal_gangs:client:ShowTaskEnd', function(data)
    local msg = {action = 'OpenTaskEndPanel'}
    for k, v in pairs(data) do msg[k] = v end
    SendNUIMessage(msg)
end)

RegisterNetEvent('brutal_gangs:client:StartTask')
AddEventHandler('brutal_gangs:client:StartTask', function(taskKey, task)
    SendNUIMessage({action='OpenTaskPanel', title='task_started', description='task_started'})
end)

RegisterNetEvent('brutal_gangs:client:StartStashLoot')
AddEventHandler('brutal_gangs:client:StartStashLoot', function(enemyJob, lootTime)
    SendNUIMessage({action='OpenTimerMenu', title='stash_loot1', description='stash_loot2', time=lootTime*60, maxtime=lootTime*60})
    -- Allow opening enemy stash during loot time
    Citizen.SetTimeout(lootTime * 60 * 1000, function()
        SendNUIMessage({action='HideTimerMenu'})
    end)
end)

-- ============================================================
--  MAP MARKER PIN
-- ============================================================

RegisterNetEvent('brutal_gangs:client:PinMarker')
AddEventHandler('brutal_gangs:client:PinMarker', function(coords)
    if not coords then return end
    -- Convert leaflet [lat, lng] back to in-game and set waypoint
    -- Leaflet uses a custom CRS, so we do a rough reverse-transform
    -- transformation: 0.02072 * x + 117.3  => lng
    --                -0.0205 * y + 172.8   => lat
    -- x = (lng - 117.3) / 0.02072
    -- y = (lat - 172.8) / (-0.0205)
    local lng = coords[2]
    local lat = coords[1]
    local gx = (lng - 117.3) / 0.02072
    local gy = (lat - 172.8) / (-0.0205)
    SetNewWaypoint(gx, gy)
end)

-- ============================================================
--  COORDS EDIT MODE
-- ============================================================

RegisterNetEvent('brutal_gangs:client:StartCoordsEdit')
AddEventHandler('brutal_gangs:client:StartCoordsEdit', function(key, idx, editType)
    CoordsEditMode  = true
    CoordsEditKey   = key
    CoordsEditIndex = idx
    CoordsEditType  = editType

    notification('Gangs', Config.Locales.CoordsEditingText, 10000, 'info')

    Citizen.CreateThread(function()
        while CoordsEditMode do
            Citizen.Wait(0)
            -- ENTER (INPUT_CELLPHONE_SELECT = 191)
            if IsControlJustReleased(0, 191) then
                local ped = PlayerPedId()
                local pos = GetEntityCoords(ped)
                local hdg = GetEntityHeading(ped)
                CoordsEditMode = false
                TriggerServerEvent('brutal_gangs:server:SaveCoords', CoordsEditKey, CoordsEditIndex, {x=pos.x,y=pos.y,z=pos.z,w=hdg}, CoordsEditType)
            end
            -- BACKSPACE (INPUT_CELLPHONE_CANCEL = 194)
            if IsControlJustReleased(0, 194) then
                CoordsEditMode = false
                notification('Gangs', Config.Notify[3][2], 3000, 'error')
            end
        end
    end)
end)

-- ============================================================
--  GRAFFITI SYSTEM
-- ============================================================

function StartGraffitiMode()
    if GraffitiMode then return end
    GraffitiMode = true

    -- Disable controls during placement
    Citizen.CreateThread(function()
        local size = 0.5
        local previewProp = nil

        notification('Gangs', Config.Locales.GraffitiPlacingText, 15000, 'info')

        while GraffitiMode do
            Citizen.Wait(0)

            for _, ctrl in ipairs(Config.Graffiti.DisableControls) do
                DisableControlAction(0, ctrl, true)
            end

            -- Scroll to change size
            if IsControlJustReleased(0, 241) then size = math.min(1.5, size + 0.1) end  -- scroll up
            if IsControlJustReleased(0, 242) then size = math.max(0.2, size - 0.1) end  -- scroll down

            -- Raycast forward from camera
            local camPos = GetFinalRenderedCamCoord()
            local camRot = GetFinalRenderedCamRot(2)
            local fwd    = RotationToDirection(camRot)
            local dest   = camPos + fwd * 5.0

            local rayHandle = StartShapeTestRay(camPos.x, camPos.y, camPos.z, dest.x, dest.y, dest.z, -1, PlayerPedId(), 4)
            local _, hit, hitPos, hitNorm, _ = GetShapeTestResult(rayHandle)

            if previewProp and DoesEntityExist(previewProp) then
                DeleteEntity(previewProp)
                previewProp = nil
            end

            -- Get selected icon (for preview)
            local job = GetPlayerJobDatas()

            if hit == 1 then
                -- Draw a placeholder marker at hit surface
                DrawMarker(28, hitPos.x, hitPos.y, hitPos.z,
                    hitNorm.x, hitNorm.y, hitNorm.z,
                    0, 0, 0,
                    size, size, size,
                    15, 100, 210, 150,
                    false, false, 2, false, nil, nil, false)

                -- E to place
                if IsDisabledControlJustReleased(0, 38) then
                    -- Validate zone
                    local blocked = false
                    for _, bz in ipairs(Config.Graffiti.BlacklistedZones) do
                        if #(hitPos - bz.coords) < bz.radius then
                            blocked = true; break
                        end
                    end
                    if blocked then
                        notification('Gangs', Config.Notify[43][2], 5000, 'error')
                    else
                        -- Check min distance from existing graffiti
                        local tooClose = false
                        for _, gp in pairs(GraffitiProps) do
                            if gp.coords and #(hitPos - vector3(gp.coords.x, gp.coords.y, gp.coords.z)) < Config.Graffiti.MinDistances then
                                tooClose = true; break
                            end
                        end
                        if tooClose then
                            notification('Gangs', Config.Notify[44][2], 5000, 'error')
                        else
                            -- Pick prop based on job's graffiti icon
                            local prop = ''
                            if job then
                                for _, icon in ipairs(Config.Graffiti.Icons) do
                                    if icon.name == job.name or icon.name == job.label then
                                        prop = icon.prop; break
                                    end
                                end
                            end
                            local heading = GetEntityHeading(PlayerPedId())
                            GraffitiMode = false
                            TriggerServerEvent('brutal_gangs:server:PlaceGraffiti',
                                {x=hitPos.x, y=hitPos.y, z=hitPos.z}, prop, heading, size)
                        end
                    end
                end
            end

            -- ESC / backspace cancels
            if IsControlJustReleased(0, 194) or IsControlJustReleased(0, 322) then
                GraffitiMode = false
                if previewProp and DoesEntityExist(previewProp) then DeleteEntity(previewProp) end
            end
        end
    end)
end

function StartCleaningMode()
    if CleaningMode then return end
    CleaningMode = true

    Citizen.CreateThread(function()
        local found = nil

        notification('Gangs', Config.Texts[7] and Config.Texts[7][1] or '[E] - Clean nearby graffiti', 5000, 'info')

        -- Find nearest enemy graffiti
        local myJob = GetPlayerJobDatas()
        local ped   = PlayerPedId()
        local myPos = GetEntityCoords(ped)
        local nearDist = 9999
        local nearId   = nil

        for id, gp in pairs(GraffitiProps) do
            if gp.job_name ~= (myJob and myJob.name) then
                local d = #(myPos - vector3(gp.coords.x, gp.coords.y, gp.coords.z))
                if d < Config.Graffiti.ShowDistance and d < nearDist then
                    nearDist = d
                    nearId   = id
                end
            end
        end

        if not nearId then
            notification('Gangs', Config.Notify[46][2], 5000, 'error')
            CleaningMode = false
            return
        end

        while CleaningMode do
            Citizen.Wait(0)

            local gp  = GraffitiProps[nearId]
            if not gp then CleaningMode = false; break end
            local gPos = vector3(gp.coords.x, gp.coords.y, gp.coords.z)
            local dist = #(GetEntityCoords(PlayerPedId()) - gPos)

            if dist < 3.0 then
                TextUIFunction('open', Config.Texts[7] and Config.Texts[7][1] or '[E] - Clean graffiti')
                if IsControlJustReleased(0, 38) then
                    TextUIFunction('hide', '')
                    CleaningMode = false
                    TriggerServerEvent('brutal_gangs:server:CleanGraffiti', nearId)
                    break
                end
            else
                TextUIFunction('hide', '')
            end

            if IsControlJustReleased(0, 194) or IsControlJustReleased(0, 322) then
                CleaningMode = false
                TextUIFunction('hide', '')
                break
            end
        end
    end)
end

function RotationToDirection(rot)
    local z  = math.rad(rot.z)
    local x  = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

-- ============================================================
--  GRAFFITI SYNC
-- ============================================================

RegisterNetEvent('brutal_gangs:client:LoadGraffiti')
AddEventHandler('brutal_gangs:client:LoadGraffiti', function(graffitis)
    -- Clear existing props
    for _, gp in pairs(GraffitiProps) do
        if gp.entity and DoesEntityExist(gp.entity) then DeleteEntity(gp.entity) end
    end
    GraffitiProps = {}

    for _, g in ipairs(graffitis) do
        GraffitiProps[g.id] = {
            job_name = g.job_name,
            coords   = g.coords,
            prop     = g.prop,
            heading  = g.heading,
            size     = g.size,
            entity   = nil,
        }
    end
    SpawnNearbyGraffitiProps()
end)

RegisterNetEvent('brutal_gangs:client:SpawnGraffiti')
AddEventHandler('brutal_gangs:client:SpawnGraffiti', function(g)
    GraffitiProps[g.id] = {
        job_name = g.job_name,
        coords   = g.coords,
        prop     = g.prop,
        heading  = g.heading,
        size     = g.size,
        entity   = nil,
    }
    SpawnGraffitiProp(g.id, GraffitiProps[g.id])
end)

RegisterNetEvent('brutal_gangs:client:RemoveGraffiti')
AddEventHandler('brutal_gangs:client:RemoveGraffiti', function(id)
    local gp = GraffitiProps[id]
    if gp and gp.entity and DoesEntityExist(gp.entity) then
        DeleteEntity(gp.entity)
    end
    GraffitiProps[id] = nil
end)

function SpawnGraffitiProp(id, gp)
    if not gp.prop or gp.prop == '' then return end
    local model = GetHashKey(gp.prop)
    RequestModel(model)
    local t = 0
    while not HasModelLoaded(model) and t < 3000 do Citizen.Wait(100); t = t + 100 end
    if not HasModelLoaded(model) then return end
    local c   = gp.coords
    local ent = CreateObjectNoOffset(model, c.x, c.y, c.z, false, false, false)
    SetEntityHeading(ent, gp.heading or 0)
    local s = gp.size or 0.5
    SetEntityVisible(ent, true, false)
    FreezeEntityPosition(ent, true)
    SetModelAsNoLongerNeeded(model)
    GraffitiProps[id].entity = ent
end

function SpawnNearbyGraffitiProps()
    Citizen.CreateThread(function()
        while true do
            Citizen.Wait(5000)
            local ped   = PlayerPedId()
            local myPos = GetEntityCoords(ped)
            for id, gp in pairs(GraffitiProps) do
                local dist = #(myPos - vector3(gp.coords.x, gp.coords.y, gp.coords.z))
                if dist < Config.Graffiti.ShowDistance and not gp.entity then
                    SpawnGraffitiProp(id, gp)
                elseif dist >= Config.Graffiti.ShowDistance and gp.entity and DoesEntityExist(gp.entity) then
                    DeleteEntity(gp.entity)
                    GraffitiProps[id].entity = nil
                end
            end
        end
    end)
end

-- ============================================================
--  GRAFFITI CLEAN BLIP ALERT
-- ============================================================

RegisterNetEvent('brutal_gangs:client:AddGraffitiCleanBlip')
AddEventHandler('brutal_gangs:client:AddGraffitiCleanBlip', function(coords, blipCfg)
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, blipCfg.sprite)
    SetBlipColour(blip, blipCfg.color)
    SetBlipScale(blip, blipCfg.size)
    SetBlipAsShortRange(blip, true)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("Graffiti Cleaned")
    EndTextCommandSetBlipName(blip)
    Citizen.SetTimeout(blipCfg.time * 60 * 1000, function()
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end)
end)

-- ============================================================
--  JOB UPDATE  (refresh HQ when job changes)
-- ============================================================

AddEventHandler(JobUpdateEvent, function(job)
    local jn = nil
    if Config['Core']:upper() == 'ESX' then
        jn = job and job.name or nil
    else
        jn = job and job.name or nil
    end

    RemoveAllHQBlips()
    RemoveAllHQZones()
    MyJob = nil

    if jn then
        Citizen.SetTimeout(500, function()
            TriggerServerEvent('brutal_gangs:server:OpenGangMenu', 'refresh_hq')
        end)
    end
end)

-- ============================================================
--  HELPER  (PlayerHasItem client-side check)
-- ============================================================

function PlayerHasItem_(item)
    -- Simple client check via exports if ox_inventory, otherwise true (server validates anyway)
    if Config.Inventory:lower() == 'ox_inventory' then
        local inv = exports.ox_inventory:Search('count', item)
        return inv and inv > 0
    end
    return true
end
