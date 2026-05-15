ESX    = Core
QBCore = Core

function NotifyPlayer(source, notifyIndex, extra)
    local notif = Config.Notify[notifyIndex]
    if not notif then return end
    local text = notif[2]
    if extra then text = text .. ' ' .. tostring(extra) end
    TriggerClientEvent('brutal_gangs:client:notify', source, notif[1], text, notif[3], notif[4])
end

function IsAdminGroup(source)
    local group = GetPlayerGroup(source)
    for _, v in ipairs(Config.Commands.EditGangs.AdminGroups) do
        if v == group then return true end
    end
    return false
end

function GetPlayerDisplayName(source)
    if Config.SteamName then
        for i = 0, GetNumPlayerIdentifiers(source) - 1 do
            local id = GetPlayerIdentifier(source, i)
            if string.sub(id, 1, 6) == 'steam:' then return id end
        end
    end
    return GetPlayerFullName(source)
end

function TableContains(t, value)
    for _, v in pairs(t) do
        if v == value then return true end
    end
    return false
end

function TableLength(t)
    local n = 0
    for _ in pairs(t) do n = n + 1 end
    return n
end

function DeepCopy(orig)
    local copy
    if type(orig) == 'table' then
        copy = {}
        for k, v in pairs(orig) do copy[DeepCopy(k)] = DeepCopy(v) end
        setmetatable(copy, DeepCopy(getmetatable(orig)))
    else
        copy = orig
    end
    return copy
end

function SendDiscordWebhook(webhookUrl, title, description, color, fields)
    if not webhookUrl or webhookUrl == '' then return end
    local embed = {{
        title       = title,
        description = description,
        color       = color or 3145375,
        fields      = fields or {},
        footer      = {text = 'Brutal Gangs | ' .. os.date(Config.DateFormat)},
        timestamp   = os.date('!%Y-%m-%dT%H:%M:%SZ'),
    }}
    PerformHttpRequest(webhookUrl, function() end, 'POST',
        json.encode({embeds = embed}),
        {['Content-Type'] = 'application/json'})
end

-- QBCore inventory stash bridge
RegisterNetEvent('brutal_gangs:qb-inventory:server:OpenInventory')
AddEventHandler('brutal_gangs:qb-inventory:server:OpenInventory', function(stashId, options)
    if GetResourceState('qb-inventory') == 'started' then
        exports['qb-inventory']:OpenInventory(source, stashId, options)
    end
end)

-- QBCore skin save bridge
RegisterNetEvent('brutal_gangs:server:qbcore-loadPlayerSkin')
AddEventHandler('brutal_gangs:server:qbcore-loadPlayerSkin', function(model, skin)
    local src = source
    if Config['Core']:upper() ~= 'QBCORE' then return end
    local xPlayer = Core.Functions.GetPlayer(src)
    if xPlayer then
        xPlayer.PlayerData.skin = {model = model, skin = skin}
        xPlayer.Functions.Save()
    end
end)
