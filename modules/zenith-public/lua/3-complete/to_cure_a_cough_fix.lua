-----------------------------------
-- To Cure a Cough: allow page 3 before accepting the quest.
-- Amaura requires DiaryPage >= 3 to start the quest, but base Diary.lua
-- can require the quest to be accepted before showing page 3.
-- Nenne sets toCureaCough to 1 after her introductory event.
-- TODO: Remove this module once the upstream diary fix is pulled.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_toCureACoughFix')

m:addOverride('xi.zones.Southern_San_dOria.npcs.Diary.onTrigger', function(player, npc)
    if
        player:getCharVar('DiaryPage') == 2 and
        player:getCharVar('toCureaCough') == 1 and
        player:getQuestStatus(xi.questLog.SANDORIA, xi.quest.id.sandoria.THE_MEDICINE_WOMAN) == xi.questStatus.QUEST_COMPLETED and
        player:getQuestStatus(xi.questLog.SANDORIA, xi.quest.id.sandoria.TO_CURE_A_COUGH) == xi.questStatus.QUEST_AVAILABLE
    then
        player:startEvent(641) -- read page 3
        return
    end

    return super(player, npc)
end)

return m
