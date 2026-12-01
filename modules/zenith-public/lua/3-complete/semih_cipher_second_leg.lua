-----------------------------------
-- Cipher: Semih on the second Windurst leg of Mission 2-3 (support ticket #134)
-- Kupipi gives Cipher: Semih during Mission 2-3 for any nation, whichever embassy is visited first
-- (BG-Wiki, Cipher: Semih). Base only gives it on the Windurst-first leg (San d'Oria 2_3_2,
-- Bastok 2_3_2). The Windurst-second legs (2_3_4 for both nations) never give it, and the
-- Trust_Semih fallback needs Rhapsodies of Vana'diel 1-7, so those players cannot get Semih.
--
-- 1. Kupipi's Dark Key event (242) on the second leg also gives the cipher, with the same
--    conditions the first leg uses.
-- 2. The Trust_Semih fallback (talk to Kupipi) also opens once that second leg is complete,
--    for players who finished it before this module, or had a full inventory at event 242.
--
-- Upstream fix belongs in the two 2_3_4 mission scripts; drop this module once LSB has it.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_semihCipherSecondLeg')

local secondLegMissions =
{
    { file = 'scripts/missions/sandoria/2_3_4_Journey_to_Windurst2',   logId = xi.mission.log_id.SANDORIA, missionId = xi.mission.id.sandoria.JOURNEY_TO_WINDURST2 },
    { file = 'scripts/missions/bastok/2_3_4_The_Emissary_Windurst2',   logId = xi.mission.log_id.BASTOK,   missionId = xi.mission.id.bastok.THE_EMISSARY_WINDURST2     },
}

local function needsSemihCipher(player)
    return xi.settings.main.ENABLE_TRUST_QUESTS == 1 and
        not player:hasSpell(xi.magic.spell.SEMIH_LAFIHNA) and
        not player:findItem(xi.item.CIPHER_OF_SEMIHS_ALTER_EGO)
end

m:addOverride('xi.server.onServerStart', function()
    super()

    for _, entry in ipairs(secondLegMissions) do
        xi.module.modifyInteractionEntry(entry.file, function(mission)
            local towerHandlers = mission.sections[1][xi.zone.HEAVENS_TOWER].onEventFinish
            local baseDarkKeyFinish = towerHandlers[242]

            towerHandlers[242] = function(player, csid, option, npc)
                local result = baseDarkKeyFinish(player, csid, option, npc)

                if needsSemihCipher(player) then
                    npcUtil.giveItem(player, xi.item.CIPHER_OF_SEMIHS_ALTER_EGO)
                end

                return result
            end
        end)
    end

    xi.module.modifyInteractionEntry('scripts/quests/hiddenQuests/Trust_Semih', function(quest)
        local baseCheck = quest.sections[1].check

        quest.sections[1].check = function(player, questVars, vars)
            if baseCheck(player, questVars, vars) then
                return true
            end

            if not needsSemihCipher(player) or not xi.trust.hasPermit(player) then
                return false
            end

            for _, entry in ipairs(secondLegMissions) do
                if player:hasCompletedMission(entry.logId, entry.missionId) then
                    return true
                end
            end

            return false
        end
    end)
end)

return m
