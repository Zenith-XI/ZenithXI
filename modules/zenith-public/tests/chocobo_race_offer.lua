-- ZenithXI chocobo race offers (modules/zenith-public/git-patches/136-ChocoboRaceOffer.patch).
--
-- One chocobo renter per city offers A Chocobo Riding Game each Vana'diel day. The client plays the
-- offer and its yes/no menu when event parameter 0 is -3. LSB sends -1, which skips both and mounts
-- the player at once. Parameter 3 picks the destination named in the offer.
--
-- The accept, decline and normal rental cases also pass on LSB: they guard what the offer leads to.
local packetReader = require('scripts.tests.helpers.packet_reader')

describe('Zenith chocobo race offers', function()
    ---@type CClientEntityPair
    local player

    local bastokID   = zones[xi.zone.BASTOK_MINES]
    local sandoriaID = zones[xi.zone.SOUTHERN_SAN_DORIA]
    local windurstID = zones[xi.zone.WINDURST_WOODS]
    local kazhamID   = zones[xi.zone.KAZHAM]

    -- The option the client sends when the player declines or cancels
    local declined = 0x40000000

    local offers =
    {
        { name = 'Orlaine',   zone = xi.zone.WINDURST_WOODS,     npc = windurstID.npc.ORLAINE,   event = 10002, destination = xi.zone.SAUROMUGUE_CHAMPAIGN, param = 3 },
        { name = 'Sariale',   zone = xi.zone.WINDURST_WOODS,     npc = windurstID.npc.SARIALE,   event = 10003, destination = xi.zone.WEST_RONFAURE,        param = 0 },
        { name = 'Amimi',     zone = xi.zone.WINDURST_WOODS,     npc = windurstID.npc.AMIMI,     event = 10004, destination = xi.zone.SOUTH_GUSTABERG,      param = 1 },
        { name = 'Azette',    zone = xi.zone.BASTOK_MINES,       npc = bastokID.npc.AZETTE,      event = 61,    destination = xi.zone.EAST_SARUTABARUTA,    param = 2 },
        { name = 'Eulaphe',   zone = xi.zone.BASTOK_MINES,       npc = bastokID.npc.EULAPHE,     event = 62,    destination = xi.zone.ROLANBERRY_FIELDS,    param = 3 },
        { name = 'Quelle',    zone = xi.zone.BASTOK_MINES,       npc = bastokID.npc.QUELLE,      event = 63,    destination = xi.zone.WEST_RONFAURE,        param = 0 },
        { name = 'Camereine', zone = xi.zone.SOUTHERN_SAN_DORIA, npc = sandoriaID.npc.CAMEREINE, event = 599,   destination = xi.zone.SOUTH_GUSTABERG,      param = 1 },
        { name = 'Emoussine', zone = xi.zone.SOUTHERN_SAN_DORIA, npc = sandoriaID.npc.EMOUSSINE, event = 600,   destination = xi.zone.EAST_SARUTABARUTA,    param = 2 },
        { name = 'Meuneille', zone = xi.zone.SOUTHERN_SAN_DORIA, npc = sandoriaID.npc.MEUNEILLE, event = 601,   destination = xi.zone.BATALLIA_DOWNS,       param = 3 },
        { name = 'Tielleque', zone = xi.zone.KAZHAM,             npc = kazhamID.npc.TIELLEQUE,   event = 10016, destination = xi.zone.YUHTUNGA_JUNGLE,      param = 3 },
    }

    -- Talks to the renter on a day that renter offers the race, and returns the event parameters
    local function talkOnRaceDay(offer)
        -- The first Adoulin mission plays a cutscene on entering Windurst Woods
        xi.test.world:setSetting('main.ENABLE_SOA', 0)

        player = xi.test.world:spawnPlayer({ level = 20, zone = offer.zone })
        player.events:expectNotInEvent()
        player:addKeyItem(xi.keyItem.CHOCOBO_LICENSE)
        player:setGil(1000)

        local npc = player.entities:get(offer.npc)
        for _ = 1, 3 do
            if xi.chocoboGame.raceCheck(player, npc) then
                break
            end

            xi.test.world:skipToNextVanaDay()
        end

        assert(xi.chocoboGame.raceCheck(player, npc) == offer.destination, string.format('precondition: %s offers the race', offer.name))

        player.packets:clear()
        player.entities:gotoAndTrigger(offer.npc)

        return packetReader.lastEventStart(player).params
    end

    for _, offer in ipairs(offers) do
        it(string.format('%s asks before starting the race', offer.name), function()
            local params = talkOnRaceDay(offer)

            assert(params[0] == 0xFFFFFFFD, string.format('expected parameter 0 to be -3 (0xFFFFFFFD), got 0x%08X', params[0]))
            assert(params[3] == offer.param, string.format('expected destination %d, got %d', offer.param, params[3]))

            player.events:finish(offer.event, declined)
        end)
    end

    it('starts the race for free when the player accepts', function()
        talkOnRaceDay(offers[1])
        player.events:finish(offers[1].event, 0)

        player.assert:hasEffect(xi.effect.MOUNTED)
        assert(player:getGil() == 1000, string.format('expected no charge, gil is now %d', player:getGil()))
        assert(player:getCharVar('[ChocoGame]DestCity') == xi.zone.SAUROMUGUE_CHAMPAIGN, 'the race has no destination')
        assert(player:getCharVar('[ChocoGame]NextEntryTime') == 1, 'the weekly entry was not used')
    end)

    it('does not mount the player or use the weekly entry when declined', function()
        talkOnRaceDay(offers[1])
        player.events:finish(offers[1].event, declined)

        player.assert.no:hasEffect(xi.effect.MOUNTED)
        assert(player:getCharVar('[ChocoGame]DestCity') == 0, 'the declined race kept its destination')
        assert(player:getCharVar('[ChocoGame]NextEntryTime') == 0, 'declining used the weekly entry')
    end)

    it('leaves the other renters in the city on normal rentals', function()
        talkOnRaceDay(offers[1])
        player.events:finish(offers[1].event, declined)

        player.packets:clear()
        player.entities:gotoAndTrigger(offers[2].npc)

        -- Level 20 in a starting city, no sales yet: 50 + 20
        local price = packetReader.lastEventStart(player).params[0]
        assert(price == 70, string.format('expected a price of 70 gil, got %d', price))

        player.events:finish(offers[2].event, declined)
    end)
end)
