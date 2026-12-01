-----------------------------------
-- Flyers for Regine: distribute the initial flyers in two valid stacks.
-- The base 1 + 14 distribution can give only 13 flyers with two free slots.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_flyersForRegine')

m:addOverride('xi.zones.Port_San_dOria.npcs.Regine.onEventFinish', function(player, csid, option, npc)
    if csid ~= 510 or option ~= 2 then
        return super(player, csid, option, npc)
    end

    local ID = zones[xi.zone.PORT_SAN_DORIA]

    if npcUtil.giveItem(player, { { xi.item.MAGICMART_FLYER, 12 }, { xi.item.MAGICMART_FLYER, 3 } }, { silent = true }) then
        player:messageSpecial(ID.text.ITEM_OBTAINED + 9, xi.item.MAGICMART_FLYER, 15)
        player:addQuest(xi.questLog.SANDORIA, xi.quest.id.sandoria.FLYERS_FOR_REGINE)
    else
        player:messageSpecial(ID.text.ITEM_CANNOT_BE_OBTAINED, xi.item.MAGICMART_FLYER)
    end
end)

return m
