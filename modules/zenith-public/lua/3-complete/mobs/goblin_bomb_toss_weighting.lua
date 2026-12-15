-----------------------------------
-- Goblin Bomb Toss Weighting
-- Goblins previously had a 33% chance of using suicidal Bomb Toss which I don't believe is accurate to retail.
-- The new weights are arbitrary and set to 40% Goblin Rush, 40% Bomb Toss and 20% suicidal Bomb Toss when all three abilities are in range.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_goblinBombTossWeighting')

m:addOverride('xi.actions.mobskills.bomb_toss_suicide.onMobSkillCheck', function(target, mob, skill)
    local result = super(target, mob, skill)
    if result ~= 0 then
        return result
    end

    -- The mob controller tries the next skill in the shuffled list on failure.
    if math.randomInt(1, 100) <= 40 then
        return 1
    end

    return 0
end)

return m
