-- -----------------------------------
-- Mob Reposition Module Template
--
-- This module overrides the default spawn points
-- for the chosen mob groups.
--
-- NOTE: `pos` overrides no longer work for mobs that are placed by a roam
-- region instead of a fixed point. `CMobEntity::Spawn()` re-rolls a random
-- point inside the mob's region on every life and writes it straight into
-- m_SpawnPoint, which discards anything `setSpawn()` put there. Every
-- Bibiki Bay spawn is region placed (310 spawns, 310 `region:` keys, 0
-- `pos:` keys in data/zones/bibiki_bay/mobs.yaml), so the Locus_Camelopard
-- and Locus_Hypnos_Eft position overrides that used to live here were dead
-- and have been removed. There is no Lua binding for roam regions -
-- `setRoamRegions()` is C++ only - so a region placed mob can only be moved
-- by editing its `region:` in the zone YAML.
--
-- `limit` based culling is unaffected: it despawns whole spawn points and
-- never touches m_SpawnPoint.
-- -----------------------------------

require('modules/module_utils')
local m = Module:new('c-m_reposition_template')

local mobList =
{
    ['Locus_Bight_Rarab'] =
    {
        limit = 0,
    },
    ['Locus_Camelopard'] =
    {
        limit = { 4, 7, 11, 13, 17, 18, 22 },
    },
    ['Locus_Ghost_Crab'] =
    {
        limit = 20,
    },
    ['Locus_Hypnos_Eft'] =
    {
        limit = 6,
    },
}

-- KRT indices are ordered by runtime mob ID within each name.
-- Keep the existing regions and cull only the excess Locus mobs.
local krtMobList =
{
    ['Locus_Armet_Beetle'] =
    {
        expectedCount = 16,
        limit =
        {
            9, 10, 11, 12, -- Upper1: s_292
            1, 2, 3, 4, -- Upper2: s_295
        },
    },
    ['Locus_Cutlass_Scorpion'] =
    {
        expectedCount = 12,
        limit =
        {
            1, -- A3: s_329
            3, -- A4: s_334
            9, -- A8: s_410
            5, 6, -- C1: sw_398
        },
    },
    ['Locus_Dire_Bat'] =
    {
        expectedCount = 90,
        limit =
        {
            1, 2, 3, -- A1: sw_322
            5, 6, 7, -- A2: sw_325
            9, 10, 11, -- A3: s_329
            12, 13, 14, -- A4: s_334
            15, -- A5: s_339
            39, 40, 41, -- A6: s_402
            43, 44, 45, -- A7: s_406
            87, 88, -- A9: s_478
            47, 48, -- A10: s_414
            51, 52, 53, -- A11: region_106
            27, 28, -- B6: sw_361
            23, 24, -- B8: sw_353
            19, 20, -- B9: sw_349
            35, 36, -- B10: region_105
            31, 32, 33, -- B11: sw_390
            55, 56, 57, -- C2: s_438
            59, 60, -- C4: s_442
            63, 64, -- C5: region_107
            67, 68, -- C6: region_109
            71, 72, 73, -- C10: se_454
            75, 76, -- C11: se_458
            79, 80, -- C12: region_110
            83, 84, -- C13: se_466
        },
    },
    ['Locus_Hati'] =
    {
        expectedCount = 13,
        limit =
        {
            8, -- B4: sw_380
            1, 2, -- B7: sw_357
            11, -- C7: s_427
            10, -- C9: s_422
            13, -- C15: se_474
        },
    },
    ['Locus_Lemures'] =
    {
        expectedCount = 2,
        limit =
        {
            1, -- C14: se_470
        },
    },
    ['Locus_Spartoi_Sorcerer'] =
    {
        expectedCount = 17,
        limit =
        {
            1, 2, -- B2: region_104
            5, 6, -- B3: sw_375
            7, -- B4: sw_380
            9, -- B5: sw_385
            13, -- C7: s_427
            15, -- C8: region_108
            11, -- C9: s_422
            16, -- C14: se_470
            17, -- C15: se_474
        },
    },
    ['Locus_Spartoi_Warrior'] =
    {
        expectedCount = 17,
        limit =
        {
            3, 4, -- B1: sw_372
            1, -- B2: region_104
            5, -- B3: sw_375
            7, -- B4: sw_380
            9, 10, -- B5: sw_385
            13, -- C7: s_427
            11, -- C9: s_422
            16, -- C14: se_470
            17, -- C15: se_474
        },
    },
    ['Locus_Thousand_Eyes'] =
    {
        expectedCount = 10,
        limit = 10, -- Keep every Thousand Eyes spawn.
    },
    ['Locus_Tomb_Worm'] =
    {
        expectedCount = 10,
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, -- Upper3: s_482
        },
    },
}

