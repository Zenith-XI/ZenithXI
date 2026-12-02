-----------------------------------
-- Mission 2-3 trust ciphers: Semih and Halver (support ticket #134)
-- Kupipi gives Cipher: Semih and Halver gives Cipher: Halver during Mission 2-3 for any nation
-- (BG-Wiki, Cipher: Semih / Cipher: Halver). The only other source is the Trust_Semih /
-- Trust_Halver fallback, which needs Rhapsodies of Vana'diel 1-7, and RoV is not available on
-- ZenithXI.
--
-- 1. Base never gives Cipher: Semih on the Windurst-second leg of San d'Oria and Bastok 2-3
--    (2_3_4 for both nations). Kupipi's Dark Key event (242) there now gives it, with the same
--    conditions the Windurst-first leg uses.
-- 2. When the inventory is full at the cipher event, the mission still moves on and the cipher
--    is lost. The Trust_Semih and Trust_Halver fallbacks (talk to Kupipi / Halver) now also open
--    for any player who has finished Mission 2-3 (rank 3 or higher in any nation), has a trust
--    permit, and has neither the spell nor the cipher. The base RoV 1-7 check stays in front.
--
-- Point 1 belongs upstream in the two 2_3_4 mission scripts. Point 2 is a ZenithXI repair while
-- RoV is unavailable.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_mission23TrustCiphers')

local secondLegMissions =
{
    'scripts/missions/sandoria/2_3_4_Journey_to_Windurst2',
    'scripts/missions/bastok/2_3_4_The_Emissary_Windurst2',
}

local function needsCipher(player, spellId, itemId)
    return xi.settings.main.ENABLE_TRUST_QUESTS == 1 and
        not player:hasSpell(spellId) and
        not player:findItem(itemId)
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

                if needsCipher(player, xi.magic.spell.SEMIH_LAFIHNA, xi.item.CIPHER_OF_SEMIHS_ALTER_EGO) then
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
                (
                    needsCipher(player, xi.magic.spell.SEMIH_LAFIHNA, xi.item.CIPHER_OF_SEMIHS_ALTER_EGO) and
                    xi.trust.hasPermit(player) and
                    finishedMission23(player)
                )
        end
    end)

    xi.module.modifyInteractionEntry('scripts/quests/hiddenQuests/Trust_Halver', function(quest)
        local baseCheck = quest.sections[1].check

        quest.sections[1].check = function(player, questVars, vars)
            return baseCheck(player, questVars, vars) or
                (
                    needsCipher(player, xi.magic.spell.HALVER, xi.item.CIPHER_OF_HALVERS_ALTER_EGO) and
                    xi.trust.hasPermit(player) and
                    finishedMission23(player)
                )
        end
    end)
end)

return m
