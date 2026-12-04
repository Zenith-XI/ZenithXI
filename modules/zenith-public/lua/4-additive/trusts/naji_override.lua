-----------------------------------
-- Override Trust: Naji
-- Adds physical tank bonuses on top of LSB's onMobSpawn.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('a-t_naji_override')

m:addOverride('xi.actions.spells.trust.naji.onMobSpawn', function(trust)
    super(trust)

    trust:addMod(xi.mod.HPP, 10)
    trust:addMod(xi.mod.ATTP, 5)
    trust:addMod(xi.mod.DEFP, 5)
    trust:addMod(xi.mod.ENMITY, math.min(10, math.floor(trust:getMainLvl() / 10) * 5))

    if trust:getMainLvl() >= 10 then
        trust:addMod(xi.mod.STORETP, 10)
    end
end)