-- Dangruf Wadi: retain the approved populations without moving any spawn.
-- Indices are ordered by runtime mob ID within each name.
local wadiMobList =
{
    ['Goblin_Bladesmith'] =
    {
        expectedCount = 8,
        -- Cull 1 from c_257.
        limit =
        {
            1, 3, 4, 5, 6, 7, 8,
        },
    },
    ['Goblin_Brigand'] =
    {
        expectedCount = 11,
        -- Cull 1 from ne_153 and 1 from e_149.
        limit =
        {
            1, 2, 3, 4, 5, 6, 9, 10, 11,
        },
    },
    ['Goblin_Bushwhacker'] =
    {
        expectedCount = 8,
        -- Cull 1 from c_272.
        limit =
        {
            1, 2, 4, 5, 6, 7, 8,
        },
    },
    ['Goblin_Headsman'] =
    {
        expectedCount = 12,
        -- Cull 1 from n_165.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 9, 10, 11,
            12,
        },
    },
    ['Goblin_Healer'] =
    {
        expectedCount = 12,
        -- Cull 1 from ne_159.
        limit =
        {
            1, 2, 3, 4, 5, 6, 8, 9, 10, 11,
            12,
        },
    },
    ['Prim_Pika'] =
    {
        expectedCount = 26,
        -- Cull 2 from c_262, 1 from n_165, 1 from ne_159.
        limit =
        {
            1, 2, 3, 4, 5, 7, 8, 10, 11, 12,
            13, 14, 15, 16, 17, 18, 19, 20, 21, 22,
            23, 24,
        },
    },
    ['Witchetty_Grub'] =
    {
        expectedCount = 32,
        -- Cull 1 from c_272.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
            11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
            21, 22, 23, 25, 26, 27, 28, 29, 30, 31,
            32,
        },
    },
}

-- Inner Horutoto Ruins: reduce linking goblins in three GoV regions.
local innerHorutotoMobList =
{
    ['Goblin_Lurcher'] =
    {
        expectedCount = 8,
        limit =
        {
            1, -- ne_37: retain one Lurcher.
            4, -- s_79: retain one Lurcher.
            6, 7, 8, -- sw_91: retain all three Lurchers.
        },
    },
}

-- Ranguemont Pass: cull independent GoV spawns only.
-- Preserve NM placeholders, shared slots and Goblin Chaser pets.
local ranguemontMobList =
{
    ['Bilesucker'] =
    {
        expectedCount = 35,
        -- Cull one from nw_118, n_127, n_140, ne_150.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
            11, 12, 13, 15, 16, 17, 18, 19, 21, 22,
            23, 24, 26, 27, 28, 29, 30, 31, 32, 34,
            35,
        },
    },
    ['Hovering_Oculus'] =
    {
        expectedCount = 8,
        -- Cull one from ne_143.
        limit =
        {
            1, 2, 3, 4, 5, 7, 8,
        },
    },
    ['Goblin_Hoodoo'] =
    {
        expectedCount = 3,
        -- Cull one from n_135.
        limit =
        {
            1, 2,
        },
    },
}

-- Ordelles Caves: trim excess GoV spawns in the lower southern passages.
-- Preserve the larger chambers and all original monsters.
local ordellesMobList =
{
    ['Buds_Bunny'] =
    {
        expectedCount = 26,
        -- Cull one from region_85, s_203, s_206, s_208.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
            11, 12, 13, 14, 15, 16, 17, 19, 21, 23,
            25, 26,
        },
    },
    ['Swagger_Spruce'] =
    {
        expectedCount = 26,
        -- Cull one from sw_213, sw_216, sw_218.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
            11, 12, 13, 14, 15, 16, 17, 18, 19, 20,
            21, 23, 25,
        },
    },
}

