-----------------------------------
-- Override Trust: Nanaa Mihgo
-- Start Despoil on cooldown to prevent resetting it by resummoning.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('a-t_nanaa_mihgo_override')

m:addOverride('xi.actions.spells.trust.nanaa_mihgo.onMobSpawn', function(trust)
    super(trust)

    trust:addRecast(xi.recast.ABILITY, xi.jobAbility.DESPOIL, 300)
end)

return m
