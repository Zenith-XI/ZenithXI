local m = Module:new('b_regimes')

m:addOverride('xi.regime.checkRegime', function(player, mob, regimeId, index, regimeType)
    if not player then
        return
    end

    if player:getCharVar('[regime]lastReward') < VanadielUniqueDay() then
        super(player, mob, regimeId, index, regimeType)
    elseif player:getCharVar('[regime]id') == regimeId then
        -- cannot receive credit for regime today, so say why on every kill of a mob on the page
        player:printToPlayer('You must wait until the next game day to complete another Page of Valor', xi.msg.channel.SYSTEM_3)
    end
end)

-- Restore era Protect and Shell potency for regime buffs.
-- Keep these values aligned with protectShellRebalance.lua.
-- Requires 101-RegimeRestrictions.patch, tier selection and bonuses stay upstream.
local protectShellBasePower =
{
    [xi.effect.PROTECT] = { 10, 25, 40, 55, 65 },
    [xi.effect.SHELL]   = { 937, 1406, 1875, 2187, 2930 },
}

m:addOverride('xi.regime.getProtectShellBasePower', function(effect, tier)
    local powers = protectShellBasePower[effect]
    return (powers and powers[tier]) or super(effect, tier)
end)

return m
