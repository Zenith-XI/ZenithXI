-- Garrison improvements: grants outpost warps on victory

local m = Module:new('b_garrison_improvements')

-- Set regular Garrison enemies before the upstream confrontation effect and EXP suppression.
-- Bosses and allied NPCs retain their own levels.
m:addOverride('xi.garrison.addLevelCap', function(entity, definedCap)
    if entity:getObjType() == xi.objType.MOB then
        local zone = entity:getZone()
        local zoneData = xi.garrison.zoneData[zone:getID()]
        if zoneData then
            for _, boss in ipairs(zone:queryEntitiesByName(zoneData.mobBoss)) do
                if boss:getObjType() == xi.objType.MOB then
                    local bossID = boss:getID()
                    local mobID = entity:getID()
                    if mobID >= bossID - 8 and mobID < bossID then
                        local cap = definedCap == 99 and xi.settings.main.MAX_LEVEL or definedCap
                        entity:setMobLevel(math.randomInt(cap + 3, cap + 5))
                    end

                    break
                end
            end
        end
    end

    super(entity, definedCap)
end)

-- Override the gil payout function to also grant outpost warps
m:addOverride('xi.garrison.handleGilPayout', function(levelCap, players, survivors)
    if #players == 0 or survivors <= 0 then
        return
    end

    super(levelCap, players, survivors)

    -- Then add our custom outpost warp logic
    local zone = players[1]:getZone()
    local region = zone:getRegionID()
    -- User-friendly region names mapping (matching outpost teleporter display)
    local regionNames = {
        [xi.region.RONFAURE]         = 'The Ronfaure Region',
        [xi.region.ZULKHEIM]         = 'The Zulkheim Region',
        [xi.region.NORVALLEN]        = 'The Norvallen Region',
        [xi.region.GUSTABERG]        = 'The Gustaberg Region',
        [xi.region.DERFLAND]         = 'The Derfland Region',
        [xi.region.SARUTABARUTA]     = 'The Sarutabaruta Region',
        [xi.region.KOLSHUSHU]        = 'The Kolshushu Region',
        [xi.region.ARAGONEU]         = 'The Aragoneu Region',
        [xi.region.FAUREGANDI]       = 'The Fauregandi Region',
        [xi.region.VALDEAUNIA]       = 'The Valdeaunia Region',
        [xi.region.QUFIM_ISLAND]     = 'The Qufim Island Region',
        [xi.region.LITELOR]          = 'The Li\'Telor Region',
        [xi.region.KUZOTZ]           = 'The Kuzotz Region',
        [xi.region.VOLLBOW]          = 'The Vollbow Region',
        [xi.region.ELSHIMO_LOWLANDS] = 'The Elshimo Lowlands Region',
        [xi.region.ELSHIMO_UPLANDS]  = 'The Elshimo Uplands Region',
        [xi.region.TULIA]            = 'The Tu\'Lia Region',
        [xi.region.MOVALPOLOS]       = 'The Movalpolos Region',
        [xi.region.TAVNAZIAN_ARCHIPELAGO] = 'The Tavnazian Archipelago Region',
    }

    local regionName = regionNames[region] or 'This zone\'s region'
    local teleportBit = region + 5
    -- Grant outpost warp to each player
    for _, player in ipairs(players) do
        local nation = player:getNation()
        -- Check if player already has the outpost teleport for this region
        if not player:hasTeleport(nation, teleportBit) then
            player:addTeleport(nation, teleportBit)
            player:printToPlayer(fmt('You have unlocked the outpost warp for {}!', regionName), xi.msg.channel.SYSTEM_3)
        end
    end
end)

return m
