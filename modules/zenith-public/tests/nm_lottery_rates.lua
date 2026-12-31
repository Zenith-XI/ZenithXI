-- Tests custom NM lottery rates and ensures the existing respawn cooldown and chained lottery behaviour are preserved.

describe('Zenith NM lottery rates', function()
    local cases =
    {
        {
            zone        = xi.zone.LA_THEINE_PLATEAU,
            zoneName    = 'La_Theine_Plateau',
            placeholder = 'Battering_Ram',
            phIds       = 'BATTERING_RAM',
            nmName      = 'Lumbering_Lambert',
            nmId        = 'LUMBERING_LAMBERT',
            chainedNmId = 'BLOODTEAR',
        },
        {
            zone        = xi.zone.KONSCHTAT_HIGHLANDS,
            zoneName    = 'Konschtat_Highlands',
            placeholder = 'Tremor_Ram',
            phIds       = 'TREMOR_RAM',
            nmName      = 'Rampaging_Ram',
            nmId        = 'RAMPAGING_RAM',
            chainedNmId = 'STEELFLEECE',
        },
    }

    for _, entry in ipairs(cases) do
        describe(entry.nmName, function()
            it('rolls 8% once per placeholder with a 20-minute cooldown', function()
                xi.test.world:spawnPlayer({ zone = entry.zone })

                local ID    = zones[entry.zone]
                local calls = {}

                stub('xi.mob.phOnDespawn', function(ph, nmId, chance, cooldown)
                    table.insert(calls, { ph:getID(), nmId, chance, cooldown })
                end)

                assert(#ID.mob[entry.phIds] == 2, 'expected two ram placeholders')
                for _, phId in ipairs(ID.mob[entry.phIds]) do
                    local ph = GetMobByID(phId)
                    assert(ph, 'placeholder not loaded')
                    xi.zones[entry.zoneName].mobs[entry.placeholder].onMobDespawn(ph)
                end

                assert(#calls == 2, 'expected one roll per PH')
                for i, call in ipairs(calls) do
                    assert(call[1] == ID.mob[entry.phIds][i], 'wrong placeholder')
                    assert(call[2] == ID.mob[entry.nmId], 'wrong NM')
                    assert(call[3] == 8, 'expected 8% lottery chance')
                    assert(call[4] == 1200, 'expected 20-minute cooldown')
                end
            end)

            it('keeps the chained exclusion only while the higher NM is loaded', function()
                xi.test.world:spawnPlayer({ zone = entry.zone })

                local ID        = zones[entry.zone]
                local chainedId = ID.mob[entry.chainedNmId]
                local nm        = xi.zones[entry.zoneName].mobs[entry.nmName]
                local expected  = GetEntityByID(chainedId, nil, true) and chainedId or nil

                assert(nm.phList[ID.mob[entry.nmId]] == expected, 'incorrect chained lottery exclusion')
            end)

            it('skips unavailable chained NMs and keeps their base lottery otherwise', function()
                xi.test.world:spawnPlayer({ zone = entry.zone })

                local ID        = zones[entry.zone]
                local lower     = GetMobByID(ID.mob[entry.nmId])
                local chainedId = ID.mob[entry.chainedNmId]
                local available = false
                local calls     = 0

                assert(lower, 'lower NM not loaded')

                stub('GetEntityByID', function(id, _, silent)
                    assert(id == chainedId and silent, 'expected silent lookup of the chained NM')
                    return available and lower or nil
                end)

                stub('xi.mob.phOnDespawn', function(ph, nmId, chance, cooldown, params)
                    calls = calls + 1
                    assert(ph:getID() == lower:getID(), 'wrong chained placeholder')
                    assert(nmId == chainedId, 'wrong chained NM')
                    assert(chance == 10 and cooldown == 75600, 'chained lottery changed')
                    assert(params and params.doNotEnablePhSpawn, 'chained respawn behaviour changed')
                end)

                local callback = xi.zones[entry.zoneName].mobs[entry.nmName].onMobDespawn
                callback(lower)
                assert(calls == 0, 'rolled for a gated NM')

                available = true
                callback(lower)
                assert(calls == 1, 'expected one chained roll')
            end)
        end)
    end
end)
