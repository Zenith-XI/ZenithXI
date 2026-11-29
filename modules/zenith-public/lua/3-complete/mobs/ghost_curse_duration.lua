-----------------------------------
-- Scale ghost Curse base duration by monster level.
-- Base duration is rounded up to the nearest whole minute.
--
-- Monster Level | Base Duration
-- 1-10          |  1 minute
-- 15            |  2 minutes
-- 20            |  3 minutes
-- 25            |  5 minutes
-- 30            |  7 minutes
-- 35            |  9 minutes
-- 40            | 11 minutes
-- 45            | 14 minutes
-- 50            | 17 minutes
-- 55            | 21 minutes
-- 60            | 25 minutes
-- 65            | 29 minutes
-- 70            | 34 minutes
-- 75+           | 38 minutes
--
-- Duration scales between the listed levels.
-- Original potency and resistance mechanics are unchanged.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_curseDuration')

m:addOverride('xi.actions.mobskills.curse.onMobWeaponSkill', function(mob, target, skill, action)
    local level = math.max(10, math.min(mob:getMainLvl(), 75))
    local scale = (level - 10) / 65
    local duration = math.ceil(1 + 37 * (0.2 * scale + 0.8 * scale ^ 2)) * 60

    skill:setMsg(xi.mobskills.mobStatusEffectMove(mob, target, xi.effect.CURSE_I, 25, 0, duration))

    return xi.effect.CURSE_I
end)

return m
