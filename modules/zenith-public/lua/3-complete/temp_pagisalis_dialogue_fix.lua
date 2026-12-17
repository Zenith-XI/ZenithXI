-----------------------------------
-- NPC Pagisalis / quest Undying Flames
-- This fix will be deleted when it is implemented upstream.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_temp_pagisalis_dialogue_fix')

m:addOverride('xi.zones.Northern_San_dOria.npcs.Pagisalis.onTrade', function(player, npc, trade)
    if
        player:getQuestStatus(xi.questLog.SANDORIA, xi.quest.id.sandoria.UNDYING_FLAMES) == xi.questStatus.QUEST_ACCEPTED and
        not (trade:hasItemQty(xi.item.LUMP_OF_BEESWAX, 2) and trade:getItemCount() == 2)
    then
        player:startEvent(564)
        return
    end

    super(player, npc, trade)
end)

m:addOverride('xi.zones.Northern_San_dOria.npcs.Pagisalis.onTrigger', function(player, npc)
    local undyingFlames = player:getQuestStatus(xi.questLog.SANDORIA, xi.quest.id.sandoria.UNDYING_FLAMES)

    if undyingFlames == xi.questStatus.QUEST_AVAILABLE then
        player:startEvent(562)
    elseif undyingFlames == xi.questStatus.QUEST_ACCEPTED then
        player:startEvent(565)
    elseif undyingFlames == xi.questStatus.QUEST_COMPLETED then
        player:startEvent(566)
    end
end)

return m
