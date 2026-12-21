-- -----------------------------------
-- Trusts Module
--
-- This module overrides the max number of trusts a player can summon
-- and implements a cooldown system for summoning trusts.
-- Healthy Trusts release their own cooldown when dismissed.
--
-- [ZENITH MOD] Also removes the LFP restriction to allow trusts while
-- seeking a party, and allows setting LFP while trusts are deployed.
--
-- The client's Trust spell timer only shows the spell's own recast, never
-- this cooldown, so both a summon and a refused call print when the
-- player can call again (beta ticket #78).
-- -----------------------------------

require('modules/module_utils')

local m = Module:new('b_trusts')

local trustLimitVar = '[TRUST]Additional'
local trust1CooldownVar = '[TRUST]Cooldown1'
local trust2CooldownVar = '[TRUST]Cooldown2'
local trustCooldownTime = (60 * 15) -- 15 minutes
local trustDismissThreshold = 75
local cooldownNoticePendingVar = '[TRUST]CooldownNoticePending'

-- True once the player has completed LB1 (IN_DEFIANT_CHALLENGE), which unlocks
-- the second trust slot and the Cooldown2 charvar.
local function hasAdditionalTrustUnlock(player)
    return player:getCharVar(trustLimitVar) >= 1
end

-- Gets the seconds until the player can call another trust, or 0 when a call is available now.
-- Players without LB1 only use Cooldown1, so Cooldown1 alone blocks casting.
-- Players with LB1 use both slots; cast is blocked only when both are active.
local function getNextAvailableTrustTime(caster)
    local now = GetSystemTime()
    local cooldown = 0
    local t1Cooldown = caster:getCharVar(trust1CooldownVar)
    local t2Cooldown = caster:getCharVar(trust2CooldownVar)

    if hasAdditionalTrustUnlock(caster) then
        if
            t1Cooldown > now and
            t2Cooldown > now
        then
            cooldown = math.min(t1Cooldown, t2Cooldown) - now
        end
    elseif t1Cooldown > now then
        cooldown = t1Cooldown - now
    end

    return math.max(cooldown, 0)
end

-- Formats seconds as m:ss. Seconds always show two digits, so 1:09 instead of 1:9.
local function formatCooldown(seconds)
    return string.format('%d:%02d', math.floor(seconds / 60), seconds % 60)
end

-- One wording for the summon notice and the refusal. Keep it under 120 characters: the client cuts longer chat lines.
local function cooldownMessage(seconds)
    return fmt('Trust charge cooldown: You can summon another Trust in {}.', formatCooldown(seconds))
end

-- Report only when every unlocked charge is cooling down.
local function printRemainingCooldown(player)
    local cooldown = getNextAvailableTrustTime(player)
    if cooldown > 0 then
        player:printToPlayer(cooldownMessage(cooldown), xi.msg.channel.SYSTEM_3)
    end
end

-- The old zone's dismissal message can be lost while the client loads.
-- Report the remaining cooldown again once the destination zone is ready.
m:addOverride('InteractionGlobal.afterZoneIn', function(player, fallbackFn)
    local result = super(player, fallbackFn)
    printRemainingCooldown(player)
    return result
end)

-- [ZENITH MOD] Temporarily disable LFP during trust casting, then re-enable
-- This avoids duplicating all base casting restrictions and reduces maintenance burden
local lfpRestoreDelay = 10 -- seconds

m:addOverride('xi.trust.canCast', function(caster, spell, notAllowedTrustIds)
    -- Prevent trust summoning in battlefields and instances.
    if
        caster:hasStatusEffect(xi.effect.BATTLEFIELD) or
        caster:getBattlefield() or
        caster:getInstance()
    then
        return xi.msg.basic.TRUST_NO_CAST_TRUST
    end

    -- Check if both trust cooldowns are active
    local cooldown = getNextAvailableTrustTime(caster)
    if cooldown > 0 then
        caster:printToPlayer(cooldownMessage(cooldown), xi.msg.channel.SYSTEM_3)
        return xi.msg.basic.TRUST_NO_CAST_TRUST
    end

    -- Enforce custom trust count cap:
    --   default: 1 trust
    --   after LB1 (IN_DEFIANT_CHALLENGE) and level 50+: 2 trusts
    -- ROV key items still gate higher counts via the base canCast.
    local numTrusts = 0
    for _, member in pairs(caster:getPartyWithTrusts()) do
        if member:getObjType() == xi.objType.TRUST then
            numTrusts = numTrusts + 1
        end
    end

    local maxTrusts = 1
    if
        caster:getMainLvl() >= 50 and
        hasAdditionalTrustUnlock(caster)
    then
        maxTrusts = 2
    end

    if numTrusts >= maxTrusts then
        caster:messageSystem(xi.msg.system.TRUST_MAXIMUM_NUMBER)
        return -1
    end

    local wasSeekingParty = caster:isSeekingParty()

    -- Temporarily disable LFP so base check passes
    if wasSeekingParty then
        caster:setSeekingParty(false)
    end

    -- Call the original canCast with all its checks
    local result = super(caster, spell, notAllowedTrustIds)

    -- If casting will succeed and player was LFP, schedule re-enable
    if result == 0 and wasSeekingParty then
        caster:timer(lfpRestoreDelay * 1000, function(player)
            if player and player:isAlive() then
                player:setSeekingParty(true)
            end
        end)
    elseif wasSeekingParty then
        -- Casting failed, immediately restore LFP
        caster:setSeekingParty(true)
    end

    return result
end)

local function getOwnedTrust(caster, spellId)
    for _, member in pairs(caster:getPartyWithTrusts()) do
        if
            member:getObjType() == xi.objType.TRUST and
            member:getTrustID() == spellId
        then
            local master = member:getMaster()
            if master and master:getID() == caster:getID() then
                return member
            end
        end
    end

    return nil
end

m:addOverride('xi.trust.spawn', function(caster, spell)
    local spellId = spell:getID()
    if getOwnedTrust(caster, spellId) then
        return 0
    end

    local result = super(caster, spell)
    local trust = getOwnedTrust(caster, spellId)
    if not trust then
        return result
    end

    local now = GetSystemTime()
    local trustCdTimeStamp = now + trustCooldownTime
    local cooldownVar

    if caster:getCharVar(trust1CooldownVar) <= now then
        cooldownVar = trust1CooldownVar
    elseif
        hasAdditionalTrustUnlock(caster) and
        caster:getCharVar(trust2CooldownVar) <= now
    then
        cooldownVar = trust2CooldownVar
    end

    if cooldownVar then
        caster:setCharVar(cooldownVar, trustCdTimeStamp, trustCdTimeStamp)

        -- A long-lived Trust may outlast its timer and another Trust may reuse
        -- the slot. Only clear the cooldown originally assigned to this Trust.
        trust:addListener('TRUST_DISMISS', 'ZENITH_TRUST_COOLDOWN', function(dismissedTrust)
            local owner = dismissedTrust:getMaster()
            if not owner then
                return
            end

            -- Comparing actual HP/MP also handles Trusts with no MP pool.
            if
                owner:getCharVar(cooldownVar) == trustCdTimeStamp and
                dismissedTrust:getHP() * 100 >= dismissedTrust:getMaxHP() * trustDismissThreshold and
                dismissedTrust:getMP() * 100 >= dismissedTrust:getMaxMP() * trustDismissThreshold
            then
                owner:setCharVar(cooldownVar, 0)
                local slot = cooldownVar == trust1CooldownVar and 1 or 2
                owner:printToPlayer(fmt('Trust charge cooldown: Charge {} restored ({}).', slot, dismissedTrust:getPacketName()), xi.msg.channel.SYSTEM_3)
            elseif
                getNextAvailableTrustTime(owner) > 0 and
                owner:getLocalVar(cooldownNoticePendingVar) == 0
            then
                -- ClearTrusts can dismiss both Trusts in one batch. Wait until
                -- all their cooldown changes have been applied before reporting.
                owner:setLocalVar(cooldownNoticePendingVar, 1)
                owner:timer(0, function(player)
                    player:setLocalVar(cooldownNoticePendingVar, 0)
                    printRemainingCooldown(player)
                end)
            end
        end)
    end

    -- Tell the player when they can call again. With LB1 the other slot may still be free,
    -- otherwise this is the earliest slot to come off cooldown.
    local cooldown = getNextAvailableTrustTime(caster)
    if cooldown > 0 then
        caster:printToPlayer(cooldownMessage(cooldown), xi.msg.channel.SYSTEM_3)
    else
        caster:printToPlayer(fmt('Trust charge cooldown: {} started. One charge remains available.', formatCooldown(trustCooldownTime)), xi.msg.channel.SYSTEM_3)
    end

    return result
end)

m:addOverride('npcUtil.completeQuest', function(player, area, quest, params)
    -- Capture state before super(): the base npcUtil.completeQuest returns true
    -- on every call (even re-completion), so we can't use the result to detect a
    -- first-time completion. Snapshot the unlock var beforehand instead.
    local alreadyUnlocked = hasAdditionalTrustUnlock(player)
    local result = super(player, area, quest, params)

    if
        result and
        not alreadyUnlocked and
        area == xi.questLog.JEUNO and
        quest == xi.quest.id.jeuno.IN_DEFIANT_CHALLENGE
    then
        -- First-time LB1 completion: unlock the second trust slot and notify.
        player:setCharVar(trustLimitVar, 1)
        player:printToPlayer('You may now call forth an additional alter ego at level 50.', xi.msg.channel.SYSTEM_3)
    end

    return result
end)

return m
