-- ZenithXI HIDE_READIES_TARGET for enemies only (modules/zenith-public/git-patches/125-HideReadiesTargetEnemiesOnly.patch).
--
-- With map.HIDE_READIES_TARGET on, LSB puts the actor's own id in the target slot of every non-PC
-- "starts casting" and "readies" action packet, so a Trust curing the player named itself as the
-- target (beta ticket #44). The patch hides the target only when the actor's allegiance is Mob.
-- The Trust and pet cases fail without the patch. The hostile rabbit cases are controls that pass
-- either way; their setting-off rows show the hiding they see comes from the setting.
-- Targets are read from the 0x028 packets the player receives, which is what chat and target addons read.

describe('Zenith readies targets hidden only for enemies', function()
    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local mob

    before_each(function()
        xi.test.world:setSetting('map.HIDE_READIES_TARGET', true)

        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
        mob    = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(true)
        player.entities:moveTo(mob)
    end)

    -- Leave West Ronfaure as other tests expect it: no trusts or pet, the default engage type and a fresh rabbit.
    after_each(function()
        player:clearTrusts()
        player:despawnPet()
        player:setCharVar('TrustEngageType', 0)
        mob:setMobMod(xi.mobMod.NO_SPELL_COST, 0)
        mob:setUnkillable(false)
        mob:respawn()
    end)

    -- Target id of the first start packet (cast or readies) the player got from actorId for this
    -- spell or skill, or nil when there was none.
    local function startPacketTarget(actorId, category, actionId)
        for _, action in ipairs(player.packets:actionPackets()) do
            if
                action.m_uID == actorId and
                action.cmd_no == category and
                action.target[1] and
                action.target[1].result[1] and
                action.target[1].result[1].value == actionId
            then
                return action.target[1].m_uID
            end
        end

        return nil
    end

    local function assertTarget(targetId, expected, what)
        assert(targetId, string.format('precondition: the player got no start packet for %s', what))
        assert(targetId == expected, string.format('%s: expected target %d, got %d', what, expected, targetId))
    end

    it('a Trust\'s Cure names the player it heals', function()
        local trust = player:spawnTrust(xi.magic.spell.EXCENMILLE)
        assert(trust, 'precondition: Excenmille did not spawn')

        local cure = nil
        trust:addListener('MAGIC_START', 'ZENITH_TEST_READIES_TARGET', function(caster, target, spell, action)
            if not cure and spell:getSpellFamily() == xi.magic.spellFamily.CURE then
                cure = { id = spell:getID(), targetId = target:getID(), primaryId = action:getPrimaryTargetID() }
            end
        end)

        -- Excenmille's gambit cures a party member below 75% HP while his master is engaged
        player:setCharVar('TrustEngageType', 1)
        player:setHP(math.floor(player:getMaxHP() / 2))
        player.packets:clear()
        player.actions:engage(mob)

        for _ = 1, 30 do
            if cure then
                break
            end

            xi.test.world:skipTime(1)
        end

        assert(cure, 'precondition: Excenmille did not start a Cure within 30 s')
        assert(cure.targetId == player:getID(), 'precondition: Excenmille aimed his Cure at someone other than the player')

        local what = string.format('Excenmille (%d) casting Cure', trust:getID())
        assert(cure.primaryId == player:getID(), string.format('%s: the MAGIC_START action named %d, expected the player %d', what, cure.primaryId, player:getID()))
        assertTarget(startPacketTarget(trust:getID(), xi.action.category.MAGIC_START, cure.id), player:getID(), what)
    end)

    -- Excenmille's TP moves ready instantly, so a 1 s ready time is forced to make him send the readies packet.
    it('a Trust\'s TP move readies name its target', function()
        local trust = player:spawnTrust(xi.magic.spell.EXCENMILLE)
        assert(trust, 'precondition: Excenmille did not spawn')
        xi.test.world:skipTime(1)

        player.packets:clear()
        trust:useMobAbility(xi.mobSkill.DOUBLE_THRUST, mob, 1000, true)
        xi.test.world:tickEntity(trust)

        local what = string.format('Excenmille (%d) readying Double Thrust', trust:getID())
        assertTarget(startPacketTarget(trust:getID(), xi.action.category.WEAPONSKILL_START, xi.mobSkill.DOUBLE_THRUST), mob:getID(), what)
    end)

    -- Lamb Chop has a 250 ms ready time; its packet carries the mob skill id.
    it('a player\'s pet\'s Ready move names its target', function()
        player:changeJob(xi.job.BST)
        player:setLevel(75)
        player:spawnPet(xi.petId.SHEEP_FAMILIAR)

        local pet = player:getPet()
        assert(pet, 'precondition: the Sheep Familiar did not spawn')
        pet:setAutoAttackEnabled(false)
        pet:engage(mob:getTargID())
        xi.test.world:tickEntity(pet)

        player.packets:clear()
        pet:usePetAbility(xi.jobAbility.LAMB_CHOP, mob)
        xi.test.world:tickEntity(pet)

        local what = string.format('the Sheep Familiar (%d) readying Lamb Chop', pet:getID())
        assertTarget(startPacketTarget(pet:getID(), xi.action.category.WEAPONSKILL_START, xi.mobSkill.LAMB_CHOP_2), mob:getID(), what)
    end)

    -- Controls: pass with or without the patch.
    for _, hide in ipairs({ true, false }) do
        local mode = hide and 'hides' or 'names'
        local tail = hide and 'on' or 'off'

        it(string.format('a hostile mob %s its spell target with the setting %s', mode, tail), function()
            xi.test.world:setSetting('map.HIDE_READIES_TARGET', hide)
            mob:setMobMod(xi.mobMod.NO_SPELL_COST, 1)
            mob:updateEnmity(player)

            player.packets:clear()
            mob:castSpell(xi.magic.spell.STONE, player)
            xi.test.world:tickEntity(mob)
            xi.test.world:tickEntity(mob)

            local expected = hide and mob:getID() or player:getID()
            assertTarget(startPacketTarget(mob:getID(), xi.action.category.MAGIC_START, xi.magic.spell.STONE), expected, 'the rabbit casting Stone')
        end)

        it(string.format('a hostile mob %s its TP move target with the setting %s', mode, tail), function()
            xi.test.world:setSetting('map.HIDE_READIES_TARGET', hide)

            player.packets:clear()
            mob:useMobAbility(xi.mobSkill.FOOT_KICK_1, player, 1000, true)
            xi.test.world:tickEntity(mob)

            local expected = hide and mob:getID() or player:getID()
            assertTarget(startPacketTarget(mob:getID(), xi.action.category.WEAPONSKILL_START, xi.mobSkill.FOOT_KICK_1), expected, 'the rabbit readying Foot Kick')
        end)
    end
end)
