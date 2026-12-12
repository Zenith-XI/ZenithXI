-----------------------------------
-- Devil Manta respawn time update
-- Sets Kuftal Tunnel Devil Manta to a fixed 960 second (16 minute) respawn
-- Public module for ZenithXI
-- LSB f0f9945e1f arms the cooldown when a fished NM dies or despawns, so no Lua is needed.
-----------------------------------

-- Both columns must change: fishingutils::rollMobRespawnDuration only rolls rand(min, max) when
-- max_respawn > min_respawn, otherwise it uses max_respawn (base row is 600 / 600).
UPDATE `fishing_mob` SET `min_respawn` = 960, `max_respawn` = 960 WHERE `name` = 'Devil Manta' AND `zoneid` = 174;
