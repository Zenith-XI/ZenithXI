-----------------------------------
-- Out of Era vendors and other shop overrides
-- Does not restore Era functionality but customizes offerings
-- Public module for ZenitXI
-- Items with an * have had their default prices changed
-----------------------------------
local m = Module:new('c_vendorOverrides')

-- TODO: Dibstix is not yet implemented.
-- TODO: Lollyspox is not yet implemented.
-- TODO: Spondulix is not yet implemented.

-- stock tables are generally tables of rows of the form { itemid, minimum price }
-- nation shops will have an extra column to further define the place that nation needs to be in
local npcOverrides =
{
    [xi.zone.BASTOK_MARKETS] =
    {
        ['Hortense'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'HORTENSE_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_FOE_REQUIEM,         71, 3 },
                { xi.item.SCROLL_OF_FOE_REQUIEM_II,     490, 3 },
                { xi.item.SCROLL_OF_ARMYS_PAEON,         42, 3 },
                { xi.item.SCROLL_OF_ARMYS_PAEON_II,     357, 3 },
                { xi.item.SCROLL_OF_VALOR_MINUET,        25, 3 },
                { xi.item.SCROLL_OF_VALOR_MINUET_II,   1224, 3 },
            },
            stock40after = xi.item.SCROLL_OF_FOE_REQUIEM_II,
            stock40 =
            {
                { xi.item.SCROLL_OF_FOE_REQUIEM_III,   4400, 3 },
                { xi.item.SCROLL_OF_ARMYS_PAEON_III,   3600, 3 },
            },
            stock50after = xi.item.SCROLL_OF_ARMYS_PAEON_III,
            stock50 =
            {
                { xi.item.SCROLL_OF_FOE_REQUIEM_IV,    7680, 3 },
                { xi.item.SCROLL_OF_ARMYS_PAEON_IV,    6600, 3 },
                { xi.item.SCROLL_OF_VALOR_MINUET_III,  6160, 3 },
            },
        },
        ['Harmodios'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'HARMODIOS_SHOP_DIALOG',
            stock =
            {
                { xi.item.GEMSHORN,                      5159, 3 },
                { xi.item.CORNETTE,                       244, 2 },
                { xi.item.FLUTE,                           49, 3 },
                { xi.item.PICCOLO,                       1090, 1 },
                { xi.item.MAPLE_HARP,                      49, 2 },
            },
            stock65 =
            {
                { xi.item.SCROLL_OF_LOGICAL_ETUDE,      63000, 2 },
                { xi.item.SCROLL_OF_BEWITCHING_ETUDE,   60000, 3 },
            },
            stock70 =
            {
                { xi.item.SCROLL_OF_VITAL_ETUDE,        76800, 2 },
                { xi.item.SCROLL_OF_SWIFT_ETUDE,        73600, 2 },
                { xi.item.SCROLL_OF_SAGE_ETUDE,         70400, 2 },
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_HERCULEAN_ETUDE,    88400, 2 },
                { xi.item.SCROLL_OF_UNCANNY_ETUDE,      85000, 2 },
                { xi.item.SCROLL_OF_FOE_SIRVENTE,       99375, 3 },
                { xi.item.SCROLL_OF_ADVENTURERS_DIRGE,  99375, 3 },
            },
        },
        ['Olwyn'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'OLWYN_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,   700, 3 }, -- *
                { xi.item.ANTIDOTE,             316, 3 },
                { xi.item.FLASK_OF_ECHO_DROPS,  800, 2 },
                { xi.item.POTION,               910, 2 },
                { xi.item.ETHER,               1775, 1 }, -- *
            },
        },
        ['Neigepance'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'NEIGEPANCE_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_GYSAHL_GREENS,      68, 3 },
                { xi.item.CHOCOBO_FEATHER,              8, 3 },
                { xi.item.DART,                        10, 1 },
                { xi.item.BLACK_CHOCOBO_FEATHER,     1239, 1 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,      12, 3 },
                { xi.item.PET_FOOD_BETA_BISCUIT,       90, 3 },
            },
            stockROTZafter = xi.item.PET_FOOD_BETA_BISCUIT,
            stockROTZ =
            {
                { xi.item.JUG_OF_CARROT_BROTH,         90, 3 }, -- *Era
                { xi.item.JUG_OF_BUG_BROTH,           756, 3 }, -- *Era
                { xi.item.JUG_OF_HERBAL_BROTH,        138, 3 }, -- *Era
                { xi.item.JUG_OF_CARRION_BROTH,       756, 3 }, -- *Era
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CHOCOBO_MAZURKA, 55200, 3 },
            },
        },
        ['Sororo'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'SORORO_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_CURE,         68, 3 },
                { xi.item.SCROLL_OF_CURE_II,     650, 2 },
                { xi.item.SCROLL_OF_CURAGA,     1515, 3 },
                { xi.item.SCROLL_OF_POISONA,     200, 3 },
                { xi.item.SCROLL_OF_PARALYNA,    360, 3 },
                { xi.item.SCROLL_OF_BLINDNA,    1100, 3 },
                { xi.item.SCROLL_OF_DIA,          91, 3 },
                { xi.item.SCROLL_OF_BANISH,      156, 2 },
                { xi.item.SCROLL_OF_DIAGA,      1295, 1 },
                { xi.item.SCROLL_OF_BANISHGA,   1295, 2 },
                { xi.item.SCROLL_OF_PROTECT,     244, 3 },
                { xi.item.SCROLL_OF_SHELL,      1760, 3 },
                { xi.item.SCROLL_OF_BLINK,      2330, 2 },
                { xi.item.SCROLL_OF_STONESKIN,  7732, 1 },
                { xi.item.SCROLL_OF_SLOW,        921, 1 },
            },
            stockWOTGafter = xi.item.SCROLL_OF_STONESKIN,
            stockWOTG =
            {
                { xi.item.SCROLL_OF_REPOSE,    33000, 3 },
            },
        },
    },
    [xi.zone.PORT_BASTOK] =
    {
        ['Numa'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'NUMA_SHOP_DIALOG',
            stock =
            {
                { xi.item.HACHIMAKI,                 825, 2 },
                { xi.item.COTTON_HACHIMAKI,         4838, 1 },
                { xi.item.KENPOGI,                  1245, 2 },
                { xi.item.COTTON_DOGI,              7290, 1 },
                { xi.item.TEKKO,                     685, 2 },
                { xi.item.COTTON_TEKKO,             4012, 1 },
                { xi.item.SITABAKI,                  995, 2 },
                { xi.item.COTTON_SITABAKI,          5841, 1 },
                { xi.item.KYAHAN,                    635, 2 },
                { xi.item.COTTON_KYAHAN,            3738, 1 },
                { xi.item.SILVER_OBI,               3643, 1 },
                { xi.item.BAMBOO_STICK,              144, 2 },
                { xi.item.PICKAXE,                   200, 3 },
            },
            stockROTZafter = xi.item.BAMBOO_STICK,
            stockROTZ =
            {
                { xi.item.TOOLBAG_INOSHISHINOFUDA, 17325, 3 }, -- *
                { xi.item.TOOLBAG_SHIKANOFUDA,     20000, 3 },
                { xi.item.TOOLBAG_CHONOFUDA,       20000, 3 },
            },
        },
        ['Sawyer'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'SAWYER_SHOP_DIALOG',
            stock =
            {
                { xi.item.LOAF_OF_IRON_BREAD,         100, 3 },
                { xi.item.BRETZEL,                     25, 2 },
                { xi.item.LOAF_OF_PUMPERNICKEL,       159, 1 },
                { xi.item.BAKED_POPOTO,               320, 3 },
                { xi.item.SAUSAGE,                    156, 2 },
                { xi.item.BOWL_OF_PEBBLE_SOUP,        200, 3 },
                { xi.item.BOWL_OF_EGG_SOUP,          3269, 1 },
                { xi.item.FLASK_OF_DISTILLED_WATER,    12, 3 },
                { xi.item.BOTTLE_OF_MELON_JUICE,     1100, 2 }, -- *
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,  624, 1 }, -- *
                { xi.item.SLICE_OF_ROAST_MUTTON,      720, 2 },
            },
        },
        ['Melloa'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'MELLOA_SHOP_DIALOG',
            stock =
            {
                { xi.item.LOAF_OF_IRON_BREAD,         100, 3 },
                { xi.item.BRETZEL,                     24, 2 },
                { xi.item.LOAF_OF_PUMPERNICKEL,       160, 1 },
                { xi.item.BAKED_POPOTO,               320, 3 },
                { xi.item.SAUSAGE,                    156, 2 },
                { xi.item.BOWL_OF_PEBBLE_SOUP,        200, 3 },
                { xi.item.BOWL_OF_EGG_SOUP,          3300, 1 },
                { xi.item.FLASK_OF_DISTILLED_WATER,    12, 3 },
                { xi.item.BOTTLE_OF_MELON_JUICE,     1100, 2 }, -- *
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,  624, 1 }, -- *
                { xi.item.SLICE_OF_ROAST_MUTTON,      720, 2 },
            },
        },
        ['Galvin'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'GALVIN_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,   700, 3 }, -- *
                { xi.item.ANTIDOTE,             316, 3 },
                { xi.item.FLASK_OF_ECHO_DROPS,  800, 2 },
                { xi.item.POTION,               910, 2 },
                { xi.item.ETHER,               1775, 1 }, -- *
                { xi.item.WOODEN_ARROW,           4, 2 },
                { xi.item.IRON_ARROW,             8, 3 },
                { xi.item.CROSSBOW_BOLT,          6, 3 },
            },
        },
    },
    [xi.zone.BASTOK_MINES] =
    {
        ['Griselda'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'GRISELDA_SHOP_DIALOG',
            stock =
            {
                { xi.item.LOAF_OF_IRON_BREAD,         100, 3 },
                { xi.item.BRETZEL,                     25, 2 },
                { xi.item.STRIP_OF_MEAT_JERKY,        120, 3 },
                { xi.item.PICKLED_HERRING,           1440, 2 }, -- *
                { xi.item.FLASK_OF_DISTILLED_WATER,    12, 3 },
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,  624, 1 }, -- *
                { xi.item.BOTTLE_OF_MELON_JUICE,     1100, 2 }, -- *
            },
        },
        ['Neigepance'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'NEIGEPANCE_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_GYSAHL_GREENS,      68, 3 },
                { xi.item.CHOCOBO_FEATHER,              8, 3 },
                { xi.item.DART,                        10, 1 },
                { xi.item.BLACK_CHOCOBO_FEATHER,     1239, 1 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,      12, 3 },
                { xi.item.PET_FOOD_BETA_BISCUIT,       90, 3 },
                { xi.item.JUG_OF_CARROT_BROTH,         90, 3 }, -- *Era
                { xi.item.JUG_OF_BUG_BROTH,           756, 3 }, -- *Era
                { xi.item.JUG_OF_HERBAL_BROTH,        138, 3 }, -- *Era
                { xi.item.JUG_OF_CARRION_BROTH,       756, 3 }, -- *Era
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CHOCOBO_MAZURKA, 55200, 3 },
            },
        },
    },
    [xi.zone.METALWORKS] =
    {
        ['Tomasa'] =
        {
            nationShop = xi.nation.BASTOK,
            shopDialog = 'TOMASA_SHOP_DIALOG',
            stock =
            {
                { xi.item.LOAF_OF_IRON_BREAD,         100, 3 },
                { xi.item.BRETZEL,                     25, 2 },
                { xi.item.SAUSAGE_ROLL,               873, 1 }, -- *
                { xi.item.BAKED_POPOTO,               320, 3 },
                { xi.item.SAUSAGE,                    156, 2 },
                { xi.item.HARD_BOILED_EGG,             80, 1 },
                { xi.item.BOWL_OF_PEBBLE_SOUP,        200, 3 },
                { xi.item.BOWL_OF_EGG_SOUP,          3269, 1 },
                { xi.item.FLASK_OF_DISTILLED_WATER,    12, 3 },
                { xi.item.BOTTLE_OF_MELON_JUICE,     1100, 2 },
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,  624, 1 }, -- *
            },
        },
    },
    [xi.zone.SOUTHERN_SAN_DORIA] =
    {
        ['Benaige'] =
        {
            nationShop = xi.nation.SANDORIA,
            shopDialog = 'RAIMBROYS_SHOP_DIALOG',
            shopDialogOffset = 1,
            stock =
            {
                { xi.item.POT_OF_CRYING_MUSTARD,      28, 3 },
                { xi.item.PINCH_OF_DRIED_MARJORAM,    48, 2 },
                { xi.item.BAG_OF_RYE_FLOUR,           40, 3 },
                { xi.item.BAG_OF_SAN_DORIAN_FLOUR,    61, 2 },
                { xi.item.POT_OF_MAPLE_SUGAR,         40, 2 },
                { xi.item.STICK_OF_CINNAMON,         260, 1 },
                { xi.item.EAR_OF_MILLIONCORN,         48, 1 },
                { xi.item.CHUNK_OF_ROCK_SALT,         15, 3 },
                { xi.item.FLASK_OF_DISTILLED_WATER,   12, 3 },
            },
            stockCOPafter = xi.item.BAG_OF_SAN_DORIAN_FLOUR,
            stockCOP =
            {
                { xi.item.BAG_OF_SEMOLINA,          2000, 2 },
                { xi.item.SPRIG_OF_CIBOL,            220, 3 },
            },
            stockWOTGafter = xi.item.FLASK_OF_DISTILLED_WATER,
            stockWOTG =
            {
                { xi.item.ZUCCHINI,                  492, 2 },
                { xi.item.CLUSTER_OF_PAPRIKA,        568, 2 },
            },
        },
        ['Ferdoulemiont'] =
        {
            nationShop = xi.nation.SANDORIA,
            shopDialog = 'FERDOULEMIONT_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_GYSAHL_GREENS,        68, 3 },
                { xi.item.CHOCOBO_FEATHER,                8, 3 },
                { xi.item.SCROLL_OF_KNIGHTS_MINNE,       18, 3 },
                { xi.item.SCROLL_OF_KNIGHTS_MINNE_II,   960, 3 },
                { xi.item.SCROLL_OF_KNIGHTS_MINNE_III, 5720, 3 },
                { xi.item.DART,                          10, 2 },
                { xi.item.BLACK_CHOCOBO_FEATHER,       1250, 1 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,        12, 3 },
                { xi.item.PET_FOOD_BETA_BISCUIT,         90, 3 },
                { xi.item.LA_THEINE_MILLET,            2205, 3 },
            },
            stockROTZafter = xi.item.PET_FOOD_BETA_BISCUIT,
            stockROTZ =
            {
                { xi.item.JUG_OF_CARROT_BROTH,           90, 3 }, -- *Era
                { xi.item.JUG_OF_BUG_BROTH,             756, 3 }, -- *Era
                { xi.item.JUG_OF_HERBAL_BROTH,          138, 3 }, -- *Era
                { xi.item.JUG_OF_CARRION_BROTH,         756, 3 }, -- *Era
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CHOCOBO_MAZURKA, 55200, 3 },
            },
        },
        ['Shilah'] =
        {
            nationShop = xi.nation.SANDORIA,
            shopDialog = 'SHILAH_SHOP_DIALOG',
            stock =
            {
                { xi.item.LOAF_OF_BLACK_BREAD,         120, 3 },
                { xi.item.LOAF_OF_WHITE_BREAD,         200, 2 },
                { xi.item.BOWL_OF_PULS,                600, 3 },
                { xi.item.BOWL_OF_DELICIOUS_PULS,     1200, 2 },
                { xi.item.PLATE_OF_MUSHROOM_RISOTTO,  5000, 1 },
                { xi.item.BOWL_OF_PEBBLE_SOUP,         200, 3 },
                { xi.item.BOWL_OF_VEGETABLE_SOUP,     1506, 2 },
                { xi.item.BOWL_OF_MUSHROOM_SOUP,      7000, 1 },
                { xi.item.SERVING_OF_BEAUGREEN_SAUTE, 1815, 2 },
                { xi.item.FLASK_OF_DISTILLED_WATER,     12, 3 },
                { xi.item.BOTTLE_OF_GRAPE_JUICE,       930, 2 },
                { xi.item.POT_OF_SAN_DORIAN_TEA,      2772, 1 },
            },
            stockCOP =
            {
                { xi.item.BUNCH_OF_ROYAL_GRAPES,      1400, 3 },
            },
        },
    },
    [xi.zone.NORTHERN_SAN_DORIA] =
    {
        ['Pirvidiauce'] =
        {
            nationShop = xi.nation.SANDORIA,
            shopDialog = 'PIRVIDIAUCE_SHOP_DIALOG',
            stock =
            {
                { xi.item.CERAMIC_FLOWERPOT,    1000, 3, },
                { xi.item.PILE_OF_RED_GRAVEL,   2205, 3, },
                { xi.item.ASH_CLOGS,             124, 3, },
                { xi.item.HOLLY_CLOGS,          1625, 2, },
                { xi.item.CHESTNUT_SABOTS,      9180, 1, },
                { xi.item.WOODEN_ARROW,            4, 3, },
                { xi.item.CROSSBOW_BOLT,           6, 2, },
                { xi.item.FLASK_OF_EYE_DROPS,    700, 3, }, -- *
                { xi.item.ANTIDOTE,              316, 3, },
                { xi.item.FLASK_OF_ECHO_DROPS,   800, 2, },
                { xi.item.POTION,                910, 1, },
                { xi.item.ETHER,                1775, 1, }, -- *
-- { xi.item.KINGDOM_WAYSTONE,    10500, 3, }, (Synergy)
            },
        },
    },
    [xi.zone.PORT_SAN_DORIA] =
    {
        ['Coullave'] =
        {
            nationShop = xi.nation.SANDORIA,
            shopDialog = 'COULLAVE_SHOP_DIALOG',
            stock =
            {
                { xi.item.LEATHER_RING,        1250, 3, },
                { xi.item.SILVER_EARRING,      1250, 2, },
                { xi.item.HACHIMAKI,            825, 2, },
                { xi.item.KENPOGI,             1245, 2, },
                { xi.item.TEKKO,                685, 2, },
                { xi.item.SITABAKI,             995, 2, },
                { xi.item.KYAHAN,               635, 2, },
                { xi.item.BAMBOO_STICK,         144, 2, },
                { xi.item.FLASK_OF_EYE_DROPS,   700, 3, }, -- *
                { xi.item.ANTIDOTE,             316, 3, },
                { xi.item.FLASK_OF_ECHO_DROPS,  800, 2, },
                { xi.item.POTION,               910, 1, },
                { xi.item.ETHER,               1775, 1, }, -- *
                { xi.item.GRENADE,             1204, 1, },
            },
        },
    },
    [xi.zone.WINDURST_WATERS] =
    {
        ['Ness_Rugetomal'] =
        {
            nationShop = xi.nation.WINDURST,
            shopDialog = 'NESSRUGETOMALL_SHOP_DIALOG',
            stock =
            {
                { xi.item.ACORN_COOKIE,               24, 3 },
                { xi.item.CINNA_COOKIE,               15, 2 },
                { xi.item.GINGER_COOKIE,              12, 1 },
                { xi.item.STRIP_OF_MEAT_JERKY,       120, 3 },
                { xi.item.CARP_SUSHI,                720, 1 },
                { xi.item.FLASK_OF_DISTILLED_WATER,   12, 3 },
                { xi.item.BOTTLE_OF_ORANGE_JUICE,    200, 2 },
                { xi.item.BOTTLE_OF_TOMATO_JUICE,    450, 1 }, -- *
                { xi.item.ROAST_PIPIRA,             2760, 3 }, -- *
                { xi.item.BOILED_CRAB,              1540, 2 }, -- *
                { xi.item.NEBIMONITE_BAKE,          1800, 1 },
            },
        },
        ['Taajiji'] =
        {
            nationShop = xi.nation.WINDURST,
            shopDialog = 'TAAJIJI_SHOP_DIALOG',
            stock =
            {
                { xi.item.TORTILLA,                        140, 3 },
                { xi.item.MUTTON_TORTILLA,                2240, 2 }, -- *
                { xi.item.DHALMEL_PIE,                    1964, 1 }, -- *
                { xi.item.BOWL_OF_PULS,                    600, 3 },
                { xi.item.PLATE_OF_MUSHROOM_RISOTTO,      5000, 1 },
                { xi.item.BOWL_OF_DHALMEL_STEW,           2595, 3 },
                { xi.item.BOWL_OF_WHITEFISH_STEW,        13184, 2 }, -- *
                { xi.item.SERVING_OF_SHALLOPS_TROPICALE, 12636, 1 },
                { xi.item.SERVING_OF_BEAUGREEN_SAUTE,     1815, 2 },
                { xi.item.FLASK_OF_DISTILLED_WATER,         12, 3 },
                { xi.item.BOTTLE_OF_ORANGE_JUICE,          200, 2 },
                { xi.item.CUP_OF_WINDURSTIAN_TEA,          260, 3 }, -- *
                { xi.item.ORANGE_KUCHEN,                  1115, 1 }, -- *
                { xi.item.DHALMEL_STEAK,                  1647, 2 }, -- *
                { xi.item.WINDURST_SALAD,                 2790, 3 }, -- *
            },
        },
        ['Shohrun-Tuhrun'] =
        {
            nationShop = xi.nation.WINDURST,
            shopDialog = 'SHOHRUNTUHRUN_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_CURE_III,       3624, 3 },
                { xi.item.SCROLL_OF_RAISE,          5754, 2 },
                { xi.item.SCROLL_OF_DIA_II,        11200, 2 },
                { xi.item.SCROLL_OF_BANISH_II,      9000, 2 },
                { xi.item.SCROLL_OF_PROTECT_II,     7074, 2 },
                { xi.item.SCROLL_OF_SHELL_II,      17600, 2 },
                { xi.item.SCROLL_OF_HASTE,         20000, 1 },
                { xi.item.SCROLL_OF_ENFIRE,         5160, 2 },
                { xi.item.SCROLL_OF_ENBLIZZARD,     4098, 2 },
                { xi.item.SCROLL_OF_ENAERO,         2500, 2 },
                { xi.item.SCROLL_OF_ENSTONE,        2030, 2 },
                { xi.item.SCROLL_OF_ENTHUNDER,      1515, 2 },
                { xi.item.SCROLL_OF_ENWATER,        7074, 2 },
            },
            stock65 =
            {
                { xi.item.SCROLL_OF_PROTECT_IV,   100000, 3 },
                { xi.item.SCROLL_OF_PROTECTRA_IV,  95000, 3 },
            },
            stockROTZafter = xi.item.SCROLL_OF_PROTECT_II,
            stockROTZ =
            {
                { xi.item.SCROLL_OF_DISPEL,        77600, 3 },
            },
        },
    },
    [xi.zone.WINDURST_WOODS] =
    {
        ['Quesse'] =
        {
            nationShop = xi.nation.WINDURST,
            shopDialog = 'QUESSE_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_GYSAHL_GREENS,       67, 3 },
                { xi.item.CHOCOBO_FEATHER,               8, 3 },
                { xi.item.DART,                         10, 2 },
                { xi.item.BLACK_CHOCOBO_FEATHER,      1250, 1 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,       12, 3 },
                { xi.item.PET_FOOD_BETA_BISCUIT,        89, 3 },
            },
            stockROTZafter = xi.item.PET_FOOD_BETA_BISCUIT,
            stockROTZ =
            {
                { xi.item.JUG_OF_CARROT_BROTH,          90, 3 }, -- *Era
                { xi.item.JUG_OF_BUG_BROTH,            756, 3 }, -- *Era
                { xi.item.JUG_OF_HERBAL_BROTH,         138, 3 }, -- *Era
                { xi.item.JUG_OF_CARRION_BROTH,        756, 3 }, -- *Era
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CHOCOBO_MAZURKA, 55200, 3 },
            },
        },
        ['Wije_Tiren'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'WIJETIREN_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,         700 }, -- *
                { xi.item.ANTIDOTE,                   316 },
                { xi.item.FLASK_OF_ECHO_DROPS,        800 },
                { xi.item.POTION,                     910 },
                { xi.item.ETHER,                     1775 }, -- *
                { xi.item.SCROLL_OF_HERB_PASTORAL,    108 },
                { xi.item.FLASK_OF_DISTILLED_WATER,    12 },
-- { xi.item.FEDERATION_WAYSTONE,      10400 }, (Synergy)
            },
        },
    },
    [xi.zone.MHAURA] =
    {
        ['Pikini-Mikini'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'PIKINIMIKINI_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,         700 }, -- *
                { xi.item.ANTIDOTE,                   316 },
                { xi.item.FLASK_OF_ECHO_DROPS,        800 },
                { xi.item.POTION,                     910 },
                { xi.item.ETHER,                     1775 }, -- *
                { xi.item.FLASK_OF_DISTILLED_WATER,    12 },
                { xi.item.SHEET_OF_PARCHMENT,        1980 },
                { xi.item.LUGWORM,                     12 },
                { xi.item.HATCHET,                    500 },
                { xi.item.STRIP_OF_MEAT_JERKY,        120 },
                { xi.item.DISH_OF_SALSA,              296 }, -- *
                -- { xi.item.MHAURA_WAYSTONE,          10500 }, (Synergy)
            },
        },
        ['Tya_Padolih'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'TYAPADOLIH_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_REGEN,       4320 },
                { xi.item.SCROLL_OF_REGEN_II,   15660 }, -- *
                { xi.item.SCROLL_OF_SLEEPGA,    11200 },
            },
            stockSOA =
            {
                { xi.item.SCROLL_OF_DISTRACT,   71344 }, -- *
                { xi.item.SCROLL_OF_FRAZZLE,    84912 }, -- *
            },
        },
    },
    [xi.zone.SELBINA] =
    {
        ['Dohdjuma'] =
        {
            fameArea = xi.fameArea.SELBINA_RABAO,
            shopDialog = 'DOHDJUMA_SHOP_DIALOG',
            stock =
            {
                { xi.item.BAG_OF_RYE_FLOUR,            40 },
                { xi.item.SCROLL_OF_SHEEPFOE_MAMBO,   259 },
                { xi.item.FLASK_OF_EYE_DROPS,         700 }, -- *
                { xi.item.ANTIDOTE,                   316 },
                { xi.item.FLASK_OF_DISTILLED_WATER,    12 },
                { xi.item.POTION,                     910 },
                { xi.item.LUGWORM,                     12 },
                { xi.item.JUG_OF_SELBINA_MILK,         61 },
                { xi.item.PICKLED_HERRING,           1440 }, -- *
                { xi.item.SERVING_OF_HERB_QUUS,      4984 },
-- { xi.item.SELBINA_WAYSTONE,         10500 }, (Synergy)
            },
        },
        ['Quelpia'] =
        {
            fameArea = xi.fameArea.SELBINA_RABAO,
            shopDialog = 'QUELPIA_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_CURE_II,      650 },
                { xi.item.SCROLL_OF_CURE_III,    3624 },
                { xi.item.SCROLL_OF_CURAGA_II,  11200 },
                { xi.item.SCROLL_OF_RAISE,       5754 },
                { xi.item.SCROLL_OF_HOLY,       35000 },
                { xi.item.SCROLL_OF_DIA_II,     11200 },
                { xi.item.SCROLL_OF_BANISH_II,   9000 },
                { xi.item.SCROLL_OF_PROTECT_II,  7074 },
                { xi.item.SCROLL_OF_SHELL_II,   17600 },
                { xi.item.SCROLL_OF_HASTE,      20000 },
                { xi.item.SCROLL_OF_ENFIRE,      5160 },
                { xi.item.SCROLL_OF_ENBLIZZARD,  4098 },
                { xi.item.SCROLL_OF_ENAERO,      2500 },
                { xi.item.SCROLL_OF_ENSTONE,     2030 },
                { xi.item.SCROLL_OF_ENTHUNDER,   1515 },
                { xi.item.SCROLL_OF_ENWATER,     7074 },
            },
            stockSOA =
            {
                { xi.item.SCROLL_OF_FLURRY,     34320 },
            },
        },
    },
    [xi.zone.SHIP_BOUND_FOR_MHAURA] =
    {
        ['Chhaya'] =
        {
            shopDialog = 'CHHAYA_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,       700 }, -- *
                { xi.item.ANTIDOTE,                 316 },
                { xi.item.FLASK_OF_ECHO_DROPS,      800 },
                { xi.item.POTION,                   910 },
                { xi.item.ETHER,                   1775 }, -- *
            },
        },
    },
    [xi.zone.SHIP_BOUND_FOR_MHAURA_PIRATES] =
    {
        ['Chhaya'] =
        {
            shopDialog = 'CHHAYA_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,       700 }, -- *
                { xi.item.ANTIDOTE,                 316 },
                { xi.item.FLASK_OF_ECHO_DROPS,      800 },
                { xi.item.POTION,                   910 },
                { xi.item.ETHER,                   1775 }, -- *
            },
        },
    },
    [xi.zone.SHIP_BOUND_FOR_SELBINA] =
    {
        ['Maera'] =
        {
            shopDialog = 'MAERA_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,       700 }, -- *
                { xi.item.ANTIDOTE,                 316 },
                { xi.item.FLASK_OF_ECHO_DROPS,      800 },
                { xi.item.POTION,                   910 },
                { xi.item.ETHER,                   1775 }, -- *
            },
        },
    },
    [xi.zone.SHIP_BOUND_FOR_SELBINA_PIRATES] =
    {
        ['Maera'] =
        {
            shopDialog = 'MAERA_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,       700 }, -- *
                { xi.item.ANTIDOTE,                 316 },
                { xi.item.FLASK_OF_ECHO_DROPS,      800 },
                { xi.item.POTION,                   910 },
                { xi.item.ETHER,                   1775 }, -- *
            },
        },
    },
    [xi.zone.PORT_JEUNO] =
    {
        ['Gekko'] =
        {
            shopDialog = 'DUTY_FREE_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,                 700 }, -- *
                { xi.item.ANTIDOTE,                           316 },
                { xi.item.FLASK_OF_ECHO_DROPS,                800 },
                { xi.item.POTION,                             910 },
                { xi.item.ETHER,                             1775 }, -- *
                { xi.item.ROLANBERRY,                         120 },
                { xi.item.COPY_OF_AUTUMNS_END_IN_GUSTABERG, 36000 },
                { xi.item.COPY_OF_ACOLYTES_GRIEF,           31224 },
            },
        },
    },
    [xi.zone.LOWER_JEUNO] =
    {
        ['Taza'] =
        {
            removeDefault = true, -- remove default action from IF to avoid flip-flopping trigger action
            shopDialog = 'WAAG_DEEG_SHOP_DIALOG',
            stock50 =
            {
                { xi.item.SCROLL_OF_SLEEP_II,      18720 },
            },
            stock55 =
            {
                { xi.item.SCROLL_OF_STONE_III,     19932 },
                { xi.item.SCROLL_OF_WATER_III,     22682 },
            },
            stock60 =
            {
                { xi.item.SCROLL_OF_AERO_III,      27744 },
            },
            stock65 =
            {
                { xi.item.SCROLL_OF_FIRE_III,      33306 },
                { xi.item.SCROLL_OF_BLIZZARD_III,  39368 },
            },
            stock70 =
            {
                { xi.item.SCROLL_OF_THUNDER_III,   45930 },
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_PROTECTRA_V,  119240 },
                { xi.item.SCROLL_OF_SHELLRA_V,    124540 },
                { xi.item.SCROLL_OF_DIA_III,      139135 },
                { xi.item.SCROLL_OF_SLOW_II,      139135 },
                { xi.item.SCROLL_OF_PARALYZE_II,  139135 },
                { xi.item.SCROLL_OF_PHALANX_II,   139135 },
                { xi.item.SCROLL_OF_QUAKE_II,     119180 },
                { xi.item.SCROLL_OF_FLOOD_II,     119180 },
                { xi.item.SCROLL_OF_TORNADO_II,   119180 },
                { xi.item.SCROLL_OF_FLARE_II,     119180 },
                { xi.item.SCROLL_OF_FREEZE_II,    119180 },
                { xi.item.SCROLL_OF_BURST_II,     119180 },
                { xi.item.SCROLL_OF_BIO_III,      139125 },
                { xi.item.SCROLL_OF_BLIND_II,     139125 },
            },
            stockROTZafter = xi.item.SCROLL_OF_SLEEP_II,
            stockROTZ =
            {
                { xi.item.SCROLL_OF_SLEEPGA,       11200 },
            },
        },
        ['Hasim'] =
        {
            shopDialog = 'WAAG_DEEG_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_BARSTONE,         156 },
                { xi.item.SCROLL_OF_BARWATER,         360 },
                { xi.item.SCROLL_OF_BARAERO,          930 },
                { xi.item.SCROLL_OF_BARFIRE,         1760 },
                { xi.item.SCROLL_OF_BARBLIZZARD,     3624 },
                { xi.item.SCROLL_OF_BARTHUNDER,      5754 },
                { xi.item.SCROLL_OF_BARSTONRA,        156 },
                { xi.item.SCROLL_OF_BARWATERA,        360 },
                { xi.item.SCROLL_OF_BARAERA,          930 },
                { xi.item.SCROLL_OF_BARFIRA,         1760 },
                { xi.item.SCROLL_OF_BARBLIZZARA,     3624 },
                { xi.item.SCROLL_OF_BARTHUNDRA,      5754 },
                { xi.item.SCROLL_OF_PROTECTRA_II,    7074 },
                { xi.item.SCROLL_OF_SHELLRA,         1760 },
            },
            stock40after = xi.item.SCROLL_OF_BARTHUNDRA,
            stock40 =
            {
                { xi.item.SCROLL_OF_CURAGA_II,      11200 },
                { xi.item.SCROLL_OF_SHELLRA_II,     14080 },
            },
            stock50after = xi.item.SCROLL_OF_BARTHUNDRA,
            stock50 =
            {
                { xi.item.SCROLL_OF_CURE_IV,        23400 },
                { xi.item.SCROLL_OF_PROTECT_III,    32000 },
                { xi.item.SCROLL_OF_PROTECTRA_III,  19200 },
            },
            stock55 =
            {
                { xi.item.SCROLL_OF_CURAGA_III,    19932 },
            },
            stock60 =
            {
                { xi.item.SCROLL_OF_SHELL_III,     26244 },
                { xi.item.SCROLL_OF_SHELLRA_III,   26244 },
            },
            stockSOAafter = xi.item.SCROLL_OF_SHELLRA_III,
            stockSOA =
            {
                -- { xi.item.SCROLL_OF_INUNDATION,     73500 }, (Disabled)
                { xi.item.SCROLL_OF_ADDLE,         130378 },
            },
        },
        ['Susu'] =
        {
            shopDialog = 'WAAG_DEEG_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_BARSLEEP,       244 },
                { xi.item.SCROLL_OF_BARPOISON,      400 },
                { xi.item.SCROLL_OF_BARPARALYZE,    780 },
                { xi.item.SCROLL_OF_BARBLIND,      2030 },
                { xi.item.SCROLL_OF_BARSILENCE,    4608 },
                { xi.item.SCROLL_OF_BARVIRUS,      9600 },
                { xi.item.SCROLL_OF_BARPETRIFY,   15120 },
                { xi.item.SCROLL_OF_BARSLEEPRA,     244 },
                { xi.item.SCROLL_OF_BARPOISONRA,    400 },
                { xi.item.SCROLL_OF_BARPALARYZRA,   780 },
                { xi.item.SCROLL_OF_BARBLINDRA,    2030 },
                { xi.item.SCROLL_OF_BARSILENCERA,  4608 },
                { xi.item.SCROLL_OF_BARVIRA,       9600 },
                { xi.item.SCROLL_OF_BARPETRA,     15120 },
                { xi.item.SCROLL_OF_SILENA,        2330 },
                { xi.item.SCROLL_OF_CURSNA,        8586 },
                { xi.item.SCROLL_OF_VIRUNA,       13300 },
                { xi.item.SCROLL_OF_STONA,        19200 },
                { xi.item.SCROLL_OF_BANISHGA_II,  20000 },
                { xi.item.SCROLL_OF_HOLY,         35000 },
            },
        },
        ['Creepstix'] =
        {
            shopDialog = 'JUNK_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_GOBLIN_GAVOTTE,   8160 },
                { xi.item.SCROLL_OF_PROTECTRA_II  ,   7074 },
                { xi.item.SCROLL_OF_SHELLRA,          1760 },
            },
        },
        ['Stinknix'] =
        {
            shopDialog = 'JUNK_SHOP_DIALOG',
            stock =
            {
                { xi.item.PINCH_OF_POISON_DUST,      560 }, -- *
                { xi.item.PINCH_OF_VENOM_DUST,      1035 },
                { xi.item.PINCH_OF_PARALYSIS_DUST,  2000 },
                { xi.item.IRON_ARROW,                  8 },
                { xi.item.CROSSBOW_BOLT,               6 },
                { xi.item.GRENADE,                  1204 },
                -- { xi.item.DUCHY_WAYSTONE,          10000 }, (Synergy)
            },
        },
        ['Pawkrix'] =
        {
            shopDialog = 'PAWKRIX_SHOP_DIALOG',
            stock =
            {
                { xi.item.BAG_OF_HORO_FLOUR,           40 },
                { xi.item.LOAF_OF_GOBLIN_BREAD,       300 },
                { xi.item.GOBLIN_PIE,                 650 },
                { xi.item.CHUNK_OF_GOBLIN_CHOCOLATE,   35 },
                { xi.item.GOBLIN_MUSHPOT,           10140 }, -- *
                { xi.item.BAG_OF_POISON_FLOUR,        515 },
                { xi.item.GOBLIN_DOLL,                500 },
            },
        },
        ['Yoskolo'] =
        {
            shopDialog = 'YOSKOLO_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_DISTILLED_WATER,       12 },
                { xi.item.BOTTLE_OF_ORANGE_JUICE,        200 },
                { xi.item.BOTTLE_OF_APPLE_JUICE,         325 }, -- *
                { xi.item.BOTTLE_OF_MELON_JUICE,        1100 }, -- *
                { xi.item.BOTTLE_OF_GRAPE_JUICE,         930 },
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,     624 }, -- *
                { xi.item.SERVING_OF_ICECAP_ROLANBERRY, 4712 }, -- *
                { xi.item.SCROLL_OF_FIRE_CAROL,         6380 },
                { xi.item.SCROLL_OF_ICE_CAROL,          7440 },
                { xi.item.SCROLL_OF_WIND_CAROL,         5940 },
                { xi.item.SCROLL_OF_EARTH_CAROL,        4600 },
                { xi.item.SCROLL_OF_LIGHTNING_CAROL,    7920 },
                { xi.item.SCROLL_OF_WATER_CAROL,        5000 },
                { xi.item.SCROLL_OF_LIGHT_CAROL,        4200 },
                { xi.item.SCROLL_OF_DARK_CAROL,         8400 },
            },
        },
    },
    [xi.zone.UPPER_JEUNO] =
    {
        ['Glyke'] =
        {
            shopDialog = 'GLYKE_SHOP_DIALOG',
            stock =
            {
                { xi.item.LOAF_OF_IRON_BREAD,         100 },
                { xi.item.TORTILLA,                   140 },
                { xi.item.LOAF_OF_WHITE_BREAD,        200 },
                { xi.item.BOWL_OF_PEA_SOUP,          1400 },
                { xi.item.BOWL_OF_TOMATO_SOUP,       2510 }, -- *
                { xi.item.CHEESE_SANDWICH,            820 }, -- *
                { xi.item.BOILED_CRAB,               1540 }, -- *
                { xi.item.SLICE_OF_ROAST_MUTTON,      720 },
                { xi.item.PICKLED_HERRING,           1440 }, -- *
                { xi.item.BAKED_APPLE,                540 }, -- *
                { xi.item.WINDURST_SALAD,            2790 }, -- *
                { xi.item.SERVING_OF_HERB_QUUS,      4734 }, -- *
                { xi.item.BOTTLE_OF_ORANGE_JUICE,     200 },
                { xi.item.BOTTLE_OF_APPLE_JUICE,      310 }, -- *
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,  580 }, -- *
                { xi.item.BOTTLE_OF_MELON_JUICE,     1080 }, -- *
                { xi.item.BOTTLE_OF_GRAPE_JUICE,      900 },
                { xi.item.FLASK_OF_ORANGE_AU_LAIT,    400 }, -- *
                { xi.item.FLASK_OF_APPLE_AU_LAIT,     570 }, -- *
            },
            stockTOAUafter = xi.item.BAKED_APPLE,
            stockTOAU =
            {
                { xi.item.CHERRY_MUFFIN,              910 }, -- *
            },
        },
        ['Areebah'] =
        {
            shopDialog = 'MP_SHOP_DIALOG',
            stock =
            {
                { xi.item.CHAMOMILE,           130 },
                { xi.item.WIJNRUIT,            120 },
                { xi.item.CARNATION,            60 },
                { xi.item.RED_ROSE,             80 },
                { xi.item.RAIN_LILY,            96 },
                { xi.item.LILAC,               120 },
                { xi.item.AMARYLLIS,           120 },
                { xi.item.MARGUERITE,          120 },
                -- { xi.item.BAG_OF_FLOWER_SEEDS, 520 }, (Synergy)
            },
            stockABYSSEA =
            {
                { xi.item.WATER_LILY,          1260 }, -- *Kaberno (Myoshu: Ichi)
                { xi.item.QUEEN_OF_THE_NIGHT,  1380 }, -- *Ranka (Gekka: Ichi)
            },
        },
    },
    [xi.zone.KAZHAM] =
    {
        ['Pahya_Lolohoiv'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'PAHYALOLOHOIV_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_DISTILLED_WATER,   12 },
                { xi.item.FLASK_OF_EYE_DROPS,        700 }, -- *
                { xi.item.ANTIDOTE,                  316 },
                { xi.item.FLASK_OF_ECHO_DROPS,       800 },
                { xi.item.POTION,                    910 },
                { xi.item.ETHER,                    1775 }, -- *
                { xi.item.VIAL_OF_FIEND_BLOOD,       605 },
                { xi.item.PINCH_OF_POISON_DUST,      560 }, -- *
            },
        },
        ['Nuh_Celodehki'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'NUHCELODENKI_SHOP_DIALOG',
            stock =
            {
                { xi.item.FISH_MITHKABOB,            3240 }, -- *
                { xi.item.BLACKENED_FROG,            3406 },
                { xi.item.ROAST_MUSHROOM,             688 }, -- *
                { xi.item.EEL_KABOB,                 3000 },
                { xi.item.BOTTLE_OF_PINEAPPLE_JUICE,  624 }, -- *
                { xi.item.WINDURST_SALAD,            2790 }, -- *
            },
        },
        ['Ghemi_Sinterilo'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'GHEMISENTERILO_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_PAMAMAS,           80 },
                { xi.item.KAZHAM_PINEAPPLE,           60 },
                { xi.item.MITHRAN_TOMATO,             40 },
                { xi.item.BUNCH_OF_KAZHAM_PEPPERS,    60 },
                { xi.item.STICK_OF_CINNAMON,         260 },
                { xi.item.KUKURU_BEAN,               120 },
                { xi.item.ELSHIMO_COCONUT,           172 },
                -- { xi.item.KAZHAM_WAYSTONE,         10500 }, (Synergy)
                { xi.item.AQUILARIA_LOG,            3128 },
            },
            stockWOTGafter = xi.item.ELSHIMO_COCONUT,
            stockWOTG =
            {
                { xi.item.ELSHIMO_PACHIRA_FRUIT,     352 }, -- *
            },
        },
        ['Khifo_Ryuhkowa'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'KHIFORYUHKOWA_SHOP_DIALOG',
            stock =
            {
                { xi.item.KUKRI,            6210 },
                { xi.item.RAM_DAO,         91476 }, -- *166,320 (x.55)
                { xi.item.BRONZE_SPEAR,      880 },
                { xi.item.SPEAR,           17640 },
                { xi.item.PARTISAN,        65688 }, -- *82,110 (x.8)
                { xi.item.CHESTNUT_CLUB,    1740 },
                { xi.item.BONE_CUDGEL,      5376 },
                { xi.item.CHESTNUT_WAND,    5712 },
                { xi.item.MAHOGANY_STAFF,  32340 },
                { xi.item.MAHOGANY_POLE,   64680 }, -- *107,800 (x.6)
                { xi.item.BATTLE_BOW,      43200 },
                { xi.item.HAWKEYE,            60 },
                { xi.item.BOOMERANG,        1750 },
                { xi.item.WOODEN_ARROW,        4 },
            },
        },
        ['Toji_Mumosulah'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'TOJIMUMOSULAH_SHOP_DIALOG',
            stock =
            {
                { xi.item.YELLOW_JAR,                  496 },
                { xi.item.BLOOD_STONE,                 104 },
                { xi.item.FANG_NECKLACE,              3816 },
                { xi.item.BONE_EARRING,               1812 },
                { xi.item.GEMSHORN,                   5160 },
                { xi.item.PEELED_CRAYFISH,              71 },
                { xi.item.BALL_OF_INSECT_PASTE,         40 },
                { xi.item.JUG_OF_FISH_BROTH,           179 }, -- *Era
                { xi.item.JUG_OF_SEEDBED_SOIL,         998 }, -- *
                { xi.item.HATCHET,                     500 },
                { xi.item.SCROLL_OF_ARMYS_PAEON_III,  3600 },
            },
            stockWOTGafter = xi.item.BONE_EARRING,
            stockWOTG =
            {
                { xi.item.SCROLL_OF_MONOMI_ICHI,      9590 },
            },
            stockABYSSEAafter = xi.item.JUG_OF_FISH_BROTH,
            stockABYSSEA =
            {
                { xi.item.JUG_OF_WORMY_BROTH, 200 }, -- *
            },
        },
        ['Mamerie'] =
        {
            fameArea = xi.fameArea.WINDURST,
            shopDialog = 'MAMERIE_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_GYSAHL_GREENS,       68 },
                { xi.item.CHOCOBO_FEATHER,               8 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,       12 },
                { xi.item.PET_FOOD_BETA_BISCUIT,        90 },
                { xi.item.JUG_OF_CARROT_BROTH,          90 }, -- *Era
                { xi.item.JUG_OF_BUG_BROTH,            756 }, -- *Era
                { xi.item.JUG_OF_HERBAL_BROTH,         138 }, -- *Era
                { xi.item.JUG_OF_CARRION_BROTH,        756 }, -- *Era
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CHOCOBO_MAZURKA, 55200 },
            },
        },
    },
    [xi.zone.NORG] =
    {
        ['Solby-Maholby'] =
        {
            fameArea = xi.fameArea.NORG,
            shopDialog = 'SOLBYMAHOLBY_SHOP_DIALOG',
            stock =
            {
                { xi.item.LUGWORM,                      9 },
                { xi.item.EARTH_SPIRIT_PACT,          450 },
                -- { xi.item.NORG_WAYSTONE,            10500 }, (Synergy)
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_KATON_SAN,     125212 },
                { xi.item.SCROLL_OF_HYOTON_SAN,    125212 },
                { xi.item.SCROLL_OF_HUTON_SAN,     125212 },
                { xi.item.SCROLL_OF_DOTON_SAN,     125212 },
                { xi.item.SCROLL_OF_RAITON_SAN,    125212 },
                { xi.item.SCROLL_OF_SUITON_SAN,    125212 },
            },
        },
    },
    [xi.zone.RABAO] =
    {
        ['Scamplix'] =
        {
            fameArea = xi.fameArea.SELBINA_RABAO,
            shopDialog = 'SCAMPLIX_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_DISTILLED_WATER,     12 },
                { xi.item.STRIP_OF_MEAT_JERKY,         120 },
                { xi.item.LOAF_OF_GOBLIN_BREAD,        300 },
                { xi.item.CACTUS_ARM,                  800 },
                -- { xi.item.RABAO_WAYSTONE,            10500 }, (Synergy)
                { xi.item.ETHER,                      1775 }, -- *
                { xi.item.THUNDERMELON,                325 },
                { xi.item.WATERMELON,                  200 },
                { xi.item.POTION,                      910 },
                { xi.item.ANTIDOTE,                    316 },
                { xi.item.FLASK_OF_BLINDING_POTION,   1200 },
                { xi.item.MYTHRIL_EARRING,            4500 },
                { xi.item.WATER_JUG,                   200 },
            },
        },
        ['Brave_Ox'] =
        {
            fameArea = xi.fameArea.SELBINA_RABAO,
            shopDialog = 'BRAVEOX_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_PROTECT_IV,    85000 },
                { xi.item.SCROLL_OF_PROTECTRA_IV,  81000 },
                { xi.item.SCROLL_OF_DISPEL,        70000 },
                { xi.item.SCROLL_OF_STUN,          35000 },
                { xi.item.SCROLL_OF_FLASH,         35000 },
                { xi.item.SCROLL_OF_BANISH_III,    86000 },
            },
            stock70 =
            {
                { xi.item.SCROLL_OF_RERAISE_III,  600000 },
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CRUSADE,      155925 },
            },
            stockWOTGafter = xi.item.SCROLL_OF_BANISH_III,
            stockWOTG =
            {
                { xi.item.SCROLL_OF_CURA,          21840 },
                { xi.item.SCROLL_OF_SACRIFICE,     67600 },
                { xi.item.SCROLL_OF_ESUNA,         70200 },
                { xi.item.SCROLL_OF_AUSPICE,       33660 },
            },
        },
        ['Generoit'] =
        {
            fameArea = xi.fameArea.SELBINA_RABAO,
            shopDialog = 'GENEROIT_SHOP_DIALOG',
            stock =
            {
                { xi.item.BUNCH_OF_GYSAHL_GREENS,       67 },
                { xi.item.CHOCOBO_FEATHER,               8 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,       12 },
                { xi.item.PET_FOOD_BETA_BISCUIT,        89 },
                { xi.item.JUG_OF_CARROT_BROTH,          90 }, -- *Era
                { xi.item.JUG_OF_BUG_BROTH,            756 }, -- *Era
                { xi.item.JUG_OF_HERBAL_BROTH,         138 }, -- *Era
                { xi.item.JUG_OF_CARRION_BROTH,        756 }, -- *Era
            },
            stock75 =
            {
                { xi.item.SCROLL_OF_CHOCOBO_MAZURKA, 55200 },
            },
        },
    },
    [xi.zone.AHT_URHGAN_WHITEGATE] =
    {
        ['Dwago'] =
        {
            shopDialog = 'DWAGO_SHOP_DIALOG',
            stock =
            {
                { xi.item.LUGWORM,                  9 },
                { xi.item.LITTLE_WORM,              3 },
                { xi.item.PET_FOOD_ALPHA_BISCUIT,  11 },
                { xi.item.PET_FOOD_BETA_BISCUIT,   82 },
                { xi.item.JUG_OF_BUG_BROTH,       786 }, -- *Era
            },
        },
        ['Mulnith'] =
        {
            shopDialog = 'MULNITH_SHOP_DIALOG',
            stock =
            {
                { xi.item.ROAST_MUSHROOM, 688, }, -- *
                { xi.item.SIS_KEBABI,    3700, }, -- *
                { xi.item.BALIK_SIS,     4700, }, -- *
            },
        },
        ['Rubahah'] =
        {
            shopDialog = 'RUBAHAH_SHOP_DIALOG',
            stock =
            {
                { xi.item.EAR_OF_MILLIONCORN,    57, }, -- *
                { xi.item.BAG_OF_IMPERIAL_FLOUR, 60, },
                { xi.item.BAG_OF_IMPERIAL_RICE,  68, },
                { xi.item.BAG_OF_COFFEE_BEANS,  948, }, -- *
            },
        },
        ['Mazween'] =
        {
            shopDialog = 'MAZWEEN_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_SLEEPGA,      11200 },
                { xi.item.SCROLL_OF_SLEEP_II,     18720 },
                { xi.item.SCROLL_OF_POISON_II,    25200 },
                { xi.item.SCROLL_OF_BIO_II,       14000 },
                { xi.item.SCROLL_OF_POISONGA,      5160 },
                { xi.item.SCROLL_OF_STONE_III,    19932 },
                { xi.item.SCROLL_OF_WATER_III,    22682 },
                { xi.item.SCROLL_OF_AERO_III,     27744 },
                { xi.item.SCROLL_OF_FIRE_III,     33306 },
                { xi.item.SCROLL_OF_BLIZZARD_III, 39368 },
                { xi.item.SCROLL_OF_THUNDER_III,  45930 },
                { xi.item.SCROLL_OF_ABSORB_TP,    27000 },
                { xi.item.SCROLL_OF_DRAIN_II,     30780 },
                { xi.item.SCROLL_OF_DREAD_SPIKES, 70560 },
            },
        },
        ['Gavrie'] =
        {
            shopDialog = 'GAVRIE_SHOP_DIALOG',
            stock =
            {
                { xi.item.FLASK_OF_EYE_DROPS,       700 }, -- *
                { xi.item.ANTIDOTE,                 316 },
                { xi.item.FLASK_OF_ECHO_DROPS,      800 },
                { xi.item.POTION,                   910 },
                { xi.item.ETHER,                   1775 }, -- *
                { xi.item.REMEDY,                  3360 },
                { xi.item.FLASK_OF_DISTILLED_WATER,  12 },
                { xi.item.CAN_OF_AUTOMATON_OIL,     500 }, -- *
                { xi.item.CAN_OF_AUTOMATON_OIL_P1, 1000 }, -- *
                { xi.item.CAN_OF_AUTOMATON_OIL_P2, 1500 }, -- *
                { xi.item.CAN_OF_AUTOMATON_OIL_P3, 2000 }, -- *
            },
        },
    },
    [xi.zone.AL_ZAHBI] =
    {
        ['Chayaya'] =
        {
            shopDialog = 'CHAYAYA_SHOP_DIALOG',
            stock =
            {
                { xi.item.DART,                       10 },
                { xi.item.HAWKEYE,                    60 },
                { xi.item.GRENADE,                  1204 },
                { xi.item.IRON_ARROW,                  8 },
                { xi.item.WARRIOR_DIE,             68000 },
                { xi.item.MONK_DIE,                22400 },
                { xi.item.WHITE_MAGE_DIE,           5000 },
                { xi.item.BLACK_MAGE_DIE,         108000 },
                { xi.item.RED_MAGE_DIE,            62000 },
                { xi.item.THIEF_DIE,               50400 },
                { xi.item.PALADIN_DIE,             90750 },
                { xi.item.DARK_KNIGHT_DIE,          2205 },
                { xi.item.BEASTMASTER_DIE,          26600 },
                { xi.item.BARD_DIE,                12780 },
                { xi.item.RANGER_DIE,               1300 },
            },
            stockWOTG =
            {
                { xi.item.DANCER_DIE,              63375 },
                { xi.item.SCHOLAR_DIE,             68250 },
            },
        },
    },
    [xi.zone.NASHMAU] =
    {
        ['Poporoon'] =
        {
            shopDialog = 'POPOROON_SHOP_DIALOG',
            stock =
            {
                { xi.item.LEATHER_HIGHBOOTS,  336, },
                { xi.item.LIZARD_LEDELSENS,  3438, },
                { xi.item.STUDDED_BOOTS,    11172, },
                { xi.item.SOCKS,            16000, }, -- *
                { xi.item.CUIR_HIGHBOOTS,   20532, },
                { xi.item.TIGER_LEDELSENS,  65528, }, -- *
            },
        },
        ['Chichiroon'] =
        {
            shopDialog = 'CHICHIROON_SHOP_DIALOG',
            stock =
            {
                { xi.item.BOLTERS_DIE,      99224, }, -- Abyssea
                { xi.item.CASTERS_DIE,      85500, },
            },
            stockSOA =
            {
                { xi.item.GEOMANCER_DIE,    69288, },
                { xi.item.RUNE_FENCER_DIE,  73920, },
            },
        },
        ['Jajaroon'] =
        {
            shopDialog = 'JAJAROON_SHOP_DIALOG',
            stock =
            {
                { xi.item.FIRE_CARD,           75, }, -- *
                { xi.item.ICE_CARD,            75, }, -- *
                { xi.item.WIND_CARD,           75, }, -- *
                { xi.item.EARTH_CARD,          75, }, -- *
                { xi.item.THUNDER_CARD,        75, }, -- *
                { xi.item.WATER_CARD,          75, }, -- *
                { xi.item.LIGHT_CARD,          75, }, -- *
                { xi.item.DARK_CARD,           75, }, -- *
                { xi.item.TRUMP_CARD,         151, }, -- *
                { xi.item.CORSAIR_DIE,        316, },
                { xi.item.NINJA_DIE,          600, },
                { xi.item.BLUE_MAGE_DIE,     3525, },
                { xi.item.DRAGOON_DIE,       9216, },
                { xi.item.SAMURAI_DIE,      35200, },
                { xi.item.SUMMONER_DIE,     40000, },
                { xi.item.PUPPETMASTER_DIE, 82500, },
            },
        },
        ['Yoyoroon'] =
        {
            shopDialog = 'YOYOROON_SHOP_DIALOG',
            stock =
            {
                { xi.item.TENSION_SPRING,  9940, }, -- *
                { xi.item.LOUDSPEAKER,     9940, }, -- *
                { xi.item.ACCELERATOR,     9940, }, -- *
                { xi.item.ARMOR_PLATE,     9940, }, -- *
                { xi.item.STABILIZER,      9940, }, -- *
                { xi.item.MANA_JAMMER,     9940, }, -- *
                { xi.item.AUTO_REPAIR_KIT, 9940, }, -- *
                { xi.item.MANA_TANK,       9940, }, -- *
                { xi.item.SHOCK_ABSORBER, 14925, }, -- *
                { xi.item.VOLT_GUN,       14925, }, -- *
                { xi.item.STEALTH_SCREEN, 14925, }, -- *
                { xi.item.INHIBITOR,      19925, }, -- *
                { xi.item.MANA_BOOSTER,   19925, }, -- *
                { xi.item.SCOPE,          19925, }, -- *
                { xi.item.DAMAGE_GAUGE,   19925, }, -- *
                { xi.item.MANA_CONSERVER, 19925, }, -- *
            },
        },
        ['Mamaroon'] =
        {
            shopDialog = 'MAMAROON_SHOP_DIALOG',
            stock =
            {
                { xi.item.SCROLL_OF_STUN,        27000 },
                { xi.item.SCROLL_OF_ENFIRE,       5160 },
                { xi.item.SCROLL_OF_ENBLIZZARD,   4098 },
                { xi.item.SCROLL_OF_ENAERO,       2500 },
                { xi.item.SCROLL_OF_ENSTONE,      2030 },
                { xi.item.SCROLL_OF_ENTHUNDER,    1515 },
                { xi.item.SCROLL_OF_ENWATER,      7074 },
                { xi.item.SCROLL_OF_SHOCK_SPIKES, 9000 },
                { xi.item.WHITE_PUPPET_TURBAN,   39950 }, -- *
                { xi.item.BLACK_PUPPET_TURBAN,   39950 }, -- *
            },
        },
    },
    [xi.zone.SOUTHERN_SAN_DORIA_S] =
    {
        ['Geltpix'] =
        {
            shopDialog = 'DONT_HURT_GELTPIX',
            stock =
            {
                { xi.item.HI_POTION,                2500 }, -- *
                { xi.item.HI_ETHER,                 4125 }, -- *
                { xi.item.HATCHET,                   500 },
                { xi.item.ASPHODEL,                  100 },
                { xi.item.FLASK_OF_DISTILLED_WATER,   12 }, -- *
                { xi.item.BAG_OF_HORO_FLOUR,          40 }, -- *
                { xi.item.LOAF_OF_GOBLIN_BREAD,      300 }, -- *
                { xi.item.BOWL_OF_GOBLIN_STEW,      3900 }, -- *
            },
        },
    },
    [xi.zone.BASTOK_MARKETS_S] =
    {
        ['Blingbrix'] =
        {
            shopDialog = 'BLINGBRIX_SHOP_DIALOG',
            stock =
            {
                { xi.item.HI_POTION,                2500 }, -- *
                { xi.item.HI_ETHER,                 4125 }, -- *
                { xi.item.PICKAXE,                   200 },
                { xi.item.SICKLE,                    300 },
                { xi.item.FLASK_OF_DISTILLED_WATER,   12 }, -- *
                { xi.item.BAG_OF_HORO_FLOUR,          40 }, -- *
                { xi.item.LOAF_OF_GOBLIN_BREAD,      300 }, -- *
                { xi.item.BOWL_OF_GOBLIN_STEW,      3900 }, -- *
            },
        },
    },
    [xi.zone.FORT_KARUGO_NARUGO_S] =
    {
        ['Spondulix'] =
        {
            shopDialog = 'SPONDULIX_SHOP_DIALOG',
            stock =
            {
                { xi.item.HI_POTION,                  2500 }, -- *
                { xi.item.HI_ETHER,                   4125 }, -- *
                { xi.item.LUMP_OF_KARUGO_NARUGO_CLAY, 3035 },
            },
        },
    },
}

