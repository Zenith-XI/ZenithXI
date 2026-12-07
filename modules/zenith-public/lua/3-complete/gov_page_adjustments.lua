-----------------------------------
-- ZenithXI Grounds of Valor page adjustments (ZENITHDEV-295)
--
-- Zenith lowered the levels of the monster families on 44 GoV pages
-- (3-complete/mobs/mobLevelAndRespawn.lua). Those pages kept retail's
-- level ranges and base rewards. This sets each page's suggested
-- minimum and maximum level and base reward to match the new levels.
-- Kill targets, counts, page numbers and regime IDs stay as they are.
--
-- The page rows in scripts/globals/regimes.lua are shared tables: page
-- selection, review, EXP eligibility and the completion reward all read
-- the same row object. So the module edits each row in place, through
-- xi.regime.getPageByRegimeId, and every upstream calculation (reward
-- cap scaling, tabs, EXP threshold) runs unchanged on the new values.
--
-- Requires git patch: 101-RegimeRestrictions.patch (exposes
-- xi.regime.getPageByRegimeId). A hot reload of regimes.lua rebuilds the
-- rows, so a map restart re-applies this module.
--
-- Public module for ZenithXI
-----------------------------------
require('modules/module_utils')

local m = Module:new('c_gov_page_adj')

-----------------------------------
-- Zone -> regime ID -> { page, minLevel, maxLevel, baseReward }
-- Pages are found by regime ID. Page numbers are for reference and the
-- not-found message only (the test checks each page number still selects
-- its regime).
-----------------------------------
local pageAdjustments =
{
    [xi.zone.BOSTAUNIEUX_OUBLIETTE] =
    {
        [614] = { page = 5, min = 75, max = 80, reward = 2000 }, -- was 94-97, 2300
        [615] = { page = 6, min = 78, max = 80, reward = 2030 }, -- was 95-97, 2300
        [616] = { page = 7, min = 76, max = 78, reward = 1700 }, -- was 96-97, 1960
        [617] = { page = 8, min = 78, max = 83, reward = 2190 }, -- was 95-99, 2480
    },

    [xi.zone.CRAWLERS_NEST] =
    {
        [693] = { page = 7, min = 61, max = 68, reward = 1760 }, -- was 91-93, 2190
        [694] = { page = 8, min = 62, max = 67, reward = 1750 }, -- was 92-96, 2220
    },

    [xi.zone.DANGRUF_WADI] =
    {
        [642] = { page = 4, min = 21, max = 29, reward =  860 }, -- was 86-89, 1830
        [643] = { page = 5, min = 20, max = 24, reward =  690 }, -- was 86-90, 1650
        [644] = { page = 6, min = 20, max = 24, reward =  770 }, -- was 86-90, 1840
        [645] = { page = 7, min = 24, max = 27, reward =  890 }, -- was 90-91, 1860 (ticket 26-29; goblins are 24-27)
        [646] = { page = 8, min = 26, max = 30, reward = 1070 }, -- was 90-93, 2260
    },

    [xi.zone.FEIYIN] =
    {
        [717] = { page = 7, min = 45, max = 62, reward = 1450 }, -- was 95-99, 2060
        [718] = { page = 8, min = 59, max = 62, reward = 1670 }, -- was 95-99, 2250
    },

    [xi.zone.GARLAIGE_CITADEL] =
    {
        [709] = { page = 7, min = 60, max = 65, reward = 1420 }, -- was 91-96, 1840
        [710] = { page = 8, min = 58, max = 64, reward = 1690 }, -- was 92-96, 2220
    },

    [xi.zone.GUSGEN_MINES] =
    {
        [685] = { page = 7, min = 40, max = 45, reward = 1210 }, -- was 85-87, 1890
        [686] = { page = 8, min = 41, max = 45, reward = 1400 }, -- was 85-89, 2180
    },

    [xi.zone.GUSTAV_TUNNEL] =
    {
        [770] = { page = 8, min = 81, max = 84, reward = 2020 }, -- was 100-103, 2310
    },

    [xi.zone.INNER_HORUTOTO_RUINS] =
    {
        [651] = { page = 5, min = 11, max = 17, reward =  600 }, -- was 78-82, 1750
        [652] = { page = 6, min = 12, max = 17, reward =  610 }, -- was 79-82, 1760
        [653] = { page = 7, min = 13, max = 16, reward =  620 }, -- was 81-83, 1770
        [654] = { page = 8, min = 14, max = 17, reward =  630 }, -- was 81-84, 1780
    },

    [xi.zone.KORROLOKA_TUNNEL] =
    {
        [734] = { page = 8, min = 34, max = 39, reward = 1220 }, -- was 87-91, 2140
    },

    [xi.zone.KUFTAL_TUNNEL] =
    {
        [742] = { page = 8, min = 79, max = 82, reward = 1650 }, -- was 99-103, 1900
    },

    [xi.zone.LABYRINTH_OF_ONZOZO] =
    {
        [776] = { page = 6, min = 83, max = 85, reward = 1760 }, -- was 95-98, 1920
    },

    [xi.zone.MAZE_OF_SHAKHRAMI] =
    {
        [701] = { page = 7, min = 35, max = 39, reward = 1100 }, -- was 83-85, 1840
        [702] = { page = 8, min = 38, max = 42, reward = 1120 }, -- was 86-88, 1830
    },

    [xi.zone.ORDELLES_CAVES] =
    {
        [661] = { page = 7, min = 25, max = 37, reward =  970 }, -- was 84-86, 1810
        [662] = { page = 8, min = 26, max = 39, reward = 1030 }, -- was 86-88, 1890
    },

    [xi.zone.OUTER_HORUTOTO_RUINS] =
    {
        [669] = { page = 7, min = 22, max = 29, reward =  910 }, -- was 81-85, 1840
        [670] = { page = 8, min = 22, max = 26, reward =  860 }, -- was 82-85, 1850
    },

    [xi.zone.RANGUEMONT_PASS] =
    {
        [607] = { page = 6, min = 40, max = 45, reward = 1410 }, -- was 87-92, 2260
        [608] = { page = 7, min = 41, max = 44, reward = 1420 }, -- was 88-90, 2260
        [609] = { page = 8, min = 41, max = 44, reward = 1160 }, -- was 88-90, 1850
    },

    [xi.zone.THE_BOYAHDA_TREE] =
    {
        [726] = { page = 8, min = 82, max = 85, reward = 1780 }, -- was 102-105, 2040
    },

    [xi.zone.THE_ELDIEME_NECROPOLIS] =
    {
        [677] = { page = 7, min = 57, max = 60, reward = 1410 }, -- was 91-95, 1890
        [678] = { page = 8, min = 57, max = 60, reward = 1410 }, -- was 91-95, 1890
    },

    [xi.zone.TORAIMARAI_CANAL] =
    {
        [622] = { page = 5, min = 68, max = 70, reward = 1820 }, -- was 95-97, 2240
        [623] = { page = 6, min = 66, max = 72, reward = 1750 }, -- was 95-98, 2170
        [624] = { page = 7, min = 67, max = 72, reward = 1810 }, -- was 96-98, 2250
        [625] = { page = 8, min = 70, max = 73, reward = 1700 }, -- was 94-99, 2050
    },

    [xi.zone.ZERUHN_MINES] =
    {
        [628] = { page = 3, min = 19, max = 23, reward =  740 }, -- was 75-78, 1640
        [629] = { page = 4, min = 18, max = 23, reward =  710 }, -- was 75-79, 1600
        [630] = { page = 5, min = 20, max = 25, reward =  780 }, -- was 75-80, 1700
    },
}

