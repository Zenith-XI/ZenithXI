-- ZenithXI outpost teleports, gil only (modules/zenith-public/lua/3-complete/outpost_teleport_gil_only.lua).
--
-- LSB lets a player pay for an outpost teleport with conquest points: menu options 1029-1047 at the three city
-- teleporters, option 6 at an outpost vendor. ZenithXI ignores those options and always reports a balance of 0
-- conquest points to the menu, so the client refuses the choice itself. Paying with gil works as before.
-- Setup: a level 20 player of the city's nation with the Zulkheim and Ronfaure outposts, 1,000 CP and 10,000 gil.
-- The fee depends on who holds the region, so it is read from xi.conquest.outpostFee.

local packetReader = require('scripts.tests.helpers.packet_reader')

describe('Zenith outpost teleports, gil only', function()
    local startingCP  = 1000
    local startingGil = 10000

    local teleporters =
    {
        { name = 'Jeanvirgaud', zone = xi.zone.NORTHERN_SAN_DORIA, nation = xi.nation.SANDORIA, event = 716 },
        { name = 'Conrad',      zone = xi.zone.BASTOK_MINES,       nation = xi.nation.BASTOK,   event = 581 },
        { name = 'Rottata',     zone = xi.zone.PORT_WINDURST,      nation = xi.nation.WINDURST, event = 552 },
    }

    local function spawnTraveler(zone, nation)
        -- The opening cutscenes of these expansions would play on entering a city
        xi.test.world:setSetting('main.ENABLE_SOA', 0)
        xi.test.world:setSetting('main.ENABLE_ROV', 0)

        local player = xi.test.world:spawnPlayer({ zone = zone, job = xi.job.WAR, level = 20 })

        player:setNation(nation)
        player:addTeleport(nation, xi.region.RONFAURE + 5)
        player:addTeleport(nation, xi.region.ZULKHEIM + 5)
        player:setGil(startingGil)
        player:addCP(startingCP)

        assert(player:getCP() == startingCP, string.format('precondition: expected %d CP, got %d', startingCP, player:getCP()))
        assert(player:getGil() == startingGil, string.format('precondition: expected %d gil, got %d', startingGil, player:getGil()))

        return player
    end

    -- The params of the last event update (0x05C): gil, gil fee, 0, CP fee, CP balance
    local function lastEventUpdate(player)
        local params

        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x05C then
                params = packetReader.readParams(packet.data, 0x04)
            end
        end

        assert(params, 'the server sent no event update')

        return params
    end

    local function assertPaid(player, expectedGil)
        assert(player:getGil() == expectedGil, string.format('expected %d gil, got %d', expectedGil, player:getGil()))
        assert(player:getCP() == startingCP, string.format('expected %d CP, got %d', startingCP, player:getCP()))
    end

    for _, teleporter in ipairs(teleporters) do
        describe(teleporter.name, function()
            local region       = xi.region.ZULKHEIM
            local updateOption = 1073741829 + region

            ---@type CClientEntityPair
            local player
            local fee

            before_each(function()
                player = spawnTraveler(teleporter.zone, teleporter.nation)
                fee    = xi.conquest.outpostFee(player, region)

                assert(fee > 0, 'precondition: the teleport has no fee')
                player.packets:clear()
            end)

            it('does not teleport for conquest points', function()
                player.entities:gotoAndTrigger(teleporter.name, { eventId = teleporter.event, updates = { updateOption }, finishOption = 1029 + region })

                assert(not player:hasStatusEffect(xi.effect.TELEPORT), 'the player was teleported for conquest points')
                assertPaid(player, startingGil)
            end)

            it('reports no conquest points to the menu', function()
                player.entities:gotoAndTrigger(teleporter.name, { eventId = teleporter.event, updates = { updateOption }, finishOption = 0 })

                local params = lastEventUpdate(player)

                assert(params[0] == startingGil, string.format('expected a balance of %d gil, got %d', startingGil, params[0]))
                assert(params[1] == fee, string.format('expected a fee of %d gil, got %d', fee, params[1]))
                assert(params[4] == 0, string.format('expected a balance of 0 CP, got %d', params[4]))
            end)

            -- Control: passes with and without the module
            it('teleports for gil', function()
                player.entities:gotoAndTrigger(teleporter.name, { eventId = teleporter.event, updates = { updateOption }, finishOption = 5 + region })

                assert(player:hasStatusEffect(xi.effect.TELEPORT), 'the player was not teleported for gil')
                assertPaid(player, startingGil - fee)
            end)
        end)
    end

    describe('Harvetour, outpost vendor', function()
        local region = xi.region.RONFAURE
        local event  = 32756

        ---@type CClientEntityPair
        local player
        ---@type CTestEntity
        local vendor
        local vendorStatus
        local fee

        before_each(function()
            player = spawnTraveler(xi.zone.WEST_RONFAURE, xi.nation.SANDORIA)
            fee    = xi.conquest.outpostFee(player, region)

            assert(fee > 0, 'precondition: the teleport has no fee')

            -- The vendor is hidden while the beastmen or nobody holds the region
            vendor       = player.entities:get('Harvetour')
            vendorStatus = vendor:getStatus()

            vendor:setStatus(xi.status.NORMAL)
            player.packets:clear()
        end)

        after_each(function()
            vendor:setStatus(vendorStatus)
        end)

        it('does not teleport for conquest points', function()
            player.entities:gotoAndTrigger('Harvetour', { eventId = event, updates = { 0 }, finishOption = 6 })

            assert(not player:hasStatusEffect(xi.effect.TELEPORT), 'the player was teleported for conquest points')
            assertPaid(player, startingGil)
        end)

        it('reports no conquest points when the menu opens', function()
            player.entities:gotoAndTrigger('Harvetour', { eventId = event, finishOption = 0 })

            local params = packetReader.lastEventStart(player).params

            assert(params[1] == fee, string.format('expected a fee of %d gil, got %d', fee, params[1]))
            assert(params[4] == 0, string.format('expected a balance of 0 CP, got %d', params[4]))
        end)

        it('reports no conquest points on a price check', function()
            player.entities:gotoAndTrigger('Harvetour', { eventId = event, updates = { 0 }, finishOption = 0 })

            local params = lastEventUpdate(player)

            assert(params[0] == startingGil, string.format('expected a balance of %d gil, got %d', startingGil, params[0]))
            assert(params[1] == fee, string.format('expected a fee of %d gil, got %d', fee, params[1]))
            assert(params[4] == 0, string.format('expected a balance of 0 CP, got %d', params[4]))
        end)

        -- Control: passes with and without the module
        it('teleports for gil', function()
            player.entities:gotoAndTrigger('Harvetour', { eventId = event, updates = { 0 }, finishOption = 2 })

            assert(player:hasStatusEffect(xi.effect.TELEPORT), 'the player was not teleported for gil')
            assertPaid(player, startingGil - fee)
        end)
    end)
end)
