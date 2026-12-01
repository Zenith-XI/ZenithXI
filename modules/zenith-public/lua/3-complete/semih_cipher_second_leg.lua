-----------------------------------
-- Cipher: Semih on the second Windurst leg of Mission 2-3 (support ticket #134)
-- Kupipi gives Cipher: Semih during Mission 2-3 for any nation, whichever embassy is visited first
-- (BG-Wiki, Cipher: Semih). Base only gives it on the Windurst-first leg (San d'Oria 2_3_2,
-- Bastok 2_3_2). The Windurst-second legs (2_3_4 for both nations) never give it, and the
-- Trust_Semih fallback needs Rhapsodies of Vana'diel 1-7, so those players cannot get Semih.
--
-- 1. Kupipi's Dark Key event (242) on the second leg also gives the cipher, with the same
--    conditions the first leg uses.
-- 2. The Trust_Semih fallback (talk to Kupipi) also opens for any player who has finished
--    Mission 2-3 (rank 3 or higher in any nation): players who passed the second leg before this
--    module, or had a full inventory when Kupipi gave it. The base RoV 1-7 path stays open.
--
-- Upstream fix belongs in the two 2_3_4 mission scripts; drop this module once LSB has it.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_semihCipherSecondLeg')

local secondLegMissions =
{
    'scripts/missions/sandoria/2_3_4_Journey_to_Windurst2',
    'scripts/missions/bastok/2_3_4_The_Emissary_Windurst2',
}

local function needsSemihCipher(player)
    return xi.settings.main.ENABLE_TRUST_QUESTS == 1 and
        not player:hasSpell(xi.magic.spell.SEMIH_LAFIHNA) and
        not player:findItem(xi.item.CIPHER_OF_SEMIHS_ALTER_EGO)
end

-- Rank 3 is the reward for Mission 2-3. Ranks are kept per nation, so this also covers
-- players who changed nation afterwards.
local function finishedMission23(player)
    return player:getRank(xi.nation.SANDORIA) >= 3 or
        player:getRank(xi.nation.BASTOK) >= 3 or
        player:getRank(xi.nation.WINDURST) >= 3
end

m:addOverride('xi.server.onServerStart', function()
    super()

    for _, file in ipairs(secondLegMissions) do
        xi.module.modifyInteractionEntry(file, function(mission)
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
            return baseCheck(player, questVars, vars) or
                (needsSemihCipher(player) and xi.trust.hasPermit(player) and finishedMission23(player))
        end
    end)
end)

return m
