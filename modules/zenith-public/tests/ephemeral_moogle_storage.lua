-- ZenithXI Ephemeral Moogle storage limit and fail-closed safeguard.
require('scripts/globals/hobbies/crafting/ephemeral_moogle')

describe('Zenith Ephemeral Moogle storage', function()
    local originalGetter
    local npc = { getName = function() return 'Ephemeral_Moogle_Alchemy' end }
    local currency = 'fire_crystals'
    local tradeEvent = 618
    local triggerEvent = 617

    before_each(function()
        originalGetter = xi.crafting.getEphemeralMoogleStorageLimit
    end)

    after_each(function()
        xi.crafting.getEphemeralMoogleStorageLimit = originalGetter
    end)

    local function checkBlocked()
        local player =
        {
            printToPlayer = function() end,
        }

        -- Any attempt to inspect the trade or confirm it will fail on these doubles.
        xi.crafting.ephemeralMoogleOnTrade(player, npc, {})
        xi.crafting.ephemeralMoogleOnEventUpdate(player, tradeEvent, 0, npc)
    end

    it('blocks deposits and confirmation when the patch is missing', function()
        xi.crafting.getEphemeralMoogleStorageLimit = nil
        checkBlocked()
    end)

    it('blocks deposits and confirmation when the limit is incorrect', function()
        xi.crafting.getEphemeralMoogleStorageLimit = function() return 5000 end
        checkBlocked()
    end)

    it('accepts only the remaining capacity with the real patch applied', function()
        assert(type(originalGetter) == 'function' and originalGetter() == 144, 'storage limit patch missing or incorrect')

        local stored = 120
        local pending = {}
        local accepted = 0
        local eventId
        local confirmed = false
        local player =
        {
            getCurrency = function(_, name) return name == currency and stored or 0 end,
            setLocalVar = function(_, name, value) pending[name] = value end,
            getLocalVar = function(_, name) return pending[name] or 0 end,
            startEvent = function(_, id) eventId = id end,
            confirmTrade = function() confirmed = true end,
            addCurrency = function(_, name, amount)
                assert(name == currency)
                stored = stored + amount
            end,
            updateEvent = function() end,
        }
        local trade =
        {
            getItemQty = function(_, item) return item == xi.item.FIRE_CLUSTER and 4 or 0 end,
            confirmItem = function(_, item, quantity)
                assert(item == xi.item.FIRE_CLUSTER)
                accepted = accepted + quantity
            end,
        }

        xi.crafting.ephemeralMoogleOnTrade(player, npc, trade)
        assert(eventId == tradeEvent and accepted == 2, 'expected only two clusters to be accepted')
        xi.crafting.ephemeralMoogleOnEventUpdate(player, tradeEvent, 0, npc)
        assert(confirmed and stored == 144, 'deposit did not finish at the storage limit')
        assert(pending['[EM]' .. currency] == 0, 'pending deposit was not cleared')
    end)

    it('allows withdrawals when the patch is missing', function()
        xi.crafting.getEphemeralMoogleStorageLimit = nil
        local stored = 144
        local giveItem = stub('npcUtil.giveItem', true)
        local player =
        {
            getCurrency = function(_, name) return name == currency and stored or 0 end,
            getFreeSlotsCount = function() return 10 end,
            delCurrency = function(_, name, amount)
                assert(name == currency)
                stored = stored - amount
            end,
        }

        xi.crafting.ephemeralMoogleOnEventFinish(player, triggerEvent, xi.element.FIRE * 65536 + 12, npc)
        assert(stored == 132, 'withdrawal did not deduct twelve crystals')
        assert(#giveItem.calls == 1, 'withdrawal did not grant a cluster')
    end)
end)
