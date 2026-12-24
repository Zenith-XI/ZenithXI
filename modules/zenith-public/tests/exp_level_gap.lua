-- ZenithXI party level gap (modules/zenith-public/lua/3-complete/exp_level_gap.lua).
--
-- Nobody gets EXP, or credit for a Fields / Grounds of Valor page, when a member near the mob is 10
-- or more levels above the lowest one. LSB grades a page kill against the highest member only.
-- The EXP cases call xi.experiencePoints.calculate the way charutils::DistributeExperiencePoints does,
-- the page cases kill a Damselfly (level 20-23) so its own onMobDeath asks for the credit.

describe('Zenith EXP level gap', function()
    ---@type CClientEntityPair
    local low
    ---@type CClientEntityPair
    local high
    ---@type CTestEntity
    local mob

    local function resultFor(member)
        return xi.experiencePoints.calculate(GetPlayerByID(member:getID()), GetMobByID(mob:getID()),
        {
            baseExp            = 200,
            mobDifficulty      = xi.mobDifficulty.EVEN_MATCH,
            memberLevel        = member:getMainLvl(),
            highestMemberLevel = high:getMainLvl(),
            partySize          = 2,
            memberTNL          = 1000,
            highestMemberTNL   = 1000,
            regionId           = member:getCurrentRegion(),
            chainNumber        = 0,
            chainActive        = false,
        })
    end

    local function expFor(member)
        return resultFor(member).exp
    end

    local function party(lowLevel, highLevel)
        low  = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = lowLevel })
        high = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = highLevel })
        mob  = low.entities:moveTo('Wild_Rabbit')

        local pos = low:getPos()
        high:setPos(pos.x, pos.y, pos.z, 0)

        low.actions:inviteToParty(high)
        high.actions:acceptPartyInvite()
        xi.test.world:tick()
    end

    it('gives EXP with a 9 level gap', function()
        party(10, 19)

        assert(expFor(low) > 0, 'the low member got no EXP')
        assert(expFor(high) > 0, 'the high member got no EXP')
    end)

    it('gives nobody EXP with a 10 level gap', function()
        party(10, 20)

        assert(expFor(low) == 0, 'the low member got EXP')
        assert(expFor(high) == 0, 'the high member got EXP')
    end)

    it('does not spend Dedication or start an EXP chain with a 10 level gap', function()
        party(10, 20)
        low:addStatusEffect(xi.effect.DEDICATION, { power = 50, subPower = 1000, duration = 3600, origin = low })

        local result = resultFor(low)

        assert(result.exp == 0, 'the low member got EXP')
        assert(result.chainWindow == 0, 'a level gap kill opened an EXP chain window')
        assert(low:getStatusEffect(xi.effect.DEDICATION):getSubPower() == 1000, 'a level gap kill used up Dedication')
    end)

    it('ignores a member far from the mob', function()
        party(10, 20)
        local pos = low:getPos()
        high:setPos(pos.x + 150, pos.y, pos.z, 0)

        assert(expFor(low) > 0, 'a member out of range still blocked EXP')
    end)
end)

describe('Zenith page credit level gap', function()
    ---@type CClientEntityPair
    local low
    ---@type CClientEntityPair
    local high
    ---@type CTestEntity
    local mob

    local gapText = 'No Page of Valor credit: party levels are 10 or more apart.'

    -- Valkurm Dunes page 3: regime 9, five Damselflies (target 1) and three Snippers
    local function takePage(player)
        player:setCharVar('[regime]type', xi.regime.type.FIELDS)
        player:setCharVar('[regime]zone', xi.zone.VALKURM_DUNES)
        player:setCharVar('[regime]id', 9)
        player:setCharVar('[regime]needed1', 5)
        player:setCharVar('[regime]needed2', 3)
    end

    local function party(lowLevel, highLevel)
        low  = xi.test.world:spawnPlayer({ zone = xi.zone.VALKURM_DUNES, job = xi.job.WAR, level = lowLevel })
        high = xi.test.world:spawnPlayer({ zone = xi.zone.VALKURM_DUNES, job = xi.job.WAR, level = highLevel })
        mob  = low.entities:moveTo('Damselfly')
        mob:respawn()
        low.entities:moveTo(mob)

        local pos = low:getPos()
        high:setPos(pos.x, pos.y, pos.z, 0)

        low.actions:inviteToParty(high)
        high.actions:acceptPartyInvite()
        xi.test.world:tick()
        assert(low:getPartySize() == 2, 'precondition: the two players are not in a party')

        low.packets:clear()
        high.packets:clear()
    end

    local function credit(player)
        return player:getCharVar('[regime]killed1')
    end

    -- How many times the server sent the gap text as a 0x017 chat line (printToPlayer)
    local function gapLines(player)
        local count = 0
        for _, pkt in ipairs(player.packets:getIncoming()) do
            if pkt.type == 0x017 then
                local chars = {}
                for i = 23, pkt.size - 1 do
                    local byte = pkt.data[i]
                    if byte == nil or byte == 0 then
                        break
                    end

                    table.insert(chars, string.char(byte))
                end

                if table.concat(chars) == gapText then
                    count = count + 1
                end
            end
        end

        return count
    end

    -- Control: passes with and without the module's page rule.
    it('counts the kill for both members with a 9 level gap', function()
        party(21, 30)
        takePage(low)
        takePage(high)

        high:claimAndKillMob(mob)

        assert(credit(low) == 1, string.format('the low member should have 1 kill, got %d', credit(low)))
        assert(credit(high) == 1, string.format('the high member should have 1 kill, got %d', credit(high)))
        assert(gapLines(low) == 0, 'the low member was told about a level gap that does not count')
    end)

    it('counts the kill for nobody with a 10 level gap, and says why once', function()
        party(20, 30)
        takePage(low)
        takePage(high)

        high:claimAndKillMob(mob)

        assert(credit(low) == 0, string.format('the low member got page credit for a kill without EXP: %d', credit(low)))
        assert(credit(high) == 0, string.format('the high member got page credit for a kill without EXP: %d', credit(high)))
        assert(gapLines(low) == 1, string.format('the low member should be told why once, got %d lines', gapLines(low)))
        assert(gapLines(high) == 1, string.format('the high member should be told why once, got %d lines', gapLines(high)))
    end)

    it('tells only the member who has the page', function()
        party(15, 30)
        takePage(low)

        high:claimAndKillMob(mob)

        assert(credit(low) == 0, string.format('the low member got page credit for a kill without EXP: %d', credit(low)))
        assert(gapLines(low) == 1, string.format('the member with the page should be told why once, got %d lines', gapLines(low)))
        assert(gapLines(high) == 0, 'a member without the page got the message')
    end)

    -- Control: passes with and without the module's page rule.
    it('ignores a member far from the mob', function()
        party(15, 30)
        takePage(low)
        local pos = low:getPos()
        high:setPos(pos.x + 150, pos.y, pos.z, 0)

        low:claimAndKillMob(mob)

        assert(credit(low) == 1, string.format('a member out of range blocked page credit, got %d kills', credit(low)))
    end)
end)
