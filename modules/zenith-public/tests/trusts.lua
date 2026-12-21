-- ZenithXI trust limits and cooldowns (modules/zenith-public/lua/2-base/trusts.lua).
--
-- Changes against LSB's xi.trust.canCast / xi.trust.spawn / npcUtil.completeQuest:
-- - one trust at a time, two at level 50+ once LB1 (In Defiant Challenge) is done ([TRUST]Additional);
--   LSB allows three
-- - every call starts a 15 minute cooldown in [TRUST]Cooldown1, or in [TRUST]Cooldown2 when slot 1 is
--   busy and LB1 is done; a call is blocked while every slot the player has is cooling down
-- - dismissing a living Trust with at least 75% HP and MP clears only its own active cooldown
-- - a player seeking a party may call trusts (LSB refuses), and the LFP flag comes back afterwards
-- - completing In Defiant Challenge for the first time sets [TRUST]Additional
-- - the client's spell timer cannot show the cooldown (beta ticket #78), so a summon prints when the
--   player can call again. A refused cast, depleted dismissal or completed zone-in prints
--   'Trust charge cooldown' with the time left if another summon is blocked by the cooldown.
--   The chat lines are read back from the 0x017 packets printToPlayer sends.
-- The seeking-party bypass is not covered: it calls player:setSeekingParty, which the C++ module
-- modules/zenith-public/cpp/lfp_with_trusts.cpp binds. C++ modules are built into xi_map only, not
-- xi_test, so under xi_test that path raises "attempt to call method 'setSeekingParty'".
-- Trusts are put in the party with spawnTrust and the clock is moved past LSB's 120 s
-- "a member just joined" block, so a refusal can only come from the module's own limits.

