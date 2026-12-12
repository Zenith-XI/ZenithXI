-- ZenithXI dungeon aggro across layers (modules/zenith-public/git-patches/127-DungeonAggroHeightLimit.patch).
--
-- Support ticket 212: a player on an upper walkway in Beadeaux aggroed Quadavs on the floor below, which then
-- walked the long way round. With the patch, a dungeon mob that detects a target more than 4 yalms above or
-- below it only aggroes if its navmesh route is at most twice the straight line. Here: Copper Quadav 9.2 yalms
-- away in a straight line, 4.9 yalms lower, 129 yalms by route. Quadavs detect by hearing; the test raises the
-- mob's hearing range so it hears the player from below, and pins it in place so it cannot roam off.
-- The second case is a control and passes with or without the patch: it shows the mob does hear this player.

local upperWalkway = { x = -182.87, y = -4.43, z = 147.56 }
local floorBelow   = { x = -181.81, y = 0.43, z = 139.81 }
local copperQuadav = 17379339

describe('Zenith dungeon aggro across layers', function()
    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local mob

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.BEADEAUX, job = xi.job.WAR, level = 1 })
        mob    = player.entities:get(copperQuadav)
        mob:respawn()
        mob:setMobMod(xi.mobMod.NO_MOVE, 1)
        mob:setMobMod(xi.mobMod.SOUND_RANGE, 20)

        -- Get past the post-spawn neutral window so the mob can aggro at all.
        for _ = 1, 10 do
            xi.test.world:skipTime(5)
            xi.test.world:tickEntity(mob)
        end

        mob:setPos(floorBelow.x, floorBelow.y, floorBelow.z, 0)
        player.actions:move(upperWalkway.x, upperWalkway.y, upperWalkway.z, 0)
        mob:lookAt(player:getPos())
        xi.test.world:skipTime(1) -- one zone tick so the moved mob is in the player's mob list
        mob:lookAt(player:getPos())
    end)

    -- Position updates are what run the aggro check for nearby mobs.
    local function sendPositionUpdates()
        for _ = 1, 4 do
            player.actions:move(upperWalkway.x + 0.1, upperWalkway.y, upperWalkway.z, 0)
            player.actions:move(upperWalkway.x, upperWalkway.y, upperWalkway.z, 0)
        end
    end

    local function checkSetup()
        local target = GetPlayerByID(player:getID())

        assert(mob:canSee(target), 'precondition: mob should have line of sight to the player')
        assert(mob:checkDistance(target) < 20, string.format('precondition: player should be within hearing range, got %.1f', mob:checkDistance(target)))
    end

    it('does not aggro a player on the layer above when the route there is long', function()
        local dy = mob:getYPos() - player:getYPos()
        assert(dy > 4, string.format('precondition: mob should be more than 4 yalms below the player, got %.2f', dy))

        checkSetup()
        sendPositionUpdates()

        assert(not mob:isEngaged(), 'Copper Quadav on the floor below aggroed the player on the walkway (support ticket 212)')
    end)

    it('aggroes as in LSB when the player is less than 4 yalms above', function()
        mob:setPos(floorBelow.x, upperWalkway.y + 3.5, floorBelow.z, 0)
        mob:lookAt(player:getPos())

        local dy = mob:getYPos() - player:getYPos()
        assert(dy > 3 and dy < 4, string.format('precondition: mob should be 3 to 4 yalms below the player, got %.2f', dy))

        checkSetup()
        sendPositionUpdates()

        assert(mob:isEngaged(), 'a mob less than 4 yalms below should aggro the player it hears, as in LSB')
    end)
end)
