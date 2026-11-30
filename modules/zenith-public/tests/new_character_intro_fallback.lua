-- ZenithXI new character intro fallback (modules/zenith-public/lua/3-complete/new_character_intro_fallback.lua).
--
-- The opening cutscene (hidden quest New_Character_Cutscenes) gives the Adventurer's Coupon and sets
-- the home point, and plays only when the char var HQuest[newCharacterCS]notSeen is 1. The lobby writes
-- that var at creation when NEW_CHARACTER_CUTSCENE is on; the website does not (beta ticket #80). The
-- module writes it at the first login's zone-in, for characters without the NEW_ADVENTURER title and
-- with no newCharacterCS var, so LSB's intro then runs as it does for a lobby character.
--
-- Setup notes:
-- * xi_test's characters are made by the lobby's own code (loginHelpers::saveCharacter), which reads the
--   C++ setting. Turning main.NEW_CHARACTER_CUTSCENE off with setSetting before spawnPlayer creates the
--   character the way the website does, with no newCharacterCS var. The test engine forces the Lua
--   setting to 0, so the cases set xi.settings.main.NEW_CHARACTER_CUTSCENE to 1 where the server
--   should see it on, and put the Lua value back in after_each (the setting restore after each case
--   writes the C++ value into Lua too).
-- * Test characters are San d'Orian. Southern San d'Oria (the website's San d'Oria start zone) plays
--   intro event 503, which gives the coupon; its zone-in sets the home point at the cutscene's exit
--   (-100, 1, -40).
-- Only the first case fails without the module. The others are controls: the lobby case breaks if the
-- wrapper stops passing the cutscene back from super, the other two if a guard is dropped.

describe('Zenith new character intro fallback', function()
    local notSeenVar = 'HQuest[newCharacterCS]notSeen'
    local nationsVar = 'HQuest[newCharacterCS]nations'
    local introEvent = 503 -- Southern San d'Oria's opening cutscene

    local luaCutsceneSetting

    -- Let a zone change or a warp finish
    local function settle()
        for _ = 1, 8 do
            xi.test.world:skipTime(1)
        end
    end

    local function couponCount(player)
        return player:getItemCount(xi.item.ADVENTURER_COUPON)
    end

    before_each(function()
        luaCutsceneSetting = xi.settings.main.NEW_CHARACTER_CUTSCENE
    end)

    after_each(function()
        xi.settings.main.NEW_CHARACTER_CUTSCENE = luaCutsceneSetting
    end)

    it('plays the intro, with the coupon and home point, once, at a website character\'s first login', function()
        -- With the C++ setting off the lobby code writes no notSeen var: the website's state
        xi.test.world:setSetting('main.NEW_CHARACTER_CUTSCENE', 0)
        xi.settings.main.NEW_CHARACTER_CUTSCENE = 1

        -- Record the character's state at its first zone-in, before the module runs
        local firstZoneIn = nil
        local zoneIn      = stub('InteractionGlobal.onZoneIn')
        zoneIn:sideEffect(function(entity)
            if firstZoneIn == nil then
                firstZoneIn =
                {
                    hasTitle = entity:hasTitle(xi.title.NEW_ADVENTURER),
                    notSeen  = entity:getCharVar(notSeenVar),
                    nations  = entity:getCharVar(nationsVar),
                }
            end
        end)

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTHERN_SAN_DORIA, new = true })

        assert(firstZoneIn ~= nil, 'precondition: the login went through InteractionGlobal.onZoneIn')
        assert(not firstZoneIn.hasTitle, 'precondition: no NEW_ADVENTURER title at the first zone-in')
        assert(firstZoneIn.notSeen == 0 and firstZoneIn.nations == 0, 'precondition: created without a newCharacterCS var, as the website does')
        assert(player:hasTitle(xi.title.NEW_ADVENTURER), 'precondition: charCreate ran at the first login')
        assert(couponCount(player) == 0, 'precondition: charCreate gives no coupon while NEW_CHARACTER_CUTSCENE is 1')

        assert(player:isInEvent(), string.format('a website character got no opening cutscene at its first login (notSeen %d)', player:getCharVar(notSeenVar)))
        player.events:finish(introEvent)

        assert(couponCount(player) == 1, string.format('expected 1 Adventurer\'s Coupon after the intro, got %d', couponCount(player)))
        assert(player:getCharVar(notSeenVar) == 0, 'the intro did not clear notSeen')
        assert(utils.mask.getBit(player:getCharVar(nationsVar), xi.nation.SANDORIA), 'the intro did not record San d\'Oria as seen')

        -- The home point is the intro's exit: warp back to it from another zone
        player:setPos(0, 0, 0, 0, xi.zone.WEST_RONFAURE)
        settle()
        assert(player:getZoneID() == xi.zone.WEST_RONFAURE, 'precondition: moved to West Ronfaure')
        player:warp()
        settle()
        assert(player:getZoneID() == xi.zone.SOUTHERN_SAN_DORIA, string.format('warp went to zone %d, not the home point in Southern San d\'Oria', player:getZoneID()))
        assert(
            math.abs(player:getXPos() + 100) < 1 and math.abs(player:getZPos() + 40) < 1,
            string.format('warp went to (%.1f, %.1f), not the intro\'s home point (-100, -40)', player:getXPos(), player:getZPos())
        )

        -- Entering a starting city again plays nothing and gives nothing
        player.events:expectNotInEvent()
        player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA)
        player.events:expectNotInEvent()
        assert(couponCount(player) == 1, string.format('expected still 1 Adventurer\'s Coupon, got %d', couponCount(player)))
        assert(player:getCharVar(notSeenVar) == 0, 'notSeen was set again after the intro')
    end)

    it('leaves a lobby character\'s intro as it is: one intro, one coupon', function()
        xi.test.world:setSetting('main.NEW_CHARACTER_CUTSCENE', 1) -- the lobby writes notSeen = 1

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTHERN_SAN_DORIA, new = true })

        assert(player:isInEvent(), 'a lobby character got no opening cutscene at its first login')
        player.events:finish(introEvent)
        assert(couponCount(player) == 1, string.format('expected 1 Adventurer\'s Coupon after the intro, got %d', couponCount(player)))

        player:gotoZone(xi.zone.WEST_RONFAURE)
        player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA)
        player.events:expectNotInEvent()
        assert(couponCount(player) == 1, string.format('expected still 1 Adventurer\'s Coupon, got %d', couponCount(player)))
    end)

    -- The existing beta characters: made on the website, already logged in, no var and no coupon
    it('leaves a website character that has already played alone', function()
        xi.test.world:setSetting('main.NEW_CHARACTER_CUTSCENE', 0) -- created with no newCharacterCS var

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE })
        assert(player:hasTitle(xi.title.NEW_ADVENTURER), 'precondition: the character has logged in before')
        assert(player:getCharVar(notSeenVar) == 0 and player:getCharVar(nationsVar) == 0, 'precondition: no newCharacterCS var')
        assert(couponCount(player) == 0, 'precondition: no coupon')

        xi.settings.main.NEW_CHARACTER_CUTSCENE = 1
        player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA)

        assert(not player:isInEvent(), 'a character that has already played was given the opening cutscene')
        assert(player:getCharVar(notSeenVar) == 0, 'notSeen was set on a character that has already played')
        assert(couponCount(player) == 0, string.format('expected no coupon, got %d', couponCount(player)))
    end)

    it('does nothing when NEW_CHARACTER_CUTSCENE is 0, where charCreate gives the coupon', function()
        xi.test.world:setSetting('main.NEW_CHARACTER_CUTSCENE', 0)

        local player = xi.test.world:spawnPlayer({ zone = xi.zone.SOUTHERN_SAN_DORIA, new = true })

        player.events:expectNotInEvent()
        assert(player:getCharVar(notSeenVar) == 0, 'notSeen was set while NEW_CHARACTER_CUTSCENE is 0')
        assert(couponCount(player) == 1, string.format('expected the 1 coupon charCreate gives, got %d', couponCount(player)))
    end)
end)
