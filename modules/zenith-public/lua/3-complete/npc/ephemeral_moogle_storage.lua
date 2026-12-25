-----------------------------------
-- Disable crystal deposits if the Ephemeral Moogle storage limit patch is missing.
-- Withdrawals remain available.
-- Requires 131-EphemeralMoogleStorageLimit.patch.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_ephemeralMoogleStorage')

local function storageLimitVerified()
    return type(xi.crafting.getEphemeralMoogleStorageLimit) == 'function' and
        xi.crafting.getEphemeralMoogleStorageLimit() == 144
end

m:addOverride('xi.crafting.ephemeralMoogleOnTrade', function(player, npc, trade)
    if not storageLimitVerified() then
        player:printToPlayer('Crystal deposits are temporarily unavailable.', xi.msg.channel.SYSTEM_3)
        return
    end

    super(player, npc, trade)
end)

m:addOverride('xi.crafting.ephemeralMoogleOnEventUpdate', function(player, csid, option, npc)
    if not storageLimitVerified() then
        return
    end

    super(player, csid, option, npc)
end)

return m
