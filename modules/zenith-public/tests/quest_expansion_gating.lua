-- Zenith quest expansion gating (modules/zenith-public/lua/3-complete/quest_expansion_gating.lua).
--
-- Converted quest gates are applied at registration time. Most cases use a fresh lookup
-- to avoid mutating the shared interaction registry, and give it the live registry's
-- addContainer so that they fail if the gate stops reaching the live registry.
-- Legacy gates use test players.
describe('Zenith quest expansion gating', function()
    local function setExpansions(cop, toau, wotg)
        xi.test.world:setSetting('main.RESTRICT_CONTENT', 1)
        xi.test.world:setSetting('main.ENABLE_COP', cop)
        xi.test.world:setSetting('main.ENABLE_TOAU', toau)
        xi.test.world:setSetting('main.ENABLE_WOTG', wotg)
    end

    local function newLookup()
        local lookup = InteractionLookup:new()
        lookup.addContainer = InteractionGlobal.lookup.addContainer
        return lookup
    end

    local function addQuest(lookup, logId, questId)
        local quest = Quest:new(logId, questId)
        quest.sections = {}
        lookup:addContainer(quest)
        return lookup.containers[Quest.getVarPrefix(logId, questId)] == true
    end

    local function ayameLookup()
        local lookup = newLookup()
        lookup:addContainer(require('scripts/quests/bastok/Out_of_the_Depths'))
        lookup:addContainer(require('scripts/quests/bastok/Trust_Bastok'))
        return lookup
    end

    it('removes both the introduction and accepted reminder from Ayame', function()
        setExpansions(0, 0, 0)
        local lookup = ayameLookup()
        local metalworks = lookup.data[xi.zone.METALWORKS]
        local handlers = metalworks.Ayame.onTrigger

        assert(#handlers == 1, 'Out of the Depths still competes with Trust: Bastok')
        assert(handlers[1].container.questId == xi.quest.id.bastok.TRUST_BASTOK)
        assert(not metalworks.onEventFinish[859], 'blocked quest can still begin')
        assert(metalworks.onEventFinish[985], 'Ayame Trust finish was also blocked')
        assert(not lookup.containers[Quest.getVarPrefix(xi.questLog.BASTOK, xi.quest.id.bastok.OUT_OF_THE_DEPTHS)])
    end)

    describe('when a player talks to Ayame', function()
        local liveLookup

        before_each(function()
            liveLookup = InteractionGlobal.lookup
        end)

        after_each(function()
            InteractionGlobal.lookup = liveLookup
        end)

        it('offers her Trust instead of Out of the Depths until CoP opens', function()
            local player = xi.test.world:spawnPlayer({ zone = xi.zone.METALWORKS })
            player:setFame(xi.fameArea.BASTOK, 9999)
            player:addQuest(xi.questLog.BASTOK, xi.quest.id.bastok.TRUST_BASTOK)
            player:completeQuest(xi.questLog.BASTOK, xi.quest.id.bastok.TRUST_BASTOK)

            setExpansions(0, 0, 0)
            InteractionGlobal.lookup = ayameLookup()
            player.entities:gotoAndTrigger('Ayame', { eventId = 985, finishOption = 0 })

            setExpansions(1, 0, 0)
            InteractionGlobal.lookup = ayameLookup()
            player.entities:gotoAndTrigger('Ayame', { eventId = 859 })
        end)
    end)

    it('restores the CoP quest introduction and reminder when enabled', function()
        setExpansions(1, 0, 0)
        local lookup = ayameLookup()
        local metalworks = lookup.data[xi.zone.METALWORKS]

        assert(#metalworks.Ayame.onTrigger == 3)
        assert(metalworks.onEventFinish[859])
        assert(metalworks.onEventFinish[985])
    end)

    it('blocks only the intended quest tiers and preserves the two exceptions', function()
        setExpansions(0, 0, 0)
        local lookup = newLookup()
        assert(not addQuest(lookup, xi.questLog.OTHER_AREAS, xi.quest.id.otherAreas.WAKING_THE_BEAST))
        assert(not addQuest(lookup, xi.questLog.SANDORIA, xi.quest.id.sandoria.TEA_WITH_A_TONBERRY))
        assert(addQuest(lookup, xi.questLog.SANDORIA, xi.quest.id.sandoria.SIGNED_IN_BLOOD))
        assert(addQuest(lookup, xi.questLog.BASTOK, xi.quest.id.bastok.FADED_PROMISES))
        assert(addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_IV))
        assert(not addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_V))
        assert(not addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VII))
        assert(addQuest(lookup, xi.questLog.OTHER_AREAS, xi.quest.id.otherAreas.AN_EXPLORERS_FOOTSTEPS))
    end)

    it('unlocks the corresponding quests independently with each expansion', function()
        setExpansions(1, 0, 0)
        local lookup = newLookup()
        assert(addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VI))
        assert(not addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_ROAD_TO_AHT_URHGAN))
        assert(not addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VII))

        setExpansions(1, 1, 0)
        lookup = newLookup()
        assert(addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_ROAD_TO_AHT_URHGAN))
        assert(addQuest(lookup, xi.questLog.AHT_URHGAN, 0))
        assert(not addQuest(lookup, xi.questLog.CRYSTAL_WAR, 0))
        assert(not addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_VII))

        setExpansions(1, 1, 1)
        lookup = newLookup()
        assert(addQuest(lookup, xi.questLog.CRYSTAL_WAR, 0))
        assert(addQuest(lookup, xi.questLog.JEUNO, xi.quest.id.jeuno.THE_GOBBIEBAG_PART_X))
    end)

    it('gates hidden quests without gating unrelated hidden quests or missions', function()
        setExpansions(0, 0, 0)
        local lookup = newLookup()
        for _, name in ipairs({ 'ChocoboWhistle', 'DncArtifact', 'mimeoStone' }) do
            local quest = HiddenQuest:new(name)
            quest.sections = {}
            lookup:addContainer(quest)
            assert(not lookup.containers[quest.id])
        end

        local trust = HiddenQuest:new('TrustSemih')
        trust.sections = {}
        lookup:addContainer(trust)
        assert(lookup.containers[trust.id])

        local mission = Mission:new(xi.questLog.AHT_URHGAN, 0)
        mission.sections = {}
        lookup:addContainer(mission)
        assert(lookup.containers[Mission.getVarPrefix(xi.questLog.AHT_URHGAN, 0)], 'a mission was mistaken for a quest')
    end)

    it('suspends Recycling Rods without removing an accepted quest', function()
        setExpansions(0, 0, 0)
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.MHAURA })
        local quest = require('scripts/quests/otherAreas/Recycling_Rods')
        local logId = xi.questLog.OTHER_AREAS
        local questId = xi.quest.id.otherAreas.RECYCLING_RODS
        local containerId = Quest.getVarPrefix(logId, questId)
        player:addQuest(logId, questId)
        player:addItem(xi.item.CLEAN_SNAP_ROD)

        local lookup = newLookup()
        lookup:addContainer(quest)
        assert(not lookup.containers[containerId])
        assert(player:getQuestStatus(logId, questId) == xi.questStatus.QUEST_ACCEPTED)
        assert(player:getItemCount(xi.item.CLEAN_SNAP_ROD) == 1)

        setExpansions(1, 0, 0)
        lookup = newLookup()
        lookup:addContainer(quest)
        assert(lookup.containers[containerId])
        assert(player:getQuestStatus(logId, questId) == xi.questStatus.QUEST_ACCEPTED)
    end)

    it('keeps Ponono available as a guildmaster even with A Moral Manifest accepted', function()
        setExpansions(0, 0, 0)
        xi.test.world:setSetting('main.ENABLE_SOA', 0)
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.WINDURST_WOODS })
        local logId = xi.questLog.OTHER_AREAS
        local questId = xi.quest.id.otherAreas.A_MORAL_MANIFEST
        player:addQuest(logId, questId)
        player:setCharVar('moral', 1)
        player.entities:gotoAndTrigger('Ponono', { eventId = 10011 })
        assert(player:getCharVar('moral') == 1)
        assert(player:getQuestStatus(logId, questId) == xi.questStatus.QUEST_ACCEPTED)

        setExpansions(1, 0, 0)
        player.entities:gotoAndTrigger('Ponono', { eventId = 700 })
    end)

    it('preserves Too Many Chefs progress and rejects its trade until WotG opens', function()
        setExpansions(0, 0, 0)
        local player = xi.test.world:spawnPlayer({ zone = xi.zone.METALWORKS })
        local logId = xi.questLog.BASTOK
        local questId = xi.quest.id.bastok.TOO_MANY_CHEFS
        player:addQuest(logId, questId)
        player:setCharVar('TOO_MANY_CHEFS', 3)
        player:addItem(xi.item.RED_OVEN_MITT)

        player.actions:tradeNpc('Leonhardt', { xi.item.RED_OVEN_MITT })
        assert(player:getItemCount(xi.item.RED_OVEN_MITT) == 1)
        assert(player:getCharVar('TOO_MANY_CHEFS') == 3)
        assert(player:getQuestStatus(logId, questId) == xi.questStatus.QUEST_ACCEPTED)

        setExpansions(1, 1, 1)
        player.actions:tradeNpc('Leonhardt', { xi.item.RED_OVEN_MITT }, { eventId = 950 })
        assert(player:getItemCount(xi.item.RED_OVEN_MITT) == 0)
    end)

    it('honours unrestricted mode', function()
        setExpansions(0, 0, 0)
        xi.test.world:setSetting('main.RESTRICT_CONTENT', 0)
        local lookup = newLookup()
        assert(addQuest(lookup, xi.questLog.BASTOK, xi.quest.id.bastok.OUT_OF_THE_DEPTHS))
        assert(addQuest(lookup, xi.questLog.AHT_URHGAN, 0))
        assert(addQuest(lookup, xi.questLog.CRYSTAL_WAR, 0))
    end)
end)
