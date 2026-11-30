-----------------------------------
-- Conquest overseer stock: no Warp Ring, ciphers only during the Alter Ego Extravaganza
-- LSB's overseers sell the Warp Ring for 5,000 conquest points (common item, menu option 32936 in
-- scripts/globals/conquest.lua). ZenithXI keeps it out of the game. The ZenithXI-REQ client files drop
-- it from the city and embassy guards' menus, but outpost and border guards still list it, and any
-- client can send the purchase. So the server refuses it, takes no conquest points and says why.
--
-- The four alter ego ciphers on the same menu page are an Alter Ego Extravaganza item. The guard event
-- lists each one only while the server reports its campaign (getArg1 sends
-- xi.extravaganza.campaignActive() * 20 in bits 16 and up): Summer/New Year lists Tenzen and Kukki,
-- Spring/Autumn lists Rahal and Makki. LSB still sells them at any time, so the server now applies the
-- same rule. Every other overseer item, the Emperor Band included, is still sold.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_conquestOverseerStock')

local warpRingOption = 32936

-- Menu option of each cipher, and the campaign that lists it.
local cipherCampaign =
{
    [32937] = xi.extravaganza.campaign.SUMMER_NY,   -- Cipher: Tenzen
    [32938] = xi.extravaganza.campaign.SPRING_FALL, -- Cipher: Rahal
    [32939] = xi.extravaganza.campaign.SUMMER_NY,   -- Cipher: Kukki
    [32942] = xi.extravaganza.campaign.SPRING_FALL, -- Cipher: Makki
}

local function refuse(player, text)
    player:setLocalVar('boughtItemCP', 0)
    player:printToPlayer(text, xi.msg.channel.SYSTEM_3)
end

m:addOverride('xi.conquest.overseerOnEventFinish', function(player, csid, option, guardNation, guardType, guardRegion)
    if option == warpRingOption then
        refuse(player, 'The Warp Ring is not available on this server.')

        return
    end

    local campaign = cipherCampaign[option]

    -- BOTH (3) shares a bit with each campaign
    if campaign and bit.band(xi.extravaganza.campaignActive(), campaign) == 0 then
        refuse(player, 'This cipher is only sold during the Alter Ego Extravaganza.')

        return
    end

    return super(player, csid, option, guardNation, guardType, guardRegion)
end)

return m
