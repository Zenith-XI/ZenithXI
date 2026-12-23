-- ZenithXI mob reposition template (modules/zenith-public/lua/3-complete/mobs/mob_reposition_template.lua).
--
-- LSB spawns every Locus mob in Bibiki Bay. The module's Bibiki_Bay Zone.onInitialize override runs
-- zxi.mobHelpers.zoneInitReposition, which despawns and disallows respawn for the spawns outside each
-- name's limit: every Locus_Bight_Rarab (limit 0), all Locus_Camelopard but spawns 4, 7, 11, 13, 17,
-- 18 and 22, Locus_Ghost_Crab past the first 20 and Locus_Hypnos_Eft past the first 6. Spawn numbers
-- are positions in zone:queryEntitiesByName, as in the module. The module's old position overrides
-- are gone (region-placed spawns re-roll their point every life), so only the culling is checked.
--
-- Needs Bibiki_Bay enabled in zone_settings (zoneip not 0), as in sql/zone_settings.sql; a disabled
-- zone never runs Zone.onInitialize.

describe('Zenith mob reposition template', function()
    local culls =
    {
        { name = 'Locus_Bight_Rarab', keep = {}                                                 },
        { name = 'Locus_Camelopard',  keep = { [4] = true, [7] = true, [11] = true, [13] = true, [17] = true, [18] = true, [22] = true } },
        { name = 'Locus_Ghost_Crab',  keepFirst = 20                                            },
        { name = 'Locus_Hypnos_Eft',  keepFirst = 6                                             },
    }

    local function isKept(cull, idx)
        if cull.keepFirst then
            return idx <= cull.keepFirst
        end

        return cull.keep[idx] == true
    end

    for _, cull in ipairs(culls) do
        it(string.format('keeps culled %s spawns from coming back', cull.name), function()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.BIBIKI_BAY })
            local mobs   = player:getZone():queryEntitiesByName(cull.name)
            assert(#mobs > 0, string.format('precondition: no %s in Bibiki Bay', cull.name))

            local zoneScript = xi.zones.Bibiki_Bay and xi.zones.Bibiki_Bay.Zone
            assert(zoneScript and zoneScript.onInitialize, 'precondition: Bibiki_Bay Zone.lua never loaded (zone disabled in zone_settings?)')

            -- Let the culled spawns fade, then run the respawn timers. xi_test respawns nothing without SPAWN
            -- ticks: 16 are 480s, past every timer the culled spawns could have pending (Locus mobs: 60s / 330s).
            xi.test.world:skipTime(120)
            for _ = 1, 16 do
                xi.test.world:tick(xi.tick.SPAWN)
            end

            local keptUp = 0
            for idx, mob in ipairs(mobs) do
                if isKept(cull, idx) then
                    if mob:isSpawned() then
                        keptUp = keptUp + 1
                    end
                else
                    assert(not mob:isSpawned(), string.format('%s spawn %d (%d) is up, it should be culled', cull.name, idx, mob:getID()))
                end
            end

            -- the kept spawns still come up, so the culled ones being down is not just an empty zone
            if cull.keepFirst or next(cull.keep) then
                assert(keptUp > 0, string.format('precondition: none of the kept %s spawns is up', cull.name))
            end
        end)
    end

    -- Fixed expectations for the reviewed dungeon populations. IDs here are test fixtures only:
    -- a same-count upstream ID/index change must not silently select different spawns.
    -- Shared-slot members may legitimately be down; every other retained spawn must be up.
    local dungeonCases =
    {
        {
            zone = xi.zone.KING_RANPERRES_TOMB,
            zoneName = 'King_Ranperres_Tomb',
            families =
            {
                { name = 'Locus_Armet_Beetle', count = 16, culled = { 17555952, 17555953, 17555954, 17555955, 17555960, 17555961, 17555962, 17555963 } },
                { name = 'Locus_Cutlass_Scorpion', count = 12, culled = { 17555786, 17555791, 17555856, 17555857, 17555867, 17555868, 17555869 } },
                {
                    name = 'Locus_Dire_Bat',
                    count = 90,
                    culled =
                    {
                        17555780, 17555784, 17555796, 17555797, 17555798, 17555807, 17555808, 17555811,
                        17555812, 17555819, 17555820, 17555849, 17555852, 17555853, 17555861, 17555865,
                        17555872, 17555873, 17555877, 17555897, 17555900, 17555901, 17555904, 17555905,
                        17555908, 17555909, 17555913, 17555916, 17555917, 17555920, 17555921, 17555924,
                        17555925, 17555936, 17555937,
                    },
                },
                { name = 'Locus_Hati', count = 13, culled = { 17555815, 17555816, 17555825, 17555830, 17555835, 17555845, 17555926 } },
                { name = 'Locus_Lemures', count = 2, culled = { 17555933 } },
                { name = 'Locus_Spartoi_Sorcerer', count = 17, culled = { 17555828, 17555829, 17555839, 17555844, 17555881, 17555886 } },
                { name = 'Locus_Spartoi_Warrior', count = 17, culled = { 17555822, 17555832, 17555837, 17555879, 17555884, 17555888 } },
                { name = 'Locus_Thousand_Eyes', count = 10, culled = {} },
                { name = 'Locus_Tomb_Worm', count = 10, culled = { 17555945, 17555946, 17555947 } },
            },
        },
        {
            zone = xi.zone.DANGRUF_WADI,
            zoneName = 'Dangruf_Wadi',
            families =
            {
                {
                    name = 'Goblin_Bladesmith',
                    count = 8,
                    culled =
                    {
                        17559810,
                    },
                    pooled = { 17559858 },
                },
                { name = 'Goblin_Brigand', count = 11, culled = { 17559702, 17559705 } },
                {
                    name = 'Goblin_Bushwhacker',
                    count = 8,
                    culled =
                    {
                        17559826,
                    },
                    pooled = { 17559859 },
                },
                { name = 'Goblin_Headsman', count = 12, culled = { 17559718 } },
                { name = 'Goblin_Healer', count = 12, culled = { 17559713 } },
                { name = 'Prim_Pika', count = 26, culled = { 17559716, 17559722, 17559822, 17559823 } },
                { name = 'Witchetty_Grub', count = 32, culled = { 17559830 } },
            },
        },
        {
            zone = xi.zone.INNER_HORUTOTO_RUINS,
            zoneName = 'Inner_Horutoto_Ruins',
            families =
            {
                { name = 'Goblin_Lurcher', count = 8, culled = { 17563687, 17563711, 17563731 } },
            },
        },
        {
            zone = xi.zone.RANGUEMONT_PASS,
            zoneName = 'Ranguemont_Pass',
            families =
            {
                { name = 'Bilesucker', count = 35, culled = { 17457272, 17457283, 17457294, 17457306 } },
                { name = 'Hovering_Oculus', count = 8, culled = { 17457296 } },
                { name = 'Goblin_Hoodoo', count = 3, culled = { 17457287 } },
            },
        },
        {
            zone = xi.zone.ORDELLES_CAVES,
            zoneName = 'Ordelles_Caves',
            families =
            {
                { name = 'Buds_Bunny', count = 26, culled = { 17567946, 17567948, 17567951, 17567953 } },
                { name = 'Swagger_Spruce', count = 26, culled = { 17567959, 17567961, 17567964 } },
            },
        },
        {
            zone = xi.zone.OUTER_HORUTOTO_RUINS,
            zoneName = 'Outer_Horutoto_Ruins',
            families =
            {
                { name = 'Thorn_Bat', count = 12, culled = { 17571905 } },
            },
        },
        {
            zone = xi.zone.TORAIMARAI_CANAL,
            zoneName = 'Toraimarai_Canal',
            families =
            {
                { name = 'Blackwater_Pugil', count = 36, culled = { 17469599, 17469602, 17469634 } },
                { name = 'Flume_Toad', count = 22, culled = { 17469713, 17469714, 17469717, 17469726, 17469730 } },
            },
        },
        {
            zone = xi.zone.THE_ELDIEME_NECROPOLIS,
            zoneName = 'The_Eldieme_Necropolis',
            families =
            {
                { name = 'Nekros_Hound', count = 20, culled = { 17576072, 17576073, 17576075 } },
            },
        },
        {
            zone = xi.zone.CRAWLERS_NEST,
            zoneName = 'Crawlers_Nest',
            families =
            {
                { name = 'Dancing_Jewel', count = 20, culled = { 17584269, 17584270 } },
                { name = 'King_Crawler', count = 20, culled = { 17584227, 17584228 } },
                { name = 'Olid_Funguar', count = 20, culled = { 17584253, 17584283 } },
                { name = 'Vespo', count = 20, culled = { 17584231, 17584241, 17584249, 17584250 } },
            },
        },
        {
            zone = xi.zone.MAZE_OF_SHAKHRAMI,
            zoneName = 'Maze_of_Shakhrami',
            families =
            {
                { name = 'Bleeder_Leech', count = 22, culled = { 17588353, 17588354, 17588360, 17588369, 17588376, 17588377, 17588380, 17588396 } },
                { name = 'Chaser_Bats', count = 22, culled = { 17588384, 17588389, 17588392, 17588393, 17588394, 17588400 } },
                { name = 'Crypterpillar', count = 22, culled = { 17588406, 17588407, 17588415, 17588420, 17588430 } },
                { name = 'Warren_Bat', count = 20, culled = { 17588418, 17588423, 17588427, 17588428, 17588437, 17588438, 17588442, 17588443 } },
            },
        },
        {
            zone = xi.zone.GARLAIGE_CITADEL,
            zoneName = 'Garlaige_Citadel',
            families =
            {
                { name = 'Donjon_Bat', count = 18, culled = { 17596648, 17596649, 17596654, 17596675, 17596686 } },
                { name = 'Fortalice_Bats', count = 26, culled = { 17596685, 17596690, 17596695, 17596709, 17596713, 17596714, 17596715 } },
                { name = 'Kaboom', count = 10, culled = { 17596698 } },
                { name = 'Warden_Beetle', count = 18, culled = { 17596646, 17596652, 17596658, 17596672, 17596697 } },
            },
        },
        {
            zone = xi.zone.FEIYIN,
            zoneName = 'FeiYin',
            families =
            {
                { name = 'Wekufe', count = 16, culled = { 17612885, 17612915 } },
                { name = 'Balayang', count = 24, culled = { 17612920, 17612926, 17612935, 17612941 } },
            },
        },
        {
            zone = xi.zone.KORROLOKA_TUNNEL,
            zoneName = 'Korroloka_Tunnel',
            families =
            {
                { name = 'Lacerator', count = 18, culled = { 17486100, 17486137 } },
                { name = 'Spool_Leech', count = 9, culled = { 17486108 } },
            },
        },
    }

    local function checkDungeonPopulation(zone, family)
        local mobs = zone:queryEntitiesByName(family.name)
        assert(#mobs == family.count, string.format('%s: expected %d entities, got %d', family.name, family.count, #mobs))

        local byId = {}
        local culled = {}
        local pooled = {}
        for _, mob in ipairs(mobs) do
            local id = mob:getID()
            assert(not byId[id], string.format('%s: duplicate entity %d', family.name, id))
            byId[id] = mob
        end

        for _, id in ipairs(family.culled) do
            assert(byId[id], string.format('%s: expected culled entity %d is missing', family.name, id))
            culled[id] = true
        end

        for _, id in ipairs(family.pooled or {}) do
            assert(byId[id] and not culled[id], string.format('%s: expected retained shared-slot member %d is missing or culled', family.name, id))
            pooled[id] = true
        end

        for id, mob in pairs(byId) do
            if culled[id] then
                assert(not mob:isSpawned(), string.format('%s (%d) is up but should be culled', family.name, id))
            elseif not pooled[id] then
                assert(mob:isSpawned(), string.format('%s (%d) is down but should be retained', family.name, id))
            end
        end
    end

    for _, case in ipairs(dungeonCases) do
        it(string.format('preserves the reviewed population in %s', case.zoneName), function()
            local player = xi.test.world:spawnPlayer({ zone = case.zone })
            local zone = player:getZone()
            local zoneScript = xi.zones[case.zoneName] and xi.zones[case.zoneName].Zone
            assert(zoneScript and zoneScript.onInitialize, string.format('precondition: %s Zone.lua never loaded', case.zoneName))

            -- An idle mob can despawn at any time, for example to respawn inside the region it left, and xi_test
            -- respawns nothing without SPAWN ticks. 40 of them are 1200s, past the longest respawn here (960s).
            -- They run no mob AI, so nothing can despawn between them and the checks.
            xi.test.world:skipTime(120)
            for _ = 1, 40 do
                xi.test.world:tick(xi.tick.SPAWN)
            end

            for _, family in ipairs(case.families) do
                checkDungeonPopulation(zone, family)
            end
        end)
    end
end)
