-----------------------------------
-- Ankou respawn (support ticket 462)
-- LSB's King Ranperre's Tomb Zone.onGameHour disallows Ankou's respawn from 04:00 to 20:00. A mob that despawns
-- while its respawn is disallowed is never queued to come back, so a kill in those hours lost Ankou until the
-- map server restarted. Setting the timer on despawn queues him at any hour, as LSB does for Dahu.
-- His hours are a spawn window in data/zones/king_ranperres_tomb/mobs.yaml. It holds a due respawn back until 20:00
-- and makes him leave at 04:00 when nobody is fighting him.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c-m_ankou_respawn')

m:addOverride('xi.zones.King_Ranperres_Tomb.mobs.Ankou.onMobDespawn', function(mob)
    super(mob)

    -- One hour after a kill, the respawn in LSB's mobs.yaml. That is 25 Vana'diel hours, so with the same timer
    -- after leaving at 04:00 he would miss the whole next night.
    mob:setRespawnTime(mob:getHP() > 0 and 60 or 3600)
end)
