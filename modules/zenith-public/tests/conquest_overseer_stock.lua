-- ZenithXI conquest overseer stock (modules/zenith-public/lua/3-complete/conquest_overseer_stock.lua).
--
-- LSB's conquest overseers sell the Warp Ring (menu option 32936, 5,000 CP) and the four alter ego ciphers
-- (1,000 CP each) at any time. ZenithXI refuses the Warp Ring, and sells a cipher only while its Alter Ego
-- Extravaganza campaign runs: Tenzen and Kukki in Summer/New Year, Rahal and Makki in Spring/Autumn. A refused
-- purchase takes no conquest points. The Emperor Band (option 32935, 2,000 CP) is still sold.
-- Setup: Emitt, the city guard in Upper Jeuno (event 32763); the player is a San d'Orian with 10,000 CP.
-- Outpost guards would match what players see (their menu still lists the Warp Ring), but they are hidden
-- unless their nation holds the region, so the test uses a guard that is always there. The campaign is
-- stubbed, because LSB's xi.extravaganza.campaignActive() always reports none.

describe('Zenith conquest overseer stock', function()
    local startingCP = 10000
    local option     =
    {
        emperorBand = 32935,
        warpRing    = 32936,
        tenzen      = 32937,
        rahal       = 32938,
    }

    ---@type CClientEntityPair
    local player

    -- Picks the item in the overseer's menu and confirms it: the event update, then the finish.
    local function buyFromGuard(menuOption)
        player.entities:gotoAndTrigger('Emitt', { eventId = 32763, updates = { menuOption }, finishOption = menuOption })
    end

    local function assertCP(expected)
        assert(player:getCP() == expected, string.format('expected %d CP, got %d', expected, player:getCP()))
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.UPPER_JEUNO })
        player:setNation(xi.nation.SANDORIA)
        player:addCP(startingCP)

        assert(player:getCP() == startingCP, string.format('precondition: expected %d CP, got %d', startingCP, player:getCP()))
    end)

    it('refuses the Warp Ring and keeps the conquest points', function()
        buyFromGuard(option.warpRing)

        assert(not player:hasItem(xi.item.WARP_RING), 'the overseer sold a Warp Ring')
        assertCP(startingCP)
    end)

    it('refuses a cipher outside the Alter Ego Extravaganza', function()
        stub('xi.extravaganza.campaignActive', xi.extravaganza.campaign.NONE)

        buyFromGuard(option.tenzen)

        assert(not player:hasItem(xi.item.CIPHER_OF_TENZENS_ALTER_EGO), 'the overseer sold Cipher: Tenzen with no campaign running')
        assertCP(startingCP)
    end)

    it('refuses a cipher from the other campaign', function()
        stub('xi.extravaganza.campaignActive', xi.extravaganza.campaign.SUMMER_NY)

        buyFromGuard(option.rahal)

        assert(not player:hasItem(xi.item.CIPHER_OF_RAHALS_ALTER_EGO), 'the overseer sold Cipher: Rahal during the Summer/New Year campaign')
        assertCP(startingCP)
    end)

    -- Control: passes with and without the module. A cipher is still sold while its campaign runs.
    it('sells a cipher during its campaign', function()
        stub('xi.extravaganza.campaignActive', xi.extravaganza.campaign.SUMMER_NY)

        buyFromGuard(option.tenzen)

        assert(player:hasItem(xi.item.CIPHER_OF_TENZENS_ALTER_EGO), 'the overseer did not sell Cipher: Tenzen during the Summer/New Year campaign')
        assertCP(startingCP - 1000)
    end)

    -- Control: passes with and without the module. The Emperor Band stays on sale.
    it('still sells the Emperor Band', function()
        buyFromGuard(option.emperorBand)

        assert(player:hasItem(xi.item.EMPEROR_BAND), 'the overseer did not sell the Emperor Band')
        assertCP(startingCP - 2000)
    end)
end)