-----------------------------------
-- Scroll Vendor Overrides
-- iterates through the table above, inserting conditional items as needed, then showing the appropriate shop
-----------------------------------

-- inserts a single item or a table of items into stock
-- optionally, inserts after a particular itemid in the stock table
local addStockToTable = function(stock, newStock, afterItemId)
    if type(newStock) ~= 'table' then
        return
    end

    -- if no afterItem-index is found, we will insert at the end
    local index = #stock + 1
    if afterItemId then
        for k, v in ipairs(stock) do
            if v[1] == afterItemId then
                index = k + 1
            end
        end
    end

    if type(newStock[1]) ~= 'table' then
        -- single item
        table.insert(stock, index, newStock)
    else
        -- newStock is table of items
        for _, newStockItem in ipairs(newStock) do
            table.insert(stock, index, newStockItem)
            index = index + 1
        end
    end
end

for zoneId, npcs in pairs(npcOverrides) do
    local zoneName = zxi.zoneName[zoneId]

    for npcName, npcData in pairs(npcs) do
        local shopDialog = npcData.shopDialog
        local nationShop = npcData.nationShop
        local fameArea   = npcData.fameArea
        local npcMsg     = zones[zoneId].text[shopDialog]
        local npcLuaPath = fmt('xi.zones.{}.npcs.{}', zoneName, npcName)

        -- NPC scripts load after modules, and LoadLuaObjectFromFile installs them with
        -- sol::update_if_empty, so a table created here first would silently discard the
        -- real script and every hook this module does not replace (Olwyn/Ness Rugetomal
        -- onTrade, Melloa/Tomasa onSpawn). Only an NPC with no base script gets a
        -- pre-created table; otherwise the override defers until the script loads.
        local npcScript = io.open(fmt('./scripts/zones/{}/npcs/{}.lua', zoneName, npcName), 'r')
        if npcScript then
            npcScript:close()
        else
            xi.module.ensureTable(npcLuaPath)
        end

        if npcData.removeDefault then
            zxi.npcHelpers.removeDefaultHandler(zoneId, npcName)
        end

        -- add all relevant stock to table (deep copy instead of direct assignment)
        local stock = {}
        addStockToTable(stock, npcData.stock)

        -- add any level-cap restricted items
        for _, lvlCap in pairs({ 40, 50, 55, 60, 65, 70, 75 }) do
            if xi.settings.main.MAX_LEVEL >= lvlCap then
                local keyName = fmt('stock{}', lvlCap)
                local capStock = npcData[keyName]
                if capStock then
                    addStockToTable(stock, capStock, npcData[keyName..'after'])
                end
            end
        end

        -- add any content-restricted items by checking the ENABLE_* server setting
        for k, v in pairs(xi.settings.main) do
            local prefix = 'ENABLE_'
            if string.sub(k, 1, #prefix) == prefix then
                -- if expansion is enabled, insert the items
                local keyName = fmt('stock{}', string.sub(k, #prefix + 1, #k))
                local expansionStock = npcData[keyName]
                if
                    expansionStock and
                    ((type(v) == 'number' and v == 1) or
                    (type(v) == 'boolean' and v))
                then
                    addStockToTable(stock, expansionStock, npcData[keyName..'after'])
                end
            end
        end

        m:addOverride(fmt('{}.onTrigger', npcLuaPath), function(player, npc)
            if #stock == 0 then
                -- TODO fix this message if 3rd parameter of this binding is fixed to utilize the sender parameter
                player:printToPlayer(fmt('Apologies, {}. I have no stock at this time', npc:getName(), player:getName()), xi.msg.channel.SAY, npc:getName())
            else
                if npcMsg then
                    player:showText(npc, npcMsg + (npcData.shopDialogOffset or 0))
                end

                if nationShop ~= nil then
                    xi.shop.nation(player, stock, nationShop)
                else
                    xi.shop.general(player, stock, fameArea)
                end
            end
        end)
    end
end

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Nilerouche.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.LUFAISE_FLY,         108, },
        { xi.item.CLOTHESPOLE,        2640, },
        { xi.item.ARROWWOOD_LOG,        20, },
        { xi.item.ELM_LOG,            7800, },
-- { xi.item.SAFEHOLD_WAYSTONE, 10000, }, (Synergy)
    }

-- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 2, { xi.item.LITTLE_WORM,                 4 }) -- *
        table.insert(stock, 4, { xi.item.SINGLE_HOOK_FISHING_ROD, 11000 }) -- *
        table.insert(stock, 7, { xi.item.HATCHET,                   500 }) -- *
    end

    -- Bonus wares for COP completion
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.DAWN then
        table.insert(stock, 8, { xi.item.ACORN,                          100 }) -- *
        table.insert(stock, 9, { xi.item.CLUMP_OF_WINDURSTIAN_TEA_LEAVES, 26 }) -- *
        table.insert(stock, 10, { xi.item.PINCH_OF_CLUSTER_ASH,         1015 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.NILEROUCHE_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Mazuro-Oozuro.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.SCROLL_OF_CURE_II,    650, }, -- *
        { xi.item.SCROLL_OF_BANISH_II, 9000, }, -- *
    }

    -- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 3, { xi.item.SCROLL_OF_BANISH_III, 66000 })
        table.insert(stock, 4, { xi.item.SCROLL_OF_HOLY,       32200 }) -- *
    end

    -- Bonus wares for COP completion
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.DAWN then
        table.insert(stock, 5, { xi.item.SCROLL_OF_PROTECTRA_IV, 77500 }) -- *
        table.insert(stock, 6, { xi.item.SCROLL_OF_SHELLRA_IV,   82172 }) -- *
        table.insert(stock, 7, { xi.item.SCROLL_OF_INVISIBLE,     5754 }) -- *
        table.insert(stock, 8, { xi.item.SCROLL_OF_SNEAK,         2500 }) -- *
        table.insert(stock, 9, { xi.item.SCROLL_OF_DEODORIZE,     1295 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.MAZUROOOZURO_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Komalata.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.STRIP_OF_MEAT_JERKY,     120, },
        { xi.item.CHUNK_OF_ROCK_SALT,       16, },
        { xi.item.BAG_OF_RYE_FLOUR,         40, },
        { xi.item.FLASK_OF_DISTILLED_WATER, 12, },
    }

    -- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        stock =
        {
            { xi.item.BOTTLE_OF_APPLE_VINEGAR,  88, },
            { xi.item.LOAF_OF_BLACK_BREAD,     120, },
            { xi.item.STRIP_OF_MEAT_JERKY,     120, },
            { xi.item.CHUNK_OF_ROCK_SALT,       16, },
            { xi.item.BAG_OF_RYE_FLOUR,         40, },
            { xi.item.BAG_OF_SAN_DORIAN_FLOUR,  60, },
            { xi.item.SAN_DORIAN_CARROT,        32, },
            { xi.item.EAR_OF_MILLIONCORN,       48, },
            { xi.item.SPRIG_OF_APPLE_MINT,     316, },
            { xi.item.FLASK_OF_DISTILLED_WATER, 12, },
        }
    end

    -- Bonus wares for COP completion
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.DAWN then
        stock =
        {
            { xi.item.BOTTLE_OF_APPLE_VINEGAR,         88, },
            { xi.item.FLASK_OF_OLIVE_OIL,              16, },
            { xi.item.POT_OF_MAPLE_SUGAR,              41, },
            { xi.item.LOAF_OF_BLACK_BREAD,            120, },
            { xi.item.STRIP_OF_MEAT_JERKY,            120, },
            { xi.item.SMOKED_SALMON,                  248, },
            { xi.item.CHUNK_OF_ROCK_SALT,              16, },
            { xi.item.BAG_OF_RYE_FLOUR,                40, },
            { xi.item.BAG_OF_SAN_DORIAN_FLOUR,         60, },
            { xi.item.SAN_DORIAN_CARROT,               32, },
            { xi.item.BUNCH_OF_SAN_DORIAN_GRAPES,      80, },
            { xi.item.EAR_OF_MILLIONCORN,              48, },
            { xi.item.LA_THEINE_CABBAGE,               24, },
            { xi.item.SPRIG_OF_APPLE_MINT,            316, },
            { xi.item.SPRIG_OF_MISAREAUX_PARSLEY,     265, },
            { xi.item.FLASK_OF_DISTILLED_WATER,        12, },
            { xi.item.JUG_OF_SELBINA_MILK,             63, },
        }
    end

    player:showText(npc, zones[player:getZoneID()].text.KOMALATA_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Migran.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.TUNIC,         1400, }, -- *
        { xi.item.HOLLY_CLOGS,   1625, },
    }

    -- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 3, { xi.item.BLACK_TUNIC,    10356 }) -- *
        table.insert(stock, 4, { xi.item.CHESTNUT_SABOTS, 9180 }) -- *
    end

    -- Bonus wares for COP completion
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.DAWN then
        table.insert(stock, 5, { xi.item.VIR_SUBLIGAR,    8000000 })
        table.insert(stock, 6, { xi.item.FEMINA_SUBLIGAR, 8000000 })
    end

    player:showText(npc, zones[player:getZoneID()].text.MIGRAN_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Misseulieu.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.BRASS_HARNESS,  2485, },
        { xi.item.BRASS_LEGGINGS, 1240, }, -- *
    }

    -- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 3, { xi.item.PADDED_ARMOR, 31188 }) -- *
        table.insert(stock, 4, { xi.item.LEGGINGS,     15594 }) -- *
    end

    -- Bonus wares for COP completion
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.DAWN then
        table.insert(stock, 5, { xi.item.BARONE_COSCIALES, 284217 }) -- *
        table.insert(stock, 6, { xi.item.BARONE_GAMBIERAS, 295431 }) -- *
        table.insert(stock, 7, { xi.item.BARONE_MANOPOLAS, 341071 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.MISSEULIEU_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Caiphimonride.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.DAGGER,    2030, },
        { xi.item.CRUDE_ARROW,  4, }, -- *
    }

    -- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 3, { xi.item.IRON_ARROW, 8 }) -- *
        table.insert(stock, 4, { xi.item.BULLET,   100 }) -- *
        table.insert(stock, 5, { xi.item.VOULGE, 20762 })
    end

    player:showText(npc, zones[player:getZoneID()].text.CAIPHIMONRIDE_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Tavnazian_Safehold.npcs.Melleupaux.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.LONGSWORD, 9216, },
        { xi.item.RUSTY_BOLT,   4, },
    }

    -- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 3, { xi.item.MYTHRIL_BOLT, 25 }) -- *
        table.insert(stock, 3, { xi.item.DART,         10 }) -- *
        table.insert(stock, 4, { xi.item.FALX,      37296 })
    end

    player:showText(npc, zones[player:getZoneID()].text.MELLEUPAUX_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

-----------------------------------
-- Other Vendor Overrides
-----------------------------------

m:addOverride('xi.zones.Southern_San_dOria.npcs.Ostalie.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.LEATHER_BELT,          425, 3 },
        { xi.item.LIZARD_BELT,          2700, 3 },
        { xi.item.SILVER_BELT,         11172, 1 },
        { xi.item.CIRCLET,               160, 3 },
        { xi.item.ROBE,                  240, 3 },
        { xi.item.CUFFS,                 132, 3 },
        { xi.item.SLOPS,                 192, 3 },
        { xi.item.FLASK_OF_EYE_DROPS,    700, 3 }, -- *
        { xi.item.ANTIDOTE,              316, 3 },
        { xi.item.FLASK_OF_ECHO_DROPS,   800, 2 },
        { xi.item.POTION,                910, 1 },
        { xi.item.ETHER,                1775, 1 }, -- *
        { xi.item.PICKAXE,               200, 3 },
        { xi.item.HATCHET,               500, 3 },
    }

    -- Thief's tools.
    if GetNationRank(player:getNation()) >= 2 then -- Player nation rank 2 or 3.
        table.insert(stock, { xi.item.SET_OF_THIEFS_TOOLS, 3999, 3 })
    end

    -- Living Key.
    local sandyNationRank  = GetNationRank(xi.nation.SANDORIA)
    local bastokNationRank = GetNationRank(xi.nation.BASTOK)
    local windyNationRank  = GetNationRank(xi.nation.WINDURST)
    if
        (sandyNationRank == bastokNationRank and sandyNationRank == windyNationRank) or                       -- All 3 nations tied.
        (sandyNationRank ~= bastokNationRank and sandyNationRank ~= windyNationRank and sandyNationRank == 3) -- Nation not tied and nation last.
    then
        table.insert(stock, { xi.item.LIVING_KEY, 5308, 3 })
    end

    player:showText(npc, zones[player:getZoneID()].text.OSTALIE_SHOP_DIALOG)
    xi.shop.nation(player, stock, xi.nation.SANDORIA)
end)

