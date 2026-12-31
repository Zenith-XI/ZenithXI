-----------------------------------
-- Zenith Lua lottery spawn rate overrides.
-- Keep each PH's base cooldown and use xi.mob.phOnDespawn so the global
-- multipliers and persistent NM cooldown module still apply.
-- This handles simple Lua lotteries, not YAML spawn slots.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c-m_nm_lottery_rates')

local lotteryRates =
{
    {
        zone        = xi.zone.LA_THEINE_PLATEAU,
        zoneName    = 'La_Theine_Plateau',
        placeholder = 'Battering_Ram',
        nmName      = 'Lumbering_Lambert',
        nmId        = 'LUMBERING_LAMBERT',
        chance      = 8,
        cooldown    = 1200,
        chainedNmId = 'BLOODTEAR',
    },
    {
        zone        = xi.zone.KONSCHTAT_HIGHLANDS,
        zoneName    = 'Konschtat_Highlands',
        placeholder = 'Tremor_Ram',
        nmName      = 'Rampaging_Ram',
        nmId        = 'RAMPAGING_RAM',
        chance      = 8,
        cooldown    = 1200,
        chainedNmId = 'STEELFLEECE',
    },
}

for _, entry in ipairs(lotteryRates) do
    local mobPath = string.format('xi.zones.%s.mobs.', entry.zoneName)

    m:addOverride(mobPath .. entry.placeholder .. '.onMobDespawn', function(mob)
        local ID = zones[entry.zone]

        -- Replace the original roll, rather than rolling a second time through super.
        xi.mob.phOnDespawn(mob, ID.mob[entry.nmId], entry.chance, entry.cooldown)
    end)

    if entry.chainedNmId then
        -- The higher ram NM is gated until ROTZ. Its ID still exists, but the
        -- entity does not. Remove just that exclusion while it is unavailable
        -- to avoid missing-mob warnings in the base lotteryPrimed check.
        m:addOverride(string.format('xi.zones.%s.Zone.onInitialize', entry.zoneName), function(zone)
            super(zone)

            local ID        = zones[entry.zone]
            local nm        = xi.zones[entry.zoneName].mobs[entry.nmName]
            local chainedId = ID.mob[entry.chainedNmId]

            nm.phList[ID.mob[entry.nmId]] = GetEntityByID(chainedId, nil, true) and chainedId or nil
        end)

        -- Keep the base chained lottery intact once its target is loaded.
        m:addOverride(mobPath .. entry.nmName .. '.onMobDespawn', function(mob)
            local ID = zones[entry.zone]

            if GetEntityByID(ID.mob[entry.chainedNmId], nil, true) then
                super(mob)
            end
        end)
    end
end

return m
