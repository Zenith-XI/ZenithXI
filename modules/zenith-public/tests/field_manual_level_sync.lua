-- ZenithXI Field Manual buffs survive Level Sync (modules/zenith-public/git-patches/133-FieldManualBuffsSurviveSync.patch).
--
-- LSB removes every effect flagged on_level_sync when Level Sync starts, so Regen, Refresh, Protect, Shell
-- and Reraise bought from a Field or Grounds of Valor manual are lost on every sync, including the re-sync
-- a member gets on returning to the sync area (support ticket 372). The patch gives the book buffs the
-- FIELD_MANUAL effect source and keeps that source through Level Sync. The same buffs from any other source
-- are still removed. Book Haste is tagged too, but regime_restrictions.lua blocks buying it on ZenithXI.
-- Grounds options: Reraise III 100, Regen 116, Refresh 132, Protect 148, Shell 164. Fields Refresh is 69.

describe('Zenith Field Manual buffs under Level Sync', function()
    local bookBuffs =
    {
        { option = 100, effect = xi.effect.RERAISE, name = 'Reraise III' },
        { option = 116, effect = xi.effect.REGEN,   name = 'Regen'       },
        { option = 132, effect = xi.effect.REFRESH, name = 'Refresh'     },
        { option = 148, effect = xi.effect.PROTECT, name = 'Protect'     },
        { option = 164, effect = xi.effect.SHELL,   name = 'Shell'       },
    }

    before_each(function()
        xi.test.world:setSetting('map.LEVEL_SYNC_ENABLE', true)
    end)

    it('keeps Grounds of Valor Reraise, Regen, Refresh, Protect and Shell when Level Sync starts', function()
        local leader = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
        local target = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 20 })

        leader.actions:inviteToParty(target)
        target.actions:acceptPartyInvite()

        leader:addCurrency('valor_point', 500)
        for _, buff in ipairs(bookBuffs) do
            xi.regime.bookOnEventFinish(leader, buff.option, xi.regime.type.GROUNDS)
            assert(leader:hasStatusEffect(buff.effect), string.format('precondition: the book did not give %s', buff.name))
        end

        leader.actions:setLevelSync(target)
        assert(leader:hasStatusEffect(xi.effect.LEVEL_SYNC), 'precondition: Level Sync was not applied')

        for _, buff in ipairs(bookBuffs) do
            assert(leader:hasStatusEffect(buff.effect), string.format('Level Sync removed the Grounds of Valor %s', buff.name))
        end
    end)

    it('keeps a Fields of Valor Refresh through a zone change and the re-sync on return', function()
        local leader = xi.test.world:spawnPlayer({ job = xi.job.WAR, level = 75 })
        local target = xi.test.world:spawnPlayer({ job = xi.job.WAR, level = 20 })
        local member = xi.test.world:spawnPlayer({ job = xi.job.WAR, level = 75 })
        for _, player in ipairs({ leader, target, member }) do
            player:gotoZone(xi.zone.WEST_RONFAURE)
        end

        leader.actions:inviteToParty(target)
        target.actions:acceptPartyInvite()
        leader.actions:inviteToParty(member)
        member.actions:acceptPartyInvite()
        leader.actions:setLevelSync(target)
        assert(member:hasStatusEffect(xi.effect.LEVEL_SYNC), 'precondition: the member was not synced')

        member:addCurrency('valor_point', 100)
        xi.regime.bookOnEventFinish(member, 69, xi.regime.type.FIELDS)
        assert(member:hasStatusEffect(xi.effect.REFRESH), 'precondition: the book did not give Refresh')
        -- A buff from another source, to show the re-sync on return really ran.
        member:addStatusEffect(xi.effect.FLURRY_II, { power = 15, duration = 300, origin = member })

        member:gotoZone(xi.zone.EAST_RONFAURE)
        assert(not member:hasStatusEffect(xi.effect.LEVEL_SYNC), 'precondition: Level Sync outlived the zone change')
        assert(member:hasStatusEffect(xi.effect.REFRESH), 'the Fields of Valor Refresh was lost on the zone change')

        member:gotoZone(xi.zone.WEST_RONFAURE)
        xi.test.world:tick()
        assert(member:hasStatusEffect(xi.effect.LEVEL_SYNC), 'precondition: the member was not re-synced on return')
        assert(not member:hasStatusEffect(xi.effect.FLURRY_II), 'precondition: the re-sync on return did not clear enhancements')
        assert(member:hasStatusEffect(xi.effect.REFRESH), 'the re-sync on return removed the Fields of Valor Refresh')
    end)

    -- Control: passes with or without the patch. A self-cast buff that overwrites the book one must not
    -- keep the book's protection, or a high-level player could carry it into the sync.
    it('still removes a Refresh cast over the Field Manual one', function()
        local leader = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
        local target = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 20 })

        leader.actions:inviteToParty(target)
        target.actions:acceptPartyInvite()

        leader:addCurrency('valor_point', 100)
        xi.regime.bookOnEventFinish(leader, 69, xi.regime.type.FIELDS)
        leader:addStatusEffect(xi.effect.REFRESH, { power = 3, duration = 150, origin = leader, tick = 3 })

        local refresh = leader:getStatusEffect(xi.effect.REFRESH)
        assert(refresh and refresh:getPower() == 3, 'precondition: the cast Refresh did not replace the book Refresh')

        leader.actions:setLevelSync(target)
        assert(leader:hasStatusEffect(xi.effect.LEVEL_SYNC), 'precondition: Level Sync was not applied')
        assert(not leader:hasStatusEffect(xi.effect.REFRESH), 'Level Sync kept a cast Refresh')
    end)
end)
