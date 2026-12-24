-- ZenithXI Ankou respawn (modules/zenith-public/lua/3-complete/mobs/ankou_respawn.lua, with the spawn window in
-- modules/zenith-public/data/zones/king_ranperres_tomb/mobs.yaml). Support ticket 462.
--
-- LSB disallows Ankou's respawn from 04:00 to 20:00 in Zone.onGameHour, and a mob that despawns while its respawn
-- is disallowed is never queued again: killed in those hours, he was gone until the server restarted. He also
-- stayed up after dawn. The module gives him a 20:00 to 04:00 window and sets his timer on despawn: 3600s after a
-- kill, as in LSB's mobs.yaml, and 60s when he leaves unkilled.
--
-- skipTime moves only the respawn timers and startHour only the Vana'diel clock, so each case moves both. One
-- Vana'diel hour is 144s.

describe('Zenith Ankou respawn', function()
    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local ankou

    -- Runs the zone's hourly script at the given Vana'diel hour, as the time server does.
    local function startHour(hour)
        xi.test.world:setVanaTime((hour + 23) % 24, 30)
        xi.test.world:tick(xi.tick.VANA_HOUR)
        assert(VanadielHour() == hour, string.format('precondition: expected %d:00, the clock says %d:00', hour, VanadielHour()))
    end

    -- Pops him with nothing queued behind him, as the server does. respawn() leaves the respawn of the life it ended
    -- in the queue, and that would bring him back whatever the zone script did.
    -- Then waits out ClaimShield, which keeps a fresh spawn unkillable for 30 seconds.
    local function popAnkou()
        ankou:respawn()
        ankou:setRespawnTime(0)
        ankou:setRespawnTime(3600)
        player.entities:moveTo(ankou)
        xi.test.world:skipTime(35)
        xi.test.world:tickEntity(ankou)
        assert(ankou:isSpawned(), 'precondition: Ankou is up')
    end

    local function tickAnkou()
        for _ = 1, 4 do
            xi.test.world:skipTime(2)
            xi.test.world:tickEntity(ankou)
        end
    end

    -- Lets the seconds pass on his respawn timer, then checks that he waits for 20:00 and comes up.
    local function assertBackAtNightfall(seconds, message)
        xi.test.world:skipTime(seconds)
        startHour(19)
        xi.test.world:tick(xi.tick.SPAWN)
        assert(not ankou:isSpawned(), 'Ankou came up before 20:00')

        startHour(20)
        xi.test.world:tick(xi.tick.SPAWN)
        assert(ankou:isSpawned(), message)
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.KING_RANPERRES_TOMB, job = xi.job.WAR, level = 75 })
        ankou  = player.entities:get(zones[xi.zone.KING_RANPERRES_TOMB].mob.ANKOU)

        -- The first hourly tick of a run only starts the time server's clock and never reaches the zone script.
        xi.test.world:tick(xi.tick.VANA_HOUR)
        popAnkou()
    end)

    it('comes back at night after a kill at 18:00', function()
        startHour(18)
        player:claimAndKillMob(ankou, { waitForDespawn = true })

        assertBackAtNightfall(3700, 'Ankou did not come back after a daytime kill')
    end)

    it('finishes a fight that runs past 04:00 and comes back at night', function()
        startHour(3)
        ankou:updateEnmity(player)
        tickAnkou()
        assert(ankou:isEngaged(), 'precondition: Ankou is fighting before 04:00')

        startHour(4)
        tickAnkou()
        assert(ankou:isSpawned(), 'Ankou left at 04:00 in the middle of a fight')
        assert(ankou:isEngaged(), 'precondition: Ankou is still fighting after 04:00')

        player:claimAndKillMob(ankou, { waitForDespawn = true })
        assertBackAtNightfall(3700, 'Ankou did not come back after a fight that ended past 04:00')
    end)

    it('leaves at 04:00 when nobody fights him and comes back the next night', function()
        startHour(4)
        tickAnkou()
        assert(not ankou:isSpawned(), 'Ankou was still up after 04:00')

        assertBackAtNightfall(15 * 144, 'Ankou missed the night after he left at 04:00') -- 04:00 to 19:00
    end)

    -- Control: LSB already did this, so it passes without the module too.
    it('waits out his hour after a kill at night', function()
        startHour(22)
        player:claimAndKillMob(ankou, { waitForDespawn = true })

        xi.test.world:skipTime(3400)
        startHour(22)
        xi.test.world:tick(xi.tick.SPAWN)
        assert(not ankou:isSpawned(), 'Ankou came back before his hour was up')

        xi.test.world:skipTime(300)
        xi.test.world:tick(xi.tick.SPAWN)
        assert(ankou:isSpawned(), 'Ankou did not come back an hour after a night kill')
    end)
end)
