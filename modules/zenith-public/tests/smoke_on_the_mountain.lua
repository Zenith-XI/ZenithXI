-- ZenithXI Smoke on the Mountain (modules/zenith-public/lua/3-complete/smoke_on_the_mountain.lua).
-- Cooking sheep meat takes a full Vana'diel day instead of until the next Earth minute.

describe('Zenith Smoke on the Mountain', function()
    local timerVar = 'SouthGustabergCampfire'
    local cookTime = 3456 -- 57 minutes and 36 seconds

    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local campfire

    before_each(function()
        player   = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTH_GUSTABERG })
        campfire = player.entities:get('qm2')
        player.entities:moveTo(campfire)
        player:addItem(xi.item.SLICE_OF_GIANT_SHEEP_MEAT)
    end)

    it('sets a full Vana\'diel day cooking timer and prevents early collection', function()
        local beforeTrade = GetSystemTime()
        player.actions:tradeNpc(campfire, { xi.item.SLICE_OF_GIANT_SHEEP_MEAT })
        local afterTrade = GetSystemTime()
        local readyAt    = player:getCharVar(timerVar)

        assert(not player:hasItem(xi.item.SLICE_OF_GIANT_SHEEP_MEAT), 'the meat was not taken')
        assert(readyAt >= beforeTrade + cookTime and readyAt <= afterTrade + cookTime, string.format('expected a cooking time of %d seconds, got %d', cookTime, readyAt - afterTrade))

        player.actions:trigger(campfire)
        assert(not player:hasItem(xi.item.GALKAN_SAUSAGE), 'the sausage was given before it finished cooking')
        assert(player:getCharVar(timerVar) == readyAt, 'checking the campfire changed the cooking timer')

        -- Set the deadline to the current time rather than wait for the wall clock.
        player:setCharVar(timerVar, GetSystemTime())
        player.actions:trigger(campfire)
        assert(player:hasItem(xi.item.GALKAN_SAUSAGE), 'the sausage was not given after cooking')
        assert(player:getCharVar(timerVar) == 0, 'the completed cooking timer was not cleared')
    end)

    it('does not extend an existing cooking timer', function()
        local readyAt = GetSystemTime() + 60
        player:setCharVar(timerVar, readyAt)
        player.actions:tradeNpc(campfire, { xi.item.SLICE_OF_GIANT_SHEEP_MEAT })

        assert(player:getCharVar(timerVar) == readyAt, 'another trade changed the existing timer')
        assert(player:hasItem(xi.item.SLICE_OF_GIANT_SHEEP_MEAT), 'another trade consumed the meat')
    end)

    it('does not start cooking when an unrelated item is traded', function()
        player:addItem(xi.item.FLINT_STONE)
        player.actions:tradeNpc(campfire, { xi.item.FLINT_STONE })

        assert(player:getCharVar(timerVar) == 0, 'an invalid trade started cooking')
        assert(player:hasItem(xi.item.FLINT_STONE), 'an invalid trade consumed the item')
    end)
end)
