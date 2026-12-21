-- ZenithXI glamour rules for Style Lock (modules/zenith-public/git-patches/135-GlamourStyleLock.patch).
--
-- A Style Lock Set (0x053 mode 3) only takes an item when the current main job can wear it and any of the
-- character's jobs reaches its level (LSB takes any job that can wear it at its level). A style item that
-- leaves every bag but the recycle bin stops showing, and other players see a new style at once.
-- The H2H main-slot check reads the entry's slot instead of its place in the list.
-- Models: Gallant Surcoat body 76, Evoker's Doublet body 92, Bronze Harness body 15, Leather Vest body 1,
-- Cesti 126, Cat Baghnakhs 140.

describe('Zenith glamour style lock', function()
    ---@type CClientEntityPair
    local player

    local styleSet       = 3
    local emptyBody      = 0x2000
    local harnessBody    = 0x2000 + 15
    local surcoatBody    = 0x2000 + 76
    local doubletBody    = 0x2000 + 92
    local vestBody       = 0x2000 + 1
    local baghnakhsMain  = 0x6000 + 140
    local baghnakhsSub   = 0x7000 + 0x1000 + 140
    local lookUpdate     = 0x10 -- UPDATE_LOOK in the 0x00D update mask

    -- The last appearance update (0x051) the player received, or nil
    local function lastLook(pair)
        local look = nil
        for _, pkt in ipairs(pair.packets:getIncoming()) do
            if pkt.type == 0x051 then
                look = pkt
            end
        end

        return look
    end

    local function modelAt(pkt, offset)
        return pkt.data[offset] + pkt.data[offset + 1] * 256
    end

    local function bodyOf(pkt)
        return modelAt(pkt, 8)
    end

    -- Stored level per job; the last entry is left as the main job
    local function setJobLevels(levels)
        for _, entry in ipairs(levels) do
            player:changeJob(entry[1])
            player:setLevel(entry[2])
        end
    end

    local function slotOf(itemId)
        local item = player:findItem(itemId, xi.inv.INVENTORY)
        assert(item, string.format('precondition: item %d is not in the inventory', itemId))

        return item:getSlotID()
    end

    -- Wear a Bronze Harness, own the style item and lock its look on the body
    local function lockBody(styleItem, styleBody)
        setJobLevels({ { xi.job.PLD, 75 } })
        player:addItem(xi.item.BRONZE_HARNESS)
        player:equipItem(xi.item.BRONZE_HARNESS)
        assert(player:getEquipID(xi.slot.BODY) == xi.item.BRONZE_HARNESS, 'precondition: Bronze Harness not equipped')
        player:addItem(styleItem)
        player.packets:clear()

        player.actions:setLockstyle(styleSet, { { itemId = styleItem, slot = xi.slot.BODY } })

        local look = assert(lastLook(player), 'precondition: no appearance update after the style lock')
        assert(bodyOf(look) == styleBody, string.format('precondition: expected the style body 0x%04X, got 0x%04X', styleBody, bodyOf(look)))
        player.packets:clear()
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ job = xi.job.PLD, level = 75 })
    end)

    describe('job rule', function()
        it('refuses a body only another job can wear, even when that job is high enough', function()
            setJobLevels({ { xi.job.SMN, 75 }, { xi.job.PLD, 75 } })
            player:addItem(xi.item.EVOKERS_DOUBLET)
            player.packets:clear()

            player.actions:setLockstyle(styleSet, { { itemId = xi.item.EVOKERS_DOUBLET, slot = xi.slot.BODY } })

            local look = assert(lastLook(player), 'no appearance update after the style lock')
            assert(bodyOf(look) ~= doubletBody, 'a PLD took the look of the SMN-only Evoker\'s Doublet')
            assert(bodyOf(look) == emptyBody, string.format('expected the refused body 0x%04X, got 0x%04X', emptyBody, bodyOf(look)))

            local refused = false
            for _, pkt in ipairs(player.packets:getIncoming()) do
                if pkt.type == 0x11C then
                    refused = true
                end
            end

            assert(refused, 'the refused item was not reported in 0x11C')
        end)

        it('takes a PLD body above the PLD level when another job reaches it', function()
            setJobLevels({ { xi.job.WAR, 60 }, { xi.job.PLD, 20 } })
            player:addItem(xi.item.GALLANT_SURCOAT)
            player.packets:clear()

            player.actions:setLockstyle(styleSet, { { itemId = xi.item.GALLANT_SURCOAT, slot = xi.slot.BODY } })

            local look = assert(lastLook(player), 'no appearance update after the style lock')
            assert(bodyOf(look) == surcoatBody, string.format('a Lv20 PLD with WAR 60 should take the Lv60 surcoat 0x%04X, got 0x%04X', surcoatBody, bodyOf(look)))
        end)

        -- Control: LSB refuses this too
        it('refuses a PLD body when no job reaches its level', function()
            setJobLevels({ { xi.job.WAR, 59 }, { xi.job.PLD, 20 } })
            player:addItem(xi.item.GALLANT_SURCOAT)
            player.packets:clear()

            player.actions:setLockstyle(styleSet, { { itemId = xi.item.GALLANT_SURCOAT, slot = xi.slot.BODY } })

            local look = assert(lastLook(player), 'no appearance update after the style lock')
            assert(bodyOf(look) == emptyBody, string.format('no job reaches Lv60, expected 0x%04X, got 0x%04X', emptyBody, bodyOf(look)))
        end)

        -- Control: LSB counts the Mog Safe too
        it('counts an item kept in the Mog Safe', function()
            player:gotoZone(xi.zone.BASTOK_MARKETS)
            if player:isInEvent() then
                player.events:finish()
            end

            player:gotoMogHouse(xi.zone.BASTOK_MINES)
            if player:isInEvent() then
                player.events:finish()
            end

            player:addItem(xi.item.GALLANT_SURCOAT)
            player.actions:moveItem(xi.inv.INVENTORY, slotOf(xi.item.GALLANT_SURCOAT), xi.inv.MOG_SAFE, 1)
            assert(player:findItem(xi.item.GALLANT_SURCOAT, xi.inv.MOG_SAFE), 'precondition: the surcoat did not reach the Mog Safe')
            assert(not player:findItem(xi.item.GALLANT_SURCOAT, xi.inv.INVENTORY), 'precondition: the surcoat is still in the inventory')
            player.packets:clear()

            player.actions:setLockstyle(styleSet, { { itemId = xi.item.GALLANT_SURCOAT, slot = xi.slot.BODY } })

            local look = assert(lastLook(player), 'no appearance update after the style lock')
            assert(bodyOf(look) == surcoatBody, string.format('a surcoat in the Mog Safe should count, expected 0x%04X, got 0x%04X', surcoatBody, bodyOf(look)))
        end)
    end)

    describe('ownership', function()
        it('drops the style of an item thrown into the recycle bin', function()
            xi.test.world:setSetting('map.ENABLE_ITEM_RECYCLE_BIN', true)
            lockBody(xi.item.GALLANT_SURCOAT, surcoatBody)

            player.actions:dropItem(xi.inv.INVENTORY, slotOf(xi.item.GALLANT_SURCOAT), 1)
            assert(player:findItem(xi.item.GALLANT_SURCOAT, xi.inv.RECYCLE_BIN), 'precondition: the surcoat is not in the recycle bin')

            local look = assert(lastLook(player), 'no appearance update after the style item went to the recycle bin')
            assert(bodyOf(look) == harnessBody, string.format('expected the worn harness 0x%04X, got 0x%04X', harnessBody, bodyOf(look)))
        end)

        it('drops the style of an item thrown away with the recycle bin off', function()
            xi.test.world:setSetting('map.ENABLE_ITEM_RECYCLE_BIN', false)
            lockBody(xi.item.GALLANT_SURCOAT, surcoatBody)

            player.actions:dropItem(xi.inv.INVENTORY, slotOf(xi.item.GALLANT_SURCOAT), 1)
            assert(not player:hasItem(xi.item.GALLANT_SURCOAT), 'precondition: the surcoat was not thrown away')

            local look = assert(lastLook(player), 'no appearance update after the style item was thrown away')
            assert(bodyOf(look) == harnessBody, string.format('expected the worn harness 0x%04X, got 0x%04X', harnessBody, bodyOf(look)))
        end)

        -- the surcoat is Rare/Ex, so this case styles the tradeable Leather Vest
        it('drops the style of an item traded away', function()
            lockBody(xi.item.LEATHER_VEST, vestBody)

            local buyer = xi.test.world:spawnPlayer({ job = xi.job.PLD, level = 75 })
            buyer:setPos(player:getXPos(), player:getYPos(), player:getZPos())

            player.actions:tradeRequest(buyer)
            buyer.actions:tradeAccept()
            player.actions:tradeOffer(1, slotOf(xi.item.LEATHER_VEST), xi.item.LEATHER_VEST, 1)
            player.actions:tradeMake()
            buyer.actions:tradeMake()
            assert(buyer:hasItem(xi.item.LEATHER_VEST), 'precondition: the trade did not go through')

            local look = assert(lastLook(player), 'no appearance update after the style item was traded away')
            assert(bodyOf(look) == harnessBody, string.format('expected the worn harness 0x%04X, got 0x%04X', harnessBody, bodyOf(look)))
        end)

        -- Control: a move between the character's own bags never switched a style off
        it('keeps the style of an item moved to the wardrobe', function()
            lockBody(xi.item.GALLANT_SURCOAT, surcoatBody)

            player.actions:moveItem(xi.inv.INVENTORY, slotOf(xi.item.GALLANT_SURCOAT), xi.inv.WARDROBE, 1)
            assert(player:findItem(xi.item.GALLANT_SURCOAT, xi.inv.WARDROBE), 'precondition: the surcoat did not reach the wardrobe')

            -- throwing something else away runs the ownership check, which must still find the surcoat
            player:addItem(xi.item.LEATHER_VEST)
            player.actions:dropItem(xi.inv.INVENTORY, slotOf(xi.item.LEATHER_VEST), 1)

            for _, pkt in ipairs(player.packets:getIncoming()) do
                if pkt.type == 0x051 then
                    assert(bodyOf(pkt) == surcoatBody, string.format('the style switched off after a bag move, body 0x%04X', bodyOf(pkt)))
                end
            end
        end)
    end)

    describe('appearance', function()
        it('shows the new style to other players at once', function()
            -- A field zone, where the two players spawn for each other
            player        = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.PLD, level = 75 })
            local watcher = xi.test.world:spawnPlayer({ zone = xi.zone.WEST_RONFAURE, job = xi.job.PLD, level = 75 })
            player:addItem(xi.item.GALLANT_SURCOAT)

            local function sawLookUpdate()
                for _, packet in ipairs(watcher.network:received()) do
                    if
                        packet.type == 0x00D and
                        packet.entityId == player:getID() and
                        bit.band(packet.updateMask, lookUpdate) ~= 0
                    then
                        return true
                    end
                end

                return false
            end

            -- a position update is what makes the zone spawn nearby players for the client
            watcher.actions:move(player:getXPos(), player:getYPos(), player:getZPos())
            xi.test.world:skipTime(1)
            watcher.network:drain()
            assert(sawLookUpdate(), 'precondition: the other player never saw the player spawn')
            watcher.network:clearReceived()

            player.actions:setLockstyle(styleSet, { { itemId = xi.item.GALLANT_SURCOAT, slot = xi.slot.BODY } })
            xi.test.world:skipTime(1)
            watcher.network:drain()

            assert(sawLookUpdate(), 'the other player got no character update with the look bit after the style lock')
        end)

        it('reads hand-to-hand from the main slot entry, wherever it sits in the list', function()
            setJobLevels({ { xi.job.MNK, 75 } })
            player:addItem(xi.item.CESTI)
            player:equipItem(xi.item.CESTI)
            assert(player:getEquipID(xi.slot.MAIN) == xi.item.CESTI, 'precondition: Cesti not equipped')
            player:addItem(xi.item.CAT_BAGHNAKHS)
            player:addItem(xi.item.BRONZE_HARNESS)
            player.packets:clear()

            player.actions:setLockstyle(styleSet,
                {
                    { itemId = xi.item.BRONZE_HARNESS, slot = xi.slot.BODY },
                    { itemId = xi.item.CAT_BAGHNAKHS,  slot = xi.slot.MAIN },
                })

            local look = assert(lastLook(player), 'no appearance update after the style lock')
            assert(modelAt(look, 16) == baghnakhsMain, string.format('precondition: expected main 0x%04X, got 0x%04X', baghnakhsMain, modelAt(look, 16)))
            assert(modelAt(look, 18) == baghnakhsSub, string.format('expected the off-hand of the styled baghnakhs 0x%04X, got 0x%04X', baghnakhsSub, modelAt(look, 18)))
        end)
    end)
end)