-- Page row layout in scripts/globals/regimes.lua:
-- { kills1, kills2, kills3, kills4, minLevel, maxLevel, baseReward, regimeId }
local minLevelIndex = 5
local maxLevelIndex = 6
local rewardIndex   = 7

m:addOverride('xi.server.onServerStart', function()
    super()

    if not xi.regime.getPageByRegimeId then
        print('[c_gov_page_adj] xi.regime.getPageByRegimeId is missing (101-RegimeRestrictions.patch), GoV pages left unchanged')
        return
    end

    for zoneId, regimes in pairs(pageAdjustments) do
        for regimeId, adjustment in pairs(regimes) do
            local page = xi.regime.getPageByRegimeId(xi.regime.type.GROUNDS, zoneId, regimeId)

            if page and type(page[rewardIndex]) ~= 'number' then
                printf('[c_gov_page_adj] GoV regime %d in zone %d no longer has the expected row layout, page %d left unchanged', regimeId, zoneId, adjustment.page)
            elseif page then
                page[minLevelIndex] = adjustment.min
                page[maxLevelIndex] = adjustment.max
                page[rewardIndex]   = adjustment.reward
            else
                printf('[c_gov_page_adj] GoV regime %d not found in zone %d, page %d left unchanged', regimeId, zoneId, adjustment.page)
            end
        end
    end
end)

return m
