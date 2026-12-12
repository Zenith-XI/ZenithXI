-----------------------------------
-- The Vicasque's Sermon
-- This fix will be deleted when it is implemented upstream.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_temp_vicasques_sermon_fix')

m:addOverride('xi.server.onServerStart', function()
    super()

    xi.module.modifyInteractionEntry('scripts/quests/sandoria/The_Vicasques_Sermon', function(quest)
        quest.sections[1].check = function(player, status, vars)
            return status == xi.questStatus.QUEST_AVAILABLE and
                player:getFameLevel(xi.fameArea.SANDORIA) >= 2 and
                player:hasCompletedQuest(xi.questLog.SANDORIA, xi.quest.id.sandoria.WATERS_OF_THE_CHEVAL)
        end
    end)
end)

return m