describe('Zenith trust limits', function()
    ---@type CClientEntityPair
    local player

    local cooldownTime = 15 * 60

    local function canCast(spellId)
        return xi.trust.canCast(GetPlayerByID(player:getID()), GetSpell(spellId))
    end

    local function trustCount()
        local count = 0
        for _, member in ipairs(player:getPartyWithTrusts()) do
            if member:isTrust() then
                count = count + 1
            end
        end

        return count
    end

    -- Puts trusts in the party without casting, then waits out LSB's new-member block.
    local function withTrusts(...)
        for _, spellId in ipairs({ ... }) do
            player:spawnTrust(spellId)
            xi.test.world:skipTime(1)
        end

        xi.test.world:skipTime(121)
        assert(trustCount() == select('#', ...), string.format('precondition: expected %d trusts, got %d', select('#', ...), trustCount()))
        assert(GetSystemTime() - player:getPartyLastMemberJoinedTime() >= 120, 'precondition: LSB still blocks a new party member')
    end

    -- Use the module's spawn path, not the bare engine spawnTrust fixture.
    local function summonForCooldown(spellId)
        xi.trust.spawn(GetPlayerByID(player:getID()), GetSpell(spellId))

        for _, member in ipairs(player:getPartyWithTrusts()) do
            if member:isTrust() and member:getTrustID() == spellId then
                return member
            end
        end

        error(string.format('precondition: Trust %d did not spawn', spellId))
    end

    local function unlockSecondSlot()
        player:setCharVar('[TRUST]Additional', 1)
    end

    -- Text of every 0x017 chat line (printToPlayer) the server sent since the last clear. Text starts at 0x17.
    local function chatLines()
        local lines = {}
        for _, pkt in ipairs(player.packets:getIncoming()) do
            if pkt.type == 0x017 then
                local chars = {}
                for i = 0x17, pkt.size - 1 do
                    local byte = pkt.data[i]
                    if byte == nil or byte == 0 then
                        break
                    end

                    table.insert(chars, string.char(byte))
                end

                table.insert(lines, table.concat(chars))
            end
        end

        return lines
    end

    -- The chat lines that name the Zenith cooldown, plus every line for the failure message
    local function cooldownLines()
        local all   = chatLines()
        local found = {}
        for _, line in ipairs(all) do
            if string.find(line, 'Trust charge cooldown', 1, true) then
                table.insert(found, line)
            end
        end

        return found, table.concat(all, ' | ')
    end

    -- Seconds in the first m:ss of a line, or -1 when it has none
    local function secondsIn(line)
        local mins, secs = string.match(line, '(%d+):(%d%d)')
        if mins == nil then
            return -1
        end

        return tonumber(mins) * 60 + tonumber(secs)
    end

    before_each(function()
        xi.test.world:setSetting('main.ENABLE_TRUST_CASTING', 1)
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
        -- Make the casting fixtures independent of the server's launch settings
        -- and any cooldown state associated with a reused test character ID.
        player:setCharVar('[TRUST]Additional', 0)
        player:setCharVar('[TRUST]Cooldown1', 0)
        player:setCharVar('[TRUST]Cooldown2', 0)
        player:clearTrusts()
        if GetSystemTime() - player:getPartyLastMemberJoinedTime() < 120 then
            xi.test.world:skipTime(121)
        end

        assert(player:getGMLevel() == 0, 'precondition: the test character is a GM, LSB lets GMs call anything')
        local result = canCast(xi.magic.spell.SHANTOTTO)
        assert(result == 0, string.format('precondition: a fresh solo player cannot call a trust here (result %d)', result))
    end)

    it('dismisses trusts on entering Save the Children and blocks new summons', function()
        player:setNation(xi.nation.SANDORIA)
        player:addMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.SAVE_THE_CHILDREN)
        -- Set the mission state granted by Arnau's cutscene directly.
        player:setMissionStatus(xi.mission.log_id.SANDORIA, 2)
        player:gotoZone(xi.zone.GHELSBA_OUTPOST)

        -- This battlefield is in the same zone. Entry must dismiss the existing trust.
        withTrusts(xi.magic.spell.SHANTOTTO)
        player.bcnm:enter('Hut_Door', xi.battlefield.id.SAVE_THE_CHILDREN)
        xi.test.world:skipTime(1)
        local entity = GetPlayerByID(player:getID())
        assert(entity:getBattlefield(), 'the player did not enter the battlefield')
        assert(entity:hasStatusEffect(xi.effect.BATTLEFIELD), 'the battlefield status is missing')
        assert(trustCount() == 0, 'the trust survived battlefield entry')

        -- The battlefield normally allows trusts. Zenith must refuse the summon.
        assert(canCast(xi.magic.spell.NAJI) == xi.msg.basic.TRUST_NO_CAST_TRUST)
        assert(player:getCharVar('[TRUST]Cooldown1') == 0)
        assert(player:getCharVar('[TRUST]Cooldown2') == 0)

        player.bcnm:killMobs()
        player.bcnm:expectWin({ finishOption = 2 })
        xi.test.world:skipTime(121)
        assert(not entity:getBattlefield(), 'the player did not leave the battlefield')
        assert(not entity:hasStatusEffect(xi.effect.BATTLEFIELD), 'the battlefield status was not removed')
        assert(canCast(xi.magic.spell.NAJI) == 0, 'trust summoning remained blocked after leaving')
    end)

    it('blocks trust summoning while assigned to an instance', function()
        player:gotoZone(xi.zone.ALZADAAL_UNDERSEA_RUINS)
        player:createInstance(7702)
        xi.test.world:tick(xi.tick.TIME)

        local entity = GetPlayerByID(player:getID())
        assert(entity:getInstance(), 'the instance was not created')
        assert(canCast(xi.magic.spell.NAJI) == xi.msg.basic.TRUST_NO_CAST_TRUST)
        assert(player:getCharVar('[TRUST]Cooldown1') == 0)
        assert(player:getCharVar('[TRUST]Cooldown2') == 0)
    end)

    it('starts the slot 1 cooldown when a trust is called #trusts', function()
        player:addSpell(xi.magic.spell.SHANTOTTO)
        local before = GetSystemTime()

        player.actions:useSpell(player, xi.magic.spell.SHANTOTTO)
        for _ = 1, 5 do
            xi.test.world:skipTime(2)
        end

        assert(trustCount() == 1, 'precondition: the Shantotto cast did not summon her')

        local cooldown = player:getCharVar('[TRUST]Cooldown1')
        assert(cooldown >= before + cooldownTime and cooldown <= GetSystemTime() + cooldownTime,
            string.format('expected a cooldown about %d s out, got %d (now %d)', cooldownTime, cooldown, GetSystemTime()))
    end)

    it('clears the cooldown when a Trust at the 75 percent HP and MP thresholds is dismissed', function()
        local trust = summonForCooldown(xi.magic.spell.KUPIPI)
        assert(trust:getMaxMP() > 0, 'precondition: Kupipi has no MP pool')
        assert(player:getCharVar('[TRUST]Cooldown1') > GetSystemTime())

        trust:setHP(math.ceil(trust:getMaxHP() * 75 / 100))
        trust:setMP(math.ceil(trust:getMaxMP() * 75 / 100))

        -- Dismiss synchronously so a recovery tick cannot mask an off-by-one
        -- error at the boundary.
        player:clearTrusts()
        assert(trustCount() == 0)
        assert(player:getCharVar('[TRUST]Cooldown1') == 0)
    end)

    it('clears the cooldown after a healthy Trust is manually released', function()
        local trust = summonForCooldown(xi.magic.spell.KUPIPI)
        assert(player:getCharVar('[TRUST]Cooldown1') > GetSystemTime())

        local name = trust:getPacketName()
        player.packets:clear()
        player.actions:trigger(trust)
        xi.test.world:skipTime(3)

        assert(trustCount() == 0, 'the manual release did not dismiss Kupipi')
        assert(player:getCharVar('[TRUST]Cooldown1') == 0)

        local lines = cooldownLines()
        local expected = string.format('Trust charge cooldown: Charge 1 restored (%s).', name)
        assert(#lines == 1 and lines[1] == expected, 'expected one slot 1 cooldown-cleared notice')
    end)

    it('retains the cooldown when either HP or MP is below the threshold', function()
        for _, resource in ipairs({ 'HP', 'MP' }) do
            player:setCharVar('[TRUST]Cooldown1', 0)
            local trust = summonForCooldown(xi.magic.spell.KUPIPI)
            assert(trust:getMaxMP() > 0, 'precondition: Kupipi has no MP pool')
            local cooldown = player:getCharVar('[TRUST]Cooldown1')
            assert(cooldown > GetSystemTime())

            if resource == 'HP' then
                trust:setHP(math.ceil(trust:getMaxHP() * 75 / 100) - 1)
            else
                trust:setMP(math.ceil(trust:getMaxMP() * 75 / 100) - 1)
            end

            player.packets:clear()
            player:clearTrusts()
            assert(trustCount() == 0)
            assert(player:getCharVar('[TRUST]Cooldown1') == cooldown, string.format('the cooldown cleared with low %s', resource))
            xi.test.world:skipTime(1)
            local lines = cooldownLines()
            assert(#lines == 1, 'expected one retained cooldown notice')
            assert(string.find(lines[1], 'summon another Trust in', 1, true), 'expected the remaining cooldown, not a restored charge')
            local seconds = secondsIn(lines[1])
            assert(seconds > 0 and seconds <= cooldownTime, 'expected a positive remaining cooldown')
            xi.test.world:skipTime(4)
        end
    end)

    it('allows a healthy Trust with no MP pool to be dismissed', function()
        local trust = summonForCooldown(xi.magic.spell.NAJI)
        assert(trust:getMaxMP() == 0, 'precondition: Naji has an MP pool')
        assert(player:getCharVar('[TRUST]Cooldown1') > GetSystemTime())

        player:clearTrusts()

        assert(player:getCharVar('[TRUST]Cooldown1') == 0)
    end)

    it('clears a healthy Trust cooldown on zoning but retains a depleted one', function()
        summonForCooldown(xi.magic.spell.KUPIPI)
        assert(player:getCharVar('[TRUST]Cooldown1') > GetSystemTime())

        player:gotoZone(xi.zone.EAST_RONFAURE)
        assert(trustCount() == 0)
        assert(player:getCharVar('[TRUST]Cooldown1') == 0)
        assert(canCast(xi.magic.spell.KUPIPI) == 0, 'healthy zoning still blocks the next summon')

        local trust = summonForCooldown(xi.magic.spell.KUPIPI)
        trust:setMP(0)
        local cooldown = player:getCharVar('[TRUST]Cooldown1')
        assert(cooldown > GetSystemTime())

        player.packets:clear()
        player:gotoZone(xi.zone.WEST_RONFAURE)
        assert(trustCount() == 0)
        assert(player:getCharVar('[TRUST]Cooldown1') == cooldown)

        local lines = cooldownLines()
        assert(#lines == 1 and string.find(lines[1], 'summon another Trust in', 1, true), 'expected a remaining cooldown notice after zoning')
        assert(secondsIn(lines[1]) > 0, 'the zone-in notice did not contain the remaining time')
        assert(canCast(xi.magic.spell.KUPIPI) == xi.msg.basic.TRUST_NO_CAST_TRUST)
    end)

    it('reports a blocked summon on zoning even without a Trust present', function()
        player:setCharVar('[TRUST]Cooldown1', GetSystemTime() + 600)
        player.packets:clear()
        player:gotoZone(xi.zone.EAST_RONFAURE)
        assert(trustCount() == 0)

        local lines = cooldownLines()
        assert(#lines == 1 and string.find(lines[1], 'summon another Trust in', 1, true), 'expected one zone-in cooldown notice')
        local seconds = secondsIn(lines[1])
        assert(seconds > 0 and seconds <= 600, 'expected the remaining cooldown')

        unlockSecondSlot()
        player.packets:clear()
        player:gotoZone(xi.zone.WEST_RONFAURE)
        lines = cooldownLines()
        assert(#lines == 0, 'a free unlocked charge should suppress the zone-in notice')
    end)

    it('clears only the healthy cooldown when two living Trusts are removed', function()
        unlockSecondSlot()
        local first = summonForCooldown(xi.magic.spell.KUPIPI)
        local second = summonForCooldown(xi.magic.spell.NAJI)
        local name = second:getPacketName()
        first:setMP(0)

        local cooldown = player:getCharVar('[TRUST]Cooldown1')
        assert(cooldown > GetSystemTime())
        assert(player:getCharVar('[TRUST]Cooldown2') > GetSystemTime())

        player.packets:clear()
        player:clearTrusts()
        assert(trustCount() == 0)
        assert(player:getCharVar('[TRUST]Cooldown1') == cooldown)
        assert(player:getCharVar('[TRUST]Cooldown2') == 0)

        xi.test.world:skipTime(1)
        local lines = cooldownLines()
        local expected = string.format('Trust charge cooldown: Charge 2 restored (%s).', name)
        assert(#lines == 1 and lines[1] == expected, 'expected one slot 2 cooldown-cleared notice')
    end)

    it('prints one remaining cooldown notice when both deployed Trusts are depleted', function()
        unlockSecondSlot()
        local first = summonForCooldown(xi.magic.spell.KUPIPI)
        local second = summonForCooldown(xi.magic.spell.NAJI)
        first:setMP(0)
        second:setHP(1)
        player.packets:clear()
        player:clearTrusts()
        xi.test.world:skipTime(1)

        assert(player:getCharVar('[TRUST]Cooldown1') > GetSystemTime())
        assert(player:getCharVar('[TRUST]Cooldown2') > GetSystemTime())
        local lines = cooldownLines()
        assert(#lines == 1 and string.find(lines[1], 'summon another Trust in', 1, true), 'expected one remaining cooldown notice')
    end)

    it('retains a defeated Trust cooldown when the other Trust is dismissed healthy', function()
        unlockSecondSlot()
        local first = summonForCooldown(xi.magic.spell.KUPIPI)
        summonForCooldown(xi.magic.spell.NAJI)

        local cooldown = player:getCharVar('[TRUST]Cooldown1')
        assert(cooldown > GetSystemTime())
        assert(player:getCharVar('[TRUST]Cooldown2') > GetSystemTime())

        first:setHP(0)
        xi.test.world:skipTime(1)
        assert(trustCount() == 1, 'precondition: defeated Trust was not removed')

        player:clearTrusts()
        assert(trustCount() == 0)
        assert(player:getCharVar('[TRUST]Cooldown1') == cooldown)
        assert(player:getCharVar('[TRUST]Cooldown2') == 0)
    end)

    it('does not clear a cooldown slot reused after the original Trust timer expires', function()
        unlockSecondSlot()
        local first = summonForCooldown(xi.magic.spell.KUPIPI)
        local oldCooldown = player:getCharVar('[TRUST]Cooldown1')

        -- Charvars use Earth time, not the steady clock used by skipTime.
        xi.test.world:skipVanaDays(1)
        assert(GetSystemTime() > oldCooldown, 'precondition: the original cooldown has not expired')

        local second = summonForCooldown(xi.magic.spell.NAJI)
        local newCooldown = player:getCharVar('[TRUST]Cooldown1')
        assert(newCooldown > GetSystemTime() and newCooldown ~= oldCooldown)
        second:setHP(1)

        player.actions:trigger(first)
        xi.test.world:skipTime(3)
        assert(trustCount() == 1)
        assert(player:getCharVar('[TRUST]Cooldown1') == newCooldown)

        player:clearTrusts()
        assert(player:getCharVar('[TRUST]Cooldown1') == newCooldown)
    end)

    it('refuses a call while slot 1 cools down without the LB1 unlock', function()
        player:setCharVar('[TRUST]Cooldown1', GetSystemTime() + 600)

        local result = canCast(xi.magic.spell.SHANTOTTO)

        assert(result == xi.msg.basic.TRUST_NO_CAST_TRUST, string.format('expected the cooldown refusal %d, got %d', xi.msg.basic.TRUST_NO_CAST_TRUST, result))
    end)

    it('allows a call on slot 2 while slot 1 cools down, and refuses once both cool down', function()
        unlockSecondSlot()
        player:setCharVar('[TRUST]Cooldown1', GetSystemTime() + 600)

        -- Control: slot 2 is free, so this passes with or without the module.
        assert(canCast(xi.magic.spell.SHANTOTTO) == 0, 'slot 1 cooling down blocked a player with a free slot 2')

        player:setCharVar('[TRUST]Cooldown2', GetSystemTime() + 300)
        local result = canCast(xi.magic.spell.SHANTOTTO)

        assert(result == xi.msg.basic.TRUST_NO_CAST_TRUST, string.format('expected the cooldown refusal %d, got %d', xi.msg.basic.TRUST_NO_CAST_TRUST, result))
    end)

    it('records the cooldown in slot 2 when slot 1 is busy after the LB1 unlock', function()
        unlockSecondSlot()
        local slot1 = GetSystemTime() + 600
        player:setCharVar('[TRUST]Cooldown1', slot1)

        xi.trust.spawn(GetPlayerByID(player:getID()), GetSpell(xi.magic.spell.SHANTOTTO))
        xi.test.world:skipTime(1)

        local slot2 = player:getCharVar('[TRUST]Cooldown2')
        assert(slot2 >= GetSystemTime() + cooldownTime - 5, string.format('expected a slot 2 cooldown about %d s out, got %d (now %d)', cooldownTime, slot2, GetSystemTime()))
        assert(player:getCharVar('[TRUST]Cooldown1') == slot1, 'the busy slot 1 cooldown was overwritten')
    end)

    it('tells the player when they can call again after a summon #trusts', function()
        player:addSpell(xi.magic.spell.SHANTOTTO)
        player.packets:clear()

        player.actions:useSpell(player, xi.magic.spell.SHANTOTTO)
        for _ = 1, 5 do
            xi.test.world:skipTime(2)
        end

        assert(trustCount() == 1, 'precondition: the Shantotto cast did not summon her')

        local lines, all = cooldownLines()
        assert(#lines == 1, string.format('expected one Trust charge cooldown notice after the summon, got %d (chat: %s)', #lines, all))
        assert(string.find(lines[1], 'summon another Trust in', 1, true), string.format('the summon notice does not say when the next call is possible: %s', lines[1]))

        local seconds = secondsIn(lines[1])
        assert(seconds >= cooldownTime - 5 and seconds <= cooldownTime, string.format('expected about %d s in the summon notice, got %d: %s', cooldownTime, seconds, lines[1]))
    end)

    it('tells an LB1 player with a free slot that one more call is ready', function()
        unlockSecondSlot()
        player.packets:clear()

        xi.trust.spawn(GetPlayerByID(player:getID()), GetSpell(xi.magic.spell.SHANTOTTO))

        local lines, all = cooldownLines()
        assert(#lines == 1, string.format('expected one Trust charge cooldown notice after the summon, got %d (chat: %s)', #lines, all))
        assert(string.find(lines[1], '15:00 started', 1, true) and string.find(lines[1], 'One charge remains available', 1, true),
            string.format('the notice does not say the cooldown started and the other slot is free: %s', lines[1]))
    end)

    it('names the earliest free slot when an LB1 summon fills the second slot', function()
        unlockSecondSlot()
        player:setCharVar('[TRUST]Cooldown1', GetSystemTime() + 600)
        player.packets:clear()

        xi.trust.spawn(GetPlayerByID(player:getID()), GetSpell(xi.magic.spell.SHANTOTTO))

        local lines, all = cooldownLines()
        assert(#lines == 1, string.format('expected one Trust charge cooldown notice after the summon, got %d (chat: %s)', #lines, all))

        -- Slot 1 frees up first (about 600 s), not the 900 s slot 2 just started
        local seconds = secondsIn(lines[1])
        assert(seconds >= 595 and seconds <= 600, string.format('expected about 600 s (slot 1) in the notice, got %d: %s', seconds, lines[1]))
    end)

    it('names the Trust charge cooldown and the time left when a call is refused', function()
        player:setCharVar('[TRUST]Cooldown1', GetSystemTime() + 600)
        player.packets:clear()

        local result = canCast(xi.magic.spell.SHANTOTTO)

        assert(result == xi.msg.basic.TRUST_NO_CAST_TRUST, string.format('precondition: expected the cooldown refusal %d, got %d', xi.msg.basic.TRUST_NO_CAST_TRUST, result))

        local lines, all = cooldownLines()
        assert(#lines == 1, string.format('expected one Trust charge cooldown line with the refusal, got %d (chat: %s)', #lines, all))

        local seconds = secondsIn(lines[1])
        assert(seconds >= 595 and seconds <= 600, string.format('expected about 600 s left in the refusal, got %d: %s', seconds, lines[1]))
    end)

    it('allows only one trust before the LB1 unlock', function()
        withTrusts(xi.magic.spell.SHANTOTTO)

        local result = canCast(xi.magic.spell.NAJI)

        assert(result == -1, string.format('expected the trust limit refusal -1, got %d (LSB allows three)', result))
    end)

    it('allows two trusts at level 50 after the LB1 unlock, and no third', function()
        unlockSecondSlot()
        player:setLevel(50)
        withTrusts(xi.magic.spell.SHANTOTTO)

        -- Control: LSB allows this too.
        assert(canCast(xi.magic.spell.NAJI) == 0, 'a level 50 player with LB1 could not call a second trust')

        player:spawnTrust(xi.magic.spell.NAJI)
        xi.test.world:skipTime(121)
        assert(trustCount() == 2, 'precondition: Naji did not join')

        local result = canCast(xi.magic.spell.KUPIPI)
        assert(result == -1, string.format('expected the trust limit refusal -1, got %d (LSB allows three)', result))
    end)

    it('keeps the one trust limit below level 50 even after the LB1 unlock', function()
        unlockSecondSlot()
        player:setLevel(49)
        withTrusts(xi.magic.spell.SHANTOTTO)

        local result = canCast(xi.magic.spell.NAJI)

        assert(result == -1, string.format('expected the trust limit refusal -1, got %d', result))
    end)

    it('unlocks the second slot on the first In Defiant Challenge completion', function()
        assert(player:getCharVar('[TRUST]Additional') == 0, 'precondition: the second slot is already unlocked')

        npcUtil.completeQuest(GetPlayerByID(player:getID()), xi.questLog.JEUNO, xi.quest.id.jeuno.IN_DEFIANT_CHALLENGE, {})

        assert(player:hasCompletedQuest(xi.questLog.JEUNO, xi.quest.id.jeuno.IN_DEFIANT_CHALLENGE), 'precondition: the quest was not completed')
        assert(player:getCharVar('[TRUST]Additional') == 1, 'completing In Defiant Challenge did not unlock the second trust slot')
    end)
end)
