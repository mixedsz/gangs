Core = nil

if Config['Core']:upper() == 'ESX' then
    Core = exports['es_extended']:getSharedObject()

    LoadedEvent = 'esx:playerLoaded'

    function GetPlayerIdentifier(source)
        local xPlayer = Core.GetPlayerFromId(source)
        return xPlayer and xPlayer.getIdentifier() or nil
    end

    function GetPlayerFullName(source)
        local xPlayer = Core.GetPlayerFromId(source)
        return xPlayer and xPlayer.getName() or GetPlayerName(source)
    end

    function GetPlayerJob_(source)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            local job = xPlayer.getJob()
            return {name = job.name, grade = job.grade, gradeLabel = job.grade_label or ''}
        end
        return {name = Config.NoneJob.esx, grade = 0, gradeLabel = ''}
    end

    function SetPlayerJob_(source, jobname, grade)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then xPlayer.setJob(jobname, grade or 0) end
    end

    function GetPlayerMoney(source)
        local xPlayer = Core.GetPlayerFromId(source)
        return xPlayer and xPlayer.getMoney() or 0
    end

    function RemovePlayerMoney(source, amount)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then xPlayer.removeMoney(amount) end
    end

    function AddPlayerMoney(source, amount)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then xPlayer.addMoney(amount) end
    end

    function GetPlayerGroup(source)
        local xPlayer = Core.GetPlayerFromId(source)
        return xPlayer and xPlayer.getGroup() or 'user'
    end

    function GetAllPlayers()
        return Core.GetPlayers()
    end

    function GetPlayerFromIdentifier_(identifier)
        return Core.GetPlayerFromIdentifier(identifier)
    end

    function PlayerHasItem_(source, item)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then
            local inv = xPlayer.getInventoryItem(item)
            return inv and inv.count > 0
        end
        return false
    end

    function RemovePlayerItem_(source, item, count)
        local xPlayer = Core.GetPlayerFromId(source)
        if xPlayer then xPlayer.removeInventoryItem(item, count or 1) end
    end

elseif Config['Core']:upper() == 'QBCORE' then
    Core = exports['qb-core']:GetCoreObject()

    LoadedEvent = 'QBCore:Server:PlayerLoaded'

    function GetPlayerIdentifier(source)
        local xPlayer = Core.Functions.GetPlayer(source)
        return xPlayer and xPlayer.PlayerData.citizenid or nil
    end

    function GetPlayerFullName(source)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then
            return xPlayer.PlayerData.charinfo.firstname .. ' ' .. xPlayer.PlayerData.charinfo.lastname
        end
        return GetPlayerName(source)
    end

    function GetPlayerJob_(source)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then
            local gang = xPlayer.PlayerData.gang
            return {name = gang.name, grade = gang.grade.level, gradeLabel = gang.grade.name or ''}
        end
        return {name = Config.NoneJob.qb, grade = 0, gradeLabel = ''}
    end

    function SetPlayerJob_(source, jobname, grade)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then xPlayer.Functions.SetGang(jobname, grade or 0) end
    end

    function GetPlayerMoney(source)
        local xPlayer = Core.Functions.GetPlayer(source)
        return xPlayer and xPlayer.Functions.GetMoney('cash') or 0
    end

    function RemovePlayerMoney(source, amount)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then xPlayer.Functions.RemoveMoney('cash', amount) end
    end

    function AddPlayerMoney(source, amount)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then xPlayer.Functions.AddMoney('cash', amount) end
    end

    function GetPlayerGroup(source)
        local xPlayer = Core.Functions.GetPlayer(source)
        return xPlayer and xPlayer.PlayerData.permission or 'user'
    end

    function GetAllPlayers()
        return Core.Functions.GetPlayers()
    end

    function GetPlayerFromIdentifier_(identifier)
        return Core.Functions.GetPlayerByCitizenId(identifier)
    end

    function PlayerHasItem_(source, item)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then
            return xPlayer.Functions.GetItemByName(item) ~= nil
        end
        return false
    end

    function RemovePlayerItem_(source, item, count)
        local xPlayer = Core.Functions.GetPlayer(source)
        if xPlayer then xPlayer.Functions.RemoveItem(item, count or 1) end
    end
end
