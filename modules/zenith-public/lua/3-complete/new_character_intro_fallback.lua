-----------------------------------
-- New character intro fallback (beta ticket #80)
-- Public module for ZenithXI
--
-- The opening cutscene, the Adventurer's Coupon and the starting home point all come from the
-- hidden quest scripts/quests/hiddenQuests/New_Character_Cutscenes.lua, which only plays when the
-- char var HQuest[newCharacterCS]notSeen is 1. The lobby writes that var when it creates a
-- character (src/login/login_helpers.cpp saveCharacter); characters created any other way (the
-- ZenithXI website) never get it, so they get no intro, no coupon and no home point.
--
-- This module writes the same var, at the last moment before the hidden quest reads it: the
-- zone-in of the character's very first login. After that the normal intro runs unchanged.
-- It only acts when all of these hold, so it can never replay the intro or give a second coupon:
--   * NEW_CHARACTER_CUTSCENE is 1 (the lobby writes the var only then);
--   * the character has no NEW_ADVENTURER title. xi.player.charCreate adds it at the end of the
--     first login, and the engine uses the same test to decide whether to run charCreate
--     (luautils.cpp OnGameIn), so every character that has logged in before is left alone;
--   * neither HQuest[newCharacterCS]notSeen nor HQuest[newCharacterCS]nations is set, so lobby
--     characters (notSeen = 1) and characters that already saw an intro (nations bit) are skipped.
-- The website fix is the primary fix; this is the server-side safety net.
-----------------------------------
require('modules/module_utils')
-----------------------------------
local m = Module:new('c_newCharIntroFallback')

local notSeenVar = 'HQuest[newCharacterCS]notSeen'
local nationsVar = 'HQuest[newCharacterCS]nations'

-- The zone-in hook runs before xi.player.onGameIn (0x00a_login.cpp: OnZoneIn, then OnGameIn), so
-- on the first login it is the place where the intro is decided, and charCreate is still to come.
m:addOverride('InteractionGlobal.onZoneIn', function(player, prevZone, fallbackFn)
    if
        xi.settings.main.NEW_CHARACTER_CUTSCENE == 1 and
        not player:hasTitle(xi.title.NEW_ADVENTURER) and
        player:getCharVar(notSeenVar) == 0 and
        player:getCharVar(nationsVar) == 0
    then
        player:setCharVar(notSeenVar, 1)
    end

    return super(player, prevZone, fallbackFn)
end)

return m