m:addOverride('xi.zones.Bastok_Mines.npcs.Boytz.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.BRASS_FLOWERPOT,      1000, 3 },
        { xi.item.PICKAXE,               200, 3 },
        { xi.item.FLASK_OF_EYE_DROPS,    700, 3 }, -- *
        { xi.item.ANTIDOTE,              316, 3 },
        { xi.item.FLASK_OF_ECHO_DROPS,   800, 2 },
        { xi.item.POTION,                910, 2 },
        { xi.item.ETHER,                1775, 1 }, -- *
        { xi.item.WOODEN_ARROW,            4, 2 },
        { xi.item.IRON_ARROW,              8, 3 },
        { xi.item.CROSSBOW_BOLT,           6, 3 },
-- { xi.item.REPUBLIC_WAYSTONE,   10500, 3 }, (Synergy)
    }

    -- Thief's tools.
    if GetNationRank(player:getNation()) >= 2 then -- Player nation rank 2 or 3.
        table.insert(stock, { xi.item.SET_OF_THIEFS_TOOLS, 3960, 3 })
    end

    -- Living Key.
    local sandyNationRank  = GetNationRank(xi.nation.SANDORIA)
    local bastokNationRank = GetNationRank(xi.nation.BASTOK)
    local windyNationRank  = GetNationRank(xi.nation.WINDURST)
    if
        (bastokNationRank == sandyNationRank and bastokNationRank == windyNationRank) or                        -- All 3 nations tied.
        (bastokNationRank ~= sandyNationRank and bastokNationRank ~= windyNationRank and bastokNationRank == 3) -- Nation not tied and nation last.
    then
        table.insert(stock, { xi.item.LIVING_KEY, 5258, 3 })
    end

    player:showText(npc, zones[player:getZoneID()].text.BOYTZ_SHOP_DIALOG)
    xi.shop.nation(player, stock, xi.nation.BASTOK)
