-----------------------------------
-- Reduce EXP rewards from four early map quests to 200.
-- Era rewarded no EXP. Retail rewards 2,000.
-- All four award EXP regardless of map ownership.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_mapQuestExpRewards')

local expReward = 200
local quests =
{
    'scripts/quests/sandoria/Exit_the_Gambler',
    'scripts/quests/bastok/The_Bare_Bones',
    'scripts/quests/windurst/Glyph_Hanger',
}

m:addOverride('xi.server.onServerStart', function()
    super()

    for _, filename in ipairs(quests) do
        xi.module.modifyInteractionEntry(filename, function(quest)
            quest.reward.exp = expReward
        end)
    end

    xi.module.modifyInteractionEntry('scripts/quests/bastok/A_Foremans_Best_Friend', function(quest)
        -- Use the standard reward path; giveKeyItem skips maps already owned.
        quest.reward.exp = expReward
        quest.reward.keyItem = xi.keyItem.MAP_OF_THE_GUSGEN_MINES

        -- Keep the base trade completion, without its separate reward branch.
        quest.sections[2][xi.zone.PORT_BASTOK].onEventFinish[112] = function(player, csid, option, npc)
            if quest:complete(player) then
                player:tradeComplete()
            end
        end
    end)
end)

return m
