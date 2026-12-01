-- ZenithXI Cipher: Semih on the second Windurst leg of Mission 2-3
-- (modules/zenith-public/lua/3-complete/semih_cipher_second_leg.lua, support ticket #134).
--
-- LSB gives Cipher: Semih only when Windurst is the first embassy of San d'Oria / Bastok 2-3.
-- The module also gives it at Kupipi's Dark Key event (242) on the Windurst-second leg, and lets
-- players who already finished that leg collect it from Kupipi (the Trust_Semih fallback).

local cipher = xi.item.CIPHER_OF_SEMIHS_ALTER_EGO

-- Heaven's Tower has two Kupipi entries (data/zones/Heavens_Tower/npcs.yaml): 17768466 is
-- cutscene_only and hidden, 17768467 is the one players talk to.
local talkingKupipi = 17768467

local secondLegs =
{
    { name = 'San d\'Oria', nation = xi.nation.SANDORIA, logId = xi.mission.log_id.SANDORIA, missionId = xi.mission.id.sandoria.JOURNEY_TO_WINDURST2 },
    { name = 'Bastok',      nation = xi.nation.BASTOK,   logId = xi.mission.log_id.BASTOK,   missionId = xi.mission.id.bastok.THE_EMISSARY_WINDURST2     },
}

describe('Zenith Cipher: Semih on the second Windurst leg', function()
    ---@type CClientEntityPair
    local player

    local function spawnNational(nation)
        player = xi.test.world:spawnPlayer()
        player:setNation(nation)
        player:setRank(2)

        -- The SOA opener cutscene would take the first trigger in a city
        player:addMission(xi.mission.log_id.SOA, xi.mission.id.soa.RUMORS_FROM_THE_WEST)
        local soaStatus = player:getMissionStatus(xi.mission.log_id.SOA)
        soaStatus = utils.mask.setBit(soaStatus, 0, true)
        soaStatus = utils.mask.setBit(soaStatus, 1, true)
        player:setMissionStatus(xi.mission.log_id.SOA, soaStatus)
        player:completeMission(xi.mission.log_id.SOA, xi.mission.id.soa.RUMORS_FROM_THE_WEST)
    end

    before_each(function()
        xi.test.world:setSetting('main.ENABLE_TRUST_QUESTS', 1)
    end)

    for _, leg in ipairs(secondLegs) do
        it(string.format('gives the cipher at Kupipi\'s Dark Key event for %s', leg.name), function()
            spawnNational(leg.nation)
            player:addMission(leg.logId, leg.missionId)
            player:setMissionStatus(leg.logId, 7)

            player:gotoZone(xi.zone.HEAVENS_TOWER)
            player.entities:gotoAndTrigger(talkingKupipi, { eventId = 242 })

            player.assert:hasKI(xi.keyItem.DARK_KEY)
            assert(player:hasItem(cipher), string.format('%s Windurst-second leg: Kupipi\'s event 242 did not give Cipher: Semih', leg.name))
        end)

        it(string.format('lets a %s player who finished that leg collect the cipher from Kupipi', leg.name), function()
            spawnNational(leg.nation)
            player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)
            player:addMission(leg.logId, leg.missionId)
            player:completeMission(leg.logId, leg.missionId)
            assert(player:hasCompletedMission(leg.logId, leg.missionId), 'precondition: the second Windurst leg is complete')

            player:gotoZone(xi.zone.HEAVENS_TOWER)
            player.entities:gotoAndTrigger(talkingKupipi)

            assert(player:hasItem(cipher), string.format('%s player who finished the Windurst-second leg got no Cipher: Semih from Kupipi', leg.name))
        end)
    end

    it('does not give a second cipher to a player who already learned Semih', function()
        -- Control: passes with or without the module
        spawnNational(xi.nation.SANDORIA)
        player:addSpell(xi.magic.spell.SEMIH_LAFIHNA)
        player:addMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.JOURNEY_TO_WINDURST2)
        player:setMissionStatus(xi.mission.log_id.SANDORIA, 7)

        player:gotoZone(xi.zone.HEAVENS_TOWER)
        player.entities:gotoAndTrigger(talkingKupipi, { eventId = 242 })

        assert(not player:hasItem(cipher), 'a player who already knows Semih got Cipher: Semih again')
    end)
end)