end)

m:addOverride('xi.zones.Windurst_Waters.npcs.Orez-Ebrez.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.HEADGEAR,          1936, 3 },
        { xi.item.CIRCLET,            160, 2 },
        { xi.item.POETS_CIRCLET,     2070, 2 },
        { xi.item.HACHIMAKI,          825, 3 },
        { xi.item.COTTON_HEADBAND,   2000, 3 },
        { xi.item.BRONZE_CAP,         168, 3 },
        { xi.item.COTTON_HEADGEAR,   8918, 2 },
        { xi.item.LEATHER_BANDANA,    440, 2 },
        { xi.item.FLAX_HEADBAND,    16000, 2 },
        { xi.item.COTTON_HACHIMAKI,  4884, 2 },
        { xi.item.BRASS_CAP,         1635, 3 },
        { xi.item.WOOL_HAT,         12138, 2 },
        { xi.item.RED_CAP,          20000, 1 },
        { xi.item.SOIL_HACHIMAKI,   13392, 1 },
    }

    -- Windshear Hat sold after quest
    if player:getQuestStatus(xi.questLog.WINDURST, xi.quest.id.windurst.HAT_IN_HAND) == xi.questStatus.QUEST_COMPLETED then
        table.insert(stock, 9, { xi.item.WINDSHEAR_HAT, 780, 3 }) -- *
    end

    player:showText(npc, zones[xi.zone.WINDURST_WATERS].text.OREZEBREZ_SHOP_DIALOG)
    xi.shop.nation(player, stock, xi.nation.WINDURST)
