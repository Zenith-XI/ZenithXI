-- ZenithXI Mission 2-3 trust ciphers, Semih and Halver
-- (modules/zenith-public/lua/3-complete/mission23_trust_ciphers.lua, support ticket #134).
--
-- LSB gives Cipher: Semih only when Windurst is the first embassy of San d'Oria / Bastok 2-3; the
-- module also gives it at Kupipi's Dark Key event (242) on the Windurst-second leg. A cipher lost to
-- a full inventory can only come back through RoV 1-7 in LSB; the module lets any player who
-- finished Mission 2-3 (rank 3+) collect a missing cipher from Kupipi or Halver.

-- Heaven's Tower and Chateau d'Oraguille each have a hidden cutscene_only copy of the NPC
-- (Kupipi 17768466, Halver 17731678); these are the ones players talk to.
local talkingKupipi = 17768467
local talkingHalver = 17731591

local ciphers =
{
    { name = 'Semih',  zone = xi.zone.HEAVENS_TOWER,      npcId = talkingKupipi, spell = xi.magic.spell.SEMIH_LAFIHNA, item = xi.item.CIPHER_OF_SEMIHS_ALTER_EGO  },
    { name = 'Halver', zone = xi.zone.CHATEAU_DORAGUILLE, npcId = talkingHalver, spell = xi.magic.spell.HALVER,        item = xi.item.CIPHER_OF_HALVERS_ALTER_EGO },
}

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

describe('Zenith Mission 2-3 trust ciphers', function()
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

    local function talkTo(cipher)
        player:gotoZone(cipher.zone)
        player.entities:gotoAndTrigger(cipher.npcId)
    end

    before_each(function()
        xi.test.world:setSetting('main.ENABLE_TRUST_QUESTS', 1)
    end)

    for _, leg in ipairs(secondLegs) do
        it(string.format('gives Cipher: Semih at Kupipi\'s Dark Key event for %s', leg.name), function()
            spawnNational(leg.nation, 2)
            player:addMission(leg.logId, leg.missionId)
            player:setMissionStatus(leg.logId, 7)

            player:gotoZone(xi.zone.HEAVENS_TOWER)
            player.entities:gotoAndTrigger(talkingKupipi, { eventId = 242 })

            player.assert:hasKI(xi.keyItem.DARK_KEY)
            assert(player:hasItem(xi.item.CIPHER_OF_SEMIHS_ALTER_EGO), string.format('%s Windurst-second leg: Kupipi\'s event 242 did not give Cipher: Semih', leg.name))
        end)
    end

    for _, cipher in ipairs(ciphers) do
        for _, entry in ipairs(nations) do
            it(string.format('lets a rank 3 %s player collect a missing Cipher: %s', entry.name, cipher.name), function()
                spawnNational(entry.nation, 3)
                player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)

                talkTo(cipher)

                assert(player:hasItem(cipher.item), string.format('rank 3 %s player got no Cipher: %s', entry.name, cipher.name))
            end)
        end
    end

    it('gives back a Cipher: Halver lost to a full inventory once Mission 2-3 is done', function()
        spawnNational(xi.nation.SANDORIA, 2)
        player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)
        player:addMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.JOURNEY_ABROAD)
        player:changeContainerSize(xi.inventoryLocation.INVENTORY, -player:getFreeSlotsCount())

        player:gotoZone(xi.zone.CHATEAU_DORAGUILLE)
        player.entities:gotoAndTrigger(talkingHalver, { eventId = 505 })

        player.assert:hasKI(xi.keyItem.LETTER_TO_THE_CONSULS_SANDORIA)
        assert(not player:hasItem(xi.item.CIPHER_OF_HALVERS_ALTER_EGO), 'precondition: a full inventory loses the cipher at event 505')

        -- Later: 2-3 done, rank 3, on 3-3 where Halver has his own event (508) at status 0
        player:changeContainerSize(xi.inventoryLocation.INVENTORY, 5)
        player:completeMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.JOURNEY_ABROAD)
        player:setRank(3)
        player:addMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.APPOINTMENT_TO_JEUNO)
        player:setMissionStatus(xi.mission.log_id.SANDORIA, 0) -- completeMission keeps the old status; mission:complete resets it

        player.entities:gotoAndTrigger(talkingHalver)

        assert(player:hasItem(xi.item.CIPHER_OF_HALVERS_ALTER_EGO), 'Halver did not give back the Cipher: Halver lost to a full inventory')

        -- The fallback's noAction ties with the mission event, so the 3-3 event plays on the next talk
        player.entities:gotoAndTrigger(talkingHalver, { eventId = 508 })
    end)

    -- Controls: these pass with or without the module.
    it('does not give a second Cipher: Semih to a player who already learned Semih', function()
        spawnNational(xi.nation.SANDORIA, 2)
        player:addSpell(xi.magic.spell.SEMIH_LAFIHNA)
        player:addMission(xi.mission.log_id.SANDORIA, xi.mission.id.sandoria.JOURNEY_TO_WINDURST2)
        player:setMissionStatus(xi.mission.log_id.SANDORIA, 7)

        player:gotoZone(xi.zone.HEAVENS_TOWER)
        player.entities:gotoAndTrigger(talkingKupipi, { eventId = 242 })

        assert(not player:hasItem(xi.item.CIPHER_OF_SEMIHS_ALTER_EGO), 'a player who already knows Semih got Cipher: Semih again')
    end)

    for _, cipher in ipairs(ciphers) do
        it(string.format('does not give Cipher: %s below rank 3 without RoV 1-7', cipher.name), function()
            spawnNational(xi.nation.BASTOK, 2)
            player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)

            talkTo(cipher)

            assert(not player:hasItem(cipher.item), string.format('a rank 2 player without RoV 1-7 got Cipher: %s', cipher.name))
        end)

        it(string.format('keeps the base RoV 1-7 path to Cipher: %s open below rank 3', cipher.name), function()
            spawnNational(xi.nation.BASTOK, 2)
            player:addKeyItem(xi.keyItem.WINDURST_TRUST_PERMIT)
            player:addMission(xi.mission.log_id.ROV, xi.mission.id.rov.THE_PATH_UNTRAVELED)
            player:completeMission(xi.mission.log_id.ROV, xi.mission.id.rov.THE_PATH_UNTRAVELED)
            assert(player:hasCompletedMission(xi.mission.log_id.ROV, xi.mission.id.rov.THE_PATH_UNTRAVELED), 'precondition: RoV 1-7 is complete')

            talkTo(cipher)

            assert(player:hasItem(cipher.item), string.format('a rank 2 player who finished RoV 1-7 got no Cipher: %s', cipher.name))
        end)
    end
end)
