-- ZenithXI Warp Ring block (modules/zenith-public/lua/3-complete/conquest_no_warp_ring.lua).
--
-- LSB's conquest overseers sell the Warp Ring for 5,000 conquest points (common item, menu option 32936).
-- ZenithXI refuses that purchase and takes no conquest points. The Emperor Band (option 32935, 2,000 CP)
-- is still sold. Setup: Emitt, the city guard in Upper Jeuno (event 32763); the player is a San d'Orian
-- with 10,000 CP. Outpost guards would match what players see (their menu still lists the Warp Ring), but
-- they are hidden unless their nation holds the region, so the test uses a guard that is always there.

describe('Zenith conquest Warp Ring block', function()
    local startingCP        = 10000
    local warpRingOption    = 32936
    local emperorBandOption = 32935
    local emperorBandCP     = 2000

    ---@type CClientEntityPair
    local player

    -- Picks the item in the overseer's menu and confirms it: the event update, then the finish.
    local function buyFromGuard(option)
        player.entities:gotoAndTrigger('Emitt', { eventId = 32763, updates = { option }, finishOption = option })
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.UPPER_JEUNO })
        player:setNation(xi.nation.SANDORIA)
        player:addCP(startingCP)

        assert(player:getCP() == startingCP, string.format('precondition: expected %d CP, got %d', startingCP, player:getCP()))
    end)

    it('refuses the Warp Ring and keeps the conquest points', function()
        buyFromGuard(warpRingOption)

        assert(not player:hasItem(xi.item.WARP_RING), 'the overseer sold a Warp Ring')
        assert(player:getCP() == startingCP, string.format('expected %d CP, got %d', startingCP, player:getCP()))
    end)

    -- Control: passes with and without the module. It shows the purchase path still works for the other
    -- items, and that the Emperor Band in particular stays on sale.
    it('still sells the Emperor Band', function()
        buyFromGuard(emperorBandOption)

        local expected = startingCP - emperorBandCP

        assert(player:hasItem(xi.item.EMPEROR_BAND), 'the overseer did not sell the Emperor Band')
        assert(player:getCP() == expected, string.format('expected %d CP, got %d', expected, player:getCP()))
    end)
end)