-- Outer Horutoto Ruins: retain one Thorn Bat in the narrow nw_64 passage.
local outerHorutotoMobList =
{
    ['Thorn_Bat'] =
    {
        expectedCount = 12,
        limit =
        {
            1, -- nw_64: retain one of two Thorn Bats.
            3, 4, 5, 6, 7, 8, 9, 10, 11, 12, -- nw_66: retain all ten.
        },
    },
}

-- Toraimarai Canal: trim overlapping fish regions and narrow toad passages.
local toraimaraiMobList =
{
    ['Blackwater_Pugil'] =
    {
        expectedCount = 36,
        -- Cull 1 from c_193, 1 from s_158, 1 from s_160.
        limit =
        {
            1, 2, 3, 5, 6, 8, 9, 10, 11, 12,
            13, 14, 15, 16, 17, 18, 19, 20, 21, 23,
            24, 25, 26, 27, 28, 29, 30, 31, 32, 33,
            34, 35, 36,
        },
    },
    ['Flume_Toad'] =
    {
        expectedCount = 22,
        -- Cull 2 from se_270, 1 from se_275, 1 from se_285, 1 from se_287.
        limit =
        {
            1, 2, 3, 6, 7, 9, 10, 11, 12, 13,
            14, 16, 17, 18, 20, 21, 22,
        },
    },
}

-- The Eldieme Necropolis: trim hounds in three southeastern passages.
local eldiemeMobList =
{
    ['Nekros_Hound'] =
    {
        expectedCount = 20,
        -- Cull one from se_135, se_29 and se_43.
        limit =
        {
            1, 2, 3, 6, 8, 9, 10, 11, 12, 13,
            14, 15, 16, 17, 18, 19, 20,
        },
    },
}

-- Crawlers Nest: trim the excess in the southern GoV loop.
-- Preserve all original spawns and shared spawn slots.
local crawlersNestMobList =
{
    ['Dancing_Jewel'] =
    {
        expectedCount = 20,
        -- Cull 2 from s_136.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 10,
            11, 12, 13, 16, 17, 18, 19, 20,
        },
    },
    ['King_Crawler'] =
    {
        expectedCount = 20,
        -- Cull 2 from s_96.
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 11, 12,
            13, 14, 15, 16, 17, 18, 19, 20,
        },
    },
    ['Olid_Funguar'] =
    {
        expectedCount = 20,
        -- Cull 1 from s_114, 1 from s_146.
        limit =
        {
            1, 2, 3, 4, 6, 7, 8, 9, 10, 11,
            12, 13, 14, 16, 17, 18, 19, 20,
        },
    },
    ['Vespo'] =
    {
        expectedCount = 20,
        -- Cull 1 from s_96, 1 from s_106, 2 from s_114.
        limit =
        {
            1, 2, 3, 4, 6, 7, 8, 9, 11, 12,
            13, 16, 17, 18, 19, 20,
        },
    },
}

-- Maze of Shakhrami: trim the approved GoV regions; preserve original spawns.
local shakhramiMobList =
{
    ['Bleeder_Leech'] =
    {
        expectedCount = 22,
        limit =
        {
            1, 2, 3, -- n_126
            10, 11, 12, 13, -- n_141
            15, 16, 17, -- n_149
            6, 7, 8, -- c_133
            21, -- c_166
        },
    },
    ['Chaser_Bats'] =
    {
        expectedCount = 22,
        limit =
        {
            2, -- n_149
            1, -- c_133
            3, 4, 5, -- c_157
            12, -- c_166
            7, 8, 9, 10, -- c_161
            17, 18, 19, -- c_173
            22, -- c_184
            21, -- se_205
            16, -- se_215
        },
    },
    ['Crypterpillar'] =
    {
        expectedCount = 22,
        limit =
        {
            1, -- c_166
            3, 4, 5, -- c_179
            9, 10, 11, 12, -- c_184
            13, -- c_190
            8, 15, -- e_195
            17, 18, -- se_200
            19, -- se_205
            2, 21, -- se_210
            22, -- se_215
        },
    },
    ['Warren_Bat'] =
    {
        expectedCount = 20,
        limit =
        {
            1, 2, -- c_190
            4, 5, -- e_195
            7, -- se_200
            10, 11, 12, -- se_205
            13, 14, -- se_210
            17, 18, -- se_215
        },
    },
}

