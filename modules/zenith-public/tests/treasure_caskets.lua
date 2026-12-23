-- ZenithXI treasure caskets (modules/zenith-public/lua/2-base/treasure_caskets.lua and the loot table
-- in modules/zenith-public/lua/1-enum/xi/casket_loot.lua).
--
-- treasure_caskets.lua: a locked (brown) casket gets one more guess than LSB rolls (4..6, so 5..7).
--   Rolls are stubbed: math.randomFloat 0 always drops a casket, math.randomInt returning its low end
--   makes it brown with 4 attempts (5 with the module), returning its high end makes it blue.
-- casket_loot.lua: replaces xi.casket_loot.casketItems. Prism Powder and Silent Oil are taken out of
--   every temporary-item table (Deodorizer takes their weight), and the item tables are reweighted.
--   West Ronfaure is spot-checked: Deodorizer 1200 and Rabbit Hide 3500, neither of which LSB has.
--   Coeurl Whisker and Leather Pouch come from 1-enum/xi/item.lua, which loads after casket_loot.lua, so
--   the table is built in xi.server.onServerStart; built at load time those entries had a nil itemId.
--
-- The 'attempts' cases guard treasure_caskets.lua and the 'loot' cases guard casket_loot.lua; each
-- group passes when only the other module is switched off.
--
-- Caskets are zone NPCs and keep their local vars and timers between cases, so every case starts
-- and ends with all of West Ronfaure's caskets despawned and cleared.

