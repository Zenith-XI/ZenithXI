-----------------------------------
-- Override Trust: Rughadjeen
-- Adds level-dependent enmity on top of LSB's onMobSpawn.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('a-t_rughadjeen_override')

m:addOverride('xi.actions.spells.trust.rughadjeen.onMobSpawn', function(trust)
    super(trust)

    trust:addMod(xi.mod.ENMITY, math.min(10, math.max(0, math.floor((trust:getMainLvl() - 15) / 15) * 5))) -- +5 at 30, +10 at 45
end)