-- Garlaige Citadel: trim excess GoV monsters in the basement passages.
local garlaigeMobList =
{
    ['Donjon_Bat'] =
    {
        expectedCount = 18,
        limit =
        {
            1, 4, 6, 7, 8, 9, 10, 12, 13, 15,
            16, 17, 18,
        },
    },
    ['Fortalice_Bats'] =
    {
        expectedCount = 26,
        limit =
        {
            1, 2, 3, 4, 5, 6, 7, 8, 9, 11,
            12, 14, 15, 17, 18, 19, 20, 21, 23,
        },
    },
    ['Kaboom'] =
    {
        expectedCount = 10,
        limit =
        {
            1, 2, 3, 4, 5, 6, 8, 9, 10,
        },
    },
    ['Warden_Beetle'] =
    {
        expectedCount = 18,
        limit =
        {
            1, 2, 4, 5, 7, 8, 10, 11, 12, 14,
            15, 16, 17,
        },
    },
}

-- Fei'Yin: trim six monsters in overlapping eastern chambers.
local feiYinMobList =
{
    ['Wekufe'] =
    {
        expectedCount = 16,
        limit =
        {
            1, 2, 3, 5, 6, 7, 8, 9, 10, 11,
            12, 13, 15, 16,
        },
    },
    ['Balayang'] =
    {
        expectedCount = 24,
        limit =
        {
            1, 2, 4, 5, 6, 7, 8, 10, 11, 12,
            13, 14, 15, 16, 17, 19, 20, 21, 22, 23,
        },
    },
}

-- Korroloka Tunnel: trim three independent spawns in narrow western passages.
local korrolokaMobList =
{
    ['Lacerator'] =
    {
        expectedCount = 18,
        -- Cull one from w_273 and nw_312.
        limit =
        {
            1, 2, 3, 5, 6, 7, 8, 9, 10, 11,
            12, 13, 15, 16, 17, 18,
        },
    },
    ['Spool_Leech'] =
    {
        expectedCount = 9,
        -- Cull one from nw_281; retain the leech in region_138.
        limit =
        {
            1, 2, 3, 4, 5, 7, 8, 9,
        },
    },
}

-- override zone init so we can remove or reposition mobs
m:addOverride('xi.zones.Bibiki_Bay.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, mobList)
end)

m:addOverride('xi.zones.King_Ranperres_Tomb.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, krtMobList, true)
end)

m:addOverride('xi.zones.Dangruf_Wadi.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, wadiMobList, true)
end)

m:addOverride('xi.zones.Inner_Horutoto_Ruins.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, innerHorutotoMobList, true)
end)

m:addOverride('xi.zones.Ranguemont_Pass.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, ranguemontMobList, true)
end)

m:addOverride('xi.zones.Ordelles_Caves.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, ordellesMobList, true)
end)

m:addOverride('xi.zones.Outer_Horutoto_Ruins.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, outerHorutotoMobList, true)
end)

m:addOverride('xi.zones.Toraimarai_Canal.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, toraimaraiMobList, true)
end)

m:addOverride('xi.zones.The_Eldieme_Necropolis.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, eldiemeMobList, true)
end)

m:addOverride('xi.zones.Crawlers_Nest.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, crawlersNestMobList, true)
end)

m:addOverride('xi.zones.Maze_of_Shakhrami.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, shakhramiMobList, true)
end)

m:addOverride('xi.zones.Garlaige_Citadel.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, garlaigeMobList, true)
end)

m:addOverride('xi.zones.FeiYin.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, feiYinMobList, true)
end)

m:addOverride('xi.zones.Korroloka_Tunnel.Zone.onInitialize',
function(zone)
    super(zone)
    zxi.mobHelpers.zoneInitReposition(zone, korrolokaMobList, true)
end)

return m
