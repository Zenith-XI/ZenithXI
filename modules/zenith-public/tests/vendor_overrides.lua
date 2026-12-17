-- ZenithXI vendor overrides (modules/zenith-public/lua/3-complete/vendorOverrides.lua).
--
-- Replaces the stock and prices of many NPC shops. A spot check of each way the module does it,
-- through the real NPC trigger (or LSB's caller), reading the stock handed to xi.shop.*:
--   Pikini-Mikini (Mhaura), table-driven general shop: Eye Drops 700 (base 2595), Dish of Salsa 296
--     (base 148), no Mhaura Waystone, Windurst fame.
--   Olwyn (Bastok Markets), table-driven nation shop: Ether 1775 (base 4786), Eye Drops 700 (base 2595).
--   xi.shop.outpost, a whole-function override reached through xi.conquest.vendorOnEventFinish:
--     Ether 1952 (base 4832), pet food added, and rank-6 bonus wares such as Pineapple Juice 650.
--   Macchi Gazlitah (Ru'Lude Gardens), leveling Kid Mithra shop: no Refresh II, milk 500 / 400 / 250 by
--     shop level (base 300 / 150 / 100).
--   Sororo, Hortense, Benaige, Shilah and Hasim: expansion and level-cap stock restrictions.
-- Prices are the raw stock values handed to xi.shop.*, before fame or rank adjustment.

describe('Zenith vendor overrides', function()
    ---@type CClientEntityPair
    local player

    -- Price of an item in a { itemId, price, ... } stock list, or nil when it is not stocked
    local function priceOf(stock, itemId)
        for _, row in ipairs(stock) do
            if row[1] == itemId then
                return row[2]
            end
        end
    end

    -- The stock list of the only call a spy recorded
    local function stockOf(shopSpy, what)
        assert(#shopSpy.calls == 1, string.format('expected %s to open one shop, got %d', what, #shopSpy.calls))

        return shopSpy.calls[1].args[2]
    end

    local function assertPrice(stock, itemId, expected, label)
        local price = priceOf(stock, itemId)
        assert(price == expected, string.format('expected %s at %s, got %s', label, tostring(expected), tostring(price)))
    end

    -- Stock is assembled when the module loads, so use the server's startup settings.
    local function expansionEnabled(expansion)
        local setting = xi.settings.main['ENABLE_' .. expansion]

        return setting == 1 or setting == true
    end

    describe('in Mhaura', function()
        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.MHAURA })
        end)

        it('Pikini-Mikini sells the Zenith stock with Windurst fame', function()
            local shop = spy('xi.shop.general')

            player.entities:gotoAndTrigger('Pikini-Mikini')

            local stock = stockOf(shop, 'Pikini-Mikini')
            assertPrice(stock, xi.item.FLASK_OF_EYE_DROPS, 700, 'Eye Drops (base 2595)')
            assertPrice(stock, xi.item.DISH_OF_SALSA, 296, 'Dish of Salsa (base 148)')
            assert(priceOf(stock, xi.item.MHAURA_WAYSTONE) == nil, 'Pikini-Mikini still sells the Mhaura Waystone')
            assert(shop.calls[1].args[3] == xi.fameArea.WINDURST, 'Pikini-Mikini\'s shop does not use Windurst fame')
        end)
    end)

    describe('in Bastok Markets', function()
        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.BASTOK_MARKETS)

            -- Zoning into Bastok Markets plays event 22 first
            player.events:finish(22)
        end)

        it('Olwyn sells the Zenith stock as a Bastok nation shop', function()
            local shop = spy('xi.shop.nation')

            player.entities:gotoAndTrigger('Olwyn')

            local stock = stockOf(shop, 'Olwyn')
            assertPrice(stock, xi.item.ETHER, 1775, 'Ether (base 4786)')
            assertPrice(stock, xi.item.FLASK_OF_EYE_DROPS, 700, 'Eye Drops (base 2595)')
            assert(shop.calls[1].args[3] == xi.nation.BASTOK, 'Olwyn\'s shop is not a Bastok nation shop')
        end)

        it('Sororo sells Repose only with WotG enabled', function()
            local shop = spy('xi.shop.nation')

            player.entities:gotoAndTrigger('Sororo')

            local stock = stockOf(shop, 'Sororo')
            assertPrice(stock, xi.item.SCROLL_OF_CURE, 68, 'Cure')
            assertPrice(stock, xi.item.SCROLL_OF_REPOSE, expansionEnabled('WOTG') and 33000 or nil, 'Repose')
        end)

        it('Hortense unlocks higher songs at level caps 40 and 50', function()
            local shop = spy('xi.shop.nation')

            player.entities:gotoAndTrigger('Hortense')

            local stock = stockOf(shop, 'Hortense')
            local cap40 = xi.settings.main.MAX_LEVEL >= 40
            local cap50 = xi.settings.main.MAX_LEVEL >= 50

            assertPrice(stock, xi.item.SCROLL_OF_FOE_REQUIEM_II, 490, 'Foe Requiem II')
            assertPrice(stock, xi.item.SCROLL_OF_FOE_REQUIEM_III, cap40 and 4400 or nil, 'Foe Requiem III')
            assertPrice(stock, xi.item.SCROLL_OF_ARMYS_PAEON_III, cap40 and 3600 or nil, 'Army\'s Paeon III')
            assertPrice(stock, xi.item.SCROLL_OF_FOE_REQUIEM_IV, cap50 and 7680 or nil, 'Foe Requiem IV')
            assertPrice(stock, xi.item.SCROLL_OF_ARMYS_PAEON_IV, cap50 and 6600 or nil, 'Army\'s Paeon IV')
            assertPrice(stock, xi.item.SCROLL_OF_VALOR_MINUET_III, cap50 and 6160 or nil, 'Valor Minuet III')
        end)
    end)

    describe('in Southern San d\'Oria', function()
        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTHERN_SAN_DORIA })
        end)

        it('Benaige gates ingredients by expansion', function()
            local shop = spy('xi.shop.nation')

            player.entities:gotoAndTrigger('Benaige')

            local stock = stockOf(shop, 'Benaige')
            local cop   = expansionEnabled('COP')
            local wotg  = expansionEnabled('WOTG')

            assertPrice(stock, xi.item.BAG_OF_SAN_DORIAN_FLOUR, 61, 'San d\'Orian Flour')
            assertPrice(stock, xi.item.BAG_OF_SEMOLINA, cop and 2000 or nil, 'Semolina')
            assertPrice(stock, xi.item.SPRIG_OF_CIBOL, cop and 220 or nil, 'Cibol')
            assertPrice(stock, xi.item.ZUCCHINI, wotg and 492 or nil, 'Zucchini')
            assertPrice(stock, xi.item.CLUSTER_OF_PAPRIKA, wotg and 568 or nil, 'Paprika')
        end)

        it('Shilah sells Royal Grapes only with CoP enabled', function()
            local shop = spy('xi.shop.nation')

            player.entities:gotoAndTrigger('Shilah')

            local stock = stockOf(shop, 'Shilah')
            assertPrice(stock, xi.item.LOAF_OF_BLACK_BREAD, 120, 'Black Bread')
            assertPrice(stock, xi.item.BUNCH_OF_ROYAL_GRAPES, expansionEnabled('COP') and 1400 or nil, 'Royal Grapes')
        end)
    end)

    describe('in Lower Jeuno', function()
        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.LOWER_JEUNO })
        end)

        it('Hasim unlocks Curaga II and Shellra II at level cap 40', function()
            local shop = spy('xi.shop.general')

            player.entities:gotoAndTrigger('Hasim')

            local stock = stockOf(shop, 'Hasim')
            local cap40 = xi.settings.main.MAX_LEVEL >= 40

            assertPrice(stock, xi.item.SCROLL_OF_BARSTONE, 156, 'Barstone')
            assertPrice(stock, xi.item.SCROLL_OF_CURAGA_II, cap40 and 11200 or nil, 'Curaga II')
            assertPrice(stock, xi.item.SCROLL_OF_SHELLRA_II, cap40 and 14080 or nil, 'Shellra II')
        end)
    end)

    describe('outpost vendors', function()
        before_each(function()
            player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE })
            player:setNation(xi.nation.SANDORIA)
        end)

        -- Option 1 of the outpost vendor event is "shop", which LSB sends to xi.shop.outpost
        local function openOutpostShop()
            local shop = spy('xi.shop.general')
            xi.conquest.vendorOnEventFinish(GetPlayerByID(player:getID()), 1, xi.region.RONFAURE)

            return stockOf(shop, 'the outpost vendor')
        end

        it('sell the Zenith outpost stock', function()
            player:setRank(1)

            local stock = openOutpostShop()

            assertPrice(stock, xi.item.ETHER, 1952, 'Ether (base 4832)')
            assertPrice(stock, xi.item.PET_FOOD_ALPHA_BISCUIT, 20, 'Pet Food Alpha Biscuit (base does not stock it)')
            assert(priceOf(stock, xi.item.BOTTLE_OF_PINEAPPLE_JUICE) == nil, 'rank 1 sees the rank 6 bonus wares')
        end)

        it('add bonus wares from rank 6', function()
            player:setRank(6)

            local stock = openOutpostShop()

            assertPrice(stock, xi.item.BOTTLE_OF_PINEAPPLE_JUICE, 650, 'Pineapple Juice at rank 6')
            assertPrice(stock, xi.item.PET_FOOD_EPSILON_BISCUIT, 850, 'Pet Food Epsilon Biscuit at rank 6')
        end)
    end)

    describe('Macchi Gazlitah', function()
        local stock

        -- One shop stub per case, even when a case opens the shop twice: a second stub on the same path is
        -- restored in install order, which leaves xi.shop.general pointing at the first, already freed, stub.
        before_each(function()
            stub('xi.shop.general', function(shopPlayer, shopStock)
                for _, entry in ipairs(shopStock) do
                    stock[entry[1]] = entry[2]
                end
            end)
        end)

        -- Kid Mithra shop: at level 3 it sells everything it ever does
        local function stockAtLevel(level)
            player = xi.test.world:spawnPlayer({ zone = xi.zone.RULUDE_GARDENS })
            stock  = {}

            SetServerVariable('[Macchi]Level', level, JstMidnight())
            SetServerVariable('[Macchi]Sales', 0, JstMidnight())

            player.entities:gotoAndTrigger('Macchi_Gazlitah')

            return stock
        end

        after_each(function()
            SetServerVariable('[Macchi]Level', 0)
            SetServerVariable('[Macchi]Sales', 0)
        end)

        it('does not sell Refresh II', function()
            local onSale = stockAtLevel(3)

            assert(onSale[xi.item.SCROLL_OF_ENFIRE_II] == 31878, 'precondition: the level 3 stock should be on sale')
            assert(onSale[xi.item.SCROLL_OF_REFRESH_II] == nil, 'Refresh II is still for sale')
        end)

        it('sells milk at the Zenith price for each shop level', function()
            local level1 = stockAtLevel(1)[xi.item.JUG_OF_ULEGUERAND_MILK]
            local level3 = stockAtLevel(3)[xi.item.JUG_OF_ULEGUERAND_MILK]

            assert(level1 == 500, string.format('level 1 milk: expected 500 (base 300), got %s', tostring(level1)))
            assert(level3 == 250, string.format('level 3 milk: expected 250 (base 100), got %s', tostring(level3)))
        end)
    end)
end)