describe('Zenith treasure caskets', function()
    local spawnedClosed = 1 -- casketInfo.spawnStatus.SPAWNED_CLOSED in scripts/globals/caskets.lua

    ---@type CClientEntityPair
    local player
    ---@type CTestEntity
    local mob

    local function caskets()
        return GetPlayerByID(player:getID()):getZone():queryEntitiesByName('Treasure_Casket')
    end

    local function resetCaskets()
        for _, casket in ipairs(caskets()) do
            casket:clearTimerQueue()
            casket:resetLocalVars()
            casket:setStatus(xi.status.DISAPPEAR)
        end
    end

    local function spawnedCaskets()
        local result = {}
        for _, casket in ipairs(caskets()) do
            if casket:getLocalVar('[caskets]SPAWNSTATUS') == spawnedClosed then
                table.insert(result, casket)
            end
        end

        return result
    end

    -- Drop a casket from the rabbit, as the spawn_casket mixin does on its death
    local function dropCasket()
        local pos = mob:getPos()
        xi.caskets.spawnCasket(GetPlayerByID(player:getID()), GetMobByID(mob:getID()), pos.x, pos.y, pos.z, pos.rot)
    end

    -- Stub the rolls once per case and switch ends through an upvalue. Stubbing a path a second time
    -- in one case leaves a freed stub installed after the restore, and a later melee swing that calls
    -- math.randomInt then crashes xi_test.
    local rollsStubbed = false
    local rollHighEnd  = false

    local function stubRolls(highEnd)
        rollHighEnd = highEnd
        if rollsStubbed then
            return
        end

        rollsStubbed = true
        stub('math.randomFloat', 0)
        stub('math.randomInt', function(low, high)
            if rollHighEnd then
                return high
            end

            return low
        end)
    end

    local function hasItem(entries, itemId)
        for _, entry in ipairs(entries or {}) do
            if entry.itemId == itemId then
                return true
            end
        end

        return false
    end

    local function weightOf(entries, itemId)
        for _, entry in ipairs(entries or {}) do
            if entry.itemId == itemId then
                return entry.weight
            end
        end

        return 0
    end

    before_each(function()
        rollsStubbed = false
        player = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.WAR, level = 75 })
        mob    = player.entities:moveTo('Wild_Rabbit')
        mob:respawn()
        mob:setUnkillable(false) -- other files leave the shared rabbit unkillable, and respawn() keeps it
        resetCaskets()
    end)

    after_each(function()
        resetCaskets()
    end)

    describe('attempts', function()
        it('gives a locked casket one extra attempt', function()
            stubRolls(false)
            dropCasket()

            local spawned = spawnedCaskets()
            assert(#spawned == 1, string.format('precondition: expected one casket to drop, got %d', #spawned))
            assert(spawned[1]:getLocalVar('[caskets]LOCKED') == 1, 'precondition: a low type roll should drop a locked casket')

            local attempts = spawned[1]:getLocalVar('[caskets]ATTEMPTS')
            assert(attempts == 5, string.format('expected 5 attempts (LSB rolled 4, +1), got %d', attempts))
        end)

        it('adds the extra attempt to the new casket only', function()
            stubRolls(false)
            dropCasket()
            local first = spawnedCaskets()[1]
            assert(first ~= nil, 'precondition: the first casket did not drop')

            dropCasket()
            local spawned = spawnedCaskets()
            assert(#spawned == 2, string.format('precondition: expected two caskets, got %d', #spawned))

            for _, casket in ipairs(spawned) do
                local attempts = casket:getLocalVar('[caskets]ATTEMPTS')
                assert(attempts == 5, string.format('casket %d: expected 5 attempts after a second drop, got %d', casket:getID(), attempts))
            end
        end)

        -- The real path: the spawn_casket mixin calls xi.caskets.spawnCasket when the rabbit dies.
        it('gives the extra attempt to a casket from a real kill', function()
            local spawnSpy = spy('xi.caskets.spawnCasket')
            stubRolls(false)

            player:claimAndKillMob(mob)

            assert(#spawnSpy.calls >= 1, 'precondition: killing the rabbit did not call xi.caskets.spawnCasket')

            local spawned = spawnedCaskets()
            assert(#spawned == 1, string.format('precondition: expected one casket from the kill, got %d', #spawned))

            local attempts = spawned[1]:getLocalVar('[caskets]ATTEMPTS')
            assert(attempts == 5, string.format('expected 5 attempts on the dropped casket, got %d', attempts))
        end)
    end)

    describe('loot', function()
        it('keeps Prism Powder and Silent Oil out of every temporary-item table', function()
            for zoneId, zoneLoot in pairs(xi.casket_loot.casketItems) do
                for _, key in ipairs({ 'temps', 'tempsHi', 'tempsLow' }) do
                    assert(not hasItem(zoneLoot[key], xi.item.PINCH_OF_PRISM_POWDER), string.format('zone %d %s still holds Prism Powder', zoneId, key))
                    assert(not hasItem(zoneLoot[key], xi.item.POT_OF_SILENT_OIL), string.format('zone %d %s still holds Silent Oil', zoneId, key))
                end
            end
        end)

        it('uses the reweighted West Ronfaure tables', function()
            local zoneLoot = xi.casket_loot.casketItems[xi.zone.WEST_RONFAURE]

            assert(weightOf(zoneLoot.temps, xi.item.FLASK_OF_DEODORIZER) == 1200, string.format('expected Deodorizer at 1200 in temps, got %d', weightOf(zoneLoot.temps, xi.item.FLASK_OF_DEODORIZER)))
            assert(weightOf(zoneLoot.items, xi.item.RABBIT_HIDE) == 3500, string.format('expected Rabbit Hide at 3500 in items, got %d', weightOf(zoneLoot.items, xi.item.RABBIT_HIDE)))
        end)

        it('gives every entry an item ID', function()
            for zoneId, zoneLoot in pairs(xi.casket_loot.casketItems) do
                for key, entries in pairs(zoneLoot) do
                    if key ~= 'regionalItems' and type(entries) == 'table' then
                        for i, entry in ipairs(entries) do
                            assert(entry.itemId ~= nil, string.format('zone %d %s entry %d has a nil itemId', zoneId, key, i))
                        end
                    end
                end
            end
        end)

        it('holds the items that only the module item enum adds', function()
            local ranguemont = xi.casket_loot.casketItems[xi.zone.RANGUEMONT_PASS].items
            local yuhtunga   = xi.casket_loot.casketItems[xi.zone.YUHTUNGA_JUNGLE].items

            assert(hasItem(ranguemont, xi.item.LEATHER_POUCH), 'Ranguemont Pass items lost Leather Pouch')
            assert(hasItem(yuhtunga, xi.item.COEURL_WHISKER), 'Yuhtunga Jungle items lost Coeurl Whisker')
        end)

        it('uses the approved regional minimum levels for all 60 zones', function()
            local expected =
            {
                [xi.zone.WEST_RONFAURE] = 1,
                [xi.zone.EAST_RONFAURE] = 1,
                [xi.zone.LA_THEINE_PLATEAU] = 1,
                [xi.zone.VALKURM_DUNES] = 1,
                [xi.zone.JUGNER_FOREST] = 1,
                [xi.zone.BATALLIA_DOWNS] = 1,
                [xi.zone.NORTH_GUSTABERG] = 1,
                [xi.zone.SOUTH_GUSTABERG] = 1,
                [xi.zone.KONSCHTAT_HIGHLANDS] = 1,
                [xi.zone.PASHHOW_MARSHLANDS] = 1,
                [xi.zone.ROLANBERRY_FIELDS] = 1,
                [xi.zone.BEAUCEDINE_GLACIER] = 1,
                [xi.zone.XARCABARD] = 1,
                [xi.zone.CAPE_TERIGGAN] = 62,
                [xi.zone.EASTERN_ALTEPA_DESERT] = 1,
                [xi.zone.QUICKSAND_CAVES] = 55,
                [xi.zone.WEST_SARUTABARUTA] = 1,
                [xi.zone.EAST_SARUTABARUTA] = 1,
                [xi.zone.TAHRONGI_CANYON] = 1,
                [xi.zone.BUBURIMU_PENINSULA] = 1,
                [xi.zone.MERIPHATAUD_MOUNTAINS] = 1,
                [xi.zone.SAUROMUGUE_CHAMPAIGN] = 1,
                [xi.zone.THE_SANCTUARY_OF_ZITAH] = 38,
                [xi.zone.ROMAEVE] = 1,
                [xi.zone.YUHTUNGA_JUNGLE] = 1,
                [xi.zone.YHOATOR_JUNGLE] = 35,
                [xi.zone.WESTERN_ALTEPA_DESERT] = 1,
                [xi.zone.QUFIM_ISLAND] = 26,
                [xi.zone.BEHEMOTHS_DOMINION] = 1,
                [xi.zone.VALLEY_OF_SORROWS] = 1,
                [xi.zone.RUAUN_GARDENS] = 1,
                [xi.zone.THE_BOYAHDA_TREE] = 62,
                [xi.zone.MIDDLE_DELKFUTTS_TOWER] = 25,
                [xi.zone.UPPER_DELKFUTTS_TOWER] = 64,
                [xi.zone.TEMPLE_OF_UGGALEPIH] = 56,
                [xi.zone.DEN_OF_RANCOR] = 64,
                [xi.zone.RANGUEMONT_PASS] = 27,
                [xi.zone.BOSTAUNIEUX_OUBLIETTE] = 60,
                [xi.zone.TORAIMARAI_CANAL] = 60,
                [xi.zone.ZERUHN_MINES] = 18,
                [xi.zone.KORROLOKA_TUNNEL] = 22,
                [xi.zone.KUFTAL_TUNNEL] = 65,
                [xi.zone.SEA_SERPENT_GROTTO] = 66,
                [xi.zone.VELUGANNON_PALACE] = 1,
                [xi.zone.THE_SHRINE_OF_RUAVITAU] = 1,
                [xi.zone.LOWER_DELKFUTTS_TOWER] = 25,
                [xi.zone.KING_RANPERRES_TOMB] = 62,
                [xi.zone.DANGRUF_WADI] = 20,
                [xi.zone.INNER_HORUTOTO_RUINS] = 10,
                [xi.zone.ORDELLES_CAVES] = 20,
                [xi.zone.OUTER_HORUTOTO_RUINS] = 22,
                [xi.zone.THE_ELDIEME_NECROPOLIS] = 55,
                [xi.zone.GUSGEN_MINES] = 37,
                [xi.zone.CRAWLERS_NEST] = 43,
                [xi.zone.MAZE_OF_SHAKHRAMI] = 20,
                [xi.zone.GARLAIGE_CITADEL] = 56,
                [xi.zone.FEIYIN] = 52,
                [xi.zone.IFRITS_CAULDRON] = 61,
                [xi.zone.GUSTAV_TUNNEL] = 65,
                [xi.zone.LABYRINTH_OF_ONZOZO] = 69,
            }
            local count = 0
            for zoneId, minimum in pairs(expected) do
                local loot = xi.casket_loot.casketItems[zoneId]
                assert(loot and loot.regionalItems, string.format('missing regional loot for zone %d', zoneId))
                assert((loot.regionalMinLevel or 1) == minimum, string.format('incorrect regional minimum for zone %d', zoneId))
                count = count + 1
            end

            assert(count == 60)
            for zoneId, loot in pairs(xi.casket_loot.casketItems) do
                if loot.regionalItems then
                    assert(expected[zoneId], string.format('unreviewed regional loot for zone %d', zoneId))
                end
            end
        end)

        describe('regional minimum level', function()
            local zoneLoot
            local originalMinLevel
            local originalItems
            local originalItemsLow
            local originalItemsHi

            before_each(function()
                zoneLoot = xi.casket_loot.casketItems[xi.zone.WEST_RONFAURE]
                originalMinLevel = zoneLoot.regionalMinLevel
                originalItems = zoneLoot.items
                originalItemsLow = zoneLoot.itemsLow
                originalItemsHi = zoneLoot.itemsHi
                zoneLoot.regionalMinLevel = 8
            end)

            after_each(function()
                zoneLoot.regionalMinLevel = originalMinLevel
                zoneLoot.items = originalItems
                zoneLoot.itemsLow = originalItemsLow
                zoneLoot.itemsHi = originalItemsHi
            end)

            local function spawnAtLevel(level, blue)
                if blue then
                    stubRolls(true)
                else
                    stubRolls(false)
                end

                local existing = {}
                for _, casket in ipairs(spawnedCaskets()) do
                    existing[casket:getID()] = true
                end

                dropCasket()
                for _, casket in ipairs(spawnedCaskets()) do
                    if not existing[casket:getID()] then
                        casket:setLocalVar('[caskets]MOBLVL', level)
                        return casket
                    end
                end

                error('precondition: no casket spawned')
            end

            local function trigger(casket)
                xi.caskets.onTrigger(GetPlayerByID(player:getID()), casket)
            end

            local function forceFourItems()
                stub('utils.randomEntry', function(entries)
                    -- The first entry of the item-count table is 1; select its second entry (4).
                    -- The regional table in West Ronfaure has only one entry.
                    return entries[2] or entries[1]
                end)

                stub('xi.itemUtils.pickItemRandom', function(entries)
                    return entries[1].itemId
                end)
            end

            it('fills all four ordinary slots below the threshold and does not reroll', function()
                local casket = spawnAtLevel(7)
                forceFourItems()
                trigger(casket)
                for i = 1, 4 do
                    assert(casket:getLocalVar('[caskets]ITEM' .. i) == zoneLoot.items[1].itemId)
                end

                assert(casket:getLocalVar('[caskets]ITEMS_SET') == 1)
                casket:setLocalVar('[caskets]ITEM1', xi.item.MAPLE_LOG)
                trigger(casket)
                assert(casket:getLocalVar('[caskets]ITEM1') == xi.item.MAPLE_LOG, 'existing loot was rerolled')
            end)

            for _, level in ipairs({ 8, 9 }) do
                it(string.format('allows regional loot at monster level %d', level), function()
                    local casket = spawnAtLevel(level)
                    forceFourItems()
                    trigger(casket)
                    assert(casket:getLocalVar('[caskets]ITEM1') == zoneLoot.regionalItems[1])
                end)
            end

            it('retains regional loot without a threshold', function()
                zoneLoot.regionalMinLevel = nil
                local casket = spawnAtLevel(1)
                forceFourItems()
                trigger(casket)
                assert(casket:getLocalVar('[caskets]ITEM1') == zoneLoot.regionalItems[1])
            end)

            it('uses the low and high ordinary tables on either side of level 50', function()
                zoneLoot.regionalMinLevel = 60
                zoneLoot.items = nil
                zoneLoot.itemsLow = { { itemId = xi.item.RABBIT_HIDE, weight = 1 } }
                zoneLoot.itemsHi = { { itemId = xi.item.MAPLE_LOG, weight = 1 } }
                local low = spawnAtLevel(50)
                local high = spawnAtLevel(51)
                assert(low:getID() ~= high:getID(), 'precondition: expected two caskets')
                forceFourItems()
                trigger(low)
                trigger(high)
                assert(low:getLocalVar('[caskets]ITEM1') == xi.item.RABBIT_HIDE)
                assert(high:getLocalVar('[caskets]ITEM1') == xi.item.MAPLE_LOG)
            end)

            it('does not generate ordinary items for blue caskets', function()
                local casket = spawnAtLevel(1, true)
                trigger(casket)
                assert(casket:getLocalVar('[caskets]ITEMS_SET') == 1)
                assert(casket:getLocalVar('[caskets]ITEM1') == 0)
                assert(casket:getLocalVar('[caskets]TEMP1') ~= 0)
            end)
        end)

        -- The real path: opening a blue casket rolls its contents from xi.casket_loot.casketItems.
        it('rolls an opened casket from the module table', function()
            stubRolls(true)
            dropCasket()

            local spawned = spawnedCaskets()
            assert(#spawned == 1, string.format('precondition: expected one casket to drop, got %d', #spawned))
            assert(spawned[1]:getLocalVar('[caskets]LOCKED') == 0, 'precondition: a high type roll should drop an unlocked casket')

            local pickSpy = spy('xi.itemUtils.pickItemRandom')
            player.entities:gotoAndTrigger(spawned[1]:getID())
            player.events:finish()

            assert(#pickSpy.calls >= 1, 'precondition: opening the casket rolled no items')

            local rolledFrom = pickSpy.calls[1].args[1]
            assert(hasItem(rolledFrom, xi.item.FLASK_OF_DEODORIZER), 'the casket rolled from a table without Deodorizer')
            assert(not hasItem(rolledFrom, xi.item.PINCH_OF_PRISM_POWDER), 'the casket rolled from a table that still holds Prism Powder')
        end)
    end)
end)
