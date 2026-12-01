-----------------------------------
-- Era fame rank thresholds (ZENITHDEV-260)
-- Copy of LSB's modules/era/lua/data/fame_rank_points.lua without its xi.pre(xi.expansion.ROV) condition:
-- the points required per fame rank before the February 18th 2014 relaxation, at the 10x retail scale used
-- by this server (fame cap 2500), and the matching values baked into Namonutice's and Mendi's events.
-- https://wiki.ffo.jp/html/2683.html
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_eraFameRankPoints')

m:addOverride('xi.server.onServerStart', function()
    super()

    xi.data.fame.rankPoints =
    {
        [1] = 0,
        [2] = 200,
        [3] = 500,
        [4] = 900,
        [5] = 1300,
        [6] = 1700,
        [7] = 1950,
        [8] = 2200,
        [9] = 2450,
    }

    -- Namonutice event 31 and Mendi event 82 are special cases
    -- For whatever reason the fame values are baked into the client, don't ask
    xi.data.fame.fameConversionPoints =
    {
        [1] = 0,
        [2] = 50,
        [3] = 125,
        [4] = 225,
        [5] = 325,
        [6] = 425,
        [7] = 488,
        [8] = 550,
        [9] = 613,
    }
end)

-- Convert era fame ranks to the values expected by hard-coded client dialogue for these two reputation checkers.
m:addOverride('xi.zones.Southern_San_dOria.npcs.Namonutice.onTrigger', function(player, npc)
    player:startEvent(31, xi.data.fame.fameConversionPoints[player:getFameLevel(xi.fameArea.SANDORIA)])
end)

m:addOverride('xi.zones.Lower_Jeuno.npcs.Mendi.onTrigger', function(player, npc)
    player:startEvent(82, xi.data.fame.fameConversionPoints[player:getFameLevel(xi.fameArea.JEUNO)])
end)

return m
