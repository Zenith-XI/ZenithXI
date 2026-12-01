-- ZenithXI Cipher: Semih on the second Windurst leg of Mission 2-3
-- (modules/zenith-public/lua/3-complete/semih_cipher_second_leg.lua, support ticket #134).
--
-- LSB gives Cipher: Semih only when Windurst is the first embassy of San d'Oria / Bastok 2-3.
-- The module also gives it at Kupipi's Dark Key event (242) on the Windurst-second leg, and lets
-- any player who finished Mission 2-3 (rank 3+) collect it from Kupipi (the Trust_Semih fallback,
-- which LSB opens only after RoV 1-7).

local cipher = xi.item.CIPHER_OF_SEMIHS_ALTER_EGO

-- Heaven's Tower has two Kupipi entries (data/zones/Heavens_Tower/npcs.yaml): 17768466 is
-- cutscene_only and hidden, 17768467 is the one players talk to.
local talkingKupipi = 17768467

local secondLegs =
{
    { name = 'San d\'Oria', nation = xi.nation.SANDORIA, logId = xi.mission.log_id.SANDORIA, missionId = xi.mission.id.sandoria.JOURNEY_TO_WINDURST2 },
    { name = 'Bastok',      nation = xi.nation.BASTOK,   logId = xi.mission.log_id.BASTOK,   missionId = xi.mission.id.bastok.THE_EMISSARY_WINDURST2     },
}

local nations =
{
    { name = 'San d\'Oria', nation = xi.nation.SANDORIA },
    { name = 'Bastok',      nation = xi.nation.BASTOK   },
    { name = 'Windurst',    nation = xi.nation.WINDURST },
}

describe('Zenith Cipher: Semih on the second Windurst leg', function()
    ---@type CClientEntityPair
    local player

    local function spawnNational(nation, rank)
        player = xi.test.world:spawnPlayer()
        player:setNation(nation)
        player:setRank(rank)

        -- The SOA opener cutscene would take the first trigger in a city
        player:addMission(xi.mission.log_id.SOA, xi.mission.id.soa.RUMORS_FROM_THE_WEST)
        local soaStatus = player:getMissionStatus(xi.mission.log_id.SOA)
        soaStatus = utils.mask.setBit(soaStatus, 0, true)
        soaStatus = utils.mask.setBit(soaStatus, 1, true)
        player:setMissionStatus(xi.mission.log_id.SOA, soaStatus)
        player:completeMission(xi.mission.log_id.SOA, xi.mission.id.soa.RUMORS_FROM_THE_WEST)
    end

    local function talkToKupipi()
        player:gotoZone(xi.zone.HEAVENS_TOWER)
        player.entities:gotoAndTrigger(talkingKupipi)
    end

    before_each(function()
        xi.test.world:setSetting('main.ENABLE_TRUST_QUESTS', 1)
    end)

    for _, leg in ipairs(secondLegs) do
        it(string.format('gives the cipher at Kupipi\'s Dark Key event for %s', leg.name), function()
            spawnNational(leg.nation, 2)
            player:addMission(leg.logId, leg.missionId)
            player:setMissionStatus(leg.logId, 7)

            player:gotoZone(xi.zone.HEAVENS_TOWER)
            player.entities:gotoAndTrigger(talkingKupipi, { eventId = 242 })

            player.assert:hasKI(xi.keyItem.DARK_KEY)
            assert(player:hasItem(cipher), string.format('%s Windurst-second leg: Kupipi\'s event 242 did not give Cipher: Semih', leg.name))
        end)
    end

    for _, entry in ipairs(nations) do
        it(string.format('lets a rank 3 %s player without the cipher collect it from Kupipi', entry.name), function()
            spawnNational(entry.nation, 3)
            player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)

            talkToKupipi()

            assert(player:hasItem(cipher), string.format('rank 3 %s player got no Cipher: Semih from Kupipi', entry.name))
        end)
    end

    -- Controls: these pass with or without the module.
    it('does not give a second cipher to a player who already learned Semih', function()
        spawnNational(xi.nation.SANDORIA, 2)
        player:addSpell(xi.magic.spell.SEMIH_LAFIHNA)
        player:addMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.JOURNEY_TO_WINDURST2)
        player:setMissionStatus(xi.mission.log_id.SANDORIA, 7)

        player:gotoZone(xi.zone.HEAVENS_TOWER)
        player.entities:gotoAndTrigger(talkingKupipi, { eventId = 242 })

        assert(not player:hasItem(cipher), 'a player who already knows Semih got Cipher: Semih again')
    end)

    it('does not open the Kupipi fallback below rank 3 without RoV 1-7', function()
        spawnNational(xi.nation.BASTOK, 2)
        player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)

        talkToKupipi()

        assert(not player:hasItem(cipher), 'a rank 2 player who has not finished Mission 2-3 or RoV 1-7 got Cipher: Semih')
    end)

    it('keeps the base RoV 1-7 path open below rank 3', function()
        spawnNational(xi.nation.BASTOK, 2)
        player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)
        player:addMission(xi.mission.log_id.ROV, xi.mission.id.rov.THE_PATH_UNTRAVELED)
        player:completeMission(xi.mission.log_id.ROV, xi.mission.id.rov.THE_PATH_UNTRAVELED)
        assert(player:hasCompletedMission(xi.mission.log_id.ROV, xi.mission.id.rov.THE_PATH_UNTRAVELED), 'precondition: RoV 1-7 is complete')

        talkToKupipi()

        assert(player:hasItem(cipher), 'a rank 2 player who finished RoV 1-7 got no Cipher: Semih from Kupipi')
    end)
end)
