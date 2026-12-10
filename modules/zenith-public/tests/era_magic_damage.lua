-- ZenithXI era magic base damage (modules/zenith-public/git-patches/117-EraMagicBaseDamage.patch).
--
-- Players keep the era V (vNPC) and the old dINT curve, plus up to 25% of what the 2013 segmented dINT
-- curve adds on top, scaling from level 10 to 75. A negative dINT keeps the old penalty.
-- Stone IV: vNPC 381, vPC 400, old M 2, modern M0 5.

describe('Zenith era magic damage', function()
    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local target

    -- Base damage of Stone IV at the given caster minus target INT
    local function stoneIVAt(dINT)
        local caster = GetPlayerByID(player:getID())
        local mob    = GetMobByID(target:getID())

        -- Raise whichever side needs it, so neither INT goes below 0
        local change = dINT - (caster:getStat(xi.mod.INT) - mob:getStat(xi.mod.INT))
        if change >= 0 then
            caster:addMod(xi.mod.INT, change)
        else
            mob:addMod(xi.mod.INT, -change)
        end

        assert(caster:getStat(xi.mod.INT) - mob:getStat(xi.mod.INT) == dINT, 'precondition: dINT not set')

        return xi.spells.damage.calculateBaseDamage(caster, mob, xi.magic.spell.STONE_IV, xi.magic.spellGroup.BLACK, xi.skill.ELEMENTAL_MAGIC, xi.mod.INT)
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.BLM, level = 75 })
        target = player.entities:moveTo('Wild_Rabbit')
        target:respawn() -- clears INT added by an earlier case
        assert(player:getMod(xi.mod.MAGIC_DAMAGE) == 0, 'precondition: no magic damage gear')
    end)

    it('uses vNPC at 0 dINT', function()
        local damage = stoneIVAt(0)

        assert(damage == 381, string.format('expected V 381 (vNPC), got %d', damage))
    end)

    it('blends 25% of the modern dINT bonus on top of the old one', function()
        -- old 20 * 2 = 40, modern 20 * 5 = 100, 40 + 25% of 60 = 55
        local damage = stoneIVAt(20)

        assert(damage == 381 + 55, string.format('expected 436, got %d', damage))
    end)

    for _, row in ipairs({ { 1, 421 }, { 10, 421 }, { 30, 425 }, { 51, 430 } }) do
        it(string.format('scales secondary dINT at level %d', row[1]), function()
            player:setLevel(row[1])
            local damage = stoneIVAt(20)

            assert(damage == row[2], string.format('expected %d, got %d', row[2], damage))
        end)
    end

    -- Exercise the damage pipeline with neutral multipliers and no combat side effects.
    local function divineDamage(caster, spellId)
        local neutral =
        {
            'calculateNullification', 'calculateAbsorption', 'calculateMTDR',
            'calculateElementalStaffBonus', 'calculateElementalAffinityBonus',
            'calculateAdditionalResistTier', 'calculateDayAndWeather', 'calculateMagicBonusDiff',
            'calculateMagicCriticalMultiplier', 'calculateDivineEmblemMultiplier',
            'calculateEnhancedElementalSealMultiplier', 'calculateEbullienceMultiplier',
            'calculateNinSkillBonus', 'calculateNinFutaeBonus', 'calculateNinjutsuMultiplier',
            'calculateUndeadDivinePenalty', 'calculateHelixMeritMultiplier',
            'calculateAreaOfEffectResistance', 'calculateSpellActionTypeMultiplier',
        }

        for _, name in ipairs(neutral) do
            stub('xi.spells.damage.' .. name, 1)
        end

        stub('xi.spells.damage.calculateBaseDamage', 100)
        stub('xi.combat.magicBurst.getMagicBurstTier', 0)
        stub('xi.combat.magicHitRate.calculateResistRate', 1)
        stub('xi.combat.damage.calculateDamageAdjustment', 1)
        stub('xi.combat.damage.magicalElementSDT', 1)
        stub('xi.combat.damage.ecosystemMultiplier', 1)
        stub('xi.combat.damage.scarletDeliriumMultiplier', 1)
        stub('xi.combat.damage.steamJacketMultiplier', 1)
        local function passDamage(_, damage)
            return damage
        end

        local function noop()
            -- No combat side effects in this test.
        end

        local function notNM()
            return false
        end

        stub('utils.handlePhalanx', passDamage)
        stub('utils.handleOneForAll', passDamage)
        stub('utils.handleStoneskin', passDamage)

        local defender =
        {
            isNM                       = notNM,
            checkDamageCap             = passDamage,
            takeSpellDamage            = noop,
            handleAfflatusMiseryDamage = noop,
            updateEnmityFromDamage     = noop,
        }

        return xi.spells.damage.useDamageSpell(caster, defender, GetSpell(spellId))
    end

    for _, spellId in ipairs({ xi.magic.spell.BANISH, xi.magic.spell.HOLY }) do
        it(string.format('increases player Divine Magic damage for spell %d by 25 percent', spellId), function()
            local caster = GetPlayerByID(player:getID())
            local damage = divineDamage(caster, spellId)
            local expected = math.floor(100 * (xi.settings.main.DIVINE_POWER * 1.25))

            assert(damage == expected, string.format('expected %d, got %d', expected, damage))
        end)
    end

    it('preserves monster Divine Magic damage and the shared multiplier', function()
        local mob = GetMobByID(target:getID())
        local damage = divineDamage(mob, xi.magic.spell.BANISH)
        local expected = math.floor(100 * xi.settings.main.DIVINE_POWER)

        assert(damage == expected, string.format('expected %d, got %d', expected, damage))
        assert(xi.spells.damage.calculateSkillTypeMultiplier(xi.skill.DIVINE_MAGIC) == xi.settings.main.DIVINE_POWER)
    end)

    it('keeps the old penalty for a negative dINT', function()
        local damage = stoneIVAt(-30)

        assert(damage == 381 - 30, string.format('expected 351, got %d', damage))
    end)
end)
