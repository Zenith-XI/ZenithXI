-----------------------------------
-- Expansion-specific quest interactions
-- Keep later quests from competing with available content (e.g. Ayame's Trust).
-- Block registration, not quest progress: accepted/completed quests retain their
-- state and become interactive again when the expansion is enabled and the map
-- server restarts. No per-interaction checks for converted quests.
-----------------------------------
require('modules/module_utils')
require('scripts/globals/quests')
require('scripts/globals/interaction/interaction_lookup')
-----------------------------------
local m = Module:new('c_questExpansionGating')

local questExpansions = {}
local wholeLogs =
{
    [xi.questLog.AHT_URHGAN]  = xi.expansion.TOAU,
    [xi.questLog.CRYSTAL_WAR] = xi.expansion.WOTG,
}

local function register(expansion, logId, questNames)
    questExpansions[logId] = questExpansions[logId] or {}
    local ids = xi.quest.id[xi.quest.area[logId]]

    for _, questName in ipairs(questNames) do
        local questId = assert(ids[questName], string.format('Unknown gated quest: %s', questName))
        questExpansions[logId][questId] = expansion
    end
end

-- Chains of Promathia
register(xi.expansion.COP, xi.questLog.BASTOK,
{
    'OUT_OF_THE_DEPTHS',
    'A_QUESTION_OF_FAITH',
    'RETURN_TO_THE_DEPTHS',
    'TEAK_ME_TO_THE_STARS',
    'BRYGID_THE_STYLIST_RETURNS',
    'CHIPS',
})

register(xi.expansion.COP, xi.questLog.SANDORIA,
{
    'TEA_WITH_A_TONBERRY',
    'SPICE_GALS',
})

register(xi.expansion.COP, xi.questLog.WINDURST,
{
    'ONE_GOOD_DEED',
    'WAKING_DREAMS',
})

register(xi.expansion.COP, xi.questLog.JEUNO,
{
    'EMPTY_MEMORIES',
    'DUCAL_HOSPITALITY',
    'IN_THE_MOOD_FOR_LOVE',
    'HOOK_LINE_AND_SINKER',
    'A_CHOCOBOS_TALE',
    'THE_GOBBIEBAG_PART_V',
    'THE_GOBBIEBAG_PART_VI',
    'UNLISTED_QUALITIES',
    'STORMS_OF_FATE',
    'SHADOWS_OF_THE_DEPARTED',
    'APOCALYPSE_NIGH',
})

register(xi.expansion.COP, xi.questLog.OUTLANDS,
{
    'CHASING_DREAMS',
})

register(xi.expansion.COP, xi.questLog.OTHER_AREAS,
{
    'WAKING_THE_BEAST',
    'RECYCLING_RODS',
    'MISSIONARY_MOBLIN',
    'FOR_THE_BIRDS',
    'BETTER_THE_DEMON_YOU_KNOW',
    'A_HARD_DAYS_KNIGHT',
    'A_BITTER_PAST',
    'X_MARKS_THE_SPOT',
    'THE_CALL_OF_THE_SEA',
    'PARADISE_SALVATION_AND_MAPS',
    'GO_GO_GOBMUFFIN',
    'UNFORGIVEN',
    'SECRETS_OF_OVENS_LOST',
    'PETALS_FOR_PARELBRIAUX',
    'ELDERLY_PURSUITS',
    'BEHIND_THE_SMILE',
    'KNOCKING_ON_FORBIDDEN_DOORS',
    'CONFESSIONS_OF_A_BELLMAKER',
    'IN_SEARCH_OF_THE_TRUTH',
    'UNINVITED_GUESTS',
    'TANGO_WITH_A_TRACKER',
    'REQUIEM_OF_SIN',
    'BOMBS_AWAY',
})

-- Treasures of Aht Urhgan (in addition to the whole Aht Urhgan quest log)
register(xi.expansion.TOAU, xi.questLog.BASTOK,
{
    'LURE_OF_THE_WILDCAT',
    'ACHIEVING_TRUE_POWER',
})

register(xi.expansion.TOAU, xi.questLog.SANDORIA, { 'LURE_OF_THE_WILDCAT' })
register(xi.expansion.TOAU, xi.questLog.WINDURST, { 'LURE_OF_THE_WILDCAT' })

register(xi.expansion.TOAU, xi.questLog.JEUNO,
{
    'LURE_OF_THE_WILDCAT',
    'THE_ROAD_TO_AHT_URHGAN',
    'CHOCOBO_ON_THE_LOOSE',
})

-- One quest per job, with consecutive IDs (as in UnlockingAMyth:new).
for questId = xi.quest.id.jeuno.UNLOCKING_A_MYTH_WARRIOR, xi.quest.id.jeuno.UNLOCKING_A_MYTH_SCHOLAR do
    questExpansions[xi.questLog.JEUNO][questId] = xi.expansion.TOAU
end

-- Wings of the Goddess (in addition to the whole Crystal War quest log)
register(xi.expansion.WOTG, xi.questLog.JEUNO,
{
    'THE_GOBBIEBAG_PART_VII',
    'THE_GOBBIEBAG_PART_VIII',
    'THE_GOBBIEBAG_PART_IX',
    'THE_GOBBIEBAG_PART_X',
    'LAKESIDE_MINUET',
    'THE_UNFINISHED_WALTZ',
    'THE_ROAD_TO_DIVADOM',
    'COMEBACK_QUEEN',
})

register(xi.expansion.WOTG, xi.questLog.SANDORIA, { 'ATELLOUNES_LAMENT' })

-- HiddenQuest ids are HQuest[<name>], not normal quest log IDs.
local hiddenExpansions =
{
    ['HQuest[mimeoStone]']       = xi.expansion.COP,
    ['HQuest[ChocoboWhistle]']   = xi.expansion.TOAU,
    ['HQuest[LostChick]']        = xi.expansion.TOAU,
    ['HQuest[CorArtifact]']      = xi.expansion.TOAU,
    ['HQuest[MagusArtifact]']    = xi.expansion.TOAU,
    ['HQuest[PuppetryArtifact]'] = xi.expansion.TOAU,
    ['HQuest[Invitation_Cards]'] = xi.expansion.TOAU,
    ['HQuest[DncArtifact]']      = xi.expansion.WOTG,
}

-- Match normal quest containers by quest id rather than area id alone, since
-- missions also have an area id. Hidden quests use their stable container id.
-- Override the live registry itself: interaction_lookup.lua runs again after
-- InteractionGlobal.lookup is created, so an override on InteractionLookup lands
-- on a table that the live registry never reads.
-- This also covers containers re-registered by another module; it never reloads
-- or mutates the underlying quest scripts. "!reloadinteraction true" builds a new
-- registry without this gate, so restart the map server after using it.
m:addOverride('InteractionGlobal.lookup.addContainer', function(self, container, validZoneTable)
    local expansion = hiddenExpansions[container.id]

    if container.questId ~= nil then
        local entries = questExpansions[container.areaId]
        expansion = wholeLogs[container.areaId] or (entries and entries[container.questId])
    end

    if expansion and xi.pre(expansion) then
        -- Normally absent at startup; also remove any previous registration
        -- when an interaction is explicitly re-registered while restricted.
        if self.containers[container.id] then
            self:removeContainer(container)
        end

        return
    end

    return super(self, container, validZoneTable)
end)

-- Legacy quests do not use InteractionLookup. Each handler listed below is
-- quest-specific in the current base scripts. Leave all other handlers alone.
local function gateLegacy(expansion, npcPath, handlers)
    for _, handler in ipairs(handlers) do
        m:addOverride(string.format('xi.zones.%s.%s', npcPath, handler), function(...)
            if not xi.pre(expansion) then
                return super(...)
            end
        end)
    end
end

-- Over the Hills and Far Away
gateLegacy(xi.expansion.COP, 'Port_San_dOria.npcs.Antreneau', { 'onTrigger', 'onEventFinish' })
gateLegacy(xi.expansion.COP, 'Uleguerand_Range.npcs.qm_moblin_hotrok', { 'onTrigger', 'onTrade', 'onEventFinish' })

-- Tuning In / Tuning Out
gateLegacy(xi.expansion.COP, 'Windurst_Waters.npcs.Leepe-Hoppe', { 'onTrigger', 'onTrade', 'onEventFinish' })
gateLegacy(xi.expansion.COP, 'Kazham.npcs.Jakoh_Wahcondalo', { 'onTrigger', 'onEventFinish' })
gateLegacy(xi.expansion.COP, 'Kazham.npcs.Romaa_Mihgo', { 'onTrigger', 'onEventFinish' })
gateLegacy(xi.expansion.COP, 'Norg.npcs.Comitiolus', { 'onTrigger', 'onTrade', 'onEventFinish' })
gateLegacy(xi.expansion.COP, 'Beaucedine_Glacier.npcs.Torino-Samarino', { 'onTrigger', 'onEventFinish' })
gateLegacy(xi.expansion.COP, 'Yuhtunga_Jungle.npcs.qm2', { 'onTrigger', 'onEventFinish' })

-- A Moral Manifest? shares Ponono with the Clothcraft guild and Altar Room
-- with mission cutscenes. Keep those unrelated interactions available.
m:addOverride('xi.zones.Altar_Room.Zone.onZoneIn', function(player, prevZone)
    local cs = super(player, prevZone)
    if xi.pre(xi.expansion.COP) and (cs == 46 or cs == 47 or cs == 51) then
        return -1
    end

    return cs
end)

m:addOverride('xi.zones.Altar_Room.Zone.onEventFinish', function(player, csid, option, npc)
    if xi.pre(xi.expansion.COP) and (csid == 46 or csid == 47 or csid == 51) then
        return
    end

    return super(player, csid, option, npc)
end)

m:addOverride('xi.zones.Windurst_Woods.npcs.Ponono.onTrigger', function(player, npc)
    if xi.pre(xi.expansion.COP) then
        return xi.crafting.guildMasterOnTrigger(player, npc)
    end

    return super(player, npc)
end)

m:addOverride('xi.zones.Windurst_Woods.npcs.Ponono.onTrade', function(player, npc, trade)
    if xi.pre(xi.expansion.COP) then
        return xi.crafting.guildMasterOnTrade(player, npc, trade)
    end

    return super(player, npc, trade)
end)

m:addOverride('xi.zones.Windurst_Woods.npcs.Ponono.onEventFinish', function(player, csid, option, npc)
    if xi.pre(xi.expansion.COP) and (csid == 700 or csid == 705) then
        return
    end

    return super(player, csid, option, npc)
end)

gateLegacy(xi.expansion.COP, 'Altar_Room.npcs.Stone_Lid', { 'onTrigger', 'onTrade', 'onEventFinish' })

m:addOverride('xi.zones.Altar_Room.mobs.Yagudo_Avatar.onMobDeath', function(mob, player, optParams)
    if xi.pre(xi.expansion.COP) then
        -- Preserve the original mob cleanup without advancing the quest.
        local avatar = zones[xi.zone.ALTAR_ROOM].mob.YAGUDO_AVATAR
        for i = avatar + 1, avatar + 8 do
            DespawnMob(i)
        end

        return
    end

    return super(mob, player, optParams)
end)

-- Too Many Chefs: protect all progress paths, including previously accepted
-- characters, while keeping the NPCs' standard dialogue available.
local function gateLegacyWithDialogue(expansion, npcPath, defaultEvent)
    m:addOverride(string.format('xi.zones.%s.onTrigger', npcPath), function(player, npc)
        if xi.pre(expansion) then
            player:startEvent(defaultEvent)
            return
        end

        return super(player, npc)
    end)
end

local chefs = xi.expansion.WOTG
gateLegacyWithDialogue(chefs, 'Metalworks.npcs.Ferghus', 420)
gateLegacy(chefs, 'Metalworks.npcs.Ferghus', { 'onEventFinish' })
gateLegacyWithDialogue(chefs, 'Metalworks.npcs.Leonhardt', 945)
gateLegacy(chefs, 'Metalworks.npcs.Leonhardt', { 'onTrade', 'onEventFinish' })
gateLegacyWithDialogue(chefs, 'Bastok_Markets_[S].npcs.Raginmund', 111)
gateLegacy(chefs, 'Bastok_Markets_[S].npcs.Raginmund', { 'onEventFinish' })
gateLegacy(chefs, 'Bastok_Markets.npcs.Umberto', { 'onTrigger', 'onEventFinish' })

return m