end)

m:addOverride('xi.zones.Windurst_Waters.npcs.Upih_Khachla.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.PINCH_OF_DRIED_MARJORAM,   48, 3 },
        { xi.item.CHAMOMILE,                130, 2 },
        { xi.item.WIJNRUIT,                 120, 1 },
        { xi.item.FLASK_OF_EYE_DROPS,       700, 3 }, -- *
        { xi.item.ANTIDOTE,                 316, 3 },
        { xi.item.FLASK_OF_ECHO_DROPS,      800, 2 },
        { xi.item.POTION,                   910, 1 },
        { xi.item.ETHER,                   1775, 2 }, -- *
        { xi.item.GRENADE,                 1204, 1 },
        { xi.item.PINCH_OF_TWINKLE_POWDER,  385, 3 },
        { xi.item.ONZ_OF_DESALINATOR,      4400, 3 },
        { xi.item.ONZ_OF_SALINATOR,        4400, 3 },
        { xi.item.PICKAXE,                  200, 3 },
        { xi.item.SICKLE,                   300, 3 },
    }

    -- Thief's tools.
    if GetNationRank(player:getNation()) >= 2 then -- Player nation rank 2 or 3.
        table.insert(stock, { xi.item.SET_OF_THIEFS_TOOLS, 3999, 3 })
    end

    -- Living Key.
    local sandyNationRank  = GetNationRank(xi.nation.SANDORIA)
    local bastokNationRank = GetNationRank(xi.nation.BASTOK)
    local windyNationRank  = GetNationRank(xi.nation.WINDURST)
    if
        (windyNationRank == sandyNationRank and windyNationRank == bastokNationRank) or                       -- All 3 nations tied.
        (windyNationRank ~= sandyNationRank and windyNationRank ~= bastokNationRank and windyNationRank == 3) -- Nation not tied and nation last.
    then
        table.insert(stock, { xi.item.LIVING_KEY, 5308, 3 })
    end

    player:showText(npc, zones[player:getZoneID()].text.UPIHKHACHLA_SHOP_DIALOG)
    xi.shop.nation(player, stock, xi.nation.WINDURST)
