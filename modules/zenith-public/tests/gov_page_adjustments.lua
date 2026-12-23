-- ZenithXI Grounds of Valor page adjustments (modules/zenith-public/lua/3-complete/gov_page_adjustments.lua).
--
-- ZENITHDEV-295: 44 GoV pages whose monster families Zenith downscaled keep retail's suggested
-- levels and base rewards in LSB. The module lowers each page's minimum level, maximum level and base
-- reward. Kill targets, kill counts, page numbers and regime IDs stay LSB's. Dangruf Wadi page 7
-- uses 24-27 (its goblins' levels in mobLevelAndRespawn.lua), not the ticket's 26-29.
--
-- Cases marked "control" pass with or without the module on purpose: they pin the pages the module
-- must not touch and the Zenith regime rules (101-RegimeRestrictions.patch, 2-base/regimes.lua) the
-- adjusted pages must still follow.

describe('Zenith GoV page adjustments', function()
    -- Expected values from the ticket. Kill counts and regime IDs are LSB's.
    local adjusted =
    {
        { zone = xi.zone.BOSTAUNIEUX_OUBLIETTE,  page = 5, id = 614, kills = { 6, 1, 0, 0 }, min = 75, max = 80, reward = 2000 },
        { zone = xi.zone.BOSTAUNIEUX_OUBLIETTE,  page = 6, id = 615, kills = { 6, 1, 0, 0 }, min = 78, max = 80, reward = 2030 },
        { zone = xi.zone.BOSTAUNIEUX_OUBLIETTE,  page = 7, id = 616, kills = { 6, 0, 0, 0 }, min = 76, max = 78, reward = 1700 },
        { zone = xi.zone.BOSTAUNIEUX_OUBLIETTE,  page = 8, id = 617, kills = { 2, 5, 0, 0 }, min = 78, max = 83, reward = 2190 },
        { zone = xi.zone.CRAWLERS_NEST,          page = 7, id = 693, kills = { 4, 3, 0, 0 }, min = 61, max = 68, reward = 1760 },
        { zone = xi.zone.CRAWLERS_NEST,          page = 8, id = 694, kills = { 4, 3, 0, 0 }, min = 62, max = 67, reward = 1750 },
        { zone = xi.zone.DANGRUF_WADI,           page = 4, id = 642, kills = { 4, 2, 0, 0 }, min = 21, max = 29, reward =  860 },
        { zone = xi.zone.DANGRUF_WADI,           page = 5, id = 643, kills = { 5, 2, 0, 0 }, min = 20, max = 24, reward =  690 },
        { zone = xi.zone.DANGRUF_WADI,           page = 6, id = 644, kills = { 5, 2, 0, 0 }, min = 20, max = 24, reward =  770 },
        { zone = xi.zone.DANGRUF_WADI,           page = 7, id = 645, kills = { 2, 2, 2, 0 }, min = 24, max = 27, reward =  890 },
        { zone = xi.zone.DANGRUF_WADI,           page = 8, id = 646, kills = { 5, 2, 0, 0 }, min = 26, max = 30, reward = 1070 },
        { zone = xi.zone.FEIYIN,                 page = 7, id = 717, kills = { 4, 2, 0, 0 }, min = 45, max = 62, reward = 1450 },
        { zone = xi.zone.FEIYIN,                 page = 8, id = 718, kills = { 4, 3, 0, 0 }, min = 59, max = 62, reward = 1670 },
        { zone = xi.zone.GARLAIGE_CITADEL,       page = 7, id = 709, kills = { 5, 2, 0, 0 }, min = 60, max = 65, reward = 1420 },
        { zone = xi.zone.GARLAIGE_CITADEL,       page = 8, id = 710, kills = { 4, 3, 0, 0 }, min = 58, max = 64, reward = 1690 },
        { zone = xi.zone.GUSGEN_MINES,           page = 7, id = 685, kills = { 2, 5, 0, 0 }, min = 40, max = 45, reward = 1210 },
        { zone = xi.zone.GUSGEN_MINES,           page = 8, id = 686, kills = { 2, 5, 0, 0 }, min = 41, max = 45, reward = 1400 },
        { zone = xi.zone.GUSTAV_TUNNEL,          page = 8, id = 770, kills = { 5, 2, 0, 0 }, min = 81, max = 84, reward = 2020 },
        { zone = xi.zone.INNER_HORUTOTO_RUINS,   page = 5, id = 651, kills = { 3, 3, 0, 0 }, min = 11, max = 17, reward =  600 },
        { zone = xi.zone.INNER_HORUTOTO_RUINS,   page = 6, id = 652, kills = { 3, 3, 0, 0 }, min = 12, max = 17, reward =  610 },
        { zone = xi.zone.INNER_HORUTOTO_RUINS,   page = 7, id = 653, kills = { 2, 4, 0, 0 }, min = 13, max = 16, reward =  620 },
        { zone = xi.zone.INNER_HORUTOTO_RUINS,   page = 8, id = 654, kills = { 2, 4, 0, 0 }, min = 14, max = 17, reward =  630 },
        { zone = xi.zone.KORROLOKA_TUNNEL,       page = 8, id = 734, kills = { 4, 3, 0, 0 }, min = 34, max = 39, reward = 1220 },
        { zone = xi.zone.KUFTAL_TUNNEL,          page = 8, id = 742, kills = { 3, 3, 0, 0 }, min = 79, max = 82, reward = 1650 },
        { zone = xi.zone.LABYRINTH_OF_ONZOZO,    page = 6, id = 776, kills = { 4, 2, 0, 0 }, min = 83, max = 85, reward = 1760 },
        { zone = xi.zone.MAZE_OF_SHAKHRAMI,      page = 7, id = 701, kills = { 3, 3, 0, 0 }, min = 35, max = 39, reward = 1100 },
        { zone = xi.zone.MAZE_OF_SHAKHRAMI,      page = 8, id = 702, kills = { 3, 3, 0, 0 }, min = 38, max = 42, reward = 1120 },
        { zone = xi.zone.ORDELLES_CAVES,         page = 7, id = 661, kills = { 3, 3, 0, 0 }, min = 25, max = 37, reward =  970 },
        { zone = xi.zone.ORDELLES_CAVES,         page = 8, id = 662, kills = { 3, 3, 0, 0 }, min = 26, max = 39, reward = 1030 },
        { zone = xi.zone.OUTER_HORUTOTO_RUINS,   page = 7, id = 669, kills = { 5, 1, 0, 0 }, min = 22, max = 29, reward =  910 },
        { zone = xi.zone.OUTER_HORUTOTO_RUINS,   page = 8, id = 670, kills = { 5, 1, 0, 0 }, min = 22, max = 26, reward =  860 },
        { zone = xi.zone.RANGUEMONT_PASS,        page = 6, id = 607, kills = { 5, 2, 0, 0 }, min = 40, max = 45, reward = 1410 },
        { zone = xi.zone.RANGUEMONT_PASS,        page = 7, id = 608, kills = { 3, 3, 0, 0 }, min = 41, max = 44, reward = 1420 },
        { zone = xi.zone.RANGUEMONT_PASS,        page = 8, id = 609, kills = { 3, 3, 0, 0 }, min = 41, max = 44, reward = 1160 },
        { zone = xi.zone.THE_BOYAHDA_TREE,       page = 8, id = 726, kills = { 2, 2, 2, 0 }, min = 82, max = 85, reward = 1780 },
        { zone = xi.zone.THE_ELDIEME_NECROPOLIS, page = 7, id = 677, kills = { 3, 3, 0, 0 }, min = 57, max = 60, reward = 1410 },
        { zone = xi.zone.THE_ELDIEME_NECROPOLIS, page = 8, id = 678, kills = { 3, 3, 0, 0 }, min = 57, max = 60, reward = 1410 },
        { zone = xi.zone.TORAIMARAI_CANAL,       page = 5, id = 622, kills = { 4, 3, 0, 0 }, min = 68, max = 70, reward = 1820 },
        { zone = xi.zone.TORAIMARAI_CANAL,       page = 6, id = 623, kills = { 5, 2, 0, 0 }, min = 66, max = 72, reward = 1750 },
        { zone = xi.zone.TORAIMARAI_CANAL,       page = 7, id = 624, kills = { 5, 2, 0, 0 }, min = 67, max = 72, reward = 1810 },
        { zone = xi.zone.TORAIMARAI_CANAL,       page = 8, id = 625, kills = { 8, 2, 0, 0 }, min = 70, max = 73, reward = 1700 },
        { zone = xi.zone.ZERUHN_MINES,           page = 3, id = 628, kills = { 5, 2, 0, 0 }, min = 19, max = 23, reward =  740 },
        { zone = xi.zone.ZERUHN_MINES,           page = 4, id = 629, kills = { 5, 2, 0, 0 }, min = 18, max = 23, reward =  710 },
        { zone = xi.zone.ZERUHN_MINES,           page = 5, id = 630, kills = { 5, 2, 0, 0 }, min = 20, max = 25, reward =  780 },
    }

    -- LSB's values for pages next to the adjusted ones, and a Fields of Valor page.
    local unchanged =
    {
        { type = xi.regime.type.GROUNDS, zone = xi.zone.DANGRUF_WADI,        page = 3, id = 641, kills = { 3, 2, 0, 0 }, min = 11, max = 14, reward =  490 },
        { type = xi.regime.type.GROUNDS, zone = xi.zone.GUSGEN_MINES,        page = 6, id = 684, kills = { 3, 3, 0, 0 }, min = 32, max = 36, reward = 1000 },
        { type = xi.regime.type.GROUNDS, zone = xi.zone.ZERUHN_MINES,        page = 2, id = 627, kills = { 3, 0, 0, 0 }, min =  2, max =  4, reward =  110 },
        { type = xi.regime.type.GROUNDS, zone = xi.zone.LABYRINTH_OF_ONZOZO, page = 5, id = 775, kills = { 4, 1, 0, 0 }, min = 70, max = 74, reward = 1350 },
        { type = xi.regime.type.GROUNDS, zone = xi.zone.THE_BOYAHDA_TREE,    page = 7, id = 725, kills = { 3, 3, 0, 0 }, min = 74, max = 78, reward = 1640 },
        { type = xi.regime.type.FIELDS,  zone = xi.zone.WEST_RONFAURE,       page = 1, id =   1, kills = { 6, 0, 0, 0 }, min =  1, max =  6, reward =  270 },
    }

    local zoneNames = {}
    for name, id in pairs(xi.zone) do
        zoneNames[id] = name
    end

    local function describePage(row)
        return string.format('%s page %d (regime %d)', zoneNames[row.zone] or tostring(row.zone), row.page, row.id)
    end

    -- Book menu option that selects page n (sharedOptions in scripts/globals/regimes.lua: 18, 34, ... 162)
    local function pageOption(page)
        return 2 + 16 * page
    end

    -- Calls xi.regime.bookOnEventUpdate with a stand-in reader in zoneId and returns the updateEvent
    -- parameters the book sends to the client (nil when it sends none).
    local function readBook(regimeType, zoneId, option, charVars)
        local params
        local reader =
        {
            getZoneID = function()
                return zoneId
            end,

            getCharVar = function(_, name)
                return (charVars and charVars[name]) or 0
            end,

            updateEvent = function(_, ...)
                params = { ... }
            end,
        }

        xi.regime.bookOnEventUpdate(reader, option, regimeType)

        return params
    end

    local function assertParams(label, actual, expected)
        assert(actual, label .. ': the book sent no event update')
        for i = 1, #expected do
            assert(actual[i] == expected[i], string.format('%s: event param %d expected %d, got %s', label, i, expected[i], tostring(actual[i])))
        end
    end

    local function assertPage(row, regimeType)
        local label = describePage(row)
        local page  = xi.regime.getPageByRegimeId(regimeType, row.zone, row.id)
        assert(page, label .. ': regime not found')

        for i = 1, 4 do
            assert(page[i] == row.kills[i], string.format('%s: kill count %d expected %d, got %d', label, i, row.kills[i], page[i]))
        end

        assert(page[8] == row.id, string.format('%s: regime ID expected %d, got %d', label, row.id, page[8]))
        assert(page[5] == row.min, string.format('%s: minimum level expected %d, got %d', label, row.min, page[5]))
        assert(page[6] == row.max, string.format('%s: maximum level expected %d, got %d', label, row.max, page[6]))
        assert(page[7] == row.reward, string.format('%s: base reward expected %d, got %d', label, row.reward, page[7]))

        -- Selecting the page: kill targets, suggested levels and regime ID, through the same page number
        local selected = readBook(regimeType, row.zone, pageOption(row.page))
        assertParams(label .. ' select', selected, { row.kills[1], row.kills[2], row.kills[3], row.kills[4], 0, row.min, row.max, row.id })

        -- Reviewing the current regime's level range (updateOptions details: 5 in the Grounds Tome, 6 in the Field Manual)
        local detailsOption = regimeType == xi.regime.type.GROUNDS and 5 or 6
        local reviewed      = readBook(regimeType, row.zone, detailsOption,
        {
            ['[regime]type'] = regimeType,
            ['[regime]zone'] = row.zone,
            ['[regime]id']   = row.id,
        })
        assertParams(label .. ' review', reviewed, { 0, 0, 0, 0, 0, row.min, row.max, 0 })
    end

    for _, row in ipairs(adjusted) do
        it(string.format('%s suggests levels %d-%d and pays %d', describePage(row), row.min, row.max, row.reward), function()
            assertPage(row, xi.regime.type.GROUNDS)
        end)
    end

    for _, row in ipairs(unchanged) do
        -- control
        it(string.format('leaves %s as LSB has it', describePage(row)), function()
            assertPage(row, row.type)
        end)
    end

    describe('page completion', function()
        -- Gusgen Mines page 7: two Accursed Soldiers and five Rockmills. LSB 85-87 / 1890, Zenith 40-45 / 1210.
        local gusgen
        for _, row in ipairs(adjusted) do
            if row.id == 685 then
                gusgen = row
            end
        end

        ---@type CClientEntityPair
        local player
        ---@type CTestEntity
        local mob

        -- Puts the player one kill short of finishing the page (index 1 is the last open target)
        local function almostFinish(row, keepLastReward)
            player:setCharVar('[regime]type', xi.regime.type.GROUNDS)
            player:setCharVar('[regime]zone', row.zone)
            player:setCharVar('[regime]id', row.id)
            player:setCharVar('[regime]repeat', 0)
            if not keepLastReward then
                player:setCharVar('[regime]lastReward', 0)
            end

            for i = 1, 4 do
                player:setCharVar('[regime]needed' .. i, row.kills[i])
                player:setCharVar('[regime]killed' .. i, row.kills[i])
            end

            player:setCharVar('[regime]killed1', row.kills[1] - 1)
        end

        -- Kills the last target through xi.regime.checkRegime, as a mob's onMobDeath does, and returns
        -- the EXP the page granted. The proxy forwards every call to the real player and records addExp.
        local function finishPage(row)
            local entity = GetPlayerByID(player:getID())
            local exp    = 0
            local proxy  = setmetatable({},
            {
                __index = function(_, key)
                    if key == 'addExp' then
                        return function(_, amount)
                            exp = exp + amount
                        end
                    end

                    local value = entity[key]
                    if type(value) == 'function' then
                        return function(_, ...)
                            return value(entity, ...)
                        end
                    end

                    return value
                end,
            })

            xi.regime.checkRegime(proxy, GetMobByID(mob:getID()), row.id, 1, xi.regime.type.GROUNDS)

            return exp
        end

        before_each(function()
            xi.test.world:setSetting('main.TABS_RATE', 1)
            xi.test.world:setSetting('main.BOOK_EXP_RATE', 1)
            xi.test.world:setSetting('main.REGIME_WAIT', 1)
            xi.test.world:setSetting('main.REGIME_REWARD_THRESHOLD', 15)
            xi.test.world:setSetting('main.NORMAL_MOB_MAX_LEVEL_RANGE_MAX', 0)

            player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 1 })
            player:setGil(0)
            player:setCurrency('valor_point', 0)
            mob = player.entities:moveTo('Forest_Hare')
            mob:respawn()
            player.entities:moveTo(mob)

            -- Records level 1 on the mob, so checkKillCredit grants credit whatever level the case sets next
            GetMobByID(mob:getID()):updateEnmityFromDamage(GetPlayerByID(player:getID()), 1)
        end)

        -- The hare is shared by every file and stays engaged on this player's target index, which the
        -- next player spawned in West Ronfaure reuses: it would start with enmity and could not call Trusts.
        after_each(function()
            mob:respawn()
        end)

        it('pays the revised gil, tabs and EXP for Gusgen Mines page 7', function()
            player:setLevel(50)
            almostFinish(gusgen)

            local exp      = finishPage(gusgen)
            local gil      = player:getGil()
            local tabs     = player:getCurrency('valor_point')
            local expected = math.floor(math.floor(gusgen.reward / 10) / 3) -- 101-RegimeRestrictions.patch: a third of the tabs

            assert(gil == gusgen.reward, string.format('gil expected %d, got %d', gusgen.reward, gil))
            assert(tabs == expected, string.format('tabs expected %d, got %d', expected, tabs))
            assert(exp == gusgen.reward, string.format('EXP expected %d, got %d', gusgen.reward, exp))
        end)

        it('grants EXP 15 levels below the revised minimum level', function()
            player:setLevel(gusgen.min - 15)
            almostFinish(gusgen)

            local exp = finishPage(gusgen)

            assert(player:getGil() > 0, 'precondition: the page should have paid out')
            assert(exp == gusgen.reward, string.format('level %d: EXP expected %d (LSB minimum 85 gives none), got %d', gusgen.min - 15, gusgen.reward, exp))
        end)

        -- control
        it('grants no EXP more than 15 levels below the revised minimum level', function()
            player:setLevel(gusgen.min - 16)
            almostFinish(gusgen)

            local exp = finishPage(gusgen)

            assert(player:getGil() > 0, 'precondition: the page should have paid out')
            assert(exp == 0, string.format('level %d: expected no EXP, got %d', gusgen.min - 16, exp))
        end)

        -- control: 101-RegimeRestrictions.patch
        it('grants no Prowess for an adjusted page', function()
            player:setLevel(50)
            almostFinish(gusgen)

            finishPage(gusgen)

            assert(player:getGil() > 0, 'precondition: the page should have paid out')
            assert(not player:hasStatusEffect(xi.effect.PROWESS), 'an adjusted Grounds page granted Prowess')
        end)

        -- control: 2-base/regimes.lua daily limit
        it('pays an adjusted page only once per game day', function()
            player:setLevel(50)
            almostFinish(gusgen)
            finishPage(gusgen)
            local firstGil = player:getGil()
            assert(firstGil > 0, 'precondition: the first completion should have paid out')

            almostFinish(gusgen, true)
            local exp = finishPage(gusgen)

            assert(player:getGil() == firstGil, string.format('second completion paid gil: expected %d total, got %d', firstGil, player:getGil()))
            assert(exp == 0, string.format('second completion granted %d EXP', exp))
        end)
    end)
end)
