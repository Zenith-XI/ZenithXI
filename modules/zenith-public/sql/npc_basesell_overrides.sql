-- -----------------------------------------------------------------------------
-- ZenithXI NPC Resale Price Adjustments
--
-- Adjusts the base sale price of NPCed items
--
-- resaleItemChanges.sql applies Zenith's global 10% resale reduction.
-- This module overrides the discounted BaseSell directly and update the same tracking table to prevent the reduction from being applied twice.
--
-- Keep this SQL in sync with resaleItemChanges.sql
-- -----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `zenith_resale_applied` (
    `itemid` SMALLINT(5) UNSIGNED NOT NULL COMMENT 'item_basic.itemid',
    `applied_sell` INT(10) UNSIGNED NOT NULL COMMENT 'BaseSell this file last wrote for the item',
    PRIMARY KEY (`itemid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Ninja tools
-- ----------------------------------------------------------------------
-- Sairui-Ran: 25 -> 17g (15g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(17 * 0.90) WHERE `name` = 'sairui-ran';
-- Tsurara: 10 -> 5g (4g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(5 * 0.90) WHERE `name` = 'tsurara';
-- Shihei: 25 -> 17g (15g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(17 * 0.90) WHERE `name` = 'shihei';
-- Soshi: 25 -> 17g (15g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(17 * 0.90) WHERE `name` = 'soshi';
-- Shinobi-Tabi: 25 -> 17g (15g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(17 * 0.90) WHERE `name` = 'shinobi-tabi';

-- Consumables and utility
-- ----------------------------------------------------------------------
-- Holy Water: 145 -> 75g (67g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(75 * 0.90) WHERE `name` = 'flask_of_holy_water';
-- Rock Cheese: 97 -> 85g (76g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(85 * 0.90) WHERE `name` = 'block_of_rock_cheese';
-- Tortilla Buena: 52 -> 47g (42g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(47 * 0.90) WHERE `name` = 'tortilla_buena';
-- Pumpkin Soup: 519 -> 419g (377g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(419 * 0.90) WHERE `name` = 'bowl_of_pumpkin_soup';
-- Silent Oil: 300 -> 250g (225g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(250 * 0.90) WHERE `name` = 'pot_of_silent_oil';
-- Prism Powder: 350 -> 300g (270g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(300 * 0.90) WHERE `name` = 'pinch_of_prism_powder';

-- Jug pet items
-- ----------------------------------------------------------------------
-- Quadav Bug Broth: 225 -> 20g (18g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(20 * 0.90) WHERE `name` = 'jug_of_quadav_bug_broth';
-- Grasshopper Broth: 172 -> 15g (13g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(15 * 0.90) WHERE `name` = 'jug_of_grasshopper_broth';
-- Cold Carrion Broth: 237 -> 48g (43g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(48 * 0.90) WHERE `name` = 'jug_of_cold_carrion_broth';
-- Tree Sap: 104 -> 92g (82g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(92 * 0.90) WHERE `name` = 'jug_of_tree_sap';
-- Blood Broth: 341 -> 54g (48g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(54 * 0.90) WHERE `name` = 'jug_of_blood_broth';
-- Clear Blood Broth: 451 -> 71g (63g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(71 * 0.90) WHERE `name` = 'jug_of_clear_blood_broth';
-- Fragrant Antica Broth: 512 -> 102g (91g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(102 * 0.90) WHERE `name` = 'jug_of_fragrant_antica_broth';
-- Pet Food Delta Biscuit: 96 -> 75g (67g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(75 * 0.90) WHERE `name` = 'pet_food_delta_biscuit';

-- Potions and powders
-- ----------------------------------------------------------------------
-- Potion Drop: 332 -> 50g (45g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(50 * 0.90) WHERE `name` = 'bottle_of_potion_drops';
-- Silencing Potion: 150 -> 125g (112g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(125 * 0.90) WHERE `name` = 'flask_of_silencing_potion';
-- Ether Drop: 415 -> 219g (197g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(219 * 0.90) WHERE `name` = 'bottle_of_ether_drops';
-- Hi-Ether Drop: 573 -> 319g (287g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = FLOOR(319 * 0.90) WHERE `name` = 'bottle_of_hi-ether_drops';
-- Rainbow Powder: 590 -> 466g (419g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(466 * 0.90) WHERE `name` = 'pinch_of_rainbow_powder';

-- Food and crafting
-- ----------------------------------------------------------------------
-- Pogaca: 299 -> 1g (1g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'pogaca';
-- Pogaca +1: 373 -> 2g (2g final base) -- Retail resale correction
UPDATE `item_basic` SET `BaseSell` = CEILING(2 * 0.90) WHERE `name` = 'pogaca_+1';
-- Living Key: 300 -> 250g (225g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(250 * 0.90) WHERE `name` = 'living_key';
-- Yogurt: 204 -> 180g (162g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(180 * 0.90) WHERE `name` = 'bowl_of_yogurt';
-- Ramen Noodles: 310 -> 250g (225g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(250 * 0.90) WHERE `name` = 'container_of_ramen_noodles';
-- Mercury: 300 -> 250g (225g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(250 * 0.90) WHERE `name` = 'vial_of_mercury';
-- Carbon Fiber: 200 -> 173g (155g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(173 * 0.90) WHERE `name` = 'loop_of_carbon_fiber';
-- Octopus Sushi (NQ only): 532 -> 302g (271g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(302 * 0.90) WHERE `name` = 'plate_of_octopus_sushi';

-- Equipment and ammunition
-- ----------------------------------------------------------------------
-- Riot Grenade: 600 -> 575g (517g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(575 * 0.90) WHERE `name` = 'riot_grenade';
-- Darksteel Pick: 12,180 -> 11,180g (10,062g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(11180 * 0.90) WHERE `name` = 'darksteel_pick';
-- Mythril Pick: 7,395 -> 6,895g (6,205g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(6895 * 0.90) WHERE `name` = 'mythril_pick';
-- Trumpet Ring: 3,315 -> 1,000g (900g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1000 * 0.90) WHERE `name` = 'trumpet_ring';
-- Cermet Claws: 5,280 -> 3,696g (3,326g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3696 * 0.90) WHERE `name` = 'cermet_claws';
-- Cermet Knife: 5,850 -> 4,972g (4,474g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4972 * 0.90) WHERE `name` = 'cermet_knife';
-- Cermet Sword: 9,460 -> 8,041g (7,236g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(8041 * 0.90) WHERE `name` = 'cermet_sword';
-- Cermet Lance: 2,650 -> 2,650g (2,650g final base) -- Exempt from the 10% global reduction
UPDATE `item_basic` SET `BaseSell` = 2650 WHERE `name` = 'cermet_lance';
-- Mahogany Pole: 7,700 -> 7,200g (6,480g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7200 * 0.90) WHERE `name` = 'mahogany_pole';

-- Fishing resale reductions (-25%)
-- ----------------------------------------------------------------------
-- Giant Chirai: 1,100 -> 825g (742g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(825 * 0.90) WHERE `name` = 'giant_chirai' AND `BaseSell` > 0;
-- Pirarucu: 1,032 -> 774g (696g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(774 * 0.90) WHERE `name` = 'pirarucu' AND `BaseSell` > 0;
-- Armored Pisces: 950 -> 713g (641g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(713 * 0.90) WHERE `name` = 'armored_pisces' AND `BaseSell` > 0;
-- Pterygotus: 780 -> 585g (526g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(585 * 0.90) WHERE `name` = 'pterygotus' AND `BaseSell` > 0;
-- Bibiki Urchin: 750 -> 562g (505g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(562 * 0.90) WHERE `name` = 'bibiki_urchin' AND `BaseSell` > 0;
-- Ahtapot: 700 -> 525g (472g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(525 * 0.90) WHERE `name` = 'ahtapot' AND `BaseSell` > 0;
-- Black Sole: 700 -> 525g (472g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(525 * 0.90) WHERE `name` = 'black_sole' AND `BaseSell` > 0;
-- Dil: 700 -> 525g (472g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(525 * 0.90) WHERE `name` = 'dil' AND `BaseSell` > 0;
-- Grimmonite: 700 -> 525g (472g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(525 * 0.90) WHERE `name` = 'grimmonite' AND `BaseSell` > 0;
-- Garpike: 610 -> 457g (411g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(457 * 0.90) WHERE `name` = 'garpike' AND `BaseSell` > 0;
-- Bastore Bream: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'bastore_bream' AND `BaseSell` > 0;
-- Black Ghost: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'black_ghost' AND `BaseSell` > 0;
-- Emperor Fish: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'emperor_fish' AND `BaseSell` > 0;
-- Gigant Squid: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'gigant_squid' AND `BaseSell` > 0;
-- Jungle Catfish: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'jungle_catfish' AND `BaseSell` > 0;
-- Mercanbaligi: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'mercanbaligi' AND `BaseSell` > 0;
-- Morinabaligi: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'morinabaligi' AND `BaseSell` > 0;
-- Rhinochimera: 600 -> 450g (405g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(450 * 0.90) WHERE `name` = 'rhinochimera' AND `BaseSell` > 0;
-- Ca Cuong: 560 -> 420g (378g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(420 * 0.90) WHERE `name` = 'ca_cuong' AND `BaseSell` > 0;
-- Trumpet Shell (50%): 512 -> 256 (230 final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(256 * 0.90) WHERE `name` = 'trumpet_shell' AND `BaseSell` > 0;
-- Gavial Fish: 500 -> 375g (337g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(375 * 0.90) WHERE `name` = 'gavial_fish' AND `BaseSell` > 0;
-- Norg Shell (50%): 500 -> 250g (225g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(250 * 0.90) WHERE `name` = 'norg_shell' AND `BaseSell` > 0;
-- Silver Shark: 500 -> 375g (337g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(375 * 0.90) WHERE `name` = 'silver_shark' AND `BaseSell` > 0;
-- Three-Eyed Fish: 500 -> 375g (337g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(375 * 0.90) WHERE `name` = 'three-eyed_fish' AND `BaseSell` > 0;
-- Gurnard: 475 -> 356g (320g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(356 * 0.90) WHERE `name` = 'gurnard' AND `BaseSell` > 0;
-- Veydal Wrasse: 450 -> 337g (303g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(337 * 0.90) WHERE `name` = 'veydal_wrasse' AND `BaseSell` > 0;
-- Crescent Fish: 440 -> 330g (297g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(330 * 0.90) WHERE `name` = 'crescent_fish' AND `BaseSell` > 0;
-- Bladefish: 400 -> 300g (270g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(300 * 0.90) WHERE `name` = 'bladefish' AND `BaseSell` > 0;
-- Noble Lady: 400 -> 300g (270g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(300 * 0.90) WHERE `name` = 'noble_lady' AND `BaseSell` > 0;
-- Zebra Eel: 400 -> 300g (270g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(300 * 0.90) WHERE `name` = 'zebra_eel' AND `BaseSell` > 0;
-- Tavnazian Goby: 331 -> 248g (223g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(248 * 0.90) WHERE `name` = 'tavnazian_goby' AND `BaseSell` > 0;
-- Kayabaligi: 310 -> 248g (223g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(248 * 0.90) WHERE `name` = 'kayabaligi' AND `BaseSell` > 0;
-- Bhefhel Marlin: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'bhefhel_marlin' AND `BaseSell` > 0;
-- Bluetail: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'bluetail' AND `BaseSell` > 0;
-- Gold Carp: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'gold_carp' AND `BaseSell` > 0;
-- Istiridye: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'istiridye' AND `BaseSell` > 0;
-- Kaplumbaga: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'kaplumbaga' AND `BaseSell` > 0;
-- Kilicbaligi: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'kilicbaligi' AND `BaseSell` > 0;
-- Monke-Onke: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'monke-onke' AND `BaseSell` > 0;
-- Red Terrapin: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'red_terrapin' AND `BaseSell` > 0;
-- Sazanbaligi: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'sazanbaligi' AND `BaseSell` > 0;
-- Shall Shell: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'shall_shell' AND `BaseSell` > 0;
-- Uskumru: 300 -> 225g (202g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(225 * 0.90) WHERE `name` = 'uskumru' AND `BaseSell` > 0;
-- Brass Loach: 270 -> 202g (181g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(202 * 0.90) WHERE `name` = 'brass_loach' AND `BaseSell` > 0;
-- Blindfish: 225 -> 168g (151g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(168 * 0.90) WHERE `name` = 'blindfish' AND `BaseSell` > 0;
-- Yilanbaligi: 200 -> 144g (129g final base) -- TOAU version of Black Eel. Standardizing the resale.
UPDATE `item_basic` SET `BaseSell` = FLOOR(144 * 0.90) WHERE `name` = 'yilanbaligi' AND `BaseSell` > 0;
-- Black Eel: 192 -> 144g (129g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(144 * 0.90) WHERE `name` = 'black_eel' AND `BaseSell` > 0;

-- FFXIclopedia resale audit
-- ----------------------------------------------------------------------
-- Alchemy
-- Bittern: 296 -> 102g (91g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(102 * 0.90) WHERE `name` = 'bowl_of_bittern' AND `BaseSell` > 0;

-- Ammunition
-- Crude Arrow +2: 2 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'crude_arrow_+2' AND `BaseSell` > 0;
-- Crude Arrow +3: 3 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'crude_arrow_+3' AND `BaseSell` > 0;
-- Crude Arrow +4: 4 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'crude_arrow_+4' AND `BaseSell` > 0;
-- Crude Arrow +5: 5 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'crude_arrow_+5' AND `BaseSell` > 0;
-- Crude Arrow +6: 6 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'crude_arrow_+6' AND `BaseSell` > 0;
-- Crude Arrow +7: 7 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'crude_arrow_+7' AND `BaseSell` > 0;
-- Dogbolt +1: 2 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'dogbolt_+1' AND `BaseSell` > 0;
-- Dogbolt +2: 3 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'dogbolt_+2' AND `BaseSell` > 0;
-- Dogbolt +4: 5 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'dogbolt_+4' AND `BaseSell` > 0;
-- Dark Adaman Bullet: 8 -> 7g (6g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7 * 0.90) WHERE `name` = 'dark_adaman_bullet' AND `BaseSell` > 0;
-- Raaz Arrow: 16 -> 7g (6g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7 * 0.90) WHERE `name` = 'raaz_arrow' AND `BaseSell` > 0;

-- Automaton
-- Accelerator II: 1007 -> 530g (477g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(530 * 0.90) WHERE `name` = 'accelerator_ii' AND `itemid` = 2249 AND `BaseSell` > 0;

-- Back
-- Feral Mantle: 7579 -> 1402g (1261g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1402 * 0.90) WHERE `name` = 'feral_mantle' AND `BaseSell` > 0;
-- Torama Mantle: 8289 -> 2870g (2583g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2870 * 0.90) WHERE `name` = 'torama_mantle' AND `BaseSell` > 0;
-- Peace Cape +1: 9770 -> 5535g (4981g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(5535 * 0.90) WHERE `name` = 'peace_cape_+1' AND `BaseSell` > 0;
-- Gaia Mantle: 6039 -> 3264g (2937g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3264 * 0.90) WHERE `name` = 'gaia_mantle' AND `BaseSell` > 0;
-- Desert Mantle: 7343 -> 1347g (1212g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1347 * 0.90) WHERE `name` = 'desert_mantle' AND `BaseSell` > 0;
-- Rearguard Mantle: 4737 -> 2250g (2025g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2250 * 0.90) WHERE `name` = 'rearguard_mantle' AND `BaseSell` > 0;
-- Birdman Cape: 8172 -> 5052g (4546g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(5052 * 0.90) WHERE `name` = 'birdman_cape' AND `BaseSell` > 0;
-- Miraculous Cape: 7106 -> 2970g (2673g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2970 * 0.90) WHERE `name` = 'miraculous_cape' AND `BaseSell` > 0;
-- Pirate's Cape: 7106 -> 4085g (3676g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4085 * 0.90) WHERE `name` = 'pirates_cape' AND `BaseSell` > 0;
-- Peiste Mantle: 6987 -> 1280g (1152g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1280 * 0.90) WHERE `name` = 'peiste_mantle' AND `BaseSell` > 0;
-- Cuchulain's Mantle: 8764 -> 1806g (1625g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1806 * 0.90) WHERE `name` = 'cuchulains_mantle' AND `BaseSell` > 0;

-- Body
-- Antares Harness: 10558 -> 2919g (2627g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2919 * 0.90) WHERE `name` = 'antares_harness' AND `BaseSell` > 0;
-- Zahak's Mail: 10558 -> 2862g (2575g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2862 * 0.90) WHERE `name` = 'zahaks_mail' AND `BaseSell` > 0;
-- White Cloak +1: 8778 -> 7650g (6885g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7650 * 0.90) WHERE `name` = 'white_cloak_+1' AND `BaseSell` > 0;
-- Elder's Surcoat: 2160 -> 1500g (1350g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1500 * 0.90) WHERE `name` = 'elders_surcoat' AND `BaseSell` > 0;
-- Strong Vest: 4461 -> 2318g (2086g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2318 * 0.90) WHERE `name` = 'strong_vest' AND `BaseSell` > 0;
-- Silk Cloak +1: 11896 -> 6500g (5850g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(6500 * 0.90) WHERE `name` = 'silk_cloak_+1' AND `BaseSell` > 0;
-- Hauberk +1: 13118 -> 11792g (10612g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(11792 * 0.90) WHERE `name` = 'hauberk_+1' AND `BaseSell` > 0;
-- San d'Orian Vest: 2231 -> 496g (446g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(496 * 0.90) WHERE `name` = 'san_dorian_vest' AND `BaseSell` > 0;
-- Windurstian Doublet: 5056 -> 3427g (3084g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3427 * 0.90) WHERE `name` = 'windurstian_doublet' AND `BaseSell` > 0;
-- Bachelor Vest: 10855 -> 6120g (5508g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(6120 * 0.90) WHERE `name` = 'bachelor_vest' AND `BaseSell` > 0;
-- Rubious Tunic: 4461 -> 2955g (2659g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2955 * 0.90) WHERE `name` = 'rubious_tunic' AND `BaseSell` > 0;
-- Chasuble: 10707 -> 7687g (6918g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7687 * 0.90) WHERE `name` = 'chasuble' AND `BaseSell` > 0;
-- Mana Cloak: 5056 -> 1976g (1778g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1976 * 0.90) WHERE `name` = 'mana_cloak' AND `BaseSell` > 0;
-- Healing Justaucorps: 8625 -> 4680g (4212g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4680 * 0.90) WHERE `name` = 'healing_justaucorps' AND `BaseSell` > 0;
-- Bannaret Mail: 3569 -> 2549g (2294g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2549 * 0.90) WHERE `name` = 'bannaret_mail' AND `BaseSell` > 0;
-- Hydra Mail: 10707 -> 2875g (2587g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2875 * 0.90) WHERE `name` = 'hydra_mail' AND `BaseSell` > 0;
-- Taikyoku Kenpogi: 1189 -> 297g (267g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(297 * 0.90) WHERE `name` = 'taikyoku_kenpogi' AND `BaseSell` > 0;
-- Silken Coat: 7882 -> 4228g (3805g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4228 * 0.90) WHERE `name` = 'silken_coat' AND `BaseSell` > 0;
-- Khimaira Jacket: 10558 -> 9255g (8329g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(9255 * 0.90) WHERE `name` = 'khimaira_jacket' AND `BaseSell` > 0;

-- Bonecraft
-- Smooth Beetle Jaw: 370 -> 117g (105g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(117 * 0.90) WHERE `name` = 'smooth_beetle_jaw' AND `BaseSell` > 0;
-- Vivio Scorpion Claw: 740 -> 322g (289g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(322 * 0.90) WHERE `name` = 'vivio_scorpion_claw' AND `BaseSell` > 0;
-- Wailing Shell: 118 -> 31g (27g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(31 * 0.90) WHERE `name` = 'wailing_shell' AND `BaseSell` > 0;
-- Lithic Wyvern Scale: 1080 -> 850g (765g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(850 * 0.90) WHERE `name` = 'lithic_wyvern_scale' AND `BaseSell` > 0;
-- Luminous Shell: 607 -> 390g (351g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(390 * 0.90) WHERE `name` = 'luminous_crab_shell' AND `BaseSell` > 0;

-- Bow
-- San d'Orian Bow: 657 -> 529g (476g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(529 * 0.90) WHERE `name` = 'san_dorian_bow' AND `BaseSell` > 0;
-- Kingdom Bow: 821 -> 529g (476g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(529 * 0.90) WHERE `name` = 'kingdom_bow' AND `BaseSell` > 0;
-- Blunderbuss: 3246 -> 2405g (2164g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2405 * 0.90) WHERE `name` = 'blunderbuss' AND `BaseSell` > 0;

-- Breads Rice
-- Yahata Sushi: 785 -> 271g (243g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(271 * 0.90) WHERE `name` = 'plate_of_yahata-style_carp_sushi' AND `BaseSell` > 0;
-- Shrimp Cracker +1: 3 -> 2g (1g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2 * 0.90) WHERE `name` = 'shrimp_cracker_+1' AND `BaseSell` > 0;
-- Anchovy Pizza +1: 636 -> 318g (286g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(318 * 0.90) WHERE `name` = 'anchovy_pizza_+1' AND `BaseSell` > 0;
-- Marinara: 1348 -> 411g (369g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(411 * 0.90) WHERE `name` = 'dish_of_spaghetti_marinara' AND `BaseSell` > 0;

-- Clothcraft
-- Smooth Velvet: 755 -> 550g (495g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(550 * 0.90) WHERE `name` = 'square_of_smooth_velvet_cloth' AND `BaseSell` > 0;
-- Magical Silk Cloth: 784 -> 620g (558g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(620 * 0.90) WHERE `name` = 'square_of_magical_silk_cloth' AND `BaseSell` > 0;
-- Dull Gold Thread: 858 -> 495g (445g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(495 * 0.90) WHERE `name` = 'spool_of_dull_gold_thread' AND `BaseSell` > 0;

-- Club
-- Royal Guard's Rod: 2239 -> 1738g (1564g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1738 * 0.90) WHERE `name` = 'royal_guards_rod' AND `BaseSell` > 0;
-- Maple Wand +1: 18 -> 13g (11g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(13 * 0.90) WHERE `name` = 'maple_wand_+1' AND `BaseSell` > 0;
-- Windurstian Club: 611 -> 176g (158g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(176 * 0.90) WHERE `name` = 'windurstian_club' AND `BaseSell` > 0;

-- Cursed Items
-- Bewitched Haidate: 13254 -> 10102g (9091g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(10102 * 0.90) WHERE `name` = 'bewitched_haidate' AND `BaseSell` > 0;

-- Dagger
-- Silence Dagger +1: 466 -> 414g (372g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(414 * 0.90) WHERE `name` = 'silence_dagger_+1' AND `BaseSell` > 0;

-- Drinks
-- Healing Tea: 553 -> 96g (86g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(96 * 0.90) WHERE `name` = 'cup_of_healing_tea' AND `BaseSell` > 0;

-- Earrings
-- Blood Earring: 1128 -> 970g (873g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(970 * 0.90) WHERE `name` = 'blood_earring' AND `BaseSell` > 0;
-- Goshenite Earring: 1128 -> 1020g (918g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1020 * 0.90) WHERE `name` = 'goshenite_earring' AND `BaseSell` > 0;
-- Ametrine Earring: 1128 -> 1000g (900g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1000 * 0.90) WHERE `name` = 'ametrine_earring' AND `BaseSell` > 0;
-- Turquoise Earring: 1128 -> 1025g (922g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1025 * 0.90) WHERE `name` = 'turquoise_earring' AND `BaseSell` > 0;
-- Dark Earring: 1274 -> 820g (738g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(820 * 0.90) WHERE `name` = 'dark_earring' AND `BaseSell` > 0;

-- Feet
-- Tiger Ledelsens: 3732 -> 2040g (1836g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2040 * 0.90) WHERE `name` = 'tiger_ledelsens' AND `BaseSell` > 0;
-- Mercenary's Kyahan: 1185 -> 805g (724g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(805 * 0.90) WHERE `name` = 'mercenarys_kyahan' AND `BaseSell` > 0;
-- Battle Boots: 3495 -> 2931g (2637g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2931 * 0.90) WHERE `name` = 'battle_boots' AND `BaseSell` > 0;
-- Beetle Leggings +1: 1555 -> 1183g (1064g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1183 * 0.90) WHERE `name` = 'beetle_leggings_+1' AND `BaseSell` > 0;
-- Carapace Leggings +1: 1686 -> 1493g (1343g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1493 * 0.90) WHERE `name` = 'carapace_leggings_+1' AND `BaseSell` > 0;
-- Battle Boots +1: 4368 -> 3190g (2871g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3190 * 0.90) WHERE `name` = 'battle_boots_+1' AND `BaseSell` > 0;
-- Kung Fu Shoes: 3021 -> 739g (665g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(739 * 0.90) WHERE `name` = 'kung_fu_shoes' AND `BaseSell` > 0;
-- Air Solea: 1659 -> 785g (706g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(785 * 0.90) WHERE `name` = 'air_solea' AND `BaseSell` > 0;
-- Inferno Sabots: 2429 -> 1820g (1638g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1820 * 0.90) WHERE `name` = 'inferno_sabots' AND `BaseSell` > 0;
-- Nomad's Boots: 889 -> 72g (64g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(72 * 0.90) WHERE `name` = 'nomads_boots' AND `BaseSell` > 0;
-- Rider's Boots: 889 -> 581g (522g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(581 * 0.90) WHERE `name` = 'riders_boots' AND `BaseSell` > 0;
-- Mist Pumps: 1777 -> 1334g (1200g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1334 * 0.90) WHERE `name` = 'mist_pumps' AND `BaseSell` > 0;
-- Baron's Pigaches: 1185 -> 437g (393g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(437 * 0.90) WHERE `name` = 'barons_pigaches' AND `BaseSell` > 0;

-- Fish
-- Soryu: 9465 -> 3085g (2776g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3085 * 0.90) WHERE `name` = 'soryu' AND `BaseSell` > 0;
-- Sekiryu: 8280 -> 3085g (2776g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3085 * 0.90) WHERE `name` = 'sekiryu' AND `BaseSell` > 0;
-- Kokuryu: 9512 -> 3085g (2776g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3085 * 0.90) WHERE `name` = 'kokuryu' AND `BaseSell` > 0;
-- Dorado Gar: 5205 -> 1172g (1054g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1172 * 0.90) WHERE `name` = 'dorado_gar' AND `BaseSell` > 0;

-- Fishing Gear
-- Lizard Lure: 207 -> 156g (140g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(156 * 0.90) WHERE `name` = 'lizard_lure' AND `BaseSell` > 0;

-- Furnishings
-- Carmine Desk: 3600 -> 1060g (954g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1060 * 0.90) WHERE `name` = 'carmine_desk' AND `BaseSell` > 0;

-- Greataxe
-- Senior Gold Musketeer's Axe: 8688 -> 7229g (6506g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7229 * 0.90) WHERE `name` = 'senior_gold_musketeers_axe' AND `BaseSell` > 0;
-- Gawain's Axe: 8688 -> 7350g (6615g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7350 * 0.90) WHERE `name` = 'gawains_axe' AND `BaseSell` > 0;
-- Leucous Voulge: 6119 -> 4900g (4410g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4900 * 0.90) WHERE `name` = 'leucous_voulge' AND `BaseSell` > 0;

-- Greatsword
-- Federation Sword: 3661 -> 2456g (2210g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2456 * 0.90) WHERE `name` = 'federation_sword' AND `BaseSell` > 0;

-- H2H
-- Silence Baghnakhs +1: 951 -> 845g (760g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(845 * 0.90) WHERE `name` = 'silence_baghnakhs_+1' AND `BaseSell` > 0;
-- Torama Cesti: 2784 -> 2111g (1899g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2111 * 0.90) WHERE `name` = 'torama_cesti' AND `BaseSell` > 0;
-- Stun Claws +1: 7290 -> 6615g (5953g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(6615 * 0.90) WHERE `name` = 'stun_claws_+1' AND `BaseSell` > 0;
-- Hushed Baghnakhs: 1017 -> 240g (216g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(240 * 0.90) WHERE `name` = 'hushed_baghnakhs' AND `BaseSell` > 0;
-- Smash Cesti: 642 -> 246g (221g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(246 * 0.90) WHERE `name` = 'smash_cesti' AND `BaseSell` > 0;

-- Hands
-- Gavial Finger Gauntlets: 4436 -> 2000g (1800g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2000 * 0.90) WHERE `name` = 'gavial_finger_gauntlets' AND `BaseSell` > 0;
-- Mage's Mitts: 3080 -> 2720g (2448g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2720 * 0.90) WHERE `name` = 'mages_mitts' AND `BaseSell` > 0;
-- Asbestos Mitts: 369 -> 122g (109g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(122 * 0.90) WHERE `name` = 'asbestos_mitts' AND `BaseSell` > 0;
-- Torama Gloves: 4250 -> 3587g (3228g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3587 * 0.90) WHERE `name` = 'torama_gloves' AND `BaseSell` > 0;
-- Arhat's Tekko: 3881 -> 3305g (2974g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3305 * 0.90) WHERE `name` = 'arhats_tekko' AND `BaseSell` > 0;
-- Garden Bangles: 3881 -> 630g (567g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(630 * 0.90) WHERE `name` = 'garden_bangles' AND `BaseSell` > 0;
-- Nomad's Gloves: 924 -> 72g (64g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(72 * 0.90) WHERE `name` = 'nomads_gloves' AND `BaseSell` > 0;
-- Wise Gloves: 4436 -> 1125g (1012g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1125 * 0.90) WHERE `name` = 'wise_gloves' AND `BaseSell` > 0;
-- Akinji Bazubands: 3388 -> 2654g (2388g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2654 * 0.90) WHERE `name` = 'akinji_bazubands' AND `BaseSell` > 0;
-- Marid Mittens: 4005 -> 746g (671g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(746 * 0.90) WHERE `name` = 'marid_mittens' AND `BaseSell` > 0;
-- Silken Cuffs: 3265 -> 2652g (2386g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2652 * 0.90) WHERE `name` = 'silken_cuffs' AND `BaseSell` > 0;

-- Head
-- Beak Helm +1: 3808 -> 2795g (2515g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2795 * 0.90) WHERE `name` = 'beak_helm_+1' AND `BaseSell` > 0;
-- Strong Bandana: 1576 -> 1162g (1045g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1162 * 0.90) WHERE `name` = 'strong_bandana' AND `BaseSell` > 0;
-- Rubious Crown: 1576 -> 750g (675g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(750 * 0.90) WHERE `name` = 'rubious_crown' AND `BaseSell` > 0;
-- Noct Beret +1: 1970 -> 1050g (945g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1050 * 0.90) WHERE `name` = 'noct_beret_+1' AND `BaseSell` > 0;
-- Wise Cap: 3782 -> 2818g (2536g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2818 * 0.90) WHERE `name` = 'wise_cap' AND `BaseSell` > 0;
-- Hydra Mask: 3782 -> 691g (621g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(691 * 0.90) WHERE `name` = 'hydra_mask' AND `BaseSell` > 0;
-- Tabin Beret: 3415 -> 3024g (2721g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3024 * 0.90) WHERE `name` = 'tabin_beret' AND `BaseSell` > 0;
-- Wivre Mask: 3415 -> 1097g (987g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1097 * 0.90) WHERE `name` = 'wivre_mask' AND `BaseSell` > 0;
-- Wivre Mask +1: 4268 -> 1134g (1020g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1134 * 0.90) WHERE `name` = 'wivre_mask_+1' AND `BaseSell` > 0;

-- Ingredients
-- Helmet Mole: 643 -> 70g (63g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(70 * 0.90) WHERE `name` = 'helmet_mole' AND `BaseSell` > 0;

-- Instruments
-- Ebony Harp: 4278 -> 2651g (2385g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2651 * 0.90) WHERE `name` = 'ebony_harp' AND `BaseSell` > 0;
-- Ebony Harp +1: 5347 -> 2754g (2478g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2754 * 0.90) WHERE `name` = 'ebony_harp_+1' AND `BaseSell` > 0;
-- Cornette +2: 83 -> 74g (66g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(74 * 0.90) WHERE `name` = 'cornette_+2' AND `BaseSell` > 0;

-- Katana
-- Shamo: 4510 -> 1903g (1712g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1903 * 0.90) WHERE `name` = 'shamo' AND `BaseSell` > 0;
-- Melt Katana: 2882 -> 1240g (1116g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1240 * 0.90) WHERE `name` = 'melt_katana' AND `BaseSell` > 0;
-- Kugui: 4636 -> 4130g (3717g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4130 * 0.90) WHERE `name` = 'kugui' AND `BaseSell` > 0;

-- Leathercraft
-- Caliginous Wolf Hide: 444 -> 129g (116g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(129 * 0.90) WHERE `name` = 'caliginous_wolf_hide' AND `BaseSell` > 0;
-- Fragrant Ram Skin: 533 -> 391g (351g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(391 * 0.90) WHERE `name` = 'fragrant_ram_skin' AND `BaseSell` > 0;
-- Frigid Skin: 755 -> 532g (478g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(532 * 0.90) WHERE `name` = 'frigid_raptor_skin' AND `BaseSell` > 0;

-- Legs
-- Coral Cuisses: 5624 -> 4484g (4035g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4484 * 0.90) WHERE `name` = 'coral_cuisses' AND `BaseSell` > 0;
-- Mercenary Captain's Hose: 2636 -> 2322g (2089g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2322 * 0.90) WHERE `name` = 'mercenary_captains_hose' AND `BaseSell` > 0;
-- Coral Subligar: 5887 -> 3335g (3001g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3335 * 0.90) WHERE `name` = 'coral_subligar' AND `BaseSell` > 0;
-- Legionnaire's Subligar: 1757 -> 1265g (1138g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1265 * 0.90) WHERE `name` = 'legionnaires_subligar' AND `BaseSell` > 0;
-- Wool Hose +1: 5400 -> 4880g (4392g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4880 * 0.90) WHERE `name` = 'wool_hose_+1' AND `BaseSell` > 0;
-- Cuir Trousers +1: 1890 -> 1256g (1130g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1256 * 0.90) WHERE `name` = 'cuir_trousers_+1' AND `BaseSell` > 0;
-- White Slacks +1: 5738 -> 5100g (4590g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(5100 * 0.90) WHERE `name` = 'white_slacks_+1' AND `BaseSell` > 0;
-- Gilt Cuisses: 5272 -> 4131g (3717g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4131 * 0.90) WHERE `name` = 'gilt_cuisses' AND `BaseSell` > 0;
-- Feral Trousers: 5535 -> 2203g (1982g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2203 * 0.90) WHERE `name` = 'feral_trousers' AND `BaseSell` > 0;
-- Opaline Hose: 3515 -> 3190g (2871g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3190 * 0.90) WHERE `name` = 'opaline_hose' AND `BaseSell` > 0;
-- Angler's Hose: 1318 -> 519g (467g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(519 * 0.90) WHERE `name` = 'anglers_hose' AND `BaseSell` > 0;
-- Sipahi Zerehs: 5184 -> 4554g (4098g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4554 * 0.90) WHERE `name` = 'sipahi_zerehs' AND `BaseSell` > 0;
-- Sturdy Slacks: 703 -> 185g (166g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(185 * 0.90) WHERE `name` = 'sturdy_slacks' AND `BaseSell` > 0;
-- Hydra Cuisses: 6327 -> 2040g (1836g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2040 * 0.90) WHERE `name` = 'hydra_cuisses' AND `BaseSell` > 0;
-- Sangoma Lappa: 6502 -> 2990g (2691g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2990 * 0.90) WHERE `name` = 'sangoma_lappas' AND `BaseSell` > 0;
-- Stearc Subligar: 5400 -> 600g (540g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(600 * 0.90) WHERE `name` = 'stearc_subligar' AND `BaseSell` > 0;

-- Meat Eggs
-- Bison Jerky: 778 -> 366g (329g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(366 * 0.90) WHERE `name` = 'strip_of_bison_jerky' AND `BaseSell` > 0;

-- Misc
-- Red Gravel: 569 -> 441g (396g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(441 * 0.90) WHERE `name` = 'pile_of_red_gravel' AND `BaseSell` > 0;
-- Arborfruit Seed: 72 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'arborfruit_seed' AND `BaseSell` > 0;
-- Grove Humus: 72 -> 64g (57g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(64 * 0.90) WHERE `name` = 'clump_of_grove_humus' AND `BaseSell` > 0;
-- Grove Mulch: 72 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'sack_of_grove_mulch' AND `BaseSell` > 0;
-- Auserum: 72 -> 64g (57g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(64 * 0.90) WHERE `name` = 'vial_of_auserum' AND `BaseSell` > 0;
-- Baitball: 72 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'baitball' AND `BaseSell` > 0;
-- Bass Chum: 72 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'ponze_of_bass_chum' AND `BaseSell` > 0;
-- Shrimp Chum: 72 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'ponze_of_shrimp_chum' AND `BaseSell` > 0;
-- Mincemeat Chum: 72 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'ponze_of_mincemeat_chum' AND `BaseSell` > 0;

-- Misc 2
-- Void Crystal: 161 -> 135g (121g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(135 * 0.90) WHERE `name` = 'void_crystal' AND `BaseSell` > 0;

-- Neck
-- Green Gorget: 1108 -> 982g (883g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(982 * 0.90) WHERE `name` = 'green_gorget' AND `BaseSell` > 0;
-- Paisley Scarf: 1584 -> 1246g (1121g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1246 * 0.90) WHERE `name` = 'paisley_scarf' AND `BaseSell` > 0;
-- Merman's Gorget: 2955 -> 1690g (1521g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1690 * 0.90) WHERE `name` = 'mermans_gorget' AND `BaseSell` > 0;
-- Agile Gorget: 2111 -> 1750g (1575g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1750 * 0.90) WHERE `name` = 'agile_gorget' AND `BaseSell` > 0;
-- Storm Gorget: 2639 -> 1937g (1743g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1937 * 0.90) WHERE `name` = 'storm_gorget' AND `BaseSell` > 0;
-- Orochi Nodowa +1: 4948 -> 2183g (1964g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2183 * 0.90) WHERE `name` = 'orochi_nodowa_+1' AND `BaseSell` > 0;
-- Ancient Torque: 3906 -> 2667g (2400g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2667 * 0.90) WHERE `name` = 'ancient_torque' AND `BaseSell` > 0;

-- None
-- Glocolite: 563 -> 309g (278g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(309 * 0.90) WHERE `name` = 'chunk_of_glocolite' AND `BaseSell` > 0;
-- Torn Epistle: 5 -> 4g (3g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4 * 0.90) WHERE `name` = 'torn_epistle' AND `BaseSell` > 0;
-- Elshimo Marble: 1377 -> 300g (270g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(300 * 0.90) WHERE `name` = 'slab_of_elshimo_marble' AND `BaseSell` > 0;
-- Shoalweed: 2419 -> 913g (821g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(913 * 0.90) WHERE `name` = 'clump_of_shoalweed' AND `BaseSell` > 0;
-- Lucky Egg: 360 -> 204g (183g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(204 * 0.90) WHERE `name` = 'lucky_egg' AND `BaseSell` > 0;
-- Fire Feather: 234 -> 79g (71g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(79 * 0.90) WHERE `name` = 'fire_feather' AND `BaseSell` > 0;
-- Forest Carp Creel: 135 -> 100g (90g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(100 * 0.90) WHERE `name` = 'creel_of_forest_carp' AND `BaseSell` > 0;
-- Getsul Ring: 3376 -> 999g (899g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(999 * 0.90) WHERE `name` = 'getsul_ring' AND `BaseSell` > 0;
-- Naruko Earring: 2220 -> 989g (890g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(989 * 0.90) WHERE `name` = 'naruko_earring' AND `BaseSell` > 0;
-- Nebimonite Belt: 3267 -> 850g (765g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(850 * 0.90) WHERE `name` = 'nebimonite_belt' AND `BaseSell` > 0;
-- Gargoyle Boots: 1777 -> 700g (630g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(700 * 0.90) WHERE `name` = 'gargoyle_boots' AND `BaseSell` > 0;
-- Thyrsusstab: 9746 -> 3187g (2868g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3187 * 0.90) WHERE `name` = 'thyrsusstab' AND `BaseSell` > 0;
-- Niokiyotsuna: 2381 -> 400g (360g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(400 * 0.90) WHERE `name` = 'niokiyotsuna' AND `BaseSell` > 0;
-- Perseus's Harpe: 4385 -> 25g (22g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(25 * 0.90) WHERE `name` = 'perseuss_harpe' AND `BaseSell` > 0;

-- Pet Items
-- Spore Bomb: 221 -> 123g (110g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(123 * 0.90) WHERE `name` = 'spore_bomb' AND `BaseSell` > 0;
-- Chocobo Hood: 486 -> 53g (47g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(53 * 0.90) WHERE `name` = 'chocobo_hood' AND `BaseSell` > 0;
-- Pet Food Alpha: 3 -> 2g (1g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2 * 0.90) WHERE `name` = 'pet_food_alpha_biscuit' AND `BaseSell` > 0;
-- Mellow Bird Broth: 171 -> 80g (72g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(80 * 0.90) WHERE `name` = 'jug_of_mellow_bird_broth' AND `BaseSell` > 0;
-- Burning Carrion Broth: 36 -> 17g (15g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(17 * 0.90) WHERE `name` = 'jug_of_burning_carrion_broth' AND `BaseSell` > 0;
-- Tantalizing Broth: 113 -> 78g (70g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(78 * 0.90) WHERE `name` = 'jug_of_tantalizing_broth' AND `BaseSell` > 0;

-- Polearm
-- Partisan: 4837 -> 2463g (2216g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2463 * 0.90) WHERE `name` = 'partisan' AND `BaseSell` > 0;
-- Sacred Lance: 4498 -> 3177g (2859g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3177 * 0.90) WHERE `name` = 'sacred_lance' AND `BaseSell` > 0;
-- Lucent Lance: 2885 -> 1900g (1710g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1900 * 0.90) WHERE `name` = 'lucent_lance' AND `BaseSell` > 0;

-- Rings
-- Goshenite Ring: 1992 -> 1281g (1152g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1281 * 0.90) WHERE `name` = 'goshenite_ring' AND `BaseSell` > 0;
-- Sphene Ring: 1992 -> 1275g (1147g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1275 * 0.90) WHERE `name` = 'sphene_ring' AND `BaseSell` > 0;
-- Painite Ring: 2988 -> 2375g (2137g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2375 * 0.90) WHERE `name` = 'painite_ring' AND `BaseSell` > 0;
-- Mea Ring: 2419 -> 268g (241g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(268 * 0.90) WHERE `name` = 'teleport_ring_mea' AND `BaseSell` > 0;
-- Armored Ring: 774 -> 212g (190g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(212 * 0.90) WHERE `name` = 'armored_ring' AND `BaseSell` > 0;

-- Seafood
-- Ikra Gunkan +1: 627 -> 123g (110g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(123 * 0.90) WHERE `name` = 'plate_of_ikra_gunkan_+1' AND `BaseSell` > 0;
-- Salmon Sushi: 471 -> 314g (282g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(314 * 0.90) WHERE `name` = 'plate_of_salmon_sushi' AND `BaseSell` > 0;

-- Shield
-- Divine Shield: 3278 -> 717g (645g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(717 * 0.90) WHERE `name` = 'divine_shield' AND `BaseSell` > 0;
-- Pilferer's Aspis: 1967 -> 1500g (1350g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1500 * 0.90) WHERE `name` = 'pilferers_aspis' AND `BaseSell` > 0;
-- Killer Targe: 1967 -> 1537g (1383g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1537 * 0.90) WHERE `name` = 'killer_targe' AND `BaseSell` > 0;
-- Singer's Shield: 1967 -> 1537g (1383g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1537 * 0.90) WHERE `name` = 'singers_shield' AND `BaseSell` > 0;
-- Flat Shield: 2347 -> 1845g (1660g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1845 * 0.90) WHERE `name` = 'flat_shield' AND `BaseSell` > 0;

-- Smithing
-- Copper Nugget: 10 -> 1g (1g final base)
UPDATE `item_basic` SET `BaseSell` = CEILING(1 * 0.90) WHERE `name` = 'copper_nugget' AND `BaseSell` > 0;

-- Songs
-- Mage's Ballad II: 2140 -> 825g (742g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(825 * 0.90) WHERE `name` = 'scroll_of_mages_ballad_ii' AND `BaseSell` > 0;
-- Dragonfoe Mambo: 2061 -> 752g (676g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(752 * 0.90) WHERE `name` = 'scroll_of_dragonfoe_mambo' AND `BaseSell` > 0;
-- Puppet's Operetta: 2684 -> 1175g (1057g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1175 * 0.90) WHERE `name` = 'scroll_of_puppets_operetta' AND `BaseSell` > 0;
-- Carnage Elegy: 2295 -> 943g (848g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(943 * 0.90) WHERE `name` = 'scroll_of_carnage_elegy' AND `BaseSell` > 0;
-- Fire Carol: 904 -> 580g (522g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(580 * 0.90) WHERE `name` = 'scroll_of_fire_carol' AND `BaseSell` > 0;

-- Soups
-- Goblin Stew: 479 -> 114g (102g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(114 * 0.90) WHERE `name` = 'bowl_of_goblin_stew' AND `BaseSell` > 0;
-- Goulash +1: 709 -> 409g (368g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(409 * 0.90) WHERE `name` = 'bowl_of_goulash_+1' AND `BaseSell` > 0;

-- Staff
-- Elm Pole +1: 5005 -> 817g (735g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(817 * 0.90) WHERE `name` = 'elm_pole_+1' AND `BaseSell` > 0;
-- Holly Pole +1: 485 -> 425g (382g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(425 * 0.90) WHERE `name` = 'holly_pole_+1' AND `BaseSell` > 0;
-- Dolphin Staff: 3604 -> 1760g (1584g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1760 * 0.90) WHERE `name` = 'dolphin_staff' AND `BaseSell` > 0;
-- Walrus Staff: 6675 -> 4674g (4206g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(4674 * 0.90) WHERE `name` = 'walrus_staff' AND `BaseSell` > 0;
-- Sunlight Pole: 6942 -> 5000g (4500g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(5000 * 0.90) WHERE `name` = 'sunlight_pole' AND `BaseSell` > 0;
-- Windurstian Pole: 3070 -> 1228g (1105g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1228 * 0.90) WHERE `name` = 'windurstian_pole' AND `BaseSell` > 0;
-- Windurstian Staff: 2002 -> 212g (190g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(212 * 0.90) WHERE `name` = 'windurstian_staff' AND `BaseSell` > 0;
-- Grim Staff: 9478 -> 7350g (6615g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7350 * 0.90) WHERE `name` = 'grim_staff' AND `BaseSell` > 0;
-- Wyvern Perch: 9746 -> 7650g (6885g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(7650 * 0.90) WHERE `name` = 'wyvern_perch' AND `BaseSell` > 0;
-- Spiro Staff: 2461 -> 1704g (1533g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1704 * 0.90) WHERE `name` = 'spiro_staff' AND `BaseSell` > 0;
-- Qi Staff: 3172 -> 2800g (2520g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2800 * 0.90) WHERE `name` = 'qi_staff' AND `BaseSell` > 0;

-- Sweets
-- Cinna-cookie: 4 -> 3g (2g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3 * 0.90) WHERE `name` = 'cinna-cookie' AND `BaseSell` > 0;
-- Dried Date +1: 102 -> 66g (59g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(66 * 0.90) WHERE `name` = 'dried_date_+1' AND `BaseSell` > 0;
-- Konigskuchen: 486 -> 79g (71g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(79 * 0.90) WHERE `name` = 'konigskuchen' AND `BaseSell` > 0;
-- Maple Cake: 270 -> 200g (180g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(200 * 0.90) WHERE `name` = 'maple_cake' AND `BaseSell` > 0;
-- Cherry Bavarois +1: 851 -> 260g (234g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(260 * 0.90) WHERE `name` = 'serving_of_cherry_bavarois_+1' AND `BaseSell` > 0;

-- Sword
-- Saber: 9341 -> 8200g (7380g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(8200 * 0.90) WHERE `name` = 'saber' AND `BaseSell` > 0;
-- Mailbreaker +1: 9462 -> 3213g (2891g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(3213 * 0.90) WHERE `name` = 'mailbreaker_+1' AND `BaseSell` > 0;
-- Shotel: 5300 -> 1894g (1704g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1894 * 0.90) WHERE `name` = 'shotel' AND `BaseSell` > 0;

-- Vegetables
-- Emerald Quiche: 311 -> 184g (165g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(184 * 0.90) WHERE `name` = 'emerald_quiche' AND `BaseSell` > 0;
-- Windurst Taco: 306 -> 63g (56g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(63 * 0.90) WHERE `name` = 'windurst_taco' AND `BaseSell` > 0;

-- Waist
-- Desert Rope: 4085 -> 1230g (1107g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1230 * 0.90) WHERE `name` = 'desert_rope' AND `BaseSell` > 0;
-- Twinthread Obi: 3034 -> 1500g (1350g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1500 * 0.90) WHERE `name` = 'twinthread_obi' AND `BaseSell` > 0;
-- Mace Belt: 1751 -> 1353g (1217g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1353 * 0.90) WHERE `name` = 'mace_belt' AND `BaseSell` > 0;
-- Staff Belt: 1751 -> 1350g (1215g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1350 * 0.90) WHERE `name` = 'staff_belt' AND `BaseSell` > 0;
-- Venturer's Belt: 4143 -> 2138g (1924g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2138 * 0.90) WHERE `name` = 'venturers_belt' AND `BaseSell` > 0;
-- Samsonian Belt: 1051 -> 747g (672g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(747 * 0.90) WHERE `name` = 'samsonian_belt' AND `BaseSell` > 0;
-- Tough Belt: 1051 -> 747g (672g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(747 * 0.90) WHERE `name` = 'tough_belt' AND `BaseSell` > 0;
-- Runner's Belt: 1051 -> 747g (672g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(747 * 0.90) WHERE `name` = 'runners_belt' AND `BaseSell` > 0;
-- Acrobat's Belt: 1051 -> 765g (688g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(765 * 0.90) WHERE `name` = 'acrobats_belt' AND `BaseSell` > 0;
-- Resolute Belt: 3501 -> 2549g (2294g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2549 * 0.90) WHERE `name` = 'resolute_belt' AND `BaseSell` > 0;
-- Peiste Belt +1: 4303 -> 2344g (2109g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2344 * 0.90) WHERE `name` = 'peiste_belt_+1' AND `BaseSell` > 0;

-- White Magic
-- Barparalyze: 467 -> 156g (140g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(156 * 0.90) WHERE `name` = 'scroll_of_barparalyze' AND `BaseSell` > 0;
-- Barblind: 701 -> 393g (353g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(393 * 0.90) WHERE `name` = 'scroll_of_barblind' AND `BaseSell` > 0;
-- Barvirus: 1517 -> 1200g (1080g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(1200 * 0.90) WHERE `name` = 'scroll_of_barvirus' AND `BaseSell` > 0;
-- Refresh II: 6750 -> 2600g (2340g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(2600 * 0.90) WHERE `name` = 'scroll_of_refresh_ii' AND `BaseSell` > 0;
-- Firestorm: 2938 -> 806g (725g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(806 * 0.90) WHERE `name` = 'firestorm_schema' AND `BaseSell` > 0;

-- Woodworking
-- Armored Arrowheads: 858 -> 162g (145g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(162 * 0.90) WHERE `name` = 'handful_of_armored_arrowheads' AND `BaseSell` > 0;
-- Mana Willow Lumber: 192 -> 111g (99g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(111 * 0.90) WHERE `name` = 'mana_willow_lumber' AND `BaseSell` > 0;
-- Paralysis Arrowheads: 1140 -> 48g (43g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(48 * 0.90) WHERE `name` = 'handful_of_paralysis_arrowheads' AND `BaseSell` > 0;
-- Water Arrowheads: 844 -> 91g (81g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(91 * 0.90) WHERE `name` = 'handful_of_water_arrowheads' AND `BaseSell` > 0;
-- Gnat Fletchings: 54 -> 25g (22g final base)
UPDATE `item_basic` SET `BaseSell` = FLOOR(25 * 0.90) WHERE `name` = 'bag_of_gnat_fletchings' AND `BaseSell` > 0;

-- Records the final basesell values so resaleItemChanges.sql doesn't apply them twice.
REPLACE INTO `zenith_resale_applied` (`itemid`, `applied_sell`)
SELECT `itemid`, `BaseSell`
FROM `item_basic`
WHERE `name` IN (
    'sairui-ran',
    'tsurara',
    'shihei',
    'soshi',
    'shinobi-tabi',
    'flask_of_holy_water',
    'block_of_rock_cheese',
    'tortilla_buena',
    'bowl_of_pumpkin_soup',
    'pot_of_silent_oil',
    'pinch_of_prism_powder',
    'jug_of_quadav_bug_broth',
    'jug_of_grasshopper_broth',
    'jug_of_cold_carrion_broth',
    'jug_of_tree_sap',
    'jug_of_blood_broth',
    'jug_of_clear_blood_broth',
    'jug_of_fragrant_antica_broth',
    'pet_food_delta_biscuit',
    'bottle_of_potion_drops',
    'flask_of_silencing_potion',
    'bottle_of_ether_drops',
    'bottle_of_hi-ether_drops',
    'pinch_of_rainbow_powder',
    'pogaca',
    'pogaca_+1',
    'living_key',
    'bowl_of_yogurt',
    'container_of_ramen_noodles',
    'vial_of_mercury',
    'loop_of_carbon_fiber',
    'plate_of_octopus_sushi',
    'riot_grenade',
    'darksteel_pick',
    'mythril_pick',
    'trumpet_ring',
    'cermet_claws',
    'cermet_knife',
    'cermet_sword',
    'cermet_lance',
    'mahogany_pole',
    'giant_chirai',
    'pirarucu',
    'armored_pisces',
    'pterygotus',
    'bibiki_urchin',
    'ahtapot',
    'black_sole',
    'dil',
    'grimmonite',
    'garpike',
    'bastore_bream',
    'black_ghost',
    'emperor_fish',
    'gigant_squid',
    'jungle_catfish',
    'mercanbaligi',
    'morinabaligi',
    'rhinochimera',
    'ca_cuong',
    'trumpet_shell',
    'gavial_fish',
    'norg_shell',
    'silver_shark',
    'three-eyed_fish',
    'gurnard',
    'veydal_wrasse',
    'crescent_fish',
    'bladefish',
    'noble_lady',
    'zebra_eel',
    'tavnazian_goby',
    'kayabaligi',
    'bhefhel_marlin',
    'bluetail',
    'gold_carp',
    'istiridye',
    'kaplumbaga',
    'kilicbaligi',
    'monke-onke',
    'red_terrapin',
    'sazanbaligi',
    'shall_shell',
    'uskumru',
    'brass_loach',
    'blindfish',
    'yilanbaligi',
    'black_eel'
) OR (
    `BaseSell` > 0
    AND (
        `name` IN (
            'acrobats_belt',
            'agile_gorget',
            'air_solea',
            'akinji_bazubands',
            'ametrine_earring',
            'anchovy_pizza_+1',
            'ancient_torque',
            'anglers_hose',
            'antares_harness',
            'arborfruit_seed',
            'arhats_tekko',
            'armored_ring',
            'asbestos_mitts',
            'bachelor_vest',
            'bag_of_gnat_fletchings',
            'baitball',
            'bannaret_mail',
            'barons_pigaches',
            'battle_boots',
            'battle_boots_+1',
            'beak_helm_+1',
            'beetle_leggings_+1',
            'bewitched_haidate',
            'birdman_cape',
            'blood_earring',
            'blunderbuss',
            'bowl_of_bittern',
            'bowl_of_goblin_stew',
            'bowl_of_goulash_+1',
            'caliginous_wolf_hide',
            'carapace_leggings_+1',
            'carmine_desk',
            'chasuble',
            'chocobo_hood',
            'chunk_of_glocolite',
            'cinna-cookie',
            'clump_of_grove_humus',
            'clump_of_shoalweed',
            'copper_nugget',
            'coral_cuisses',
            'coral_subligar',
            'cornette_+2',
            'creel_of_forest_carp',
            'crude_arrow_+2',
            'crude_arrow_+3',
            'crude_arrow_+4',
            'crude_arrow_+5',
            'crude_arrow_+6',
            'crude_arrow_+7',
            'cuchulains_mantle',
            'cuir_trousers_+1',
            'cup_of_healing_tea',
            'dark_adaman_bullet',
            'dark_earring',
            'desert_mantle',
            'desert_rope',
            'dish_of_spaghetti_marinara',
            'divine_shield',
            'dogbolt_+1',
            'dogbolt_+2',
            'dogbolt_+4',
            'dolphin_staff',
            'dorado_gar',
            'dried_date_+1',
            'ebony_harp',
            'ebony_harp_+1',
            'elders_surcoat',
            'elm_pole_+1',
            'emerald_quiche',
            'federation_sword',
            'feral_mantle',
            'feral_trousers',
            'fire_feather',
            'firestorm_schema',
            'flat_shield',
            'fragrant_ram_skin',
            'frigid_raptor_skin',
            'gaia_mantle',
            'garden_bangles',
            'gargoyle_boots',
            'gavial_finger_gauntlets',
            'gawains_axe',
            'getsul_ring',
            'gilt_cuisses',
            'goshenite_earring',
            'goshenite_ring',
            'green_gorget',
            'grim_staff',
            'handful_of_armored_arrowheads',
            'handful_of_paralysis_arrowheads',
            'handful_of_water_arrowheads',
            'hauberk_+1',
            'healing_justaucorps',
            'helmet_mole',
            'holly_pole_+1',
            'hushed_baghnakhs',
            'hydra_cuisses',
            'hydra_mail',
            'hydra_mask',
            'inferno_sabots',
            'jug_of_burning_carrion_broth',
            'jug_of_mellow_bird_broth',
            'jug_of_tantalizing_broth',
            'khimaira_jacket',
            'killer_targe',
            'kingdom_bow',
            'kokuryu',
            'konigskuchen',
            'kugui',
            'kung_fu_shoes',
            'legionnaires_subligar',
            'leucous_voulge',
            'lithic_wyvern_scale',
            'lizard_lure',
            'lucent_lance',
            'lucky_egg',
            'luminous_crab_shell',
            'mace_belt',
            'mages_mitts',
            'mailbreaker_+1',
            'mana_cloak',
            'mana_willow_lumber',
            'maple_cake',
            'maple_wand_+1',
            'marid_mittens',
            'melt_katana',
            'mercenary_captains_hose',
            'mercenarys_kyahan',
            'mermans_gorget',
            'miraculous_cape',
            'mist_pumps',
            'naruko_earring',
            'nebimonite_belt',
            'niokiyotsuna',
            'noct_beret_+1',
            'nomads_boots',
            'nomads_gloves',
            'opaline_hose',
            'orochi_nodowa_+1',
            'painite_ring',
            'paisley_scarf',
            'partisan',
            'peace_cape_+1',
            'peiste_belt_+1',
            'peiste_mantle',
            'perseuss_harpe',
            'pet_food_alpha_biscuit',
            'pile_of_red_gravel',
            'pilferers_aspis',
            'pirates_cape',
            'plate_of_ikra_gunkan_+1',
            'plate_of_salmon_sushi',
            'plate_of_yahata-style_carp_sushi',
            'ponze_of_bass_chum',
            'ponze_of_mincemeat_chum',
            'ponze_of_shrimp_chum',
            'qi_staff',
            'raaz_arrow',
            'rearguard_mantle',
            'resolute_belt',
            'riders_boots',
            'royal_guards_rod',
            'rubious_crown',
            'rubious_tunic',
            'runners_belt',
            'saber',
            'sack_of_grove_mulch',
            'sacred_lance',
            'samsonian_belt',
            'san_dorian_bow',
            'san_dorian_vest',
            'sangoma_lappas',
            'scroll_of_barblind',
            'scroll_of_barparalyze',
            'scroll_of_barvirus',
            'scroll_of_carnage_elegy',
            'scroll_of_dragonfoe_mambo',
            'scroll_of_fire_carol',
            'scroll_of_mages_ballad_ii',
            'scroll_of_puppets_operetta',
            'scroll_of_refresh_ii',
            'sekiryu',
            'senior_gold_musketeers_axe',
            'serving_of_cherry_bavarois_+1',
            'shamo',
            'shotel',
            'shrimp_cracker_+1',
            'silence_baghnakhs_+1',
            'silence_dagger_+1',
            'silk_cloak_+1',
            'silken_coat',
            'silken_cuffs',
            'singers_shield',
            'sipahi_zerehs',
            'slab_of_elshimo_marble',
            'smash_cesti',
            'smooth_beetle_jaw',
            'soryu',
            'sphene_ring',
            'spiro_staff',
            'spool_of_dull_gold_thread',
            'spore_bomb',
            'square_of_magical_silk_cloth',
            'square_of_smooth_velvet_cloth',
            'staff_belt',
            'stearc_subligar',
            'storm_gorget',
            'strip_of_bison_jerky',
            'strong_bandana',
            'strong_vest',
            'stun_claws_+1',
            'sturdy_slacks',
            'sunlight_pole',
            'tabin_beret',
            'taikyoku_kenpogi',
            'teleport_ring_mea',
            'thyrsusstab',
            'tiger_ledelsens',
            'torama_cesti',
            'torama_gloves',
            'torama_mantle',
            'torn_epistle',
            'tough_belt',
            'turquoise_earring',
            'twinthread_obi',
            'venturers_belt',
            'vial_of_auserum',
            'vivio_scorpion_claw',
            'void_crystal',
            'wailing_shell',
            'walrus_staff',
            'white_cloak_+1',
            'white_slacks_+1',
            'windurst_taco',
            'windurstian_club',
            'windurstian_doublet',
            'windurstian_pole',
            'windurstian_staff',
            'wise_cap',
            'wise_gloves',
            'wivre_mask',
            'wivre_mask_+1',
            'wool_hose_+1',
            'wyvern_perch',
            'zahaks_mail'
        )
        -- Accelerator II shares its name with item 8516; only change item 2249.
        OR (`name` = 'accelerator_ii' AND `itemid` = 2249)
    )
);
