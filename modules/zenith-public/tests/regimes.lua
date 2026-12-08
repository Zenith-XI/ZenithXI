-- ZenithXI regime Protect and Shell (modules/zenith-public/lua/2-base/regimes.lua and
-- modules/zenith-public/git-patches/101-RegimeRestrictions.patch).
--
-- The patch routes the Field Manual / Grounds Tome Protect and Shell power through
-- xi.regime.getProtectShellBasePower and applies them at overwrite tier 6. The module returns era
-- potencies: Protect 10 / 25 / 40 / 55 / 65 and Shell 937 / 1406 / 1875 / 2187 / 2930 by tier, where
-- LSB gives Protect 20 / 50 / 90 / 140 / 220 and Shell 1055 / 1641 / 2188 / 2617 / 2930.
-- The service restrictions and the rest of patch 101 are tested in regime_restrictions.lua.

-- Test Field Support purchases through the existing book handler.
-- Include tier V for completeness, even though it is unavailable at the level 75 cap.
describe('Zenith regime Protect and Shell', function()
    local books =
    {
        { name = 'Field Manual', zone = xi.zone.WEST_RONFAURE, regimeType = xi.regime.type.FIELDS,  protect =  85, shell = 101 },
        { name = 'Grounds Tome', zone = xi.zone.GUSGEN_MINES,  regimeType = xi.regime.type.GROUNDS, protect = 148, shell = 164 },
    }
    local buffs =
    {
        {
            name = 'Protect', key = 'protect', effect = xi.effect.PROTECT, mod = xi.mod.DEF, sign = 1, bonus = 2,
            tiers = { { 1, 26, 10 }, { 27, 46, 25 }, { 47, 62, 40 }, { 63, 75, 55 }, { 76, 76, 65 } },
        },
        {
            name = 'Shell', key = 'shell', effect = xi.effect.SHELL, mod = xi.mod.DMGMAGIC, sign = -1, bonus = 39,
            tiers = { { 1, 36, 937 }, { 37, 56, 1406 }, { 57, 67, 1875 }, { 68, 75, 2187 }, { 76, 76, 2930 } },
        },
    }
    local function spawn(book, level, tabs)
        local player = xi.test.world:spawnPlayer({ zone = book.zone, job = xi.job.WAR, level = level })
        local entity = GetPlayerByID(player:getID())
        assert(entity:getMainLvl() == level, 'precondition: player level differs from test level')
        player:setCurrency('valor_point', tabs)
        assert(not entity:hasKeyItem(xi.keyItem.RHAPSODY_IN_WHITE), 'precondition: no discount key item')
        return player, entity
    end

    local function buy(book, buff, entity)
        xi.regime.bookOnEventFinish(entity, book[buff.key], book.regimeType)
    end

    local function assertBuff(entity, buff, power)
        local effect = entity:getStatusEffect(buff.effect)
        assert(effect, buff.name .. ' was not applied')
        assert(effect:getPower() == power, string.format('%s: expected power %d, got %d', buff.name, power, effect:getPower()))
        assert(effect:getTier() == 6, string.format('%s: expected overwrite tier 6, got %d', buff.name, effect:getTier()))
        assert(effect:getDuration() == 1800000, buff.name .. ' duration should be 1800 seconds')
    end

    for _, book in ipairs(books) do
        for _, buff in ipairs(buffs) do
            for tier, row in ipairs(buff.tiers) do
                -- Both sides of each level threshold, including the normal level cap.
                local levels = { row[1] }
                if row[2] ~= row[1] then
                    table.insert(levels, row[2])
                end

                for _, level in ipairs(levels) do
                    it(string.format('%s %s tier %d at level %d', book.name, buff.name, tier, level), function()
                        local player, entity = spawn(book, level, 15)
                        local baseline = entity:getMod(buff.mod)
                        buy(book, buff, entity)
                        assertBuff(entity, buff, row[3])
                        assert(player:getCurrency('valor_point') == 0, 'purchase should cost 15 tabs')
                        assert(entity:getMod(buff.mod) == baseline + buff.sign * row[3], 'incorrect applied modifier')
                        entity:delStatusEffect(buff.effect)
                        assert(entity:getMod(buff.mod) == baseline, 'modifier was not removed')
                    end)
                end
            end

            it(string.format('%s %s refuses a purchase with insufficient tabs', book.name, buff.name), function()
                local player, entity = spawn(book, 75, 14)
                buy(book, buff, entity)
                assert(not entity:hasStatusEffect(buff.effect), 'buff applied without enough tabs')
                assert(player:getCurrency('valor_point') == 14, 'failed purchase deducted tabs')
            end)

            it(string.format('%s %s preserves the equipment bonus and replaces the old effect', book.name, buff.name), function()
                local player, entity = spawn(book, 75, 30)
                local baseline = entity:getMod(buff.mod)
                local power = buff.tiers[4][3]
                buy(book, buff, entity)
                assertBuff(entity, buff, power)
                entity:addMod(xi.mod.ENHANCES_PROT_SHELL_RCVD, 1)
                local enhanced = power + 4 * buff.bonus
                buy(book, buff, entity)
                assertBuff(entity, buff, enhanced)
                assert(player:getCurrency('valor_point') == 0, 'two purchases should cost 30 tabs')
                assert(entity:getMod(buff.mod) == baseline + buff.sign * enhanced, 'old modifier was not replaced')
                entity:delStatusEffect(buff.effect)
                assert(entity:getMod(buff.mod) == baseline, 'modifier remained after removal')
            end)

            it(string.format('%s %s preserves the Rhapsody in White discount', book.name, buff.name), function()
                local player, entity = spawn(book, 75, 5)
                entity:addKeyItem(xi.keyItem.RHAPSODY_IN_WHITE)
                assert(entity:hasKeyItem(xi.keyItem.RHAPSODY_IN_WHITE), 'precondition: discount key item missing')
                buy(book, buff, entity)
                assertBuff(entity, buff, buff.tiers[4][3])
                assert(player:getCurrency('valor_point') == 0, 'discounted purchase should cost 5 tabs')
            end)
        end
    end
end)
