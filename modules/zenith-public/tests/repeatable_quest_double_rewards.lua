-- ZenithXI repeatable quest double gil (modules/zenith-public/lua/4-additive/quests/repeatableQuestDoubleRewards.lua).
--
-- Whitelisted repeatable quests pay their gil reward twice, for the first 3 completions of each
-- quest per real day (char var DailyGilBonus_<log>_<quest>, expiring at JST midnight, not at
-- Vana'diel midnight). The module marks the quest in
-- npcUtil.completeQuest and InteractionGlobal.onEventFinish, and adds the bonus from the
-- xi.player.onPlayerAddGil hook that 108-addGil-module-hook.patch puts into player:addGil. LSB
-- pays the reward once. Rewards scale with GIL_RATE, so expected amounts read it.
--
-- The bonus lines (printToPlayer) state the normal reward, the total and the 00:00 JST reset,
-- because they can print before the quest's own "Obtained X gil." line (beta ticket #33).
--
-- The quest context is a pair of localVars that the next player:addGil consumes. A context that
-- no gil consumed (a completion that pays an item, or pays before quest:complete()) must not stay
-- behind, or it doubles the next unrelated payment and uses up that quest's daily bonus. Quests
-- that pay after quest:complete() inside their reward event must still double.

describe('Zenith repeatable quest double gil', function()
    ---@type CClientEntityPair
    local player

    local function gil(amount)
        return amount * xi.settings.main.GIL_RATE
    end

    -- Every text the server printed to the player through printSpy (args are self, text, channel)
    local function printedLines(printSpy)
        local lines = {}
        for _, call in ipairs(printSpy.calls) do
            for _, arg in ipairs(call.args) do
                if type(arg) == 'string' then
                    table.insert(lines, arg)
                end
            end
        end

        return lines
    end

    local function hasLineWith(lines, text)
        for _, line in ipairs(lines) do
            if string.find(line, text, 1, true) then
                return true
            end
        end

        return false
    end

    local function assertPrinted(lines, text)
        assert(hasLineWith(lines, text), string.format('no line says "%s"; the player was told: %s', text, table.concat(lines, ' | ')))
    end

    -- The client cuts chat lines longer than 120 characters
    local function assertFitsChat(lines)
        assert(#lines > 0, 'precondition: the module printed something')
        for _, line in ipairs(lines) do
            assert(#line <= 120, string.format('%d characters is over the 120 character chat limit: %s', #line, line))
        end
    end

    describe('in Bastok', function()
        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.BASTOK_MARKETS)

            -- Zoning into Bastok Markets plays event 22 first
            player.events:finish(22)
            player:setGil(0)
        end)

        it('doubles the Breaking Stones reward traded to Horatius', function()
            -- 400 gil reward, quest:complete() from the event 101 finish
            player:addQuest(xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES)
            player:addItem(xi.item.DANGRUF_STONE)
            assert(player:hasItem(xi.item.DANGRUF_STONE), 'precondition: Dangruf Stone in inventory')

            player.actions:tradeNpc('Horatius', { xi.item.DANGRUF_STONE }, { eventId = 101 })

            assert(player:hasCompletedQuest(xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES), 'precondition: Breaking Stones completed')
            assert(player:getGil() == gil(800), string.format('expected %d gil (400 doubled), got %d', gil(800), player:getGil()))

            local count = player:getCharVar(string.format('DailyGilBonus_%d_%d', xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES))
            assert(count == 1, string.format('expected 1 daily bonus used, got %d', count))
        end)

        it('stops doubling after 3 completions of the same quest', function()
            local raw = GetPlayerByID(player:getID())

            -- Bonus on completions 1-3, plain reward on the 4th: 3 * 200 + 100
            for _ = 1, 4 do
                npcUtil.completeQuest(raw, xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES, { gil = 100 })
            end

            assert(player:getGil() == gil(700), string.format('expected %d gil from 3 doubled and 1 plain reward, got %d', gil(700), player:getGil()))
        end)

        -- Control: passes with and without the module. The Darksmith was taken off the whitelist,
        -- so a module that doubled every quest would fail here.
        it('does not double a quest that is not on the whitelist', function()
            local raw = GetPlayerByID(player:getID())

            npcUtil.completeQuest(raw, xi.questLog.BASTOK, xi.quest.id.bastok.THE_DARKSMITH, { gil = 100 })

            assert(player:getGil() == gil(100), string.format('expected %d gil, got %d', gil(100), player:getGil()))
        end)

        it('does not let a whitelisted completion that paid no gil double the next reward', function()
            local raw      = GetPlayerByID(player:getID())
            local bonusVar = string.format('DailyGilBonus_%d_%d', xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES)

            -- Breaking Stones is whitelisted; this completion's reward has no gil
            npcUtil.completeQuest(raw, xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES, {})
            npcUtil.completeQuest(raw, xi.questLog.BASTOK, xi.quest.id.bastok.THE_DARKSMITH, { gil = 100 })

            assert(player:getGil() == gil(100), string.format('expected %d gil for The Darksmith, got %d (doubled by the Breaking Stones context)', gil(100), player:getGil()))
            assert(player:getCharVar(bonusVar) == 0, string.format('Breaking Stones used %d daily bonus(es) on another quest\'s gil', player:getCharVar(bonusVar)))
        end)

        describe('daily cap', function()
            local capVar = string.format('DailyGilBonus_%d_%d', xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES)

            -- Complete Breaking Stones `times` times for a 100 gil reward each
            local function complete(times)
                local raw = GetPlayerByID(player:getID())
                for _ = 1, times do
                    npcUtil.completeQuest(raw, xi.questLog.BASTOK, xi.quest.id.bastok.BREAKING_STONES, { gil = 100 })
                end
            end

            -- Start just after a JST midnight, so a whole real day lies ahead of the case
            local function startOfJstDay()
                xi.test.world:tick(xi.tick.JST_DAY)
                assert(JstMidnight() - GetSystemTime() > 23 * 3600, string.format('precondition: a full JST day ahead, %d s left', JstMidnight() - GetSystemTime()))
            end

            it('expires the cap at the next JST midnight', function()
                local setVar = spy('CBaseEntity.setCharVar')

                complete(1)

                local expiry = nil
                for _, call in ipairs(setVar.calls) do
                    for i, arg in ipairs(call.args) do
                        if arg == capVar then
                            expiry = call.args[i + 2]
                        end
                    end
                end

                assert(expiry ~= nil, string.format('the module never set %s', capVar))
                assert(expiry == JstMidnight(), string.format('expected %s to expire at JST midnight %d, it expires at %d (%d s away)', capVar, JstMidnight(), expiry, expiry - GetSystemTime()))
            end)

            it('keeps the cap after a Vana\'diel day passes', function()
                startOfJstDay()
                complete(3)
                assert(player:getCharVar(capVar) == 3, string.format('precondition: cap reached, count is %d', player:getCharVar(capVar)))

                -- skipVanaDays moves the earth clock (GetSystemTime, char var expiry) by 57.6 minutes;
                -- skipTime only moves the server's tick clock, so it cannot expire a char var
                local vanaMidnight = getVanaMidnight(0)
                local jstMidnight  = JstMidnight()
                xi.test.world:skipVanaDays(1)
                xi.test.world:skipTime(1)
                -- JST midnight is also a Vana'diel midnight (25 Vana'diel days per Earth day), so this
                -- lands exactly on the next one, where a var expiring then already reads as 0
                assert(GetSystemTime() >= vanaMidnight, string.format('precondition: a Vana\'diel midnight passed (midnight %d, now %d)', vanaMidnight, GetSystemTime()))
                assert(GetSystemTime() < jstMidnight, 'precondition: still the same JST day')

                complete(1)

                assert(player:getCharVar(capVar) == 3, string.format('the cap reset after a Vana\'diel day: count is %d', player:getCharVar(capVar)))
                assert(player:getGil() == gil(700), string.format('expected %d gil (3 doubled, then 1 plain on the same JST day), got %d', gil(700), player:getGil()))
            end)

            -- The pre-fix module also resets here (a JST midnight is a Vana'diel midnight too), so this
            -- case guards the reset itself; the case above guards that it waits for JST midnight.
            it('resets the cap at JST midnight', function()
                startOfJstDay()
                complete(3)
                assert(player:getCharVar(capVar) == 3, string.format('precondition: cap reached, count is %d', player:getCharVar(capVar)))

                xi.test.world:tick(xi.tick.JST_DAY)
                xi.test.world:skipTime(1)

                complete(1)

                assert(player:getCharVar(capVar) == 1, string.format('expected a fresh count of 1 after JST midnight, got %d', player:getCharVar(capVar)))
                assert(player:getGil() == gil(800), string.format('expected %d gil (3 doubled, then doubled again on the new day), got %d', gil(800), player:getGil()))
            end)
        end)
    end)

    describe('in Port Windurst', function()
        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.PORT_WINDURST)
            player.events:expectNotInEvent()
            player:setGil(0)
        end)

        -- Tokaka pays with a plain player:addGil() in his own event 210 finish, so only the
        -- InteractionGlobal.onEventFinish override can mark the quest here.
        it('doubles the Something Fishy reward from Tokaka', function()
            player:addQuest(xi.questLog.WINDURST, xi.quest.id.windurst.SOMETHING_FISHY)
            player:setCharVar('TokakaSpokenTo', 1)
            player:addItem(xi.item.BASTORE_SARDINE_1)
            assert(player:hasItem(xi.item.BASTORE_SARDINE_1), 'precondition: Bastore Sardine in inventory')

            player.actions:tradeNpc('Tokaka', { xi.item.BASTORE_SARDINE_1 }, { eventId = 210 })

            assert(not player:hasItem(xi.item.BASTORE_SARDINE_1), 'precondition: the sardine was taken')
            assert(player:getGil() == gil(140), string.format('expected %d gil (70 doubled), got %d', gil(140), player:getGil()))
        end)
    end)

    -- Ticket #33: Parvipon's event 89 completes The Merchant's Bidding, then pays 120 gil with
    -- giveCurrency, so the bonus line prints before "Obtained 120 gil." The old line, "Bonus Gil
    -- Awarded: 120 (2/3 bonuses remaining for this quest)", read as if no bonus was paid.
    describe('in Southern San d\'Oria', function()
        local capVar = string.format('DailyGilBonus_%d_%d', xi.questLog.SANDORIA, xi.quest.id.sandoria.THE_MERCHANTS_BIDDING)

        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.SOUTHERN_SAN_DORIA)
            player.events:expectNotInEvent()
            player:setGil(0)

            player:addQuest(xi.questLog.SANDORIA, xi.quest.id.sandoria.THE_MERCHANTS_BIDDING)
            player:addItem(xi.item.RABBIT_HIDE, 3)
            assert(player:hasItem(xi.item.RABBIT_HIDE), 'precondition: Rabbit Hides in inventory')
        end)

        local function tradeHides()
            player.actions:tradeNpc('Parvipon', { { itemId = xi.item.RABBIT_HIDE, quantity = 3 } }, { eventId = 89 })
            assert(not player:hasItem(xi.item.RABBIT_HIDE), 'precondition: the Rabbit Hides were taken')
        end

        it('tells the player the bonus, the total and the 00:00 JST reset', function()
            local printSpy = spy('CBaseEntity.printToPlayer')

            tradeHides()

            assert(player:getGil() == gil(240), string.format('expected %d gil (120 doubled), got %d', gil(240), player:getGil()))

            local lines = printedLines(printSpy)
            assertPrinted(lines, string.format('+%d gil on top of the %d gil reward', gil(120), gil(120)))
            assertPrinted(lines, string.format('%d gil in total', gil(240)))
            assertPrinted(lines, '2 of 3 bonuses left')
            assertPrinted(lines, '00:00 JST')
            assertFitsChat(lines)
        end)

        it('names the normal reward and the 00:00 JST reset once the daily bonuses are used', function()
            player:setCharVar(capVar, 3, JstMidnight())
            local printSpy = spy('CBaseEntity.printToPlayer')

            tradeHides()

            assert(player:getGil() == gil(120), string.format('expected the normal %d gil after the cap, got %d', gil(120), player:getGil()))

            local lines = printedLines(printSpy)
            assertPrinted(lines, string.format('the normal %d gil', gil(120)))
            assertPrinted(lines, '00:00 JST')
            assertFitsChat(lines)
        end)
    end)

    describe('in Windurst Waters', function()
        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.WINDURST_WATERS)
            player.events:expectNotInEvent()
            player:setGil(0)
        end)

        -- Moreno-Toeno's event 440 pays 250 gil with a bare addGil (no GIL_RATE) and only then
        -- calls quest:complete(), whose reward has no gil. That completion used to leave the
        -- Teacher's Pet context behind for the next payment.
        it('does not double the next reward after Teacher\'s Pet pays before completing', function()
            local raw      = GetPlayerByID(player:getID())
            local bonusVar = string.format('DailyGilBonus_%d_%d', xi.questLog.WINDURST, xi.quest.id.windurst.TEACHERS_PET)

            player:addQuest(xi.questLog.WINDURST, xi.quest.id.windurst.TEACHERS_PET)
            player:addItem(xi.item.BIRD_FEATHER)
            player:addItem(xi.item.TWO_LEAF_MANDRAGORA_BUD)

            player.actions:tradeNpc('Moreno-Toeno', { xi.item.BIRD_FEATHER, xi.item.TWO_LEAF_MANDRAGORA_BUD }, { eventId = 440 })

            assert(player:hasCompletedQuest(xi.questLog.WINDURST, xi.quest.id.windurst.TEACHERS_PET), 'precondition: Teacher\'s Pet completed')
            assert(player:getGil() == 500, string.format('precondition: expected 500 gil (250 doubled), got %d', player:getGil()))

            npcUtil.completeQuest(raw, xi.questLog.WINDURST, xi.quest.id.windurst.HAT_IN_HAND, { gil = 100 })

            assert(player:getGil() == 500 + gil(100), string.format('expected %d gil after Hat in Hand\'s plain %d, got %d (doubled by the Teacher\'s Pet context)', 500 + gil(100), gil(100), player:getGil()))
            assert(player:getCharVar(bonusVar) == 1, string.format('expected Teacher\'s Pet to use 1 daily bonus, it used %d', player:getCharVar(bonusVar)))
        end)
    end)

    describe('in Windurst Woods', function()
        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.WINDURST_WOODS)

            -- Zoning into Windurst Woods plays the Rumors from the West (SoA) opener, event 839, first
            player.events:finish(839)
            player:setGil(0)
        end)

        -- Guard for the context fix: Nanaa Mihgo's repeat event 494 calls quest:complete() (no gil in
        -- the reward) and then pays 200 gil with a bare addGil. It used to double only through the
        -- context that completion left behind, so event 494 is now in the reward event mapping.
        -- Passes on the old module too; fails on a context fix that does not map event 494.
        it('still doubles the Mihgo\'s Amigo repeat reward from Nanaa Mihgo', function()
            local bonusVar = string.format('DailyGilBonus_%d_%d', xi.questLog.WINDURST, xi.quest.id.windurst.MIHGOS_AMIGO)

            player:addQuest(xi.questLog.WINDURST, xi.quest.id.windurst.MIHGOS_AMIGO)
            player:completeQuest(xi.questLog.WINDURST, xi.quest.id.windurst.MIHGOS_AMIGO)
            player:addItem(xi.item.YAGUDO_BEAD_NECKLACE, 4)
            assert(player:hasCompletedQuest(xi.questLog.WINDURST, xi.quest.id.windurst.MIHGOS_AMIGO), 'precondition: Mihgo\'s Amigo already completed')

            -- Windurst Woods has three Nanaa_Mihgo NPCs; two of them are cutscene-only and hidden
            local nanaaMihgo = nil
            for _, npc in ipairs(player:getZone():queryEntitiesByName('Nanaa_Mihgo')) do
                if npc:getStatus() == xi.status.NORMAL then
                    nanaaMihgo = npc
                end
            end

            assert(nanaaMihgo ~= nil, 'precondition: a visible Nanaa Mihgo in Windurst Woods')

            player.actions:tradeNpc(nanaaMihgo, { { itemId = xi.item.YAGUDO_BEAD_NECKLACE, quantity = 4 } }, { eventId = 494 })

            assert(not player:hasItem(xi.item.YAGUDO_BEAD_NECKLACE), 'precondition: the necklaces were taken')
            assert(player:getGil() == 400, string.format('expected 400 gil (200 doubled), got %d', player:getGil()))
            assert(player:getCharVar(bonusVar) == 1, string.format('expected 1 daily bonus used, got %d', player:getCharVar(bonusVar)))
        end)
    end)

    describe('in Rabao', function()
        before_each(function()
            player = xi.test.world:spawnPlayer()
            player:gotoZone(xi.zone.RABAO)
            player.events:expectNotInEvent()
            player:setGil(0)
        end)

        -- Edigey's event 4 is in the reward event mapping, so its finish sets the Don't Forget the
        -- Antidote context. The first completion pays a Dotanuki and no gil, which used to leave
        -- that context behind after the event.
        it('does not double the next reward after an event that paid no gil', function()
            local raw      = GetPlayerByID(player:getID())
            local bonusVar = string.format('DailyGilBonus_%d_%d', xi.questLog.OUTLANDS, xi.quest.id.outlands.DONT_FORGET_THE_ANTIDOTE)

            player:addQuest(xi.questLog.OUTLANDS, xi.quest.id.outlands.DONT_FORGET_THE_ANTIDOTE)
            player:setCharVar('DontForgetAntidoteVar', 1)
            player:addItem(xi.item.VIAL_OF_DESERT_VENOM)

            player.actions:tradeNpc('Edigey', { xi.item.VIAL_OF_DESERT_VENOM }, { eventId = 4 })

            assert(player:hasCompletedQuest(xi.questLog.OUTLANDS, xi.quest.id.outlands.DONT_FORGET_THE_ANTIDOTE), 'precondition: Don\'t Forget the Antidote completed')
            assert(player:hasItem(xi.item.DOTANUKI), 'precondition: Dotanuki received')
            assert(player:getGil() == 0, string.format('precondition: the first completion pays no gil, got %d', player:getGil()))

            npcUtil.completeQuest(raw, xi.questLog.OUTLANDS, xi.quest.id.outlands.MAMA_MIA, { gil = 100 })

            assert(player:getGil() == gil(100), string.format('expected %d gil for Mama Mia, got %d (doubled by the Don\'t Forget the Antidote context)', gil(100), player:getGil()))
            assert(player:getCharVar(bonusVar) == 0, string.format('Don\'t Forget the Antidote used %d daily bonus(es) on another quest\'s gil', player:getCharVar(bonusVar)))
        end)
    end)
end)
