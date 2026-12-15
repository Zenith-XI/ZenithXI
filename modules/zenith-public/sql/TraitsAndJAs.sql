--------------------------------
-- Job Ability Changes
-- Public Module for ZenithXI
--------------------------------
-- Job trait changes are in modules/zenith-public/data/traits.yaml. Upstream replaced the `traits` table with data/traits.yaml.
-- Content tags set NULL ensure they aren't disabled before we enable the corresponding `content_tag` expansion.
-- Any ability is subject to rebalance or removal before an expansion release but many from 2010+ have already been reduced in potency.
-------------------
-- Job Abilities --
-------------------

-- WAR
-- (Lvl 60) Retaliation - WOTG
UPDATE `abilities` SET `level` = 71, `content_tag`= 'TOAU' WHERE `name` = 'restraint';
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'blood_rage'; -- Abyssea

-- MNK
UPDATE `abilities` SET `recastTime` = 15 WHERE `name` = 'boost'; -- Boost recast has been changed but the ability is currently unchanged upstream from Era.
-- (Lvl 65) Footwork - WOTG - Modern implementation but reduced power
UPDATE `abilities` SET `level` = 71, `recastTime`= 90, `content_tag`= 'TOAU' WHERE `name` = 'perfect_counter'; -- Recast changed from 60 to 90
-- UPDATE `abilities` SET `level` = 75 WHERE `name` = 'impetus'; -- Abyssea
UPDATE `abilities` SET `recastTime` = 300 WHERE `name` = 'focus' AND `abilityId` = 36; -- Focus: Update recast from 120 seconds (2 minutes) to 300 seconds (5 minutes)
UPDATE `abilities` SET `recastTime` = 300 WHERE `name` = 'dodge' AND `abilityId` = 37; -- Dodge: Update recast from 120 seconds (2 minutes) to 300 seconds (5 minutes)

-- WHM
UPDATE `abilities` SET `content_tag`= 'TOAU' WHERE `name` = 'afflatus_solace'; -- Set TOAU rather than WOTG due to retail merit category
UPDATE `abilities` SET `content_tag`= 'TOAU' WHERE `name` = 'afflatus_misery'; -- Set TOAU rather than WOTG due to retail merit category
-- UPDATE `abilities` SET `level` = 60, `content_tag`= 'COP' WHERE `name` = 'divine_caress'; -- TODO: Not implemented
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'sacrosanctity'; -- Abyssea

-- BLM
UPDATE `abilities` SET `level` = 40, `recastTime`= 90, `content_tag`= NULL WHERE `name` = 'cascade'; -- Recast changed from 60 to 90
UPDATE `abilities` SET `level` = 60, `content_tag`= 'TOAU' WHERE `name` = 'manawell';
UPDATE `abilities` SET `level` = 70, `content_tag`= 'COP' WHERE `name` = 'enmity_douse';
-- UPDATE `abilities` SET `level` = 75 WHERE `name` = 'mana_wall'; -- TODO: Not implemented -- Abyssea

-- RDM
-- (Lvl 50) Composure - WOTG - Era implementation
UPDATE `abilities` SET `level` = 60, `content_tag`= 'COP' WHERE `name` = 'spontaneity';
UPDATE `abilities` SET `level` = 75, `recastTime`= 600 WHERE `name` = 'saboteur'; -- Recast changed from 180 to 600 - Abyssea

-- THF
UPDATE `abilities` SET `level` = 40, `content_tag`= NULL WHERE `name` = 'accomplice' ;
UPDATE `abilities` SET `level` = 40, `content_tag`= 'ROTZ' WHERE `name` = 'collaborator';
UPDATE `abilities` SET `level` = 60, `content_tag`= 'COP' WHERE `name` = 'despoil';
UPDATE `abilities` SET `level` = 65, `content_tag`= 'TOAU' WHERE `name` = 'conspirator';
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'bully'; -- Abyssea

-- PLD
UPDATE `abilities` SET `recastTime` = 600 WHERE name = 'holy_circle'; -- 10 Minute recast (Era) but modern duration and bonuses preserved
UPDATE `abilities` SET `recastTime` = 180 WHERE name = 'shield_bash'; -- 3 Minute recast instead of the modern 1 minute
-- (Lvl 62) Rampart - ROTZ
UPDATE `abilities` SET `level` = 65, `content_tag`= 'WOTG' WHERE `name` = 'divine_emblem';
UPDATE `abilities` SET `level` = 75, `content_tag`= 'ROTZ' WHERE `name` = 'sepulcher';