end)

m:addOverride('xi.zones.Upper_Jeuno.npcs.Antonia.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.MYTHRIL_ROD,       6256 },
        { xi.item.OAK_CUDGEL,       11232 },
        { xi.item.MYTHRIL_MACE,     18048 },
        { xi.item.WARHAMMER,         6558 },
        { xi.item.OAK_POLE,         37440 },
        { xi.item.HALBERD,          40095 }, -- *44,550 (x.9)
        { xi.item.SCYTHE,           10596 },
        { xi.item.IRON_ARROW,           8 },
    }

    -- Bonus wares if Rank 10
    if
        player:getRank(xi.nation.BASTOK) >= 10 or
        player:getRank(xi.nation.SANDORIA) >= 10 or
        player:getRank(xi.nation.WINDURST) >= 10
    then
        table.insert(stock, 2, { xi.item.DARKSTEEL_ROD,   53122 }) -- *
        table.insert(stock, 5, { xi.item.DARKSTEEL_MACE,  62348 }) -- *
        table.insert(stock, 9, { xi.item.DARKSTEEL_LANCE, 68912 }) -- *
        table.insert(stock, 12, { xi.item.SILVER_ARROW,      18 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.VIETTES_SHOP_DIALOG)
    xi.shop.general(player, stock, xi.fameArea.JEUNO)
end)

