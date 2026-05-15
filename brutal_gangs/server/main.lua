-- ============================================================
--  BRUTAL GANGS  |  server/main.lua
-- ============================================================

GangsCache      = {}   -- [job_name] = gang table
ActiveScouts    = {}   -- [job_name] = scout session
ActiveRaids     = {}   -- [attacking_job] = raid session
PendingInvites  = {}   -- [target_identifier] = invite data
RaidCooldowns   = {}   -- [job_name] = unix timestamp of last raid
GraffitiTimers  = {}   -- [identifier] = {graffiti=ts, clean=ts}

-- ============================================================
--  DATABASE INIT
-- ============================================================

MySQL.ready(function()
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `brutal_gangs` (
            `job_name`      varchar(50)  NOT NULL,
            `job_label`     varchar(100) NOT NULL DEFAULT '',
            `balance`       bigint(20)   NOT NULL DEFAULT 0,
            `rep`           bigint(20)   NOT NULL DEFAULT 0,
            `level`         int(11)      NOT NULL DEFAULT 0,
            `hq`            varchar(100) NOT NULL DEFAULT '',
            `graffiti_icon` varchar(200)          DEFAULT 'None.png',
            `ranks`         longtext              DEFAULT NULL,
            `coords`        longtext              DEFAULT NULL,
            `scouts`        longtext              DEFAULT NULL,
            `friends`       longtext              DEFAULT NULL,
            `members`       longtext              DEFAULT NULL,
            `mapdata`       longtext              DEFAULT NULL,
            `clothes`       longtext              DEFAULT NULL,
            PRIMARY KEY (`job_name`)
        )
    ]])
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `brutal_gangs_garages` (
            `id`       int(11)     NOT NULL AUTO_INCREMENT,
            `job_name` varchar(50) NOT NULL,
            `plate`    varchar(20) NOT NULL,
            `vehicle`  longtext    NOT NULL,
            `type`     int(11)     NOT NULL DEFAULT 1,
            `name`     varchar(100)         DEFAULT NULL,
            `out`      tinyint(1)  NOT NULL DEFAULT 0,
            PRIMARY KEY (`id`)
        )
    ]])
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `brutal_gangs_graffiti` (
            `id`       int(11)      NOT NULL AUTO_INCREMENT,
            `job_name` varchar(50)  NOT NULL,
            `coords`   longtext     NOT NULL,
            `prop`     varchar(100)          DEFAULT NULL,
            `heading`  float                 DEFAULT 0,
            `size`     float                 DEFAULT 0.5,
            PRIMARY KEY (`id`)
        )
    ]])
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `brutal_gangs_timers` (
            `identifier`     varchar(100) NOT NULL,
            `graffiti_timer` bigint(20)            DEFAULT 0,
            `clean_timer`    bigint(20)            DEFAULT 0,
            PRIMARY KEY (`identifier`)
        )
    ]])
    MySQL.query([[
        CREATE TABLE IF NOT EXISTS `brutal_gangs_lastgang` (
            `identifier` varchar(100) NOT NULL,
            `job_name`   varchar(50)           DEFAULT NULL,
            `rank`       varchar(50)           DEFAULT NULL,
            PRIMARY KEY (`identifier`)
        )
    ]])

    LoadAllGangs()

    MySQL.query('SELECT * FROM brutal_gangs_timers', {}, function(rows)
        for _, r in ipairs(rows) do
            GraffitiTimers[r.identifier] = {graffiti = r.graffiti_timer or 0, clean = r.clean_timer or 0}
        end
    end)
end)

-- ============================================================
--  GANG DATA HELPERS
-- ============================================================

function LoadAllGangs()
    MySQL.query('SELECT * FROM brutal_gangs', {}, function(rows)
        GangsCache = {}
        for _, r in ipairs(rows) do
            GangsCache[r.job_name] = {
                job_name      = r.job_name,
                job_label     = r.job_label,
                balance       = r.balance,
                rep           = r.rep,
                level         = r.level,
                hq            = r.hq,
                graffiti_icon = r.graffiti_icon or 'None.png',
                ranks         = r.ranks   and json.decode(r.ranks)   or DefaultRanks(),
                coords        = r.coords  and json.decode(r.coords)  or {},
                scouts        = r.scouts  and json.decode(r.scouts)  or {},
                friends       = r.friends and json.decode(r.friends) or {},
                members       = r.members and json.decode(r.members) or {},
                mapdata       = r.mapdata and json.decode(r.mapdata) or {},
                clothes       = r.clothes and json.decode(r.clothes) or {},
            }
        end
        print('[BrutalGangs] Loaded ' .. TableLength(GangsCache) .. ' gang(s).')
    end)
end

function SaveGang(gang)
    MySQL.query(
        'UPDATE brutal_gangs SET job_label=?,balance=?,rep=?,level=?,hq=?,graffiti_icon=?,' ..
        'ranks=?,coords=?,scouts=?,friends=?,members=?,mapdata=?,clothes=? WHERE job_name=?',
        {
            gang.job_label, gang.balance, gang.rep, gang.level, gang.hq, gang.graffiti_icon,
            json.encode(gang.ranks),   json.encode(gang.coords),
            json.encode(gang.scouts),  json.encode(gang.friends),
            json.encode(gang.members), json.encode(gang.mapdata),
            json.encode(gang.clothes), gang.job_name,
        }
    )
end

function DefaultRanks()
    return {
        {name='member', label=Config.Locales.MemberRankName, permissions={settings=false,invite=false,edit_ranks=false,tasks=false,scoutandraid=false}},
        {name='leader', label=Config.Locales.LeaderRankName, permissions={settings=true, invite=true, edit_ranks=true, tasks=true, scoutandraid=true}},
    }
end

function DefaultCoords(hq)
    local hqCfg = Config.HQS[hq]
    if not hqCfg then return {Cloakrooms={},Stashes={},BalanceManages={},Garages={}} end
    local out = {}
    for key, list in pairs(hqCfg.DefaultCoords) do
        out[key] = {}
        for i, v in ipairs(list) do
            if type(v) == 'vector3' then
                out[key][i] = {x=v.x, y=v.y, z=v.z}
            elseif type(v) == 'table' then
                if v.open then
                    out[key][i] = {
                        open  = {x=v.open.x,  y=v.open.y,  z=v.open.z},
                        spawn = {x=v.spawn.x, y=v.spawn.y, z=v.spawn.z, w=v.spawn.w},
                    }
                else
                    out[key][i] = {x=v.x, y=v.y, z=v.z}
                end
            end
        end
    end
    return out
end

function GetRankData(gang, rankName)
    for i, r in ipairs(gang.ranks) do
        if r.name == rankName then return r, i - 1 end  -- grade is 0-indexed
    end
    return nil, 0
end

