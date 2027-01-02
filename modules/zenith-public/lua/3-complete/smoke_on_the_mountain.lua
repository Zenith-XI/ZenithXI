-----------------------------------
-- Smoke on the Mountain
-- Restores the original one Vana'diel day cooking time (57 minutes and 36 seconds).
-- Based on LSB's era/lua/zones/south_gustaberg/npcs/qm2.lua, without the expansion condition.
-- The June 7, 2016 update shortened the wait to one Earth minute.
-- Source: https://wiki.ffo.jp/html/8848.html
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_smokeOnTheMountain')

m:addOverride('xi.zones.South_Gustaberg.npcs.qm2.onTrade', function(player, npc, trade)
    local hadCook = player:getCharVar('SouthGustabergCampfire') ~= 0
    local result  = super(player, npc, trade)

    if not hadCook and player:getCharVar('SouthGustabergCampfire') ~= 0 then
        player:setCharVar('SouthGustabergCampfire', GetSystemTime() + xi.vanaTime.DAY)
    end

    return result
end)

return m