m:addOverride('xi.zones.Upper_Jeuno.npcs.Coumuna.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.MYTHRIL_CLAWS,    29760 },
        { xi.item.KATARS,           15488 },
        { xi.item.MYTHRIL_KNIFE,    14560 },
        { xi.item.KRIS,             12096 },
        { xi.item.MYTHRIL_DEGEN,    31000 },
        { xi.item.KNIGHTS_SWORD,    55413 }, -- * 85,250 (x.65)
        { xi.item.TWO_HANDED_SWORD, 13926 },
        { xi.item.MYTHRIL_AXE,      43740 }, -- * 48,600 (x.9)
        { xi.item.GREATAXE,          4550 },
    }

    -- Bonus wares if Rank 10
    if
        player:getRank(xi.nation.BASTOK) >= 10 or
        player:getRank(xi.nation.SANDORIA) >= 10 or
        player:getRank(xi.nation.WINDURST) >= 10
    then
        table.insert(stock, 2, { xi.item.DARKSTEEL_CLAWS, 62496 }) -- *
        table.insert(stock, 5, { xi.item.DARKSTEEL_KNIFE, 59520 }) -- *
        table.insert(stock, 11, { xi.item.DARKSTEEL_AXE,  65630 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.VIETTES_SHOP_DIALOG)
    xi.shop.general(player, stock, xi.fameArea.JEUNO)
end)

