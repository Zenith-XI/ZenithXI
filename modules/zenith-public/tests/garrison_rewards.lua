-- Garrison completion rolls, gil, eligibility and the Zenith progression hooks.

describe('Zenith garrison completion rewards', function()
    local zoneID = xi.zone.VALKURM_DUNES

    local function runVictory(roster, survivors, dead)
        local zoneData = xi.garrison.zoneData[zoneID]
        local npc = GetNPCByID(zones[zoneID].npc.OVERSEER_BASE)
        local saved =
        {
            players      = zoneData.players,
            state        = zoneData.state,
            isRunning    = zoneData.isRunning,
            npcs         = zoneData.npcs,
            deadNPCCount = zoneData.deadNPCCount,
            lastTick     = zoneData.lastTick,
        }

        zoneData.players = roster
        zoneData.state = xi.garrison.state.GRANT_LOOT
        zoneData.isRunning = false
        zoneData.npcs = {}
        for i = 1, survivors + dead do
            zoneData.npcs[i] = i
        end

        zoneData.deadNPCCount = dead

        local ok, err = pcall(xi.garrison.tick, npc)
        local finalState = zoneData.state

        zoneData.players      = saved.players
        zoneData.state        = saved.state
        zoneData.isRunning    = saved.isRunning
        zoneData.npcs         = saved.npcs
        zoneData.deadNPCCount = saved.deadNPCCount
        zoneData.lastTick     = saved.lastTick

        assert(ok, tostring(err))
        assert(finalState == xi.garrison.state.ENDED, 'victory did not finish')
    end

    it('rolls the specified scroll and equipment counts for every survivor count and cap', function()
        local expected =
        {
            [0]  = { 0, 0 },
            [1]  = { 1, 1 },
            [2]  = { 1, 1 },
            [3]  = { 1, 1 },
            [4]  = { 1, 1 },
            [5]  = { 1, 1 },
            [6]  = { 1, 1 },
            [7]  = { 1, 2 },
            [8]  = { 1, 2 },
            [9]  = { 1, 2 },
            [10] = { 1, 3 },
            [11] = { 1, 3 },
            [12] = { 1, 3 },
            [13] = { 2, 3 },
            [14] = { 2, 3 },
            [15] = { 2, 3 },
            [16] = { 2, 4 },
            [17] = { 2, 4 },
            [18] = { 2, 4 },
        }

        local caps =
        {
            [20] = { xi.item.DRAGON_CHRONICLES, xi.item.GARRISON_TUNICA },
            [30] = { xi.item.DRAGON_CHRONICLES, xi.item.MILITARY_GUN },
            [40] = { xi.item.DRAGON_CHRONICLES, xi.item.VARIABLE_MANTLE },
            [50] = { xi.item.MIRATETES_MEMOIRS, xi.item.UNDEAD_EARRING },
            [99] = { xi.item.MIRATETES_MEMOIRS, xi.item.MIGHTY_BOW },
        }

        stub('math.randomInt', function(low, high)
            assert(low == 1 and high > 1, 'equipment rolls must cover the full pool')
            return low
        end)

        -- Capture the rolls before the native treasure pool's rare-item and capacity checks.
        local items = {}
        local pool =
        {
            addItem = function(_, itemID)
                table.insert(items, itemID)
            end,
        }

        local player =
        {
            getID = function()
                return 1
            end,

            getTreasurePool = function()
                return pool
            end,
        }

        pool.getMembers = function()
            return { player }
        end

        for cap, rewards in pairs(caps) do
            -- Descending counts also catch accidental mutation of shared reward tables.
            for survivors = 18, 0, -1 do
                items = {}
                xi.garrison.handleLootRolls(cap, { player }, survivors)

                local scrolls = expected[survivors][1]
                local gear = expected[survivors][2]
                assert(#items == scrolls + gear, 'incorrect completion reward count')
                for i = 1, scrolls do
                    assert(items[i] == rewards[1], 'wrong scroll for this cap')
                end

                for i = scrolls + 1, #items do
                    assert(items[i] == rewards[2], 'duplicate equipment rolls must be allowed')
                end
            end
        end

        items = {}
        xi.garrison.handleLootRolls(20, {}, 18)
        assert(#items == 0, 'no original participants means no completion loot')
    end)

    it('splits the gil total among eligible players with whole-gil rounding at every cap', function()
        local participants = {}
        local entities = {}
        for i = 1, 3 do
            participants[i] = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
            entities[i] = GetPlayerByID(participants[i]:getID())
        end

        local gilRates = { [20] = 2000, [30] = 3000, [40] = 4000, [50] = 5000, [99] = 6000 }
        for cap, gilRate in pairs(gilRates) do
            for _, survivors in ipairs({ 0, 1, 18 }) do
                local initial = {}
                for _, player in ipairs(participants) do
                    initial[player:getID()] = player:getGil()
                end

                xi.garrison.handleGilPayout(cap, entities, survivors)
                local expected = math.floor(xi.settings.main.GIL_RATE * gilRate * survivors / #participants)

                for _, player in ipairs(participants) do
                    assert(player:getGil() == initial[player:getID()] + expected, 'gil was not split evenly by survivors')
                end
            end
        end

        xi.garrison.handleGilPayout(20, {}, 18)
    end)

    it('uses the original roster and puts one reward set in the largest eligible pool', function()
        local solo = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
        local leader = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
        local member = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
        local late = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
        local unrestricted = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
        local offZone = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 30 })

        member:setPos(leader:getXPos(), leader:getYPos(), leader:getZPos())
        late:setPos(leader:getXPos(), leader:getYPos(), leader:getZPos())
        leader.actions:inviteToParty(member)
        member.actions:acceptPartyInvite()
        leader.actions:inviteToParty(late)
        late.actions:acceptPartyInvite()
        assert(leader:getPartySize() == 3, 'party was not formed')

        for _, player in ipairs({ solo, leader, member, offZone }) do
            xi.garrison.addLevelCap(GetPlayerByID(player:getID()), 30)
        end

        member:setHP(0)
        assert(GetPlayerByID(member:getID()):hasStatusEffect(xi.effect.LEVEL_RESTRICTION), 'KO player lost the restriction')

        local initialGil = {}
        for _, player in ipairs({ solo, leader, member, late, unrestricted, offZone }) do
            initialGil[player:getID()] = player:getGil()
        end

        stub('math.randomInt', function(low, _)
            return low
        end)

        -- Missing ID first, then a disconnected hole, a player who left the zone,
        -- and a player who no longer has the required status.
        runVictory({ 0, solo:getID(), leader:getID(), 0, member:getID(), unrestricted:getID(), offZone:getID() }, 7, 5)

        local share = math.floor(xi.settings.main.GIL_RATE * 3000 * 7 / 3)
        for _, player in ipairs({ solo, leader, member }) do
            assert(player:getGil() == initialGil[player:getID()] + share, 'eligible participant did not receive their share')
            assert(player:hasTeleport(player:getNation(), xi.region.ZULKHEIM + 5), 'outpost unlock missing')
            assert(xi.garrisonTracking.hasCompletedGarrison(GetPlayerByID(player:getID()), zoneID), 'wardrobe credit missing')
        end

        for _, player in ipairs({ late, unrestricted, offZone }) do
            assert(player:getGil() == initialGil[player:getID()], 'ineligible participant was paid')
            assert(not player:hasTeleport(player:getNation(), xi.region.ZULKHEIM + 5), 'ineligible participant received outpost unlock')
            assert(not xi.garrisonTracking.hasCompletedGarrison(GetPlayerByID(player:getID()), zoneID), 'ineligible participant received wardrobe credit')
        end

        local scrolls = 0
        local gear = 0
        for _, item in ipairs(leader:getTreasurePool():getItems()) do
            if item.id == xi.item.DRAGON_CHRONICLES then
                scrolls = scrolls + 1
            elseif item.id == xi.item.MILITARY_GUN then
                gear = gear + 1
            end
        end

        assert(scrolls == 1 and gear == 2, 'completion items did not enter the shared pool exactly once')
        assert(not solo:hasItem(xi.item.DRAGON_CHRONICLES), 'solo participant received a duplicate reward set')
        assert(not solo:hasItem(xi.item.MILITARY_GUN), 'solo participant received duplicate equipment')
    end)

    it('grants no gil, loot or progression when all allies die or no eligible players remain', function()
        local player = xi.test.world:spawnPlayer({ zone = zoneID, job = xi.job.WAR, level = 30 })
        local entity = GetPlayerByID(player:getID())
        local initial = player:getGil()

        xi.garrison.addLevelCap(entity, 30)
        player.packets:clear()
        runVictory({ player:getID() }, 0, 6)

        local failureText = zones[zoneID].text.GARRISON_BASE + 39
        local toldFailure = false
        for _, packet in ipairs(player.packets:getIncoming()) do
            if
                packet.type == 0x036 and
                packet.data[0x0A] + packet.data[0x0B] * 256 == failureText
            then
                toldFailure = true
            end
        end

        assert(toldFailure, 'players were not told the garrison failed when no ally survived')

        entity:delStatusEffect(xi.effect.LEVEL_RESTRICTION)
        runVictory({ player:getID() }, 6, 0)

        assert(player:getGil() == initial, 'invalid completion paid gil')
        assert(not player:hasTeleport(player:getNation(), xi.region.ZULKHEIM + 5), 'invalid completion granted an outpost')
        assert(not xi.garrisonTracking.hasCompletedGarrison(entity, zoneID), 'invalid completion granted wardrobe credit')
        assert(not player:hasItem(xi.item.DRAGON_CHRONICLES), 'invalid completion granted a scroll')
        assert(not player:hasItem(xi.item.MILITARY_GUN), 'invalid completion granted equipment')
    end)
end)
