-- ZenithXI FoV/GoV regime restrictions (modules/zenith-public/lua/2-base/regime_restrictions.lua
-- and modules/zenith-public/git-patches/101-RegimeRestrictions.patch).
--
-- Module: the Field Manual / Grounds Tome services for food, Circumspection (GoV) and Haste (GoV)
-- are refused. LSB sells them for tabs and applies the effect; the module charges nothing and
-- applies nothing. Every other service is sold as in LSB.
--
-- Patch (Lua only, it edits scripts/globals/regimes.lua): page tabs are 1/3 of LSB's, GoV pages no
-- longer grant Prowess, and '[regime]lastReward' survives clearRegimeVars. The patch cannot be
-- switched off without rebuilding the tree, so the 'patch' cases pass with or without the module
-- file; they fail only if the patch stops applying or LSB changes the code under it.

describe('Zenith regime restrictions', function()
    local startTabs = 100

    ---@type CClientEntityPair
    local player

    local function buy(option, regimeType)
        xi.regime.bookOnEventFinish(GetPlayerByID(player:getID()), option, regimeType)
    end

    local function assertRefused(option, regimeType, effects)
        buy(option, regimeType)

        local tabs = player:getCurrency('valor_point')
        assert(tabs == startTabs, string.format('option %d: tabs were deducted (LSB behaviour), expected %d, got %d', option, startTabs, tabs))

        for _, effect in ipairs(effects) do
            assert(not player:hasStatusEffect(effect), string.format('option %d: blocked service still applied effect %d', option, effect))
        end
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
        player:setCurrency('valor_point', startTabs)
        assert(player:getCurrency('valor_point') == startTabs, 'precondition: 100 tabs')
        assert(not player:hasStatusEffect(xi.effect.FOOD), 'precondition: no food effect')
    end)

    local refusedCases =
    {
        { name = 'FoV Dried Meat',       option = 117, regimeType = xi.regime.type.FIELDS,  effects = { xi.effect.FOOD } },
        { name = 'FoV Salted Fish',      option = 133, regimeType = xi.regime.type.FIELDS,  effects = { xi.effect.FOOD } },
        { name = 'FoV Hard Cookie',      option = 149, regimeType = xi.regime.type.FIELDS,  effects = { xi.effect.FOOD } },
        { name = 'FoV Instant Noodles',  option = 165, regimeType = xi.regime.type.FIELDS,  effects = { xi.effect.FOOD } },
        { name = 'GoV Circumspection',   option =  36, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.SNEAK, xi.effect.INVISIBLE } },
        { name = 'GoV Haste',            option = 180, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.HASTE } },
        { name = 'GoV Dried Meat',       option = 196, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.FOOD } },
        { name = 'GoV Salted Fish',      option = 212, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.FOOD } },
        { name = 'GoV Hard Cookie',      option = 228, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.FOOD } },
        { name = 'GoV Instant Noodles',  option = 244, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.FOOD } },
        { name = 'GoV Dried Agaricus',   option = 260, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.FOOD } },
        { name = 'GoV Instant Rice',     option = 276, regimeType = xi.regime.type.GROUNDS, effects = { xi.effect.FOOD } },
    }

    for _, case in ipairs(refusedCases) do
        it(string.format('refuses %s and keeps the tabs', case.name), function()
            assertRefused(case.option, case.regimeType, case.effects)
        end)
    end

    it('refuses a blocked option sent with the repeat flag', function()
        -- The client sets bit 31 on repeat requests; the module masks it off before the lookup
        assertRefused(bit.bor(117, 0x80000000), xi.regime.type.FIELDS, { xi.effect.FOOD })
    end)

    -- Control: passes with and without the module. Proves the purchase path works in this setup
    -- (so the refusals above are the module's doing) and that other services stay on sale.
    it('still sells FoV Regen for 20 tabs', function()
        buy(53, xi.regime.type.FIELDS)

        local tabs = player:getCurrency('valor_point')
        assert(tabs == startTabs - 20, string.format('precondition: Regen should cost 20 tabs, expected %d, got %d', startTabs - 20, tabs))
        assert(player:hasStatusEffect(xi.effect.REGEN), 'precondition: Regen service should apply Regen')
    end)

    -- Control: passes with and without the module. Same as the FoV Regen control, for a Grounds service.
    it('still sells GoV Refresh for 20 tabs', function()
        buy(132, xi.regime.type.GROUNDS)

        local tabs = player:getCurrency('valor_point')
        assert(tabs == startTabs - 20, string.format('precondition: Refresh should cost 20 tabs, expected %d, got %d', startTabs - 20, tabs))
        assert(player:hasStatusEffect(xi.effect.REFRESH), 'precondition: Refresh service should apply Refresh')
    end)

    -- Goes in from the side LSB calls: the Field Manual NPC's onEventFinish calls
    -- xi.regime.bookOnEventFinish with the menu option the client picked.
    it('refuses Dried Meat bought from the West Ronfaure Field Manual', function()
        player.entities:gotoAndTrigger('Field_Manual', { eventId = 61, finishOption = 117 })

        local tabs = player:getCurrency('valor_point')
        assert(tabs == startTabs, string.format('Field Manual charged for Dried Meat (LSB behaviour), expected %d, got %d', startTabs, tabs))
        assert(not player:hasStatusEffect(xi.effect.FOOD), 'Field Manual applied Dried Meat')
    end)

    describe('Field Support overwrite priority', function()
        local cases =
        {
            { name = 'Regen',   effect = xi.effect.REGEN,   fov = 53,  gov = 116, cost = 20, tier = 6, duration = 3600000,
                spells = { 'regen', 'regen_ii', 'regen_iii', 'regen_iv', 'regen_v' }, blue = 'regeneration', drink = 'jug_of_selbina_milk' },
            { name = 'Refresh', effect = xi.effect.REFRESH, fov = 69,  gov = 132, cost = 20, tier = 3, duration = 3600000,
                spells = { 'refresh', 'refresh_ii' }, blue = 'battery_charge', drink = 'bottle_of_orange_juice' },
            { name = 'Protect', effect = xi.effect.PROTECT, fov = 85,  gov = 148, cost = 15, tier = 6, duration = 1800000,
                spells = { 'protect', 'protect_ii', 'protect_iii', 'protect_iv', 'protect_v', 'protectra', 'protectra_ii', 'protectra_iii', 'protectra_iv', 'protectra_v' } },
            { name = 'Shell',   effect = xi.effect.SHELL,   fov = 101, gov = 164, cost = 15, tier = 6, duration = 1800000,
                spells = { 'shell', 'shell_ii', 'shell_iii', 'shell_iv', 'shell_v', 'shellra', 'shellra_ii', 'shellra_iii', 'shellra_iv', 'shellra_v' } },
        }

        local function cast(entity, group, name)
            xi.actions.spells[group][name].onSpellCast(entity, entity, GetSpell(xi.magic.spell[string.upper(name)]))
        end

        for _, case in ipairs(cases) do
            for _, book in ipairs({ { name = 'FoV', option = case.fov, kind = xi.regime.type.FIELDS }, { name = 'GoV', option = case.gov, kind = xi.regime.type.GROUNDS } }) do
                it(string.format('%s %s retains its effect against spells and drinks', book.name, case.name), function()
                    local entity = GetPlayerByID(player:getID())
                    cast(entity, 'white', case.spells[1])
                    assert(entity:hasStatusEffect(case.effect), 'precondition: ordinary spell applied')
                    buy(book.option, book.kind)
                    assert(player:getCurrency('valor_point') == startTabs - case.cost, 'incorrect tab cost')
                    local effect = entity:getStatusEffect(case.effect)
                    assert(effect and effect:getTier() == case.tier, 'incorrect Field Support tier')
                    assert(effect:getDuration() == case.duration, 'incorrect Field Support duration')
                    local power = effect:getPower()
                    local function assertPreserved()
                        local current = entity:getStatusEffect(case.effect)
                        assert(current and current:getTier() == case.tier and current:getPower() == power and current:getDuration() == case.duration, 'Field Support was overwritten')
                    end

                    for _, name in ipairs(case.spells) do
                        cast(entity, 'white', name)
                        assertPreserved()
                    end

                    if case.blue then
                        cast(entity, 'blue', case.blue)
                        assertPreserved()
                    end

                    if case.drink then
                        local noEffect = false
                        local action =
                        {
                            messageID = function(_, _, msg)
                                noEffect = msg == xi.msg.basic.ITEM_NO_EFFECT
                            end,
                        }
                        xi.items[case.drink].onItemUse(entity, entity, nil, action)
                        assert(noEffect, 'drink should report no effect')
                        assertPreserved()
                    end

                    entity:delStatusEffectSilent(case.effect)
                    cast(entity, 'white', case.spells[1])
                    effect = entity:getStatusEffect(case.effect)
                    assert(effect and effect:getTier() == 1, 'ordinary spell should work after cancellation')
                end)
            end
        end

        it('blocks Sublimation and allows Refresh III to replace Field Support Refresh', function()
            local entity = GetPlayerByID(player:getID())
            entity:addStatusEffect(xi.effect.SUBLIMATION_ACTIVATED, { duration = 7200, origin = entity, tick = 3 })
            assert(entity:hasStatusEffect(xi.effect.SUBLIMATION_ACTIVATED), 'precondition: Sublimation active')
            buy(69, xi.regime.type.FIELDS)
            assert(not entity:hasStatusEffect(xi.effect.SUBLIMATION_ACTIVATED), 'book Refresh should remove Sublimation')
            local msg
            local ability =
            {
                setMsg = function(_, value)
                    msg = value
                end,
            }
            xi.actions.abilities.sublimation.onUseAbility(entity, entity, ability)
            assert(msg == xi.msg.basic.JA_NO_EFFECT_2, 'Sublimation should report no effect')
            assert(not entity:hasStatusEffect(xi.effect.SUBLIMATION_ACTIVATED), 'Sublimation should be blocked')
            assert(entity:getStatusEffect(xi.effect.REFRESH):getSubPower() == 1, 'book Refresh should remain')
            cast(entity, 'white', 'refresh_iii')
            local effect = entity:getStatusEffect(xi.effect.REFRESH)
            assert(effect and effect:getTier() == 3 and effect:getSubPower() == 0 and effect:getPower() > 1, 'Refresh III should replace book Refresh')
            cast(entity, 'white', 'refresh')
            assert(entity:getStatusEffect(xi.effect.REFRESH):getTier() == 1, 'ordinary Refresh overwrite behavior should remain unchanged')
        end)
    end)

    describe('patch', function()
        ---@type CTestEntity
        local mob

        -- Puts the player one kill short of finishing a page (index 1 is the last open target)
        local function almostFinish(regimeType, zoneId, regimeId, needed)
            player:setCharVar('[regime]type', regimeType)
            player:setCharVar('[regime]zone', zoneId)
            player:setCharVar('[regime]id', regimeId)
            player:setCharVar('[regime]repeat', 0)
            player:setCharVar('[regime]lastReward', 0)

            for i = 1, 4 do
                player:setCharVar('[regime]needed' .. i, needed[i])
                player:setCharVar('[regime]killed' .. i, needed[i])
            end

            player:setCharVar('[regime]killed1', needed[1] - 1)
        end

        local function finishPage(regimeId, regimeType)
            xi.regime.checkRegime(GetPlayerByID(player:getID()), GetMobByID(mob:getID()), regimeId, 1, regimeType)
        end

        before_each(function()
            player:setLevel(1)
            player:setCurrency('valor_point', 0)
            mob = player.entities:moveTo('Forest_Hare')
            mob:respawn()
            player.entities:moveTo(mob)

            -- Records the player's level on the mob, which checkKillCredit reads
            GetMobByID(mob:getID()):updateEnmityFromDamage(GetPlayerByID(player:getID()), 1)
        end)

        -- Patch case: passes with and without the module file.
        it('pays a third of the page tabs', function()
            -- West Ronfaure page 1: regime 1, six of target 1, reward 270 gil -> LSB 27 tabs, patch 9
            almostFinish(xi.regime.type.FIELDS, xi.zone.WEST_RONFAURE, 1, { 6, 0, 0, 0 })

            finishPage(1, xi.regime.type.FIELDS)

            local expected = math.floor(math.floor(270 / 10) * xi.settings.main.TABS_RATE / 3)
            local tabs     = player:getCurrency('valor_point')
            assert(tabs == expected, string.format('101-RegimeRestrictions.patch tab cut is gone: expected %d tabs, got %d', expected, tabs))
        end)

        -- Patch case: passes with and without the module file. regimes.lua's daily lock reads this var.
        it('keeps the daily reward stamp after the page clears its vars', function()
            almostFinish(xi.regime.type.FIELDS, xi.zone.WEST_RONFAURE, 1, { 6, 0, 0, 0 })

            finishPage(1, xi.regime.type.FIELDS)

            assert(player:getCharVar('[regime]id') == 0, 'precondition: a non-repeating page should clear the regime vars')
            local stamp = player:getCharVar('[regime]lastReward')
            assert(stamp == VanadielUniqueDay(), string.format('101-RegimeRestrictions.patch: lastReward was wiped by clearRegimeVars, got %d', stamp))
        end)

        -- Patch case: passes with and without the module file.
        it('grants no Prowess for a Grounds page', function()
            -- The Boyahda Tree page 1: regime 719, targets 3 + 3
            almostFinish(xi.regime.type.GROUNDS, xi.zone.THE_BOYAHDA_TREE, 719, { 3, 3, 0, 0 })

            finishPage(719, xi.regime.type.GROUNDS)

            assert(player:getCurrency('valor_point') > 0, 'precondition: the Grounds page should have paid out')
            assert(not player:hasStatusEffect(xi.effect.PROWESS), '101-RegimeRestrictions.patch: a Grounds page granted Prowess')
        end)
    end)
end)

-- Exercise the actual service handler, including the regime restrictions override.
-- The server's permanent cap makes tier V unreachable in normal play; test it anyway.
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