m:addOverride('xi.zones.Upper_Jeuno.npcs.Deadly_Minnow.onTrigger', function(player, npc)
        local stock =
        {
            { xi.item.STUDDED_BANDANA, 14326 },
            { xi.item.SILVER_MASK,     22800 },
            { xi.item.BANDED_HELM,     47025 },
            { xi.item.STUDDED_VEST,    22800 },
            { xi.item.SILVER_MAIL,     35200 },
            { xi.item.BANDED_MAIL,     72600 },
            { xi.item.STUDDED_GLOVES,  11970 },
            { xi.item.SILVER_MITTENS,  18800 },
            { xi.item.GAUNTLETS,       25920 },
            { xi.item.MUFFLERS,        38775 },
        }

    -- Bonus wares if Rank 10
    if
        player:getRank(xi.nation.BASTOK) >= 10 or
        player:getRank(xi.nation.SANDORIA) >= 10 or
        player:getRank(xi.nation.WINDURST) >= 10
    then
        table.insert(stock, 4, { xi.item.BASCINET, 78968 }) -- *
        table.insert(stock, 12, { xi.item.DARKSTEEL_MUFFLERS, 65113 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.DURABLE_SHIELDS_SHOP_DIALOG)
    xi.shop.general(player, stock, xi.fameArea.JEUNO)
end)

m:addOverride('xi.zones.Upper_Jeuno.npcs.Khe_Chalahko.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.SALLET,         31860 },
        { xi.item.BREASTPLATE,    49140 },
        { xi.item.CUISSES,        37800 },
        { xi.item.PLATE_LEGGINGS, 23760 },
        { xi.item.BREECHES,       57750 },
        { xi.item.SOLLERETS,      35475 },
    }

    -- Bonus wares if Rank 10
    if
        player:getRank(xi.nation.BASTOK) >= 10 or
        player:getRank(xi.nation.SANDORIA) >= 10 or
        player:getRank(xi.nation.WINDURST) >= 10
    then
        table.insert(stock, 6, { xi.item.DARKSTEEL_BREECHES,  96976 }) -- *
        table.insert(stock, 8, { xi.item.DARKSTEEL_SOLLERETS, 59571 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.DURABLE_SHIELDS_SHOP_DIALOG)
    xi.shop.general(player, stock, xi.fameArea.JEUNO)
end)

m:addOverride('xi.zones.Upper_Jeuno.npcs.Leillaine.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.FLASK_OF_DISTILLED_WATER,   12 },
        { xi.item.FLASK_OF_EYE_DROPS,        700 }, -- *
        { xi.item.ANTIDOTE,                  316 },
        { xi.item.FLASK_OF_ECHO_DROPS,       800 },
        { xi.item.POTION,                    910 },
        { xi.item.ETHER,                    1775 }, -- *
        { xi.item.REMEDY,                   3360 },
    }
-- Bonus wares after mission 3-5
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.SHELTERING_DOUBT then
        table.insert(stock, 6, { xi.item.POTION_P1, 1001 }) -- *
        table.insert(stock, 8, { xi.item.ETHER_P1,  2000 }) -- *
    end

    -- Bonus wares after mission 5-3
    if player:getCurrentMission(xi.mission.log_id.COP) >= xi.mission.id.cop.FOR_WHOM_THE_VERSE_IS_SUNG then
        table.insert(stock, 7, { xi.item.HI_POTION, 2500 }) -- *
        table.insert(stock, 10, { xi.item.HI_ETHER, 4125 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.LEILLAINE_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

-- Kid Mithra shop (WOTG): stock grows with the server-wide takings of the day (xi.kidMithraShop).
-- Same as base except the stock tables; base's onShopBuy still raises the shop level.
local macchiLevelUpSales = { 10000, 20000 }
local macchiMilkPrice    = { 500, 400, 250 } -- *
local macchiCheesePrice  = { 2500, 2000, 1500 } -- *
local macchiExtraStock   =
{
    [2] =
    {
        { xi.item.CHEESE_SANDWICH,      800 },
        { xi.item.SERVING_OF_BAVAROIS, 3360 },
        { xi.item.CREAM_PUFF,          1300 },
    },
    [3] =
    {
        { xi.item.BUFFALO_MILK_CASE,          5000 },
        { xi.item.SLICE_OF_BUFFALO_MEAT,      3980 }, -- *
        { xi.item.SCROLL_OF_ENFIRE_II,       31878 },
        { xi.item.SCROLL_OF_ENBLIZZARD_II,   30492 },
        { xi.item.SCROLL_OF_ENAERO_II,       27968 },
        { xi.item.SCROLL_OF_ENSTONE_II,      26112 },
        { xi.item.SCROLL_OF_ENTHUNDER_II,    25600 },
        { xi.item.SCROLL_OF_ENWATER_II,      33000 },
        -- SCROLL_OF_REFRESH_II removed: out of era
    },
}

m:addOverride('xi.zones.RuLude_Gardens.npcs.Macchi_Gazlitah.onTrigger', function(player, npc)
    local ID    = zones[xi.zone.RULUDE_GARDENS]
    local level = xi.kidMithraShop.settle('[Macchi]', macchiLevelUpSales, 0)
    local stock =
    {
        { xi.item.JUG_OF_ULEGUERAND_MILK, macchiMilkPrice[level] },
        { xi.item.WEDGE_OF_CHALAIMBILLE,  macchiCheesePrice[level] },
    }

    if xi.settings.main.ENABLE_ABYSSEA == 1 then
        table.insert(stock, { xi.item.JUG_OF_WORMY_BROTH, 100 })
    end

    for stockLevel = 2, level do
        for _, entry in ipairs(macchiExtraStock[stockLevel]) do
            table.insert(stock, entry)
        end
    end

    local greetings =
    {
        ID.text.MACCHI_GAZLITAH_SHOP_DIALOG1,
        ID.text.MACCHI_GAZLITAH_SHOP_DIALOG2,
        ID.text.MACCHI_GAZLITAH_SHOP_DIALOG3,
    }

    player:showText(npc, greetings[level])
    xi.shop.general(player, stock, xi.fameArea.JEUNO)
end)

-----------------------------------
-- TOAU Vendor Overrides
-----------------------------------

if xi.settings.main.ENABLE_TOAU == 1 then
    m:addOverride('xi.zones.Aht_Urhgan_Whitegate.npcs.Khaf_Jhifanm.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.FLASK_OF_AYRAN,            600, }, -- *
        { xi.item.BALIK_SANDVICI,            2810 }, -- *
        { xi.item.BAG_OF_WILDGRASS_SEEDS,    320, },
        { xi.item.SCROLL_OF_RAPTOR_MAZURKA, 4400, },
-- { xi.item.EMPIRE_WAYSTONE,         10000, }, (Synergy)
    }

    if player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.SOCIAL_GRACES then
        table.insert(stock, 1, { xi.item.DRIED_DATE,      650 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.KHAFJHIFANM_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Aht_Urhgan_Whitegate.npcs.Fayeewah.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.CUP_OF_CHAI,        544, }, -- *
        { xi.item.POGACA,              41, }, -- *
    }

    if player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.SOCIAL_GRACES then
        table.insert(stock, 3, { xi.item.PLATE_OF_IC_PILAV, 4600 }) -- *
    end

    if player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.A_TASTE_OF_HONEY) == xi.questStatus.QUEST_COMPLETED then
        table.insert(stock, { xi.item.IRMIK_HELVASI, 4150 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.FAYEEWAH_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Aht_Urhgan_Whitegate.npcs.Yafaaf.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.BOTTLE_OF_MULSUM,        785, }, -- *
        { xi.item.CUP_OF_IMPERIAL_COFFEE, 1800, }, -- *
    }

    if player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.SOCIAL_GRACES then
        table.insert(stock, { xi.item.SIMIT, 1875 }) -- *
    end

    if player:getQuestStatus(xi.questLog.AHT_URHGAN, xi.quest.id.ahtUrhgan.ARTS_AND_CRAFTS) == xi.questStatus.QUEST_COMPLETED then
        table.insert(stock, 1, { xi.item.BOWL_OF_SUTLAC, 3000 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.YAFAAF_SHOP_DIALOG)
    xi.shop.general(player, stock)
end)

m:addOverride('xi.zones.Nashmau.npcs.Pipiroon.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.PEBBLE,                   25, }, -- *
        { xi.item.GRENADE,                1204, },
        { xi.item.RIOT_GRENADE,           6000, },
        { xi.item.CHAKRAM,                9996, }, -- *
        { xi.item.PINCH_OF_BOMB_ASH,       515, },
        { xi.item.FLASK_OF_DISTILLED_WATER, 12, }, -- *
        { xi.item.LITTLE_WORM,               3, }, -- *
        { xi.item.CLUMP_OF_MOKO_GRASS,      20, }, -- *
        { xi.item.HATCHET,                 500, }, -- *
-- { xi.item.NASHMAU_WAYSTONE,      10000, }, (Synergy)
    }

    if player:getCurrentMission(xi.mission.log_id.TOAU) >= xi.mission.id.toau.SOCIAL_GRACES then
        table.insert(stock, 10, { xi.item.JAR_OF_REMEDY_OINTMENT, 2700 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.PIPIROON_SHOP_DIALOG)
    xi.shop.general(player, stock)
    end)
end

-----------------------------------
-- Outpost Vendor Overrides
-----------------------------------

m:addOverride('xi.shop.outpost', function(player, npc)
    local stock =
    {
        { xi.item.ANTIDOTE,                  347 }, -- *
        { xi.item.FLASK_OF_ECHO_DROPS,       880 }, -- *
        { xi.item.ETHER,                    1952 }, -- *
        { xi.item.FLASK_OF_EYE_DROPS,        770 }, -- *
        { xi.item.POTION,                   1000 }, -- *
        { xi.item.FLASK_OF_DISTILLED_WATER,   12 }, -- *
        { xi.item.BOTTLE_OF_ORANGE_JUICE,    220 }, -- *
        { xi.item.SLICE_OF_SALTED_HARE,      150 }, -- *
        { xi.item.CHUNK_OF_SWEET_LIZARD,     150 }, -- *
        { xi.item.MUG_OF_HONEYED_EGG,        150 }, -- *
        { xi.item.PET_FOOD_ALPHA_BISCUIT,     20 }, -- *
        { xi.item.PET_FOOD_BETA_BISCUIT,     110 }, -- *
        { xi.item.PET_FOOD_GAMMA_BISCUIT,    350 }, -- *
        { xi.item.PET_FOOD_DELTA_BISCUIT,    550 }, -- *
    }
    -- Bonus wares if Rank 6 or higher
    if player:getRank(player:getNation()) >= 6 then
        table.insert(stock, 8, { xi.item.BOTTLE_OF_PINEAPPLE_JUICE, 650 }) -- *
        table.insert(stock, 10, { xi.item.STRIP_OF_MEAT_JERKY, 300 }) -- *
        table.insert(stock, 12, { xi.item.BOILED_CRAYFISH, 450 }) -- *
        table.insert(stock, 14, { xi.item.BAKED_APPLE, 560 }) -- *
        table.insert(stock, 19, { xi.item.PET_FOOD_EPSILON_BISCUIT, 850 }) -- *
    end

    xi.shop.general(player, stock)
end)

-----------------------------------
-- WOTG Goblin Vendor Overrides
-----------------------------------

if xi.settings.main.ENABLE_WOTG == 1 then
    m:addOverride('xi.zones.Windurst_Waters_[S].npcs.Pelftrix.onTrigger', function(player, npc)
    local stock =
    {
        { xi.item.HI_POTION,                2500 }, -- *
        { xi.item.HI_ETHER,                 4125 }, -- *
        { xi.item.SICKLE,                    300 },
        { xi.item.HATCHET,                   500 },
        { xi.item.FLASK_OF_DISTILLED_WATER,   12 }, -- *
        { xi.item.BAG_OF_HORO_FLOUR,          40 }, -- *
        { xi.item.LOAF_OF_GOBLIN_BREAD,      300 }, -- *
        { xi.item.BOWL_OF_GOBLIN_STEW,      3900 }, -- *
    }

    if player:getQuestStatus(xi.questLog.CRYSTAL_WAR, xi.quest.id.crystalWar.HEALING_HERBS) == xi.questStatus.QUEST_COMPLETED then
        table.insert(stock, 9, { xi.item.VIAL_OF_TINCTURE, 1500 }) -- *
    end

    player:showText(npc, zones[player:getZoneID()].text.PELFTRIX_SHOP_DIALOG)
    xi.shop.general(player, stock)
    end)
end

-- Other shops that can't fit into the paradigm above

m:addOverride('xi.shop.handleValerianoShop', function(player, npc)
    local zoneTable =
    {
        [xi.zone.SOUTHERN_SAN_DORIA] = { xi.nation.SANDORIA, xi.fameArea.SANDORIA },
        [xi.zone.PORT_BASTOK       ] = { xi.nation.BASTOK,   xi.fameArea.BASTOK   },
        [xi.zone.WINDURST_WOODS    ] = { xi.nation.WINDURST, xi.fameArea.WINDURST },
    }

    local stock =
    {
        { xi.item.GINGER_COOKIE,               12 },
        { xi.item.FLUTE,                       49 },
        { xi.item.PICCOLO,                   1144 },
        { xi.item.SCROLL_OF_SCOPS_OPERETTA,   677 },
        { xi.item.SCROLL_OF_FOWL_AUBADE,     3369 },
        { xi.item.SCROLL_OF_ADVANCING_MARCH, 2379 },
    }

    if xi.settings.main.MAX_LEVEL >= 70 then
        table.insert(stock, 5, { xi.item.SCROLL_OF_PUPPETS_OPERETTA,  19552 })
    end

    if xi.settings.main.MAX_LEVEL >= 75 then
        table.insert(stock, { xi.item.SCROLL_OF_GODDESSS_HYMNUS,  104000 })
    end

    local zoneId = player:getZoneID()

    -- fail-safe in case npc didnt despawn.
    if GetNationRank(zoneTable[zoneId][1]) ~= 1 then
        return
    end

    player:showText(npc, zones[zoneId].text.VALERIANO_SHOP_DIALOG)
    xi.shop.general(player, stock, zoneTable[zoneId][2])
end)

return m
