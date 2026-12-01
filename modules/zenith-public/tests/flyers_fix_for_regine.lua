-- ZenithXI Flyers for Regine initial flyer distribution.
-- The two-slot case regresses with the base 1 + 14 distribution.

describe('Zenith Flyers for Regine', function()
    ---@type CClientEntityPair
    local player
    local questLog = xi.questLog.SANDORIA
    local questId  = xi.quest.id.sandoria.FLYERS_FOR_REGINE
    local flyer    = xi.item.MAGICMART_FLYER

    local function acceptQuest()
        local entity = GetPlayerByID(player:getID())
        xi.zones.Port_San_dOria.npcs.Regine.onEventFinish(entity, 510, 2, nil)
    end

    local function leaveFreeSlots(slots)
        player:changeContainerSize(xi.inv.INVENTORY, slots - player:getFreeSlotsCount())
        assert(player:getFreeSlotsCount() == slots, 'unexpected number of free inventory slots')
    end

    local function assertAccepted()
        assert(player:getItemCount(flyer) == 15, 'expected all 15 flyers')
        assert(player:getQuestStatus(questLog, questId) == xi.questStatus.QUEST_ACCEPTED, 'quest did not start')
    end

    local function assertAvailable()
        assert(player:getItemCount(flyer) == 0, 'received flyers with insufficient inventory space')
        assert(player:getQuestStatus(questLog, questId) == xi.questStatus.QUEST_AVAILABLE, 'quest started with insufficient inventory space')
    end

    before_each(function()
        player = xi.test.world:spawnPlayer({ zone = xi.zone.PORT_SAN_DORIA })
        assertAvailable()
    end)

    it('gives all 15 flyers with ample inventory space', function()
        assert(player:getFreeSlotsCount() >= 3, 'precondition: expected at least three free slots')
        acceptQuest()
        assertAccepted()
    end)

    it('gives all 15 flyers with exactly two free inventory slots', function()
        leaveFreeSlots(2)
        acceptQuest()
        assertAccepted()
    end)

    it('does not start the quest with one free inventory slot', function()
        leaveFreeSlots(1)
        acceptQuest()
        assertAvailable()
    end)

    it('does not start the quest with a full inventory', function()
        leaveFreeSlots(0)
        acceptQuest()
        assertAvailable()
    end)

    it('allows acceptance after freeing inventory space', function()
        leaveFreeSlots(1)
        acceptQuest()
        assertAvailable()

        leaveFreeSlots(2)
        acceptQuest()
        assertAccepted()
    end)
end)
