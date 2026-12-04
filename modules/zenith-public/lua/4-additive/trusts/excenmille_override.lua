-----------------------------------
-- Override Trust: Excenmille (configurable)
-- Adds the ticket's (ZENITHDEV-200) mods on top of LSB's onMobSpawn.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('a-t_excenmille_override')

m:addOverride('xi.actions.spells.trust.excenmille.onMobSpawn', function(trust)
    super(trust)

    trust:addMod(xi.mod.HPP, 10)
    trust:addMod(xi.mod.MPP, 20)
    trust:addMod(xi.mod.ENMITY, math.min(10, math.floor(trust:getMainLvl() / 10) * 5)) -- +5 enmity every 10 levels. Cap: 10

    -- Replace LSB's unconditional Store TP +25 with level-dependent bonuses.
    local lvl = trust:getMainLvl()
    trust:delMod(xi.mod.STORETP, 25)

    if lvl >= 30 then
        trust:addMod(xi.mod.STORETP, 20)
    elseif lvl >= 10 then
        trust:addMod(xi.mod.STORETP, 10)
    end
end)
