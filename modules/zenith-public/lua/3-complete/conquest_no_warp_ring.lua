-----------------------------------
-- Conquest overseers do not sell the Warp Ring
-- LSB's overseers sell the Warp Ring for 5,000 conquest points (common item, menu option 32936 in
-- scripts/globals/conquest.lua). ZenithXI keeps it out of the game. The ZenithXI-REQ client files hide
-- the menu page that lists it at the city and embassy guards, but outpost and border guards still show
-- it, and any client can send the purchase. So the server refuses it here, takes no conquest points and
-- says why. Every other overseer item, the Emperor Band included, is still sold.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_conquestNoWarpRing')

local warpRingOption = 32936

m:addOverride('xi.conquest.overseerOnEventFinish', function(player, csid, option, guardNation, guardType, guardRegion)
    if option == warpRingOption then
        player:setLocalVar('boughtItemCP', 0)
        player:printToPlayer('The Warp Ring is not available on this server.', xi.msg.channel.SYSTEM_3)

        return
    end

    return super(player, csid, option, guardNation, guardType, guardRegion)
end)

return m