-- DRK
UPDATE `abilities` SET `recastTime` = 600 WHERE name = 'arcane_circle'; -- 10 Minute recast (Era) but modern duration and bonuses preserved
UPDATE `abilities` SET `content_tag`= 'COP' WHERE `name` = 'consume_mana';
UPDATE `abilities` SET `level` = 65, `content_tag`= 'WOTG' WHERE `name` = 'nether_void';
UPDATE `abilities` SET `level` = 75, `content_tag`= 'ROTZ' WHERE `name` = 'arcane_crest'; -- Duration changed from 180 to 120.
-- UPDATE `abilities` SET `level` = 75, `recastTime`= 180 WHERE `name` = 'scarlet_delirium'; -- Recast changed from 90 to 180 - Abyssea TODO: Not fully implemented

-- BST
-- (Lvl 45) Snarl - WOTG
UPDATE `abilities` SET `level` = 65 WHERE `name` = 'spur';
-- UPDATE `abilities` SET `level` = 75 WHERE `name` = 'run_wild'; -- Abyssea

-- BRD
UPDATE `abilities` SET `content_tag`= NULL WHERE `name` = 'pianissimo'; -- (Lvl 1)
-- UPDATE `abilities` SET `level` = 40, `content_tag`= NULL WHERE `name` = 'tenuto'; -- TODO: Not yet implemented
UPDATE `abilities` SET `level` = 75, `content_tag`= NULL WHERE `name` = 'marcato';

-- RNG
-- (Lvl 45) Velocity Shot - TOAU
-- (Lvl 51) Unlimited Shot - ROTZ
UPDATE `abilities` SET `level` = 60, `content_tag`= 'COP' WHERE `name` = 'bounty_shot';
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'double_shot'; -- Abyssea

-- SAM
UPDATE `abilities` SET `recastTime` = 600 WHERE name = 'warding_circle'; -- 10 Minute recast (Era) but modern duration and bonuses preserved
-- (Lvl 25) Hasso - TOAU
-- (Lvl 35) Seigan - TOAU
-- (Lvl 40) Sekkanoki - WOTG
-- UPDATE `abilities` SET `level` = 71 WHERE `name` = 'hagakure'; -- Abyssea - JA unavailable due to SAM over-efficiency
-- UPDATE `abilities` SET `level` = 65, `recastTime`= 300, `content_tag`= 'COP' WHERE `name` = 'konzen-ittai'; -- Recast changed from 180s to 300s - JA unavailable due to SAM over efficiency
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'sengikori'; -- Abyssea
UPDATE `abilities` SET `level` = 75, `content_tag`= 'ROTZ' WHERE `name` = 'hamanoha';

-- NIN
UPDATE `abilities` SET `content_tag`= 'TOAU' WHERE `name` = 'yonin'; -- Set TOAU rather than WOTG due to retail merit category
UPDATE `abilities` SET `content_tag`= 'TOAU' WHERE `name` = 'innin'; -- Set TOAU rather than WOTG due to retail merit category
UPDATE `abilities` SET `level` = 50, `content_tag`= 'ROTZ' WHERE `name` = 'futae';
UPDATE `abilities` SET `level` = 71, `content_tag`= 'COP' WHERE `name` = 'issekigan';
UPDATE `abilities` SET `recastTime`= 300 WHERE `name` = 'sange'; -- Reverts recast reduction from October 2014 update

-- DRG
UPDATE `abilities` SET `content_tag`= 'ROTZ' WHERE `name` = 'spirit_surge'; -- (Lvl 1)
UPDATE `abilities` SET `recastTime` = 600 WHERE name = 'ancient_circle'; -- 10 Minute recast (Era) but modern duration and bonuses preserved
UPDATE `abilities` SET `level` = 40, `content_tag`= 'ROTZ' WHERE `name` = 'smiting_breath';
UPDATE `abilities` SET `level` = 60, `content_tag`= 'COP' WHERE `name` = 'steady_wing';
-- UPDATE `abilities` SET `level` = 65, `content_tag`= 'TOAU' WHERE `name` = 'spirit_bond'; -- TODO: 50% damage split needs to be coded
UPDATE `abilities` SET `level` = 70, `recastTime`= 180, `content_tag`= 'ROTZ' WHERE `name` = 'restoring_breath'; -- Recast changed from 60 to 180
UPDATE `abilities` SET `level` = 75, `content_tag`= 'ROTZ' WHERE `name` = 'dragon_breaker';

