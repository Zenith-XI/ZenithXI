-- ZenithXI Trust recovery reset (modules/zenith-public/git-patches/129-TrustRecoveryReset.patch).
--
-- Out of combat a Trust recovers 5% HP and MP per tick, first after 15 s and then at 10, 10 and 3 s
-- intervals (CTrustController::DoRoamTick). LSB never resets the tick counter between fights, so a
-- Trust that once reached the 3 s interval keeps it for as long as it is summoned (ZENITHDEV-294).
-- The patch restarts the cycle on every combat tick and while the master has enmity.
-- Disengaging must not allow a Trust to recover while the encounter is still active.
-- Kupipi's MP is the gauge: it is set to 0 before each fight so she casts nothing, and every rise
-- is one recovery tick. Times come from the simulated steady clock.

describe('Zenith Trust recovery reset', function()
    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WHM, level = 75 })
        player:setCharVar('TrustEngageType', 1) -- engage with the master, no first swing needed

        mob = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(false) -- survives respawn, and other tests leave the rabbit unkillable
        mob:setAutoAttackEnabled(false) -- a hit on Kupipi would hold her recovery for 15 s by itself
        mob:setMobAbilityEnabled(false)
    end)

    -- Leave West Ronfaure as other tests expect it: no trusts out, the default engage type and a fresh rabbit.
    after_each(function()
        player:clearTrusts()
        player:setCharVar('TrustEngageType', 0)
        mob:setAutoAttackEnabled(true)
        mob:setMobAbilityEnabled(true)
        mob:delStatusEffect(xi.effect.PETRIFICATION)
        mob:respawn()
    end)

    -- Steps the clock 1 s at a time until the trust's MP has risen `count` times or `limit` seconds
    -- have passed. Returns each rise as { at = steady time, amount = MP added }.
    local function watchRecovery(trust, count, limit)
        local heals  = {}
        local lastMP = trust:getMP()
        local stopAt = xi.test.world:getSteadyTime() + limit

        while #heals < count and xi.test.world:getSteadyTime() < stopAt do
            xi.test.world:skipTime(1)

            local mp = trust:getMP()
            if mp > lastMP then
                table.insert(heals, { at = xi.test.world:getSteadyTime(), amount = mp - lastMP })
            end

            lastMP = mp
        end

        return heals
    end

    local function summonKupipi()
        local trust = player:spawnTrust(xi.magic.spell.KUPIPI)
        assert(trust, 'precondition: Kupipi did not spawn')
        assert(trust:getBaseMP() >= 100, string.format('precondition: Kupipi has only %d base MP', trust:getBaseMP()))
        xi.test.world:skipTime(1)
        trust:setMod(xi.mod.REGEN, 0)
        trust:setMod(xi.mod.REFRESH, 0)

        return trust
    end

    -- Drains Kupipi and lets her recover until the counter sits at the 3 s interval.
    local function reachShortInterval(trust)
        trust:setMP(0)

        local heals = watchRecovery(trust, 4, 60)
        assert(#heals == 4, string.format('precondition: Kupipi recovered %d times in 60 s, expected 4', #heals))

        local gap = heals[4].at - heals[3].at
        assert(gap < 5, string.format('precondition: the 4th recovery came %.1f s after the 3rd, expected the 3 s interval', gap))
    end

    -- Engages the rabbit with Kupipi and waits until she is engaged too.
    local function startFight(trust)
        trust:setMP(0) -- no MP, so she casts nothing during the fight
        player.entities:moveTo(mob)
        player.actions:engage(mob)

        for _ = 1, 10 do
            if trust:isEngaged() then
                break
            end

            xi.test.world:skipTime(1)
        end

        assert(trust:isEngaged(), 'precondition: Kupipi did not engage within 10 s')
    end

    -- After a fight Kupipi must wait 15 s for her first recovery and 10 s for the second.
    local function assertFreshCycle(trust, combatEnd, what)
        trust:setMP(0)

        local heals = watchRecovery(trust, 2, 45)
        assert(#heals == 2, string.format('%s: Kupipi recovered %d times in 45 s, expected 2', what, #heals))

        local first = heals[1].at - combatEnd
        assert(first >= 14, string.format('%s: first recovery %.1f s after the fight, expected the 15 s delay', what, first))

        local gap = heals[2].at - heals[1].at
        assert(gap >= 9.5, string.format('%s: second recovery %.1f s after the first, expected 10 s, not the 3 s interval', what, gap))
    end

    -- A summoned Trust may already have taken a tick or two, so the full sequence is measured from a kill.
    it('after a kill recovers 5% at 15 s, then every 10, 10 and 3 s', function()
        local trust = summonKupipi()

        reachShortInterval(trust)
        startFight(trust)
        player:claimAndKillMob(mob)
        local combatEnd = xi.test.world:getSteadyTime()
        trust:setMP(0)

        local heals = watchRecovery(trust, 4, 60)
        assert(#heals == 4, string.format('Kupipi recovered %d times in 60 s after the kill, expected 4', #heals))

        local expectedAmount = math.floor(trust:getBaseMP() * 0.05) -- the engine uses base max MP, not getMaxMP()
        for i, heal in ipairs(heals) do
            assert(heal.amount == expectedAmount, string.format('recovery %d gave %d MP, expected %d (5%%)', i, heal.amount, expectedAmount))
        end

        local first = heals[1].at - combatEnd
        assert(first >= 14 and first < 17, string.format('first recovery %.1f s after the kill, expected 15 s', first))

        local expectedGaps = { 10, 10, 3 }
        for i, expected in ipairs(expectedGaps) do
            local gap = heals[i + 1].at - heals[i].at
            assert(gap >= expected - 0.5 and gap < expected + 2, string.format('gap %d was %.1f s, expected %d s', i, gap, expected))
        end
    end)

    it('starts a new recovery cycle after each kill', function()
        local trust = summonKupipi()

        for encounter = 1, 2 do
            reachShortInterval(trust)
            startFight(trust)

            player:claimAndKillMob(mob)
            local combatEnd = xi.test.world:getSteadyTime()

            assertFreshCycle(trust, combatEnd, string.format('kill %d', encounter))

            mob:respawn()
            mob:setAutoAttackEnabled(false)
            mob:setMobAbilityEnabled(false)
        end
    end)

    -- Keep enmity without incoming attacks. This isolates passive recovery from LastAttacked.
    local function holdMasterEnmity()
        mob:addStatusEffect(xi.effect.PETRIFICATION, { power = 1, duration = 600, origin = mob })
        mob:addEnmity(player, 100, 100)
        assert(player:hasEnmity(), 'precondition: the master has no enmity')
    end

    local function assertNoRecovery(trust)
        trust:setHP(1)
        trust:setMP(0)

        -- Longer than the entire recovery ramp, including its fast phase.
        for _ = 1, 60 do
            xi.test.world:skipTime(1)
            assert(player:hasEnmity(), 'precondition: the master lost enmity')
            assert(not player:isEngaged(), 'precondition: the master is engaged')
            assert(not trust:isEngaged(), 'precondition: Kupipi is engaged')
            assert(trust:getHP() == 1, 'Kupipi recovered HP while her master had enmity')
            assert(trust:getMP() == 0, 'Kupipi recovered MP while her master had enmity')
        end
    end

    it('does not recover after disengaging while the master has enmity', function()
        local trust = summonKupipi()

        reachShortInterval(trust)
        startFight(trust)
        holdMasterEnmity()

        player:disengage()
        for _ = 1, 5 do
            xi.test.world:skipTime(1)
            if not trust:isEngaged() then
                break
            end
        end

        assertNoRecovery(trust)

        mob:despawn()
        local combatEnd = xi.test.world:getSteadyTime()
        assert(not player:hasEnmity(), 'precondition: the master still has enmity after despawn')
        assertFreshCycle(trust, combatEnd, 'master lost enmity')
        assert(trust:getHP() > 1, 'Kupipi did not resume HP recovery')
    end)

    it('does not recover when the master gains enmity without engaging', function()
        local trust = summonKupipi()

        reachShortInterval(trust)
        holdMasterEnmity()
        assertNoRecovery(trust)

        mob:despawn()
        local combatEnd = xi.test.world:getSteadyTime()
        assert(not player:hasEnmity(), 'precondition: the master still has enmity after despawn')
        assertFreshCycle(trust, combatEnd, 'master lost enmity without engaging')
        assert(trust:getHP() > 1, 'Kupipi did not resume HP recovery')
    end)
end)
