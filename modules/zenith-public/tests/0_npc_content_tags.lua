-- ZenithXI NPC content tags (modules/zenith-public/data/zones/*/npcs.yaml).
--
-- With RESTRICT_CONTENT on, the engine gates an NPC whose yaml `content:` expansion is off when its
-- zone loads: it moves the NPC to 0, 0, 0, sets it DISAPPEAR and marks it content-disabled, and the
-- server then ignores anyone who talks to it (0x01a_action.cpp). The overlays tag Trust NPCs and
-- Explorer Moogles none, so those are never gated, and give an expansion tag to NPCs LSB leaves
-- untagged or tags differently (Nhobi Zalkia rotz, the Metalworks relic rotz, Mystic Retriever
-- rov instead of soa). Guild Point NPCs keep LSB's rotz and Crafter Point NPCs LSB's rov: the
-- overlays moved them to cop and soa first, and went back to LSB's tags on 2026-11-30.
--
-- A zone loads once per run, when a player first enters it, so each gate case turns its gates on
-- and then enters its zone for the first time. Test files run in name order, module tests before
-- LSB's, and other module tests enter Windurst Woods too (chocobo_race_offer.lua,
-- repeatable_quest_double_rewards.lua), so the 0_ in this file's name makes it run first. In each of
-- those zones the gates turned off hide only NPCs that no test uses. A precondition fails the case if
-- its zone was loaded earlier.
--
-- Without the overlays, the Selbina Explorer Moogle and Wetata are gated, and Nhobi Zalkia, Mystic
-- Retriever and the Metalworks relic stay in view. The Guild Point and Crafter Point checks pass
-- either way; they pin the 2026-11-30 decision. The talk checks also fail against the Lua module
-- these overlays replaced, which moved gated NPCs back into view but could not make them answer.
-- The last case pins every overlay id to the NPC it was written for, so an LSB renumbering fails
-- here instead of re-tagging another NPC; it passes with or without the overlays.

describe('Zenith NPC content tags', function()
    -- Every content tag that has an ENABLE_ setting (data/enums/content.yaml)
    local expansions =
    {
        'ROTZ', 'COP', 'TOAU', 'WOTG', 'ACP', 'AMK', 'ASA', 'ABYSSEA', 'SOA', 'ROV', 'TVR', 'VOIDWATCH',
        'FIELD_MANUALS', 'GROUNDS_TOMES', 'SURVIVAL_GUIDE', 'DAILY_TALLY', 'TRUST_QUESTS',
    }

    -- Turns content restriction on with only the named expansions off, then enters the zone,
    -- which loads it under those gates. The values are 1 and 0, as in settings/main.lua, because
    -- scripts compare them with == 1 (Wetata.lua) and a boolean would read as off. zoneInEvent is
    -- the cutscene a new character gets on entering, finished so the case can talk to NPCs.
    local function enterGated(zoneId, off, zoneInEvent)
        assert(GetZone(zoneId) == nil, string.format('precondition: zone %d was loaded before this case set its content gates', zoneId))

        local isOff = {}
        for _, expansion in ipairs(off) do
            isOff[expansion] = true
        end

        xi.test.world:setSetting('main.RESTRICT_CONTENT', 1)
        for _, expansion in ipairs(expansions) do
            xi.test.world:setSetting('main.ENABLE_' .. expansion, isOff[expansion] and 0 or 1)
        end

        local player = xi.test.world:spawnPlayer({ zone = zoneId, job = xi.job.WAR, level = 75 })
        assert(GetZone(zoneId) ~= nil, string.format('precondition: zone %d did not load', zoneId))

        if zoneInEvent then
            player.events:finish(zoneInEvent)
        end

        player.events:expectNotInEvent()

        return player
    end

    local function isAt(npc, x, y, z)
        return math.abs(npc:getXPos() - x) < 0.01 and
            math.abs(npc:getYPos() - y) < 0.01 and
            math.abs(npc:getZPos() - z) < 0.01
    end

    -- Returns the NPC at that id after checking it is the one the case means
    local function npcNamed(npcId, name)
        local npc = GetNPCByID(npcId)
        assert(npc and npc:getName() == name, string.format('precondition: NPC %d is %s', npcId, name))

        return npc
    end

    -- Shown means where the yaml puts it with status NORMAL: the gate moves a gated NPC to the
    -- origin and sets it DISAPPEAR
    local function shownProblem(npc, x, y, z)
        if npc:getStatus() ~= xi.status.NORMAL or not isAt(npc, x, y, z) then
            return string.format('%s (%d) was gated: status %d at %.3f, %.3f, %.3f',
                npc:getName(), npc:getID(), npc:getStatus(), npc:getXPos(), npc:getYPos(), npc:getZPos())
        end

        return nil
    end

    -- Gated means moved to the origin with status DISAPPEAR
    local function gatedProblem(npc)
        if npc:getStatus() ~= xi.status.DISAPPEAR or not isAt(npc, 0, 0, 0) then
            return string.format('%s (%d) was not gated: status %d at %.3f, %.3f, %.3f',
                npc:getName(), npc:getID(), npc:getStatus(), npc:getXPos(), npc:getYPos(), npc:getZPos())
        end

        return nil
    end

    it('lets the Selbina Explorer Moogle answer with Wings of the Goddess off', function()
        local player = enterGated(xi.zone.SELBINA, { 'WOTG' })
        player:setRank(5) -- the Zenith rank requirement for the teleport menu (explorer_moogle.lua)

        local moogle  = npcNamed(17793131, 'Explorer_Moogle')
        local problem = shownProblem(moogle, 10.41, -14.558, 62.831)
        assert(problem == nil, problem)

        -- The gate also makes the server ignore talking to the NPC, which is what players hit
        player.entities:gotoAndTrigger(17793131, { eventId = 1135, finishOption = 0 })
    end)

    it('shows the Windurst Woods Trust NPC and gates its RotZ and RoV NPCs with those tags off', function()
        -- 839: the Seekers of Adoulin opener (missions/soa/1_1_Rumors_from_the_West.lua)
        local player = enterGated(xi.zone.WINDURST_WOODS, { 'ROTZ', 'ROV', 'TRUST_QUESTS' }, 839)

        local problems = {}
        local function check(problem)
            if problem then
                table.insert(problems, problem)
            end
        end

        check(shownProblem(npcNamed(17764794, 'Wetata'), -23.825, 2.533, -44.567)) -- Trust (LSB trust_quests)

        local gated =
        {
            { 17764464, 'Nhobi_Zalkia'     }, -- overlay rotz (LSB untagged)
            { 17764795, 'Mystic_Retriever' }, -- overlay rov (LSB soa)
            { 17764583, 'Samigo-Pormigo'   }, -- Guild Point: Bonecraft, rotz as in LSB
            { 17764584, 'Hauh_Colphioh'    }, -- Guild Point: Clothcraft, rotz as in LSB
            { 17764827, 'Tergil'           }, -- Crafter Point: Bonecraft, rov as in LSB
            { 17764826, 'Julissois'        }, -- Crafter Point: Clothcraft, rov as in LSB
        }

        for _, row in ipairs(gated) do
            check(gatedProblem(npcNamed(row[1], row[2])))
        end

        assert(#problems == 0, table.concat(problems, '; '))

        -- And they answer: with Trust quests off, Wetata gives a new adventurer event 868
        player.entities:gotoAndTrigger(17764794, { eventId = 868, finishOption = 0 })
    end)

    it('hides the Metalworks relic and Guild Point NPC with Rise of the Zilart off', function()
        enterGated(xi.zone.METALWORKS, { 'ROTZ' })

        local problems = {}
        for _, row in ipairs({ { 17748096, 'relic' }, { 17748091, 'Lorena' } }) do -- relic: overlay rotz (LSB untagged); Lorena: Guild Point, rotz as in LSB
            local problem = gatedProblem(npcNamed(row[1], row[2]))
            if problem then
                table.insert(problems, problem)
            end
        end

        assert(#problems == 0, table.concat(problems, '; '))
    end)

    it('pins every overlay id to the NPC it re-tags', function()
        local overlays =
        {
            { xi.zone.SOUTHERN_SAN_DORIA, { [17719548] = 'Alivatand', [17720013] = 'Wolden-Bolden', [17719985] = 'Gondebaud' } },
            { xi.zone.NORTHERN_SAN_DORIA, { [17723627] = 'Macuillie', [17723628] = 'Andreas', [17723851] = 'Ore_Guzzler', [17723850] = 'Luren', [17723648] = 'Explorer_Moogle' } },
            { xi.zone.BASTOK_MINES,       { [17735810] = 'Hemewmew', [17735856] = 'Explorer_Moogle' } },
            { xi.zone.BASTOK_MARKETS,     { [17739917] = 'Ellard', [17740210] = 'Puyutete' } },
            { xi.zone.PORT_BASTOK,        { [17744189] = 'Clarion_Star' } },
            { xi.zone.METALWORKS,         { [17748091] = 'Lorena', [17748196] = 'Esvin' } },
            { xi.zone.WINDURST_WATERS,    { [17752313] = 'Qhum_Knaidjn', [17752575] = 'Isanie' } },
            { xi.zone.PORT_WINDURST,      { [17760444] = 'Fennella', [17760450] = 'Explorer_Moogle' } },
            { xi.zone.WINDURST_WOODS,     { [17764583] = 'Samigo-Pormigo', [17764584] = 'Hauh_Colphioh', [17764827] = 'Tergil', [17764826] = 'Julissois', [17764794] = 'Wetata' } },
            { xi.zone.RULUDE_GARDENS,     { [17772772] = 'Explorer_Moogle', [17772773] = 'Explorer_Moogle' } },
            { xi.zone.SELBINA,            { [17793131] = 'Explorer_Moogle' } },
            { xi.zone.MHAURA,             { [17797253] = 'Explorer_Moogle' } },
        }

        local problems = {}
        local checked  = 0

        for _, overlay in ipairs(overlays) do
            local zoneId, npcs = overlay[1], overlay[2]
            xi.test.world:spawnPlayer({ zone = zoneId })

            for npcId, name in pairs(npcs) do
                local npc = GetNPCByID(npcId)
                checked   = checked + 1

                if npc == nil then
                    table.insert(problems, string.format('zone %d: NPC %d is gone', zoneId, npcId))
                elseif npc:getName() ~= name then
                    table.insert(problems, string.format('zone %d: NPC %d is %s, the overlay was written for %s', zoneId, npcId, npc:getName(), name))
                end
            end
        end

        assert(#problems == 0, 'LSB renumbered NPCs, re-check data/zones/*/npcs.yaml: ' .. table.concat(problems, '; '))
        assert(checked == 28, string.format('expected 28 overlay NPCs, found %d', checked))
    end)
end)
