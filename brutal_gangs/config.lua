----------------------------------------------------------------------------------------------
-------------------------------------| BRUTAL GANGS :) |--------------------------------------
----------------------------------------------------------------------------------------------

--[[
Hi, thank you for buying our script, We are very grateful!

For help join our Discord server:     https://discord.gg/85u2u5c8q9
More informations about the script:   https://docs.brutalscripts.com
--]]

Config = {
    Core = 'ESX',  -- 'ESX' / 'QBCORE' | Other core setting on the 'core' folder.
    Inventory = 'ox_inventory', -- 'ox_inventory' / 'qb_inventory' / 'quasar_inventory' / 'chezza_inventory' / 'codem_inventory' / 'core_inventory' / 'origen_inventory' / 'ps-inventory' / 'tgiann-inventory' // Custom can be add in the cl_utils.lua!!!
    Wardrobe = 'illenium_appearance', -- 'default' / 'ak47_clothing' / 'codem_apperance' / 'fivem_appearance' / 'illenium_appearance' / 'qb_clothing' / 'raid_clothes' / 'rcore_clothes' / 'rcore_clothing' / 'sleek_clothestore' / 'tgiann_clothing' // Custom can be add in the cl_utils.lua!!!
    TextUI = 'ox_lib', -- false / 'brutal_textui' / 'ox_lib' / 'okokTextUI' / 'ESXTextUI' / 'QBDrawText' // Custom can be add in the cl_utils.lua!!!
    Target = '', -- 'oxtarget' / 'qb-target' // if the TextUI is set to false target will step its place. | The Target cannot be false.
    BrutalNotify = false, -- Buy here: (4€+VAT) https://store.brutalscripts.com | Or set up your own notify >> cl_utils.lua
    BrutalKeys = false, -- Buy here: (15€+VAT) https://store.brutalscripts.com | Or set up your own if you're using a different vehicle key >> cl_utils.lua
    SteamName = false, -- true = Steam name | false = character name
    DateFormat = '%d/%m/%Y', -- Date format

    SaveLastGang = true, -- true / false || If true, it saves the player's last gang, and when they set their job back to that gang, they will regain their previous rank. (This will only work if they set their job back from a non gang job like a taxi job.)
    SetJobAfterCreate = false, -- true / false || if true, it sets the player's job/gang to the one created.
    NoneJob = {esx = "unemployed", qb = "none"},
    LockPick = {resourcename = "lockpick"}, -- You can change the name of the lockpick script if you're using one of the scripts with this name.
    EnableCayoPericoMap = false, -- If your server has the "cayo perico" dlc, turn this to "true" and you will see the island in the gangmenu map.

    HQBlip = {use = true, sprite = 40, color = 32, size = 0.8},
    Marker = {marker = 20, bobUpAndDown = true, rotate = false, size = {0.3, 0.2, 0.2}, rgb = {15, 100, 210}},

    Commands = {
        GangMenu = {
            Command = 'gangmenu', 
            Suggestion = 'To open the gang menu',
            Control = '',  -- Controls list:  https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
        },

        GetGangVehicleBack = {
            Command = 'getgangvehicleback', --  /getgangvehicleback all | /getgangvehicleback DHR 432
            Suggestion = 'To get back your vehicle(s)'
        },

        CreateGraffiti = {
            Command = 'graffiti',
            Suggestion = 'To create a new graffiti',
            Item = "spraycan"
        },

        CleanGraffiti = {
            Command = 'cleangraffiti',
            Suggestion = 'To clean a graffiti',
            Item = "sprayremover"
        },

        -- Admin commands

        EditGangs = {
            AdminGroups = {'superadmin', 'admin', 'mod', 'god'},
            Command = 'editgangs', 
            Suggestion = 'To edit the gangs'
        },

        SetGangLeader = {
            AdminGroups = {'superadmin', 'admin', 'mod', 'god'},
            Command = 'setgangleader', 
            Suggestion = 'To set up the gang leader'
        },
    },

    Levels = {
        [0] = {
            maxMembersCount = 15,

            vehicles = {amount = 1, price = nil},
            stash = {size = 50, price = nil},
            ranks = {amount = 3, price = nil},
            raid = {available = false, price = nil},
        },

        [1] = {
            price = {money = 200000, rep = 5000},
            maxMembersCount = 15,

            vehicles = {amount = 2, price = nil},
            stash = {size = 125, price = nil},
            safe = {available = true, size = 20, price = nil},
            ranks = {amount = 5, price = nil},
            raid = {available = false, price = nil},
        },

        [2] = {
            price = {money = 750000, rep = 15000},
            maxMembersCount = 15,

            vehicles = {amount = 5, price = nil},
            stash = {size = 225, price = nil},
            safe = {available = true, size = 30, price = nil},
            ranks = {amount = 8, price = nil},
            raid = {available = false, price = nil},
        },

        [3] = {
            price = {money = 2500000, rep = 50000},
            maxMembersCount = 15,

            vehicles = {amount = 9, price = nil},
            stash = {size = 500, price = nil},
            safe = {available = true, size = 40, price = nil},
            ranks = {amount = 12, price = nil},
            raid = {available = false, price = nil},
        },
    },

    HQS = {
        ["1002militia"] = {
            MapPosition = {
                vector2(-2300.82, 3280.37),
                vector2(-2354.68, 3186.41),
                vector2(-2417.99, 3223.24),
                vector2(-2375.00, 3300.16),
                vector2(-2342.55, 3304.16),
            },

            MiddlePoint = vector3(-2341.94, 3257.58, 31.83),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-2349.8396, 3267.9885, 32.8108),
                },

                BalanceManages = {
                    vector3(-2345.89, 3268.28, 32.81),
                },

                Garages = {
                    {
                        open = vector3(-2312.1899, 3273.3562, 32.8269),
                        spawn = vector4(-2316.86, 3282.79, 31.83, 321)
                    },
                },
            },
        },
        ["GH3"] = {
            MapPosition = {
                vector2(133.41, 42.25),
                vector2(123.45, 50.45),
                vector2(62.08, 71.83),
                vector2(49.48, 37.79),
                vector2(122.64, 14.73),
            },

            MiddlePoint = vector3(90.75, 49.17, 73.52),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(100.2576, 53.7378, 73.5208),
                },

                BalanceManages = {
                    vector3(92.6461, 49.3510, 73.5208),
                },

                Garages = {
                    {
                        open = vector3(125.0854, 36.1139, 72.7545),
                        spawn = vector4(133.85, 33.36, 71.49, 248)
                    },
                },
            },
        },
        ["48st"] = {
            MapPosition = {
                vector2(-1437.19, -653.74),
                vector2(-1457.98, -626.90),
                vector2(-1511.25, -666.23),
                vector2(-1486.67, -689.13),
            },

            MiddlePoint = vector3(-1468.22, -657.16, 29.50),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-1489.8451, -671.3959, 33.3812),
                },

                BalanceManages = {
                    vector3(-1477.7150, -677.6039, 29.0422),
                },

                Garages = {
                    {
                        open = vector3(-1489.8634, -664.4741, 28.9431),
                        spawn = vector4(-1488.33, -672.73, 28.94, 129)
                    },
                },
            },
        },
        ["GMF"] = {
            MapPosition = {
                vector2(-31.75, 375.45),
                vector2(-47.91, 340.46),
                vector2(-32.99, 334.86),
                vector2(-16.43, 367.85),
            },

            MiddlePoint = vector3(-35.59, 344.29, 113.91),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-25.7928, 367.0280, 114.8372),
                },

                BalanceManages = {
                    vector3(-34.3197, 348.0015, 113.9976),
                },

                Garages = {
                    {
                        open = vector3(-71.9510, 308.1721, 107.8598),
                        spawn = vector4(-74.24, 302.53, 106.81, 155)
                    },
                },
            },
        },
        ["HSM"] = {
            MapPosition = {
                vector2(1601.87, 3743.02),
                vector2(1579.45, 3774.26),
                vector2(1553.75, 3754.33),
                vector2(1576.40, 3723.56),
            },

            MiddlePoint = vector3(1579.75, 3753.56, 34.72),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(1588.7775, 3738.9280, 38.1206),
                },

                BalanceManages = {
                    vector3(1579.3088, 3733.0098, 38.1207),
                },

                Garages = {
                    {
                        open = vector3(1577.9587, 3749.6792, 34.6863),
                        spawn = vector4(1578.82, 3758.84, 34.74, 10)
                    },
                },
            },
        },
        ["2CS"] = {
            MapPosition = {
                vector2(-1393.75, 220.48),
                vector2(-1346.14, 278.76),
                vector2(-1319.43, 297.96),
                vector2(-1290.69, 299.75),
                vector2(-1275.98, 290.80),
                vector2(-1266.51, 272.43),
                vector2(-1249.38, 257.18),
                vector2(-1243.05, 245.45)
            },

            MiddlePoint = vector3(-1309.00, 258.06, 62.68),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-1383.7766, 267.9625, 61.2384),
                },

                BalanceManages = {
                    vector3(-1273.7603, 315.9747, 65.5117),
                },

                Garages = {
                    {
                        open = vector3(-1297.5629, 279.0987, 64.7890),
                        spawn = vector4(-1291.05, 281.15, 64.79, 244)
                    },
                },
            },
        },
        ["ZTG"] = {
            MapPosition = {
                vector2(-176.74, -1673.98),
                vector2(-172.57, -1690.20),
                vector2(-152.35, -1707.59),
                vector2(-145.07, -1699.72),
                vector2(-137.73, -1703.92),
                vector2(-125.10, -1686.41),
                vector2(-154.20, -1662.46),
            },

            MiddlePoint = vector3(-152.50, -1687.49, 32.87),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-200.8618, -1707.7511, 32.6641),
                },

                BalanceManages = {
                    vector3(-143.4026, -1694.5688, 36.1701),
                },

                Garages = {
                    {
                        open = vector3(-203.06, -1730.07, 32.66),
                        spawn = vector4(-206.11, -1738.66, 31.45, 229)
                    },
                },
            },
        },
        ["Yardies"] = {
            MapPosition = {
                vector2(-1113.19, -1554.33),
                vector2(-1163.16, -1589.24),
                vector2(-1197.34, -1538.69),
                vector2(-1147.80, -1504.25)
            },

            MiddlePoint = vector3(-1152.21, -1526.25, 4.26),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-1145.4415, -1514.5229, 10.6327),
                },

                BalanceManages = {
                    vector3(-1156.6676, -1517.3601, 10.6327),
                },

                Garages = {
                    {
                        open = vector3(-1153.1967, -1520.8894, 5.1712),
                        spawn = vector4(-1158.84, -1515.42, 4.20, 33)
                    },
                },
            },
        },
        ["TTT"] = {
            MapPosition = {
                vector2(-878.14, -1479.15),
                vector2(-960.31, -1513.03),
                vector2(-936.16, -1544.27),
                vector2(-932.05, -1550.01),
                vector2(-899.86, -1538.66),
                vector2(-873.83, -1512.05)
            },

            MiddlePoint = vector3(-908.63, -1512.70, 5.02),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-912.2808, -1511.8584, 5.0242),
                },

                BalanceManages = {
                    vector3(-880.4753, -1503.6702, 5.2438),
                },

                Garages = {
                    {
                        open = vector3(-887.7798, -1488.4578, 5.0241),
                        spawn = vector4(-895.96, -1491.14, 5.02, 108)
                    },
                },
            },
        },
        ["Cartel De Santos"] = {
            MapPosition = {
                vector2(1349.18, 1141.55),
                vector2(1349.53, 1153.40),
                vector2(1364.51, 1161.50),
                vector2(1363.79, 1185.51),
                vector2(1415.51, 1185.29),
                vector2(1428.60, 1174.67),
                vector2(1429.32, 1122.31),
                vector2(1369.34, 1123.64),
                vector2(1365.04, 1135.32),
                vector2(1355.87, 1135.68)
            },

            MiddlePoint = vector3(1388.46, 1138.49, 114.33),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(1390.1294, 1132.3271, 114.3345),
                },

                BalanceManages = {
                    vector3(1395.4485, 1152.8839, 114.3568),
                },

                Garages = {
                    {
                        open = vector3(1369.2516, 1152.2021, 113.7591),
                        spawn = vector4(1360.70, 1158.88, 113.76, 16)
                    },
                },
            },
        },
        ["31st"] = {
            MapPosition = {
                vector2(-1717.1707763672, -423.20040893555),
                vector2(-1665.4591064453, -464.92263793945),
                vector2(-1707.9138183594, -516.98834228516),
                vector2(-1731.0102539062, -495.51931762695),
                vector2(-1737.7535400391, -468.54150390625),
                vector2(-1734.1555175781, -449.38262939453)
            },

            MiddlePoint = vector3(-1707.560425, -466.654938, 41.630737),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-1709.670288, -481.054932, 41.647583),
                },

                BalanceManages = {
                    vector3(-1706.848389, -453.389008, 42.641724),
                },

                Garages = {
                    {
                        open = vector3(-1718.452759, -459.626373, 38.597778),
                        spawn = vector4(-1719.085693, -456.474731, 38.850586, 8.503937)
                    },
                },
            },
        },
        ["55th Street"] = {
            MapPosition = {
                vector2(1456.0299072266, -1480.9171142578),
                vector2(1434.2280273438, -1472.9826660156),
                vector2(1406.7338867188, -1472.4384765625),
                vector2(1362.9559326172, -1501.7745361328),
                vector2(1307.3782958984, -1510.7966308594),
                vector2(1304.9241943359, -1512.451171875),
                vector2(1310.8356933594, -1536.3059082031),
                vector2(1315.7000732422, -1561.7039794922),
                vector2(1337.1700439453, -1593.1342773438),
                vector2(1341.1458740234, -1594.0004882812),
                vector2(1348.1271972656, -1589.6400146484),
                vector2(1400.1516113281, -1550.4072265625),
                vector2(1442.5183105469, -1519.3553466797)
            },

            MiddlePoint = vector3(1379.393433, -1530.487915, 56.643921),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(1391.010986, -1508.281372, 58.430054),
                },

                BalanceManages = {
                    vector3(1379.182373, -1514.901123, 58.430054),
                },

                Garages = {
                    {
                        open = vector3(1371.336304, -1517.960449, 57.638062),
                        spawn = vector4(1372.971436, -1522.905518, 56.643921, 201.259842)
                    },
                },
            },
        },
        ["55th Blvd"] = {
            MapPosition = {
                vector2(-113.10911560059, 409.2961730957),
                vector2(49.66605758667, 341.34606933594),
                vector2(25.173505783081, 286.49731445312),
                vector2(19.674411773682, 281.89819335938),
                vector2(15.306796073914, 279.45971679688),
                vector2(10.532405853271, 278.16522216797),
                vector2(8.931547164917, 279.59661865234),
                vector2(-10.536015510559, 282.5817565918),
                vector2(-12.8317527771, 283.21829223633),
                vector2(-70.651336669922, 299.41134643555),
                vector2(-83.670013427734, 304.6819152832),
                vector2(-114.99362945557, 320.89248657227),
                vector2(-120.23857879639, 325.0969543457),
                vector2(-129.63291931152, 335.97671508789),
                vector2(-133.17097473145, 344.14154052734),
                vector2(-133.82472229004, 350.82089233398),
                vector2(-132.19415283203, 358.00482177734)
            },

            MiddlePoint = vector3(-55.199997, 346.734070, 112.248291),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-77.327469, 364.575836, 112.433716),
                },

                BalanceManages = {
                    vector3(-60.843952, 360.540649, 113.040283),
                },

                Garages = {
                    {
                        open = vector3(-54.131863, 350.676941, 112.433716),
                        spawn = vector4(-55.608788, 347.116486, 111.843994, 153.070862)
                    },
                },
            },
        },
        ["Die Grinchin"] = {
            MapPosition = {
                vector2(-135.79666137695, -371.95196533203),
                vector2(-55.377193450928, -400.09811401367),
                vector2(-38.025409698486, -405.30038452148),
                vector2(-23.597944259644, -360.15353393555),
                vector2(-2.8165254592896, -311.12936401367),
                vector2(-1.1667377948761, -303.46939086914),
                vector2(-2.6116871833801, -297.60824584961),
                vector2(-9.4764461517334, -286.39324951172),
                vector2(-13.031380653381, -284.25149536133),
                vector2(-56.469135284424, -268.08383178711),
                vector2(-70.39518737793, -267.84130859375),
                vector2(-78.524551391602, -269.82418823242),
                vector2(-89.564193725586, -273.30130004883),
                vector2(-98.628791809082, -279.85922241211),
                vector2(-105.34671783447, -287.98217773438),
                vector2(-107.89677429199, -292.3232421875),
                vector2(-109.55358123779, -296.82241821289)
            },

            MiddlePoint = vector3(-74.334061, -338.254944, 42.153076),
            HQCanBeCaptured = false,

            DefaultCoords = {
                Cloakrooms = {
                    vector3(0.7138, -1819.6553, 29.1527),
                },
    
                Stashes = {
                    vector3(-88.483513, -360.778015, 42.355347),
                },

                BalanceManages = {
                    vector3(-97.2047, -357.7499, 42.3697),
                },

                Garages = {
                    {
                        open = vector3(-114.290108, -367.476929, 37.957520),
                        spawn = vector4(-119.617584, -365.683502, 36.356812, 70.866142)
                    },
                },
            },
        },
    },

    Scout = {
        MaximumTime = 15, -- in minutes
        MinimumOnlineMembers = 1, -- minimum members online to start
    },

    Raid = {
        Price = {money = 15000, rep = 1750},
        MaximumTime = 30, -- in minutes
        MinimumOnlineMembers = 1, -- minimum members online to start
        CooldownAfterDeath = 10, -- in minutes
        WinReward = {use = true, money = 15000, rep = 1750}, -- The reward given to the attacking gang if they win the raid.
        LossReward = {use = true, money = 300, rep = 750}, -- The reward given to the defending gang if they lose the defense.
        StashLooting = {use = true, time = 5}, -- use: true / false | time = 1 = 1min
        Limit = 72, -- in hours
        TimeZoneLimit = { -- Gangs can only raid each other between the set time range {'starting time', 'ending time'} | If you don't set anything they can raid at any time of the day if the other conditions are right.
            -- {"18:00", "20:00"},
            -- {"12:00", "14:00"},
        },
    },

    Graffiti = {
        Use = true, -- You can disable the whole graffiti placing / cleaning part of our script if you set this to false.
        ShowDistance = 100.0,

        MinDistances = 10.0,
        MaxGraffitiPerGang = 25,

        LimitPerMember = 10, -- in minutes
        CleanLimitPerMember = 10, -- in minutes

        SmartPlacing = false, -- true / false

        PlaceReputation = 50,
        CleanReputation = 25,

        DisableControls = {24,257,25,263,32,34,31,30,45,22,44,37,23,288,289,170,167,73,199,59,71,72,36,47,264,257,140,141,142,143,75}, -- Disabled controls

        CleanGraffitiNotifyAlert = true,
        CleanGraffitiBlipAlert = {use = true, sprite = 161, color = 2, size = 0.8, time = 1}, -- use: true / false | time: 1 = 1min

        BlacklistedZones = {
            {coords = vector3(455.81, -997.04, 43.69), radius = 200.0}, -- Police
            {coords = vector3(324.76, -585.72, 59.15), radius = 100.0}, -- Hospital
            {coords = vector3(-376.73, -119.47, 40.73), radius = 100.0}, -- Mechanic
        },

        Icons = {
            {name = "None", prop = "", png = "None.png"}, -- this is the basic one, do not edit it.
            {name = "Vagos", prop = "sprays_vagos", png = "Vagos.png"},
            {name = "The Mandnem", prop = "sprays_mandem", png = "The_Mandnem.png"},
            {name = "The Guild", prop = "sprays_guild", png = "The_Guild.png"},
            {name = "Street Team", prop = "sprays_st", png = "Street_Team.png"},
            {name = "Seaside", prop = "sprays_seaside", png = "Seaside.png"},
            {name = "SCU", prop = "sprays_scu", png = "SCU.png"},
            {name = "Rust", prop = "sprays_rust", png = "Rust.png"},
            {name = "Ron", prop = "sprays_ron", png = "Ron.png"},
            {name = "Ramee", prop = "sprays_ramee", png = "Ramee.png"},
            {name = "NBC", prop = "sprays_nbc", png = "NBC.png"},
            {name = "Mayhem", prop = "sprays_mayhem", png = "Mayhem.png"},
            {name = "Lost MC", prop = "sprays_lost", png = "Lost_MC.png"},
            {name = "Kingz", prop = "sprays_kingz", png = "Kingz.png"},
            {name = "Hydra", prop = "sprays_hydra", png = "Hydra.png"},
            {name = "Hoa", prop = "sprays_hoa", png = "Hoa.png"},
            {name = "Gulag Gang", prop = "sprays_gg", png = "Gulag_Gang.png"},
            {name = "GSF", prop = "sprays_gsf", png = "GSF.png"},
            {name = "Chang Gang", prop = "sprays_cg", png = "Chang_Gang.png"},
            {name = "Cerberus", prop = "sprays_cerberus", png = "Cerberus.png"},
            {name = "BSK", prop = "sprays_bsk", png = "BSK.png"},
            {name = "Bondi Boys MC", prop = "sprays_bcf", png = "Bondi_Boys_Mc.png"},
            {name = "BCF", prop = "sprays_bcf", png = "BCF.png"},
            {name = "Ballas", prop = "sprays_ballas", png = "Ballas.png"},
            {name = "Angels", prop = "sprays_angels", png = "Angels.png"},
        },
    },

    Tasks = {},

    ExternalTasks = {
        /*["external_1"] = {
            Label = "EXAMPLE TASK",
            Description = "You must eliminate a high-value target quickly and discreetly, leaving no witnesses behind.",
            TimeToRestart = 1440, -- in minutes
            event = 'brutal_gangs:client:utils:StartExternalTask', -- Put here any client sided event which starts a robbery or a heist
        },*/
    },
   
    -----------------------------------------------------------
    -----------------------| TRANSLATE |-----------------------
    -----------------------------------------------------------

    MoneyForm = '$', -- Money form

    Locales = {
        CurrencyForm = "USD",
        ReputationForm = "REP",

        DefaultGradeName = "Member",

        Cloakrooms = "Cloakroom",
        Stashes = "Stash",
        BalanceManages = "Balance Manage",
        Garages = "Garage",
        Safe = "Safe",
        
        MemberRankName = "Member",
        LeaderRankName = "Leader",

        CoordsEditingText = "~y~Press ~INPUT_CELLPHONE_SELECT~ to set the new coords.~w~\nPress ~INPUT_CELLPHONE_CANCEL~ to ~r~cancel~w~ the process.",
        GraffitiPlacingText = "~y~Press ~INPUT_CELLPHONE_SELECT~ to create the graffiti.~w~\n~g~Scroll ~INPUT_WEAPON_WHEEL_NEXT~ ~w~ to change size.\nPress ~INPUT_CELLPHONE_CANCEL~ to ~r~cancel~w~ the process.",

        TaskStart = "Task Start",

        Blips = {
            HQ = "HQ",

            Safe = "Safe",
            Vehicle = "Vehicle",
            House = "House",
            Port = "Port",
            Boat = "Boat",
            Drop = "Drop",
            Company = "Company",
            DrugSelling = "Drug Selling",
            Money = "Get Money",
            Homeless = "Homeless",
            MeetingPoint = "Meeting point",
            Target = "Target",
        }
    },

    Texts = {
        [1] = {'[E] - Dress Menu', 38, 'Open the dress menu', 'fa-solid fa-person-half-dress'},
        [2] = {'[E] - Stash Menu', 38, 'Open the stash menu', 'fa-solid fa-box-open'}, 
        [3] = {'[E] - Garage Menu', 38, 'Open the garage menu', 'fa-solid fa-warehouse'}, 
        [4] = {'[E] - Vehicle storage', 38, 'To storage the vehicle', 'fa-solid fa-car'}, 
        [5] = {'[E] - Safe Menu', 38, 'Open the safe menu', 'fa-solid fa-shield'}, 
        [6] = {'[E] - Balance Manage', 38, 'Open the balance menu', 'fa-solid fa-coins'}, 
        [7] = {'[E] - Continue the task', 38},
        [8] = {'[E] - Start the task', 38},  
    },
    
    -- Notify function EDITABLE >> cl_utils.lua
    Notify = { 
        [1] = {"Gangs", "You're too far!", 5000, "error"},
        [2] = {"Gangs", "The job already exists!", 5000, "error"},
        [3] = {"Gangs", "You don't have permission to do this.", 5000, "error"},
        [4] = {"Gangs", "You've successfully invited a new member!", 5000, "success"},
        [5] = {"Gangs", "You've been successfully added to a gang!", 5000, "success"},
        [6] = {"Gangs", "You've kicked them out of the gang!", 5000, "success"},
        [7] = {"Gangs", "You've been kicked out of the gang!", 5000, "info"},
        [8] = {"Gangs", "Invalid Gang!", 5000, "error"},
        [9] = {"Gangs", "S/he is already a leader!", 5000, "error"},
        [10] = {"Gangs", "You have successfully added a new leader!", 5000, "success"},
        [11] = {"Gangs", "You're a gang leader now!", 5000, "info"},
        [12] = {"Gangs", "Invalid Player ID!", 5000, "error"},
        [13] = {"Gangs", "This rank already exists!", 5000, "error"},
        [14] = {"Gangs", "You've successfully created the new rank!", 5000, "success"},
        [15] = {"Gangs", "You've deleted the selected rank!", 5000, "success"},
        [16] = {"Gangs", "Before deleting make sure that nobody have this rank!", 5000, "error"},
        [17] = {"Gangs", "For example: /setgangleader [id] [job]", 5000, "error"},
        [18] = {"Gangs", "Successfully update!", 5000, "success"},
        [19] = {"Gangs", "There isn't enough money for that!", 5000, "error"},
        [20] = {"Gangs", "You can't turn this vehicle into a gang car because it's not yours!", 7000, "error"},
        [21] = {"Gangs", "The vehicle is not in the garage!", 5000, "error"},
        [22] = {"Gangs", "You've got it back:", 5000, "success"},
        [23] = {"Gangs", "No vehicle to get back!", 5000, "error"},
        [24] = {"Gangs", "Upgrade needed for this action!", 5000, "error"},
        [25] = {"Gangs", "Another vehicle occupies the space!", 5000, "error"},
        [26] = {"Gangs", "S/he is already a member of the group!", 5000, "error"},
        [27] = {"Gangs", "Fill in all the fields!", 5000, "error"},
        [28] = {"Gangs", "You cannot delete it!", 5000, "error"},
        [29] = {"Gangs", "You're too far from the middle of hq!", 5000, "error"},
        [30] = {"Gangs", "This HQ is already in use!", 5000, "error"},
        [31] = {"Gangs", "Invalid HQ! The hq isn't defined in the config!", 5000, "error"},
        [32] = {"Gangs", "Successful pin!", 5000, "success"},
        [33] = {"Gangs", "Your rank has been changed to:", 5000, "info"},
        [34] = {"Gangs", "The rank's name must be between 3-12 characters!", 5000, "error"},
        [35] = {"Gangs", "You have already reached today's limit!", 5000, "error"},
        [36] = {"Gangs", "You've successfully started!", 5000, "success"},
        [37] = {"Gangs", "You cannot start it right now!", 5000, "error"},
        [38] = {"Gangs", "New level of gang:", 5000, "success"},
        [39] = {"Gangs", "There isn't that much money available in the safe!", 5000, "error"},
        [40] = {"Gangs", "You don't have enough money!", 5000, "error"},
        [41] = {"Gangs", "Your gang is under attack!", 5000, "info"},
        [42] = {"Gangs", "You have successfully deleted the job!", 5000, "success"},
        [43] = {"Gangs", "You cannot put graffiti on this place.", 5000, "error"},
        [44] = {"Gangs", "Someone has already put graffiti nearby.", 5000, "error"},
        [45] = {"Gangs", "You have reached maximum graffiti in the team!", 5000, "error"},
        [46] = {"Gangs", "There is no near graffiti!", 5000, "error"},
        [47] = {"Gangs", "You do not have the necessary item!", 5000, "error"},
        [48] = {"Gangs", "You have to get out of the car!", 5000, "error"},
        [49] = {"Gangs", "You have to park your car here!", 5000, "error"},
        [50] = {"Gangs", "You failed!", 5000, "error"},
        [51] = {"Gangs", "For example: /setgangleader [player id]", 5000, "error"},
        [52] = {"Gangs", "No drugs on your hands!", 5000, "error"},
        [53] = {"Gangs", "The gang name and label must be at least 3 characters long!", 5000, "error"},
        [54] = {"Gangs", "You have successfully created the job!", 5000, "success"},
        [55] = {"Gangs", "You have successfully saved it!", 5000, "success"},
        [56] = {"Gangs", "The task has failed!", 5000, "error"},
        [57] = {"Gangs", "There is already a task in progress!", 5000, "error"},
        [58] = {"Gangs", "The selected task is already in use!", 5000, "error"},
        [59] = {"Gangs", "You have successfully completed the task!", 5000, "success"},
        [60] = {"Gangs", "You can only graffiti every 10 minutes! Try again later!", 5000, "error"},
        [61] = {"Gangs", "You can only clean graffiti every 10 minutes!", 5000, "error"},
        [62] = {"Gangs", "They all must die!", 5000, "error"},
        [63] = {"Gangs", "The vehicle must be empty!", 5000, "error"},
        [64] = {"Gangs", "There must be a vehicle near!", 5000, "error"},
        [65] = {"Gangs", "Catch the homeless man!", 5000, "info"},
        [66] = {"Gangs", "Already in progress!", 5000, "error"},
        [67] = {"Gangs", "No spaces in the gang name!", 5000, "error"},
        [68] = {"Gangs", "You are not able to open the menu!", 5000, "error"},
        [69] = {"Gangs", "The player must be a gang member first!", 5000, "error"},
        [70] = {"Gangs", "The gang icon must be selected in the menu!", 5000, "error"},
        [71] = {"Gangs", "Someone cleaned your gang's graffiti! Marked on the map!", 5000, "info"},
    },

    Webhooks = {
        Locale = {
            ['editGangDatas1'] = "⌛ Gang details updated...",
            ['gangCreation1'] = "🆕 New gang has been created...",
            ['gangDeleted1'] = "🆕 Gang has been deleted...",
            ['scout1'] = "🔍 They got the data from another gang...",
            ['raidStart1'] = "⚔️ Raid has started...",
            ['raidEnd1'] = "⚔️ Raid has ended...",

            ['editGangDatas2'] = "edited the gang's data.",
            ['gangCreation2'] = "created a new gang.",
            ['gangDeleted2'] = "deleted a gang.",
            ['scout2'] = "started the scouting...",
            ['raidStart2'] = "started a raid...",

            ['Identifier'] = "Identifier",
            ['GangName'] = "Gang Name",
            ['GangLabel'] = "Gang Label",
            ['Balance'] = "Balance",
            ['Reputation'] = "Reputation Points",
            ['Status'] = "Status 📈",
            ['Enemy'] = "Enemy 😈",
            ['TargetGang'] = "Target Gang",
            ['Table'] = "Table",
            ['Lost'] = "LOST",
            ['Won'] = "WON",

            ['Time'] = "Time ⏲️"
        },

        -- To change a webhook color you need to set the decimal value of a color, you can use this website to do that - https://www.mathsisfun.com/hexadecimal-decimal-colors.html
        Colors = {
            ['editGangDatas1'] = 3093151, 
            ['gangCreation1'] = 3145375,
            ['gangDeleted1'] = 16121856,
            ['scout1'] = 3145375,
            ['raidStart1'] = 3145375,
            ['raidEnd1'] = 5845663,
        }
    },
}