-- SMN
-- (Lvl 50) Elemental Siphon - WOTG
-- UPDATE `abilities` SET `level` = 75, `recastTime`= 300, `content_tag`= 'ROTZ' WHERE `name` = 'avatars_favor'; -- Recast reverted from 30 to 300 - TODO Perpetuation cost must first be added
UPDATE `abilities` SET `recastTime`= 300, `content_tag`= 'TOAU' WHERE `name` = 'apogee'; -- (Lvl 70) - Recast changed from 180 to 300
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'mana_cede'; -- Abyssea

-- BLU
UPDATE `abilities` SET `level` = 65 WHERE `name` = 'efflux'; -- Abyssea
UPDATE `abilities` SET `level` = 75, `content_tag`= 'WOTG' WHERE `name` = 'unbridled_learning';

-- COR
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'triple_shot'; -- Abyssea

-- PUP
UPDATE `abilities` SET `recastTime`= 180, `content_tag`= 'TOAU' WHERE `name` = 'maintenance'; -- (Lvl 30) Recast changed from 60 to 180
UPDATE `abilities` SET `level` = 60, `content_tag`= 'TOAU' WHERE `name` = 'cooldown';
-- UPDATE `abilities` SET `level` = 71 WHERE `name` = 'tactical_switch'; -- Abyssea TODO: Not yet implemented
UPDATE `abilities` SET `recastTime`= 90, `content_tag`= 'WOTG' WHERE `name` = 'deus_ex_automata'; -- (Lvl 5) Recast changed from 60 to 90

-- DNC
UPDATE `abilities` SET `content_tag`= 'WOTG' WHERE `name` = 'contradance'; -- (Lvl 50)
UPDATE `abilities` SET `content_tag`= 'WOTG' WHERE `name` = 'chocobo_jig_ii'; -- (Lvl 70)
-- UPDATE `abilities` SET `level` = 71, `recastTime`= 30, `content_tag`= 'WOTG' WHERE `name` = 'presto'; -- TODO: Revert to original potency. Grants 5 steps to 3. Daze increase from 5 to 2. Step Accuracy from +50 to +20.
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'feather_step'; -- Abyssea
-- UPDATE `abilities` SET `level` = 75 WHERE `name` = 'climactic_flourish'; -- Abyssea TODO: Not yet implemented. TODO: Flourish III Category does not display in the menu when making them available at an earlier level.
-- UPDATE `abilities` SET `level` = 71, `recastTime`= 45, `content_tag`= 'WOTG' WHERE `name` = 'striking_flourish'; -- TODO: Not yet implemented
-- UPDATE `abilities` SET `level` = 75, `recastTime`= 60 WHERE `name` = 'ternary_flourish'; -- Abyssea TODO: Not yet implemented

-- SCH
-- UPDATE `abilities` SET `level` = 75, `content_tag`= 'WOTG' WHERE `name` = 'libra'; -- TODO: Not yet implemented.
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'perpetuance'; -- Abyssea
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'immanence'; -- Abyssea

-- Strategems
UPDATE `abilities_charges` SET `level` = 65, `chargeTime` = 70 WHERE `recastId` = 231 AND `maxCharges` = 4; -- 4 stratagem limit at level 65. Recharges every 70 seconds instead of 60 (3 charges limit is 80 seconds)
UPDATE `abilities_charges` SET `level` = 75, `chargeTime` = 60 WHERE `recastId` = 231 AND `maxCharges` = 5; -- 5 stratagem limit at level 75. Recharges every 60 seconds instead of 48

-- RUN
UPDATE `abilities` SET `level` = 71 WHERE `name` = 'liement'; -- SOA
UPDATE `abilities` SET `level` = 75 WHERE `name` = 'one_for_all'; -- SOA

-- GEO
UPDATE `abilities` SET `level` = 65 WHERE `name` = 'concentric_pulse'; -- SOA
-- UPDATE `abilities` SET `level` = 71 WHERE `name` = 'theurgic_focus'; -- SOA TODO: Not yet implemented. TODO: Potency changed from +50MAB to +20MAB

------------------------
-- Disabled Abilities --
------------------------
UPDATE `abilities`
SET `level` = 76
WHERE `name` IN (
    'majesty',
    'konzen-ittai'
);
