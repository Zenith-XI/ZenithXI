-----------------------------------
-- Override Trust: Gessho
-- Replaces LSB's scripted growth, Fast Cast and flat enmity bonuses.
-- EXPERIMENTAL. Requires a balancing pass before release.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('a-t_gessho_override')

m:addOverride('xi.actions.spells.trust.gessho.onMobSpawn', function(trust)
    super(trust)

    -- Remove only LSB's scripted bonuses, preserving base stats and job traits.
    trust:delMod(xi.mod.MAIN_DMG_RATING, xi.trust.modGrowthValMax(trust, 35))
    trust:delMod(xi.mod.DOUBLE_ATTACK, xi.trust.modGrowthValMax(trust, 15))
    trust:delMod(xi.mod.ACC, xi.trust.modGrowthValMax(trust, 200))
    trust:delMod(xi.mod.EVA, xi.trust.modGrowthValMax(trust, 125))
    trust:delMod(xi.mod.FASTCAST, 5)
    trust:delMod(xi.mod.ENMITY, 10)

    trust:addMod(xi.mod.MAIN_DMG_RATING, xi.trust.modGrowthValMax(trust, 16))
    trust:addMod(xi.mod.ACC, xi.trust.modGrowthValMax(trust, 23))
    trust:addMod(xi.mod.EVA, xi.trust.modGrowthValMax(trust, 40))
    trust:addMod(xi.mod.ENMITY, math.min(10, math.max(0, math.floor((trust:getMainLvl() - 15) / 15) * 5))) -- +5 at 30, +10 at 45
end)