function GetHighestRank(gang) return gang.ranks[#gang.ranks] end

function GetMemberRankName(gang, identifier)
    for _, m in ipairs(gang.members) do
        if m.identifier == identifier then return m.rank end
    end
    return nil
end

function GetPlayerPermissions(source, gang)
    local id   = GetPlayerIdentifier(source)
    local rank = id and GetMemberRankName(gang, id)
    if not rank then return {settings=false,invite=false,edit_ranks=false,tasks=false,scoutandraid=false} end
    local rd = GetRankData(gang, rank)
    return rd and rd.permissions or {settings=false,invite=false,edit_ranks=false,tasks=false,scoutandraid=false}
end

function GetCapacity(level)
    local lc = Config.Levels[level] or Config.Levels[0]
    local safe = {size=''}
    if lc.safe and lc.safe.available then safe = {size = lc.safe.size} end
    return {
        members  = lc.maxMembersCount,
        vehicles = lc.vehicles.amount,
        stash    = {size = lc.stash.size},
        safe     = safe,
        ranks    = lc.ranks.amount,
    }
end

function GetGraffitiTimerData(identifier)
    local gl = Config.Graffiti.LimitPerMember * 60
    local cl = Config.Graffiti.CleanLimitPerMember * 60
    local now = os.time()
    local t   = GraffitiTimers[identifier] or {}
    local gr, cr = 0, 0
    if t.graffiti and t.graffiti > 0 then
        local e = now - t.graffiti; if e < gl then gr = gl - e end
    end
    if t.clean and t.clean > 0 then
        local e = now - t.clean; if e < cl then cr = cl - e end
    end
    return {graffiti_timer=gl, graffiti_timer2=gr, clean_timer=cl, clean_timer2=cr}
end

function BuildGangTable(gang)
    local onlineSet = {}
    for _, pid in ipairs(GetAllPlayers()) do
        local id = GetPlayerIdentifier(pid)
        if id then onlineSet[id] = true end
    end

    local members = {}
    for _, m in ipairs(gang.members) do
        local rd, _ = GetRankData(gang, m.rank)
        members[#members+1] = {
            identifier = m.identifier,
            name       = m.name,
            rank       = rd and {name=rd.name,label=rd.label} or {name=m.rank,label=m.rank},
            online     = onlineSet[m.identifier] == true,
        }
    end

    local cap = GetCapacity(gang.level)
    return {
        job_name = gang.job_name,
        label    = gang.job_label,
        level    = gang.level,
        members  = members,
        datas    = {
            balance       = gang.balance,
            rep           = gang.rep,
            graffiti_icon = gang.graffiti_icon,
            ranks         = gang.ranks,
            upgrades      = {},
            coords        = gang.coords,
            capacity      = cap,
            mapdata       = gang.mapdata or {},
        },
    }
end

function BuildMapTable(myJob)
    local out = {}
    for _, gang in pairs(GangsCache) do
        local hqCfg = Config.HQS[gang.hq]
        if hqCfg then
            local mapPos = {}
            for _, p in ipairs(hqCfg.MapPosition) do mapPos[#mapPos+1] = {x=p.x, y=p.y} end

            local friend = nil
            if myJob and gang.job_name ~= myJob then
                local mg = GangsCache[myJob]
                if mg then
                    if TableContains(mg.friends, gang.job_name) then friend = true
                    elseif TableContains(mg.friends, '!!'..gang.job_name) then friend = false end
                end
            end

            local scoutData = nil
            if myJob and myJob ~= gang.job_name then
                local mg = GangsCache[myJob]
                if mg and mg.scouts and mg.scouts[gang.job_name] then
                    scoutData = mg.scouts[gang.job_name]
                end
            end

            out[#out+1] = {
                job_name  = gang.job_name,
                job_label = gang.job_label,
                friend    = friend,
                scoutdata = scoutData,
                map       = mapPos,
            }
        end
    end
    return out
end

function BroadcastToGang(jobName, event, ...)
    for _, pid in ipairs(GetAllPlayers()) do
        local pj = GetPlayerJob_(pid)
        if pj and pj.name == jobName then
            TriggerClientEvent(event, pid, ...)
        end
    end
end

function RefreshGangMenu(jobName)
    local gang = GangsCache[jobName]
    if not gang then return end
    BroadcastToGang(jobName, 'brutal_gangs:client:UpdateGangMenu', BuildGangTable(gang))
end

-- ============================================================
--  PLAYER LOADED
-- ============================================================

AddEventHandler(LoadedEvent, function(...)
    local src = source
    Citizen.SetTimeout(1500, function()
        local identifier = GetPlayerIdentifier(src)
        if not identifier then return end

        local job  = GetPlayerJob_(src)
        local gang = job and GangsCache[job.name]
        if not gang then return end

        -- Keep member name current
        local name = GetPlayerDisplayName(src)
        for _, m in ipairs(gang.members) do
            if m.identifier == identifier then m.name = name; break end
        end

        -- Restore correct grade from SaveLastGang
        if Config.SaveLastGang then
            MySQL.query('SELECT rank FROM brutal_gangs_lastgang WHERE identifier=?', {identifier}, function(r)
                if #r > 0 and r[1].rank then
                    local _, grade = GetRankData(gang, r[1].rank)
                    SetPlayerJob_(src, gang.job_name, grade)
                end
            end)
        else
            local rankName = GetMemberRankName(gang, identifier) or 'member'
            local _, grade = GetRankData(gang, rankName)
            SetPlayerJob_(src, gang.job_name, grade)
        end

        TriggerClientEvent('brutal_gangs:client:SetupHQ', src, gang.job_name, gang.hq, gang.coords)
    end)
end)

-- ============================================================
--  OPEN GANG MENU
-- ============================================================

RegisterNetEvent('brutal_gangs:server:OpenGangMenu')
AddEventHandler('brutal_gangs:server:OpenGangMenu', function(openType)
    local src  = source
    local id   = GetPlayerIdentifier(src)
    if not id then return end

    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then TriggerClientEvent('brutal_gangs:client:notify', src, 'Gangs', Config.Notify[8][2], 5000, 'error'); return end

    local td  = GetGraffitiTimerData(id)
    local ped = GetPlayerPed(src)
    local pos = GetEntityCoords(ped)
    local hdg = GetEntityHeading(ped)

    local tasks = {}
    for k, t in pairs(Config.Tasks) do
        tasks[k] = DeepCopy(t)
        tasks[k].resettime = {current=0, max=(t.TimeToRestart or 60)*60}
    end
    local extTasks = {}
    for k, t in pairs(Config.ExternalTasks) do
        extTasks[k] = DeepCopy(t)
        extTasks[k].resettime = {current=0, max=(t.TimeToRestart or 60)*60}
    end

    TriggerClientEvent('brutal_gangs:client:OpenGangMenu', src, {
        type          = openType or 'open',
        gangtable     = BuildGangTable(gang),
        myjob         = job.name,
        mypermissions = GetPlayerPermissions(src, gang),
        player_coords = {pos.x, pos.y, hdg},
        cayo_perico   = Config.EnableCayoPericoMap,
        currencyforms = {balance=Config.MoneyForm, rep=Config.Locales.ReputationForm},
        locales       = {Cloakrooms='cloakroom',Stashes='stash',BalanceManages='balance_manage',Garages='garage',Safe='safe'},
        raidprices    = Config.Raid.Price,
        graffitiicons = Config.Graffiti.Icons,
        levels        = Config.Levels,
        tasks         = tasks,
        externaltasks = extTasks,
        clean_timer   = td.clean_timer,
        clean_timer2  = td.clean_timer2,
        clean_rep     = Config.Graffiti.CleanReputation,
        graffiti_timer  = td.graffiti_timer,
        graffiti_timer2 = td.graffiti_timer2,
        place_rep     = Config.Graffiti.PlaceReputation,
        maptable      = BuildMapTable(job.name),
    })
end)

-- ============================================================
--  NUI USE-BUTTON ROUTER
-- ============================================================

RegisterNetEvent('brutal_gangs:server:UseButton')
AddEventHandler('brutal_gangs:server:UseButton', function(data)
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    local act  = data.action

    if     act == 'upgrade'           then Action_Upgrade(src, gang, data)
    elseif act == 'setmemberrank'     then Action_SetRank(src, gang, data)
    elseif act == 'invite'            then Action_Invite(src, gang, data)
    elseif act == 'kick'              then Action_Kick(src, gang, data)
    elseif act == 'createrank'        then Action_CreateRank(src, gang, data)
    elseif act == 'deleterank'        then Action_DeleteRank(src, gang, data)
    elseif act == 'unlock'            then Action_UnlockLevel(src, gang)
    elseif act == 'scout'             then Action_Scout(src, gang, data)
    elseif act == 'raid'              then Action_Raid(src, gang, data)
    elseif act == 'friend'            then Action_Friend(src, gang, data)
    elseif act == 'balance'           then Action_Balance(src, gang, data)
    elseif act == 'changegangpic'     then Action_ChangeIcon(src, gang, data)
    elseif act == 'mapdata'           then Action_MapData(src, gang, data)
    elseif act == 'marker'            then Action_Marker(src, gang, data)
    elseif act == 'starttask'         then Action_StartTask(src, gang, data)
    elseif act == 'startexternaltask' then Action_StartExternalTask(src, gang, data)
    elseif act == 'addplayer'         then Admin_AddPlayer(src, data)
    elseif act == 'reopen_admin_panel'then Admin_ReopenPanel(src)
    elseif act == 'deletegang'        then Admin_DeleteGang(src, data)
    elseif act == 'creategang'        then Admin_CreateGang(src, data)
    elseif act == 'savegang'          then Admin_SaveGang(src, data)
    end
end)

-- ============================================================
--  NUI TRIGGER-CALLBACK ROUTER
-- ============================================================

RegisterNetEvent('brutal_gangs:server:TriggerCallback')
AddEventHandler('brutal_gangs:server:TriggerCallback', function(name, data, cbId)
    local src = source
    if name == 'brutal_gangs:callback:GetClosestPlayer' then
        CB_GetClosestPlayer(src, cbId)
    end
end)

function CB_GetClosestPlayer(src, cbId)
    local ped    = GetPlayerPed(src)
    local myPos  = GetEntityCoords(ped)
    local myId   = GetPlayerIdentifier(src)
    local result = {}

    for _, pid in ipairs(GetAllPlayers()) do
        if pid ~= src then
            local pPed = GetPlayerPed(pid)
            local pPos = GetEntityCoords(pPed)
            local dist = #(myPos - pPos)
            if dist <= 10.0 then
                result[#result+1] = {
                    id   = pid,
                    name = GetPlayerDisplayName(pid),
                    dist = dist,
                }
            end
        end
    end

    table.sort(result, function(a,b) return a.dist < b.dist end)
    TriggerClientEvent('brutal_gangs:client:CallbackResult', src, cbId, result)
end

-- ============================================================
--  ACTIONS
-- ============================================================

function Action_Upgrade(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.settings then NotifyPlayer(src,3); return end
    local up = data.upgradeTable
    if not up or not up.price then return end
    local p = up.price
    if (p.money or 0) > 0 and gang.balance < p.money then NotifyPlayer(src,19); return end
    if (p.rep   or 0) > 0 and gang.rep    < p.rep   then NotifyPlayer(src,19); return end
    if (p.money or 0) > 0 then gang.balance = gang.balance - p.money end
    if (p.rep   or 0) > 0 then gang.rep    = gang.rep    - p.rep   end
    SaveGang(gang)
    NotifyPlayer(src,18)
    RefreshGangMenu(gang.job_name)
end

function Action_SetRank(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.edit_ranks then NotifyPlayer(src,3); return end
    local targetId   = data.id
    local rankName   = data.rankname
    local rd, grade  = GetRankData(gang, rankName)
    if not rd then NotifyPlayer(src,13); return end
    local found = false
    for _, m in ipairs(gang.members) do
        if m.identifier == targetId then m.rank = rankName; found = true; break end
    end
    if not found then NotifyPlayer(src,12); return end
    for _, pid in ipairs(GetAllPlayers()) do
        if GetPlayerIdentifier(pid) == targetId then
            SetPlayerJob_(pid, gang.job_name, grade)
            NotifyPlayer(pid, 33, rd.label)
            if Config.SaveLastGang then
                MySQL.query('INSERT INTO brutal_gangs_lastgang (identifier,job_name,rank) VALUES (?,?,?) ON DUPLICATE KEY UPDATE rank=?',
                    {targetId, gang.job_name, rankName, rankName})
            end
            break
        end
    end
    SaveGang(gang)
    NotifyPlayer(src,18)
    RefreshGangMenu(gang.job_name)
end

function Action_Invite(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.invite then NotifyPlayer(src,3); return end
    local targetSrc = tonumber(data.id)
    if not targetSrc then NotifyPlayer(src,12); return end
    local targetId = GetPlayerIdentifier(targetSrc)
    if not targetId then NotifyPlayer(src,12); return end
    for _, m in ipairs(gang.members) do
        if m.identifier == targetId then NotifyPlayer(src,26); return end
    end
    local cap = GetCapacity(gang.level)
    if #gang.members >= cap.members then NotifyPlayer(src,24); return end
    local rankName = data.rankname or 'member'
    if not GetRankData(gang, rankName) then rankName = 'member' end
    PendingInvites[targetId] = {
        from_job   = gang.job_name,
        from_label = gang.job_label,
        rank       = rankName,
        expires    = os.time() + 30,
    }
    TriggerClientEvent('brutal_gangs:client:ShowInvitation', targetSrc, gang.job_label)
    NotifyPlayer(src,4)
end

RegisterNetEvent('brutal_gangs:server:AcceptInvite')
AddEventHandler('brutal_gangs:server:AcceptInvite', function()
    local src = source
    local id  = GetPlayerIdentifier(src)
    if not id then return end
    local inv = PendingInvites[id]
    if not inv or os.time() > inv.expires then PendingInvites[id] = nil; return end
    local gang = GangsCache[inv.from_job]
    if not gang then PendingInvites[id] = nil; return end
    local _, grade = GetRankData(gang, inv.rank)
    gang.members[#gang.members+1] = {identifier=id, name=GetPlayerDisplayName(src), rank=inv.rank}
    SetPlayerJob_(src, gang.job_name, grade)
    if Config.SaveLastGang then
        MySQL.query('INSERT INTO brutal_gangs_lastgang (identifier,job_name,rank) VALUES (?,?,?) ON DUPLICATE KEY UPDATE job_name=?,rank=?',
            {id, gang.job_name, inv.rank, gang.job_name, inv.rank})
    end
    SaveGang(gang)
    PendingInvites[id] = nil
    NotifyPlayer(src,5)
    TriggerClientEvent('brutal_gangs:client:SetupHQ', src, gang.job_name, gang.hq, gang.coords)
    RefreshGangMenu(gang.job_name)
end)

RegisterNetEvent('brutal_gangs:server:DeclineInvite')
AddEventHandler('brutal_gangs:server:DeclineInvite', function()
    local id = GetPlayerIdentifier(source)
    if id then PendingInvites[id] = nil end
end)

function Action_Kick(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.edit_ranks then NotifyPlayer(src,3); return end
    local targetId = data.id
    local topRank  = GetHighestRank(gang)
    for _, m in ipairs(gang.members) do
        if m.identifier == targetId and topRank and m.rank == topRank.name then NotifyPlayer(src,28); return end
    end
    local removed = false
    for i = #gang.members,1,-1 do
        if gang.members[i].identifier == targetId then table.remove(gang.members,i); removed=true; break end
    end
    if not removed then NotifyPlayer(src,12); return end
    local noneJob = Config['Core']:upper() == 'QBCORE' and Config.NoneJob.qb or Config.NoneJob.esx
    for _, pid in ipairs(GetAllPlayers()) do
        if GetPlayerIdentifier(pid) == targetId then
            SetPlayerJob_(pid, noneJob, 0)
            NotifyPlayer(pid,7)
            TriggerClientEvent('brutal_gangs:client:RemoveHQ', pid)
            break
        end
    end
    if Config.SaveLastGang then
        MySQL.query('UPDATE brutal_gangs_lastgang SET job_name=NULL,rank=NULL WHERE identifier=?', {targetId})
    end
    SaveGang(gang)
    NotifyPlayer(src,6)
    RefreshGangMenu(gang.job_name)
end

function Action_CreateRank(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.edit_ranks then NotifyPlayer(src,3); return end
    local label = data.ranklabel
    if not label or #label < 3 or #label > 12 then NotifyPlayer(src,34); return end
    local cap = GetCapacity(gang.level)
    if #gang.ranks >= cap.ranks then NotifyPlayer(src,24); return end
    local rname = string.lower(string.gsub(label,' ','_'))
    for _, r in ipairs(gang.ranks) do if r.name == rname then NotifyPlayer(src,13); return end end
    local pt = data.table or {}
    local newRank = {
        name  = rname,
        label = label,
        permissions = {
            settings     = pt[1] == true,
            invite       = pt[2] == true,
            edit_ranks   = pt[3] == true,
            tasks        = pt[4] == true,
            scoutandraid = pt[5] == true,
        },
    }
    local leader = table.remove(gang.ranks, #gang.ranks)
    gang.ranks[#gang.ranks+1] = newRank
    gang.ranks[#gang.ranks+1] = leader
    SaveGang(gang)
    NotifyPlayer(src,14)
    RefreshGangMenu(gang.job_name)
end

function Action_DeleteRank(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.edit_ranks then NotifyPlayer(src,3); return end
    local rname = data.rankname
    if not rname or rname == 'member' or rname == GetHighestRank(gang).name then NotifyPlayer(src,28); return end
    for _, m in ipairs(gang.members) do if m.rank == rname then NotifyPlayer(src,16); return end end
    for i = #gang.ranks,1,-1 do if gang.ranks[i].name == rname then table.remove(gang.ranks,i); break end end
    SaveGang(gang)
    NotifyPlayer(src,15)
    RefreshGangMenu(gang.job_name)
end

function Action_UnlockLevel(src, gang)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.invite then NotifyPlayer(src,3); return end
    local next = gang.level + 1
    local lc   = Config.Levels[next]
    if not lc then NotifyPlayer(src,24); return end
    local p = lc.price
    if p then
        if (p.money or 0) > 0 and gang.balance < p.money then NotifyPlayer(src,19); return end
        if (p.rep   or 0) > 0 and gang.rep    < p.rep   then NotifyPlayer(src,19); return end
        if (p.money or 0) > 0 then gang.balance = gang.balance - p.money end
        if (p.rep   or 0) > 0 then gang.rep    = gang.rep    - p.rep   end
    end
    gang.level = next
    SaveGang(gang)
    BroadcastToGang(gang.job_name, 'brutal_gangs:client:notify', 'Gangs', Config.Notify[38][2]..' '..next, 5000, 'success')
    RefreshGangMenu(gang.job_name)
end

function Action_Friend(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.scoutandraid then NotifyPlayer(src,3); return end
    local tJob = data.targetgang
    if not tJob or not GangsCache[tJob] or tJob == gang.job_name then NotifyPlayer(src,8); return end
    if data.status then
        if not TableContains(gang.friends, tJob) then gang.friends[#gang.friends+1] = tJob end
    else
        for i = #gang.friends,1,-1 do if gang.friends[i] == tJob then table.remove(gang.friends,i) end end
    end
    SaveGang(gang)
    NotifyPlayer(src,18)
    RefreshGangMenu(gang.job_name)
end

function Action_Balance(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local amount = tonumber(data.amount)
    if not amount or amount <= 0 then return end
    if data.type == 'deposit' then
        if GetPlayerMoney(src) < amount then NotifyPlayer(src,40); return end
        RemovePlayerMoney(src, amount)
        gang.balance = gang.balance + amount
        SaveGang(gang)
        TriggerClientEvent('brutal_gangs:client:UpdateBalance', src, gang.balance)
    elseif data.type == 'withdraw' then
        local perms = GetPlayerPermissions(src, gang)
        if not perms.settings then NotifyPlayer(src,3); return end
        if gang.balance < amount then NotifyPlayer(src,39); return end
        gang.balance = gang.balance - amount
        AddPlayerMoney(src, amount)
        SaveGang(gang)
        TriggerClientEvent('brutal_gangs:client:UpdateBalance', src, gang.balance)
    end
    RefreshGangMenu(gang.job_name)
end

function Action_ChangeIcon(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.settings then NotifyPlayer(src,3); return end
    local idx  = tonumber(data.id)
    local icon = idx and Config.Graffiti.Icons[idx]
    if not icon then NotifyPlayer(src,70); return end
    gang.graffiti_icon = icon.png
    SaveGang(gang)
    NotifyPlayer(src,18)
    RefreshGangMenu(gang.job_name)
end

function Action_MapData(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    gang.mapdata = data.mapdata or {}
    SaveGang(gang)
end

function Action_Marker(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.settings then NotifyPlayer(src,3); return end
    local mtype = data.type
    local key   = data.key
    local idx   = tonumber(data.index)
    if mtype == 'pin' then
        TriggerClientEvent('brutal_gangs:client:PinMarker', src, data.coords)
        NotifyPlayer(src,32)
    elseif mtype == 'delete' then
        if gang.coords[key] and gang.coords[key][idx] then
            table.remove(gang.coords[key], idx)
            SaveGang(gang)
            NotifyPlayer(src,42)
            BroadcastToGang(gang.job_name,'brutal_gangs:client:SetupHQ', gang.job_name, gang.hq, gang.coords)
        end
    elseif mtype == 'edit' or mtype == 'create' then
        TriggerClientEvent('brutal_gangs:client:StartCoordsEdit', src, key, idx, mtype)
    end
end

RegisterNetEvent('brutal_gangs:server:SaveCoords')
AddEventHandler('brutal_gangs:server:SaveCoords', function(key, idx, coords, editType)
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    if not gang.coords[key] then gang.coords[key] = {} end
    if editType == 'create' then
        gang.coords[key][#gang.coords[key]+1] = coords
    elseif editType == 'edit' and gang.coords[key][idx] then
        gang.coords[key][idx] = coords
    end
    SaveGang(gang)
    NotifyPlayer(src,55)
    BroadcastToGang(gang.job_name,'brutal_gangs:client:SetupHQ', gang.job_name, gang.hq, gang.coords)
    RefreshGangMenu(gang.job_name)
end)

function Action_StartTask(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.tasks then NotifyPlayer(src,3); return end
    local task = Config.Tasks[data.task]
    if not task then return end
    TriggerClientEvent('brutal_gangs:client:StartTask', src, data.task, task)
    NotifyPlayer(src,36)
end

function Action_StartExternalTask(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.tasks then NotifyPlayer(src,3); return end
    local task = Config.ExternalTasks[data.task]
    if not task then return end
    TriggerClientEvent(data.event, src)
    NotifyPlayer(src,36)
end

-- ============================================================
--  GARAGE
-- ============================================================

RegisterNetEvent('brutal_gangs:server:OpenGarageMenu')
AddEventHandler('brutal_gangs:server:OpenGarageMenu', function()
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    local cap = GetCapacity(gang.level)
    MySQL.query('SELECT * FROM brutal_gangs_garages WHERE job_name=?', {gang.job_name}, function(rows)
        local vehicles = {}
        for _, r in ipairs(rows) do
            vehicles[#vehicles+1] = {
                id          = r.id,
                name        = r.name or r.plate,
                vehicleProps = json.decode(r.vehicle),
                type        = r.type,
                out         = r.out == 1,
            }
        end
        TriggerClientEvent('brutal_gangs:client:OpenGarageMenu', src, {
            maxvehicles    = cap.vehicles,
            storedvehicles = #vehicles,
            table          = vehicles,
            currencyforms  = {balance=Config.MoneyForm, rep=Config.Locales.ReputationForm},
        })
    end)
end)

RegisterNetEvent('brutal_gangs:server:SpawnVehicle')
AddEventHandler('brutal_gangs:server:SpawnVehicle', function(plate)
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    MySQL.query('SELECT * FROM brutal_gangs_garages WHERE job_name=? AND plate=?', {gang.job_name, plate}, function(rows)
        if #rows == 0 then NotifyPlayer(src,21); return end
        local row = rows[1]
        if row.out == 1 then NotifyPlayer(src,66); return end
        local hqCfg = Config.HQS[gang.hq]
        local spawnCoords = nil
        if gang.coords.Garages and #gang.coords.Garages > 0 then
            spawnCoords = gang.coords.Garages[1].spawn or gang.coords.Garages[1]
        elseif hqCfg and hqCfg.DefaultCoords.Garages and #hqCfg.DefaultCoords.Garages > 0 then
            spawnCoords = hqCfg.DefaultCoords.Garages[1].spawn
        end
        MySQL.query('UPDATE brutal_gangs_garages SET out=1 WHERE id=?', {row.id})
        TriggerClientEvent('brutal_gangs:client:SpawnVehicle', src, {
            vehicleProps = json.decode(row.vehicle),
            spawnCoords  = spawnCoords,
            garage_id    = row.id,
        })
    end)
end)

RegisterNetEvent('brutal_gangs:server:StoreVehicle')
AddEventHandler('brutal_gangs:server:StoreVehicle', function(plate, vehicleProps, garage_id)
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    if garage_id then
        MySQL.query('UPDATE brutal_gangs_garages SET out=0,vehicle=? WHERE id=? AND job_name=?',
            {json.encode(vehicleProps), garage_id, gang.job_name})
        NotifyPlayer(src,55)
    else
        local cap = GetCapacity(gang.level)
        MySQL.query('SELECT COUNT(*) as cnt FROM brutal_gangs_garages WHERE job_name=?', {gang.job_name}, function(r)
            if r[1].cnt >= cap.vehicles then NotifyPlayer(src,24); return end
            local model = vehicleProps.model or plate
            MySQL.query('INSERT INTO brutal_gangs_garages (job_name,plate,vehicle,type,name,out) VALUES (?,?,?,?,?,0)',
                {gang.job_name, plate, json.encode(vehicleProps), 1, model})
            NotifyPlayer(src,22,plate)
        end)
    end
end)

-- ============================================================
--  BALANCE MENU (from HQ zone)
-- ============================================================

RegisterNetEvent('brutal_gangs:server:OpenBalanceMenu')
AddEventHandler('brutal_gangs:server:OpenBalanceMenu', function()
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    TriggerClientEvent('brutal_gangs:client:OpenBalanceMenu', src, {
        balance       = gang.balance,
        currencyforms = {balance=Config.MoneyForm, rep=Config.Locales.ReputationForm},
    })
end)

-- ============================================================
--  CLOAKROOM
-- ============================================================

RegisterNetEvent('brutal_gangs:server:OpenCloakroomMenu')
AddEventHandler('brutal_gangs:server:OpenCloakroomMenu', function()
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    TriggerClientEvent('brutal_gangs:client:OpenCloakroomMenu', src, {table = gang.clothes or {}})
end)

RegisterNetEvent('brutal_gangs:server:SaveClothes')
AddEventHandler('brutal_gangs:server:SaveClothes', function(clothesData)
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.settings then return end
    gang.clothes = clothesData
    SaveGang(gang)
    NotifyPlayer(src,55)
end)

-- ============================================================
--  GRAFFITI
-- ============================================================

RegisterNetEvent('brutal_gangs:server:PlaceGraffiti')
AddEventHandler('brutal_gangs:server:PlaceGraffiti', function(coords, prop, heading, size)
    if not Config.Graffiti.Use then return end
    local src  = source
    local id   = GetPlayerIdentifier(src)
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang or not id then return end
    -- Timer check
    local now = os.time()
    local gl  = Config.Graffiti.LimitPerMember * 60
    local gt  = GraffitiTimers[id]
    if gt and gt.graffiti and gt.graffiti > 0 and (now - gt.graffiti) < gl then NotifyPlayer(src,60); return end
    -- Max per gang
    MySQL.query('SELECT COUNT(*) as cnt FROM brutal_gangs_graffiti WHERE job_name=?', {gang.job_name}, function(r)
        if r[1].cnt >= Config.Graffiti.MaxGraffitiPerGang then NotifyPlayer(src,45); return end
        MySQL.query('INSERT INTO brutal_gangs_graffiti (job_name,coords,prop,heading,size) VALUES (?,?,?,?,?)',
            {gang.job_name, json.encode(coords), prop, heading or 0, size or 0.5},
            function(insertId)
                if not GraffitiTimers[id] then GraffitiTimers[id] = {} end
                GraffitiTimers[id].graffiti = now
                MySQL.query('INSERT INTO brutal_gangs_timers (identifier,graffiti_timer) VALUES (?,?) ON DUPLICATE KEY UPDATE graffiti_timer=?',
                    {id, now, now})
                gang.rep = gang.rep + Config.Graffiti.PlaceReputation
                SaveGang(gang)
                TriggerClientEvent('brutal_gangs:client:SpawnGraffiti', -1, {
                    id=insertId, job_name=gang.job_name, coords=coords, prop=prop, heading=heading or 0, size=size or 0.5,
                })
            end)
    end)
end)

RegisterNetEvent('brutal_gangs:server:CleanGraffiti')
AddEventHandler('brutal_gangs:server:CleanGraffiti', function(graffitiId)
    if not Config.Graffiti.Use then return end
    local src  = source
    local id   = GetPlayerIdentifier(src)
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang or not id then return end
    local now = os.time()
    local cl  = Config.Graffiti.CleanLimitPerMember * 60
    local ct  = GraffitiTimers[id]
    if ct and ct.clean and ct.clean > 0 and (now - ct.clean) < cl then NotifyPlayer(src,61); return end
    MySQL.query('SELECT * FROM brutal_gangs_graffiti WHERE id=?', {graffitiId}, function(rows)
        if #rows == 0 then NotifyPlayer(src,46); return end
        local row = rows[1]
        if row.job_name == gang.job_name then return end
        MySQL.query('DELETE FROM brutal_gangs_graffiti WHERE id=?', {graffitiId})
        if not GraffitiTimers[id] then GraffitiTimers[id] = {} end
        GraffitiTimers[id].clean = now
        MySQL.query('INSERT INTO brutal_gangs_timers (identifier,clean_timer) VALUES (?,?) ON DUPLICATE KEY UPDATE clean_timer=?',
            {id, now, now})
        gang.rep = gang.rep + Config.Graffiti.CleanReputation
        SaveGang(gang)
        TriggerClientEvent('brutal_gangs:client:RemoveGraffiti', -1, graffitiId)
        if Config.Graffiti.CleanGraffitiNotifyAlert then
            BroadcastToGang(row.job_name,'brutal_gangs:client:notify','Gangs',Config.Notify[71][2],5000,'info')
            if Config.Graffiti.CleanGraffitiBlipAlert.use then
                local c = json.decode(row.coords)
                BroadcastToGang(row.job_name,'brutal_gangs:client:AddGraffitiCleanBlip', c, Config.Graffiti.CleanGraffitiBlipAlert)
            end
        end
    end)
end)

RegisterNetEvent('brutal_gangs:server:GetGraffitiData')
AddEventHandler('brutal_gangs:server:GetGraffitiData', function()
    local src = source
    MySQL.query('SELECT * FROM brutal_gangs_graffiti', {}, function(rows)
        local out = {}
        for _, r in ipairs(rows) do
            out[#out+1] = {id=r.id, job_name=r.job_name, coords=json.decode(r.coords), prop=r.prop, heading=r.heading, size=r.size}
        end
        TriggerClientEvent('brutal_gangs:client:LoadGraffiti', src, out)
    end)
end)

-- ============================================================
--  SCOUT
-- ============================================================

function Action_Scout(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.scoutandraid then NotifyPlayer(src,3); return end
    local tJob = data.targetgang
    if not tJob or not GangsCache[tJob] or tJob == gang.job_name then NotifyPlayer(src,8); return end
    if ActiveScouts[gang.job_name] then NotifyPlayer(src,57); return end
    local online = 0
    for _, pid in ipairs(GetAllPlayers()) do
        local pj = GetPlayerJob_(pid)
        if pj and pj.name == gang.job_name then online = online + 1 end
    end
    if online < Config.Scout.MinimumOnlineMembers then NotifyPlayer(src,37); return end
    ActiveScouts[gang.job_name] = {targetgang=tJob, time_left=Config.Scout.MaximumTime*60, points=0}
    BroadcastToGang(gang.job_name,'brutal_gangs:client:OpenScoutingMenu',{time=Config.Scout.MaximumTime, members=online, points=0})
    NotifyPlayer(src,36)
    Citizen.CreateThread(function()
        while ActiveScouts[gang.job_name] do
            Citizen.Wait(10000)
            local s = ActiveScouts[gang.job_name]
            if not s then break end
            s.time_left = s.time_left - 10
            if s.time_left <= 0 then
                local tGang = GangsCache[tJob]
                if s.points >= 100 and tGang then
                    if not gang.scouts then gang.scouts = {} end
                    gang.scouts[tJob] = {
                        job_label = tGang.job_label,
                        date      = os.date(Config.DateFormat),
                        members   = #tGang.members,
                        level     = tGang.level,
                        safe      = tGang.level > 0 and Config.Levels[tGang.level].safe and tostring(Config.Levels[tGang.level].safe.size) or '',
                    }
                    gang.rep = gang.rep + 500
                    SaveGang(gang)
                    BroadcastToGang(gang.job_name,'brutal_gangs:client:ShowTaskEnd',{title='success',description='scout2',money=0,reputation=500, currencyforms={balance=Config.MoneyForm,rep=Config.Locales.ReputationForm}})
                else
                    BroadcastToGang(gang.job_name,'brutal_gangs:client:ShowTaskEnd',{title='failed',description='scout3',money=0,reputation=0, currencyforms={balance=Config.MoneyForm,rep=Config.Locales.ReputationForm}})
                end
                BroadcastToGang(gang.job_name,'brutal_gangs:client:HideScoutingMenu')
                ActiveScouts[gang.job_name] = nil
                break
            else
                BroadcastToGang(gang.job_name,'brutal_gangs:client:UpdateScoutingMenu',{time=math.ceil(s.time_left/60), members=online, points=math.floor(s.points)})
            end
        end
    end)
end

RegisterNetEvent('brutal_gangs:server:ReportInScoutZone')
AddEventHandler('brutal_gangs:server:ReportInScoutZone', function(inZone)
    local job = GetPlayerJob_(source)
    if not job then return end
    local s = ActiveScouts[job.name]
    if s and inZone then s.points = math.min(100, s.points + 2) end
end)

-- ============================================================
--  RAID
-- ============================================================

function Action_Raid(src, gang, data)
    if not gang then NotifyPlayer(src,8); return end
    local perms = GetPlayerPermissions(src, gang)
    if not perms.scoutandraid then NotifyPlayer(src,3); return end
    local lc = Config.Levels[gang.level]
    if not lc or not lc.raid or not lc.raid.available then NotifyPlayer(src,24); return end
    local tJob  = data.targetgang
    local tGang = tJob and GangsCache[tJob]
    if not tGang or tJob == gang.job_name then NotifyPlayer(src,8); return end
    if ActiveRaids[gang.job_name] then NotifyPlayer(src,57); return end
    if RaidCooldowns[gang.job_name] and (os.time()-RaidCooldowns[gang.job_name]) < Config.Raid.Limit*3600 then NotifyPlayer(src,37); return end
    local p = Config.Raid.Price
    if (p.money or 0) > 0 and gang.balance < p.money then NotifyPlayer(src,19); return end
    if (p.rep   or 0) > 0 and gang.rep    < p.rep   then NotifyPlayer(src,19); return end
    local online = 0
    for _, pid in ipairs(GetAllPlayers()) do
        local pj = GetPlayerJob_(pid)
        if pj and pj.name == gang.job_name then online = online + 1 end
    end
    if online < Config.Raid.MinimumOnlineMembers then NotifyPlayer(src,37); return end
    if (p.money or 0) > 0 then gang.balance = gang.balance - p.money end
    if (p.rep   or 0) > 0 then gang.rep    = gang.rep    - p.rep   end
    SaveGang(gang)
    local cf = {balance=Config.MoneyForm, rep=Config.Locales.ReputationForm}
    ActiveRaids[gang.job_name] = {targetgang=tJob, time_left=Config.Raid.MaximumTime*60, points1=0, points2=100}
    local hudBase = {time=Config.Raid.MaximumTime, label1=gang.job_label, label2=tGang.job_label, points1=0, points2=100, currencyforms=cf}
    BroadcastToGang(gang.job_name,'brutal_gangs:client:OpenRaidMenu', hudBase)
    BroadcastToGang(tJob,'brutal_gangs:client:notify','Gangs',Config.Notify[41][2],5000,'info')
    BroadcastToGang(tJob,'brutal_gangs:client:OpenRaidMenu', hudBase)
    NotifyPlayer(src,36)
    Citizen.CreateThread(function()
        while ActiveRaids[gang.job_name] do
            Citizen.Wait(5000)
            local rd = ActiveRaids[gang.job_name]
            if not rd then break end
            rd.time_left = rd.time_left - 5
            local hud = {time=math.ceil(rd.time_left/60), label1=gang.job_label, label2=tGang.job_label,
                         points1=math.floor(rd.points1), points2=math.floor(rd.points2), currencyforms=cf}
            BroadcastToGang(gang.job_name,'brutal_gangs:client:UpdateRaidMenu', hud)
            BroadcastToGang(tJob,'brutal_gangs:client:UpdateRaidMenu', hud)
            local atkWin = rd.points1 >= 100
            local defWin = rd.time_left <= 0 and rd.points1 < 100
            if atkWin or defWin then
                RaidCooldowns[gang.job_name] = os.time()
                local wr = Config.Raid.WinReward
                local lr = Config.Raid.LossReward
                if atkWin then
                    if wr.use then gang.balance=gang.balance+wr.money; gang.rep=gang.rep+wr.rep; SaveGang(gang) end
                    if lr.use then tGang.balance=tGang.balance+lr.money; tGang.rep=tGang.rep+lr.rep; SaveGang(tGang) end
                    BroadcastToGang(gang.job_name,'brutal_gangs:client:ShowTaskEnd',{title='success',description='raid4',money=wr.use and wr.money or 0,reputation=wr.use and wr.rep or 0,currencyforms=cf})
                    BroadcastToGang(tJob,'brutal_gangs:client:ShowTaskEnd',{title='failed',description='raid3',money=lr.use and lr.money or 0,reputation=lr.use and lr.rep or 0,currencyforms=cf})
                    if Config.Raid.StashLooting.use then
                        BroadcastToGang(gang.job_name,'brutal_gangs:client:StartStashLoot', tJob, Config.Raid.StashLooting.time)
                    end
                else
                    tGang.rep = tGang.rep + 500; SaveGang(tGang)
                    BroadcastToGang(gang.job_name,'brutal_gangs:client:ShowTaskEnd',{title='failed',description='raid3',money=0,reputation=0,currencyforms=cf})
                    BroadcastToGang(tJob,'brutal_gangs:client:ShowTaskEnd',{title='success',description='raid4',money=0,reputation=500,currencyforms=cf})
                end
                BroadcastToGang(gang.job_name,'brutal_gangs:client:HideRaidMenu')
                BroadcastToGang(tJob,'brutal_gangs:client:HideRaidMenu')
                ActiveRaids[gang.job_name] = nil
                break
            end
        end
    end)
end

RegisterNetEvent('brutal_gangs:server:ReportInRaidZone')
AddEventHandler('brutal_gangs:server:ReportInRaidZone', function(inZone, isAttacker)
    local job = GetPlayerJob_(source)
    if not job then return end
    for aJob, rd in pairs(ActiveRaids) do
        if aJob == job.name or rd.targetgang == job.name then
            if inZone then
                if job.name == aJob then
                    rd.points1 = math.min(100, rd.points1 + 0.5)
                    rd.points2 = math.max(0,   100 - rd.points1)
                else
                    rd.points1 = math.max(0,   rd.points1 - 0.2)
                    rd.points2 = math.min(100, 100 - rd.points1)
                end
            end
            break
        end
    end
end)

-- ============================================================
--  ADMIN COMMANDS
-- ============================================================

RegisterCommand(Config.Commands.EditGangs.Command, function(source, args)
    local src = source
    if not IsAdminGroup(src) then NotifyPlayer(src,3); return end
    local adminTable = {}
    for hqKey, hqCfg in pairs(Config.HQS) do
        local existGang = nil
        for _, g in pairs(GangsCache) do if g.hq == hqKey then existGang = g; break end end
        local entry = {
            hq      = hqKey,
            name    = existGang and existGang.job_name  or '',
            label   = existGang and existGang.job_label or '',
            balance = existGang and existGang.balance   or 0,
            rep     = existGang and existGang.rep       or 0,
            pos     = {x=hqCfg.MiddlePoint.x, y=hqCfg.MiddlePoint.y, z=hqCfg.MiddlePoint.z},
        }
        if existGang then
            entry.members = {}
            for _, m in ipairs(existGang.members) do
                local rd = GetRankData(existGang, m.rank)
                entry.members[#entry.members+1] = {
                    identifier = m.identifier,
                    name       = m.name,
                    rank       = rd and {name=rd.name,label=rd.label} or {name=m.rank,label=m.rank},
                }
            end
            entry.ranks = existGang.ranks
        end
        adminTable[#adminTable+1] = entry
    end
    table.sort(adminTable, function(a,b) return a.hq < b.hq end)
    TriggerClientEvent('brutal_gangs:client:OpenEditGangsMenu', src, {table=adminTable})
end, false)

RegisterCommand(Config.Commands.SetGangLeader.Command, function(source, args)
    local src = source
    if not IsAdminGroup(src) then NotifyPlayer(src,3); return end
    if not args[1] then NotifyPlayer(src,51); return end
    local tSrc = tonumber(args[1])
    if not tSrc then NotifyPlayer(src,12); return end
    local tId  = GetPlayerIdentifier(tSrc)
    if not tId then NotifyPlayer(src,12); return end
    local tJob = GetPlayerJob_(tSrc)
    local gang = tJob and GangsCache[tJob.name]
    if not gang then NotifyPlayer(src,8); return end
    local top = GetHighestRank(gang)
    for _, m in ipairs(gang.members) do
        if m.identifier == tId then
            if m.rank == top.name then NotifyPlayer(src,9); return end
            m.rank = top.name; break
        end
    end
    local _, grade = GetRankData(gang, top.name)
    SetPlayerJob_(tSrc, gang.job_name, grade)
    SaveGang(gang)
    NotifyPlayer(src,10); NotifyPlayer(tSrc,11)
    RefreshGangMenu(gang.job_name)
end, false)

RegisterCommand(Config.Commands.GetGangVehicleBack.Command, function(source, args)
    local src  = source
    local job  = GetPlayerJob_(src)
    local gang = job and GangsCache[job.name]
    if not gang then NotifyPlayer(src,8); return end
    if not args[1] then NotifyPlayer(src,23); return end
    local target = table.concat(args, ' ')
    if target == 'all' then
        MySQL.query('UPDATE brutal_gangs_garages SET out=0 WHERE job_name=?', {gang.job_name})
        NotifyPlayer(src,22,'all vehicles')
    else
        MySQL.query('SELECT id FROM brutal_gangs_garages WHERE job_name=? AND plate=? AND out=1', {gang.job_name, target}, function(r)
            if #r == 0 then NotifyPlayer(src,23); return end
            MySQL.query('UPDATE brutal_gangs_garages SET out=0 WHERE id=?', {r[1].id})
            NotifyPlayer(src,22,target)
        end)
    end
end, false)

function Admin_AddPlayer(src, data)
    if not IsAdminGroup(src) then NotifyPlayer(src,3); return end
    local jobName = data.job
    local gang    = jobName and GangsCache[jobName]
    if not gang then NotifyPlayer(src,8); return end
    local rawId     = data.id
    local targetSrc = tonumber(rawId)
    local targetId  = targetSrc and GetPlayerIdentifier(targetSrc) or rawId
    if not targetId then NotifyPlayer(src,12); return end
    for _, m in ipairs(gang.members) do if m.identifier == targetId then NotifyPlayer(src,26); return end end
    local name = targetSrc and GetPlayerDisplayName(targetSrc) or 'Unknown'
    gang.members[#gang.members+1] = {identifier=targetId, name=name, rank='member'}
    if targetSrc then
        SetPlayerJob_(targetSrc, gang.job_name, 0)
        TriggerClientEvent('brutal_gangs:client:SetupHQ', targetSrc, gang.job_name, gang.hq, gang.coords)
    end
    SaveGang(gang)
    NotifyPlayer(src,5)
    Admin_ReopenPanel(src)
end

function Admin_ReopenPanel(src)
    if not IsAdminGroup(src) then return end
    TriggerEvent(Config.Commands.EditGangs.Command, src, {})
end

function Admin_DeleteGang(src, data)
    if not IsAdminGroup(src) then NotifyPlayer(src,3); return end
    local jn   = data.job_name
    local gang = jn and GangsCache[jn]
    if not gang then NotifyPlayer(src,8); return end
    local noneJob = Config['Core']:upper() == 'QBCORE' and Config.NoneJob.qb or Config.NoneJob.esx
    for _, pid in ipairs(GetAllPlayers()) do
        local pj = GetPlayerJob_(pid)
        if pj and pj.name == jn then
            SetPlayerJob_(pid, noneJob, 0)
            TriggerClientEvent('brutal_gangs:client:RemoveHQ', pid)
        end
    end
    MySQL.query('DELETE FROM brutal_gangs WHERE job_name=?', {jn})
    MySQL.query('DELETE FROM brutal_gangs_garages WHERE job_name=?', {jn})
    MySQL.query('DELETE FROM brutal_gangs_graffiti WHERE job_name=?', {jn})
    GangsCache[jn] = nil
    NotifyPlayer(src,42)
    Admin_ReopenPanel(src)
end

function Admin_CreateGang(src, data)
    if not IsAdminGroup(src) then NotifyPlayer(src,3); return end
    local jn = data.job_name; local jl = data.job_label; local hq = data.hq
    if not jn or #jn < 3 or not jl or #jl < 3 then NotifyPlayer(src,53); return end
    if string.find(jn,' ') then NotifyPlayer(src,67); return end
    if not hq or not Config.HQS[hq] then NotifyPlayer(src,31); return end
    for _, g in pairs(GangsCache) do if g.hq == hq then NotifyPlayer(src,30); return end end
    if GangsCache[jn] then NotifyPlayer(src,2); return end
    local bal = tonumber(data.balance) or 0
    local rep = tonumber(data.reputation) or 0
    local dr  = DefaultRanks()
    local dc  = DefaultCoords(hq)
    local newGang = {job_name=jn,job_label=jl,balance=bal,rep=rep,level=0,hq=hq,graffiti_icon='None.png',
                     ranks=dr,coords=dc,scouts={},friends={},members={},mapdata={},clothes={}}
    MySQL.query('INSERT INTO brutal_gangs (job_name,job_label,balance,rep,level,hq,graffiti_icon,ranks,coords,scouts,friends,members,mapdata,clothes) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?,?)',
        {jn,jl,bal,rep,0,hq,'None.png',json.encode(dr),json.encode(dc),json.encode({}),json.encode({}),json.encode({}),json.encode({}),json.encode({})},
        function(insertId)
            if insertId then
                GangsCache[jn] = newGang
                if Config.SetJobAfterCreate then SetPlayerJob_(src, jn, 0) end
                NotifyPlayer(src,54)
                Admin_ReopenPanel(src)
            end
        end)
end

function Admin_SaveGang(src, data)
    if not IsAdminGroup(src) then NotifyPlayer(src,3); return end
    local gang = GangsCache[data.job_name]
    if not gang then NotifyPlayer(src,8); return end
    if data.job_label and #data.job_label >= 3 then gang.job_label = data.job_label end
    if data.balance    ~= nil then gang.balance = tonumber(data.balance)    or gang.balance end
    if data.reputation ~= nil then gang.rep     = tonumber(data.reputation) or gang.rep     end
    SaveGang(gang)
    NotifyPlayer(src,55)
    RefreshGangMenu(gang.job_name)
    Admin_ReopenPanel(src)
end

-- ============================================================
--  EXPORTS
-- ============================================================

exports('isPlayerInGangJob', function(source)
    local job = GetPlayerJob_(source)
    return job and GangsCache[job.name] ~= nil or false
end)

exports('playerGangRank', function(source)
    local job = GetPlayerJob_(source)
    local gang = job and GangsCache[job.name]
    if not gang then return 0 end
    local id = GetPlayerIdentifier(source)
    local rn = id and GetMemberRankName(gang, id)
    local _, grade = GetRankData(gang, rn or 'member')
    return grade
end)

exports('playerGangRankName', function(source)
    local job = GetPlayerJob_(source)
    local gang = job and GangsCache[job.name]
    if not gang then return '' end
    local id = GetPlayerIdentifier(source)
    local rn = id and GetMemberRankName(gang, id)
    local rd = rn and GetRankData(gang, rn)
    return rd and rd.label or ''
end)

exports('getGangLabelbyName', function(jobName)
    local gang = GangsCache[jobName]
    return gang and gang.job_label or ''
end)
