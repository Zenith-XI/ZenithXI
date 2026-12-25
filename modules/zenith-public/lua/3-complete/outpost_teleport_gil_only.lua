-----------------------------------
-- Outpost teleports: gil only
-- Paying for an outpost teleport with conquest points was added on December 14, 2011. LSB accepts them at
-- the three city teleporters (Jeanvirgaud, Conrad, Rottata) and at every outpost vendor's teleport home.
-- ZenithXI takes gil only, at the same price as before.
--
-- The ZenithXI-REQ client files take the conquest point line out of the city teleporters' menus and text.
-- The outpost vendors still list it, and any client can send the choice, so the server does two things:
-- it reports a balance of 0 conquest points, which makes the vendor answer that the player does not have
-- enough, and it ignores a payment in conquest points that arrives anyway.
--
-- LSB's modules/era/lua/globals/conquest.lua has the same rule, but it tells players on every price check that
-- conquest points are out of era, also when they pay with gil. Do not load both.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_outpostTeleportGilOnly')

m:addOverride('xi.conquest.vendorOnTrigger', function(player, vendorRegion, vendorEvent)
    local pNation = player:getNation()
    local owner   = GetRegionOwner(vendorRegion)
    local nation  = 0
    local fee     = xi.conquest.outpostFee(player, vendorRegion)

    if owner == pNation then
        nation = 1
    elseif xi.conquest.areAllies(pNation, owner) then
        nation = 2
    end

    player:startEvent(vendorEvent, nation, fee, 0, fee / 10, 0, 0, 0, 0)
end)

m:addOverride('xi.conquest.vendorOnEventUpdate', function(player, vendorRegion)
    local fee = xi.conquest.outpostFee(player, vendorRegion)

    player:updateEvent(player:getGil(), fee, 0, fee / 10, 0)
end)

m:addOverride('xi.conquest.vendorOnEventFinish', function(player, option, vendorRegion)
    -- Option 6 pays with conquest points
    if option == 6 then
        return
    end

    super(player, option, vendorRegion)
end)

m:addOverride('xi.conquest.teleporterOnEventUpdate', function(player, csid, option, teleporterEvent)
    if csid ~= teleporterEvent then
        return
    end

    local region = option - 1073741829
    local fee    = xi.conquest.outpostFee(player, region)

    player:updateEvent(player:getGil(), fee, 0, fee / 10, 0)
end)

m:addOverride('xi.conquest.teleporterOnEventFinish', function(player, csid, option, teleporterEvent)
    -- Options 1029-1047 pay with conquest points
    if csid == teleporterEvent and option >= 1029 and option <= 1047 then
        return
    end

    super(player, csid, option, teleporterEvent)
end)

return m
