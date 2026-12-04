-----------------------------------
-- Zenith early map quest EXP rewards.
-----------------------------------
local ffi = require('ffi')

describe('Zenith map quest EXP rewards', function()
    setup(function()
        -- Interaction entry modules are applied on server start.
        xi.server.onServerStart()
    end)

    local function readExp(player)
        player.packets:clear()
        local request = ffi.new('uint8_t[8]')
        player.packets:send(0x061, request, ffi.sizeof(request) or 0)
        for _, packet in ipairs(player.packets:getIncoming()) do
            if packet.type == 0x061 then
                return packet.data[16] + packet.data[17] * 256
            end
        end

        error('missing EXP state packet')
    end

    local function spawnPlayer(zone)
        xi.test.world:setSetting('main.EXP_RATE', 1)
        xi.test.world:setSetting('main.ENABLE_SOA', 0)
        xi.test.world:setSetting('main.ENABLE_ROV', 0)
        local player = xi.test.world:spawnPlayer({ zone = zone, level = 10 })
        player:delExp(readExp(player))
        return player
    end

    local quests =
    {
        { file = 'scripts/quests/sandoria/Exit_the_Gambler', zone = xi.zone.NORTHERN_SAN_DORIA, map = xi.keyItem.MAP_OF_KING_RANPERRES_TOMB, csid = 516, npc = 'Aurege' },
        { file = 'scripts/quests/bastok/The_Bare_Bones', zone = xi.zone.BASTOK_MARKETS, map = xi.keyItem.MAP_OF_THE_DANGRUF_WADI, csid = 258, npc = 'Degenhard', item = xi.item.BONE_CHIP },
        { file = 'scripts/quests/windurst/Glyph_Hanger', zone = xi.zone.WINDURST_WATERS, map = xi.keyItem.MAP_OF_THE_HORUTOTO_RUINS, csid = 385, npc = 'Hariga-Origa' },
        { file = 'scripts/quests/bastok/A_Foremans_Best_Friend', zone = xi.zone.PORT_BASTOK, map = xi.keyItem.MAP_OF_THE_GUSGEN_MINES, csid = 112, npc = 'Gudav', item = xi.item.DOG_COLLAR },
    }

    for _, entry in ipairs(quests) do
        for _, hasMap in ipairs({ false, true }) do
            it(entry.file .. (hasMap and ' with map' or ' without map') .. ' grants 200 EXP', function()
                local quest = require(entry.file)
                local player = spawnPlayer(entry.zone)
                player:addQuest(quest.areaId, quest.questId)
                if hasMap then
                    player:addKeyItem(entry.map)
                else
                    player:delKeyItem(entry.map)
                end

                if entry.csid == 516 then
                    quest:setVar(player, 'Stage', 1)
                    quest:setVar(player, 'Prog', 1)
                elseif entry.csid == 385 then
                    player:addKeyItem(xi.keyItem.NOTE_FROM_IPUPU)
                end

                local before = readExp(player)
                if entry.item then
                    player:addItem(entry.item)
                    player.actions:tradeNpc(entry.npc, { entry.item }, { eventId = entry.csid })
                    player.assert.no:hasItem(entry.item)
                else
                    player.entities:gotoAndTrigger(entry.npc, { eventId = entry.csid })
                end

                assert(player:hasCompletedQuest(quest.areaId, quest.questId), 'quest not completed')
                assert(player:hasKeyItem(entry.map), 'map not granted or retained')
                assert(readExp(player) == before + 200, 'incorrect EXP reward')

                if entry.csid == 385 then
                    assert(not player:hasKeyItem(xi.keyItem.NOTE_FROM_IPUPU), 'quest note not removed')
                end
            end)
        end
    end
end)
