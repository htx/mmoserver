-- The specials' damage and delay multipliers of the last patches before the
-- Combat Upgrade, as players measured or listed them between October 2003 and
-- March 2005: mmoserverdb/reference/players_2004 (sources in its README).
-- Written by tools/reference/specials_2004_sql.py; edit that, not this.
--
-- 161 specials. Before, those of the launch guide's table had its numbers
-- (migration 010), the others the base data's, the lightsabers' damages rounded
-- to whole numbers. Kept as they were: the one-handed moves (weak evidence), the
-- lightsabers' delays (nobody gives them), and all other columns.
--
-- The zones read the table when they start. Safe to run twice.

START TRANSACTION;

-- Two-handed
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'melee2hHit1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.25 WHERE commandname = 'melee2hHit2';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 3.25 WHERE commandname = 'melee2hHit3';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.6 WHERE commandname = 'melee2hHeadHit1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2.3 WHERE commandname = 'melee2hHeadHit2';
UPDATE command_table SET damage_multiplier = 3.5, delay_multiplier = 2.5 WHERE commandname = 'melee2hHeadHit3';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.7 WHERE commandname = 'melee2hSweep1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.5 WHERE commandname = 'melee2hSweep2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.8 WHERE commandname = 'melee2hSpinAttack1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.3 WHERE commandname = 'melee2hSpinAttack2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.3 WHERE commandname = 'melee2hArea1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.4 WHERE commandname = 'melee2hArea2';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.6 WHERE commandname = 'melee2hArea3';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 2.3 WHERE commandname = 'melee2hMindHit1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.5 WHERE commandname = 'melee2hMindHit2';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1.5 WHERE commandname = 'melee2hLunge1';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1.5 WHERE commandname = 'melee2hLunge2';

-- Polearm
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'polearmHit1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2 WHERE commandname = 'polearmHit2';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 3 WHERE commandname = 'polearmHit3';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.5 WHERE commandname = 'polearmLegHit1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2 WHERE commandname = 'polearmLegHit2';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 3 WHERE commandname = 'polearmLegHit3';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.2 WHERE commandname = 'polearmArea1';
UPDATE command_table SET damage_multiplier = 2.75, delay_multiplier = 3 WHERE commandname = 'polearmArea2';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.5 WHERE commandname = 'polearmSpinAttack1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 3 WHERE commandname = 'polearmSpinAttack2';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.6 WHERE commandname = 'polearmStun1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2 WHERE commandname = 'polearmStun2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'polearmSweep1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 3 WHERE commandname = 'polearmSweep2';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 2 WHERE commandname = 'polearmActionHit1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 3 WHERE commandname = 'polearmActionHit2';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1.5 WHERE commandname = 'polearmLunge1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'polearmLunge2';

-- Unarmed
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'unarmedHit1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.5 WHERE commandname = 'unarmedHit2';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 3 WHERE commandname = 'unarmedHit3';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2 WHERE commandname = 'unarmedBodyHit1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2 WHERE commandname = 'unarmedHeadHit1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2 WHERE commandname = 'unarmedLegHit1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2 WHERE commandname = 'unarmedCombo1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 4 WHERE commandname = 'unarmedCombo2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2 WHERE commandname = 'unarmedSpinAttack1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 3 WHERE commandname = 'unarmedSpinAttack2';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1.5 WHERE commandname = 'unarmedLunge1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2 WHERE commandname = 'unarmedLunge2';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1.5 WHERE commandname = 'unarmedKnockdown1';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 2 WHERE commandname = 'unarmedKnockdown2';
UPDATE command_table SET damage_multiplier = 1.25, delay_multiplier = 2 WHERE commandname = 'unarmedStun1';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 2 WHERE commandname = 'unarmedBlind1';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 2 WHERE commandname = 'unarmedDizzy1';

-- Lightsaber
UPDATE command_table SET damage_multiplier = 1 WHERE commandname = 'saberSlash1';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saberSlash2';
UPDATE command_table SET damage_multiplier = 1.5 WHERE commandname = 'saberThrow1';
UPDATE command_table SET damage_multiplier = 2 WHERE commandname = 'saberThrow2';
UPDATE command_table SET damage_multiplier = 2 WHERE commandname = 'saberThrow3';
UPDATE command_table SET damage_multiplier = 1.5 WHERE commandname = 'saber1hHit1';
UPDATE command_table SET damage_multiplier = 2 WHERE commandname = 'saber1hHit2';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saber1hHit3';
UPDATE command_table SET damage_multiplier = 1.5 WHERE commandname = 'saber1hComboHit1';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saber1hComboHit2';
UPDATE command_table SET damage_multiplier = 3 WHERE commandname = 'saber1hComboHit3';
UPDATE command_table SET damage_multiplier = 1.25 WHERE commandname = 'saber1hHeadHit1';
UPDATE command_table SET damage_multiplier = 1.75 WHERE commandname = 'saber1hHeadHit2';
UPDATE command_table SET damage_multiplier = 2.25 WHERE commandname = 'saber1hHeadHit3';
UPDATE command_table SET damage_multiplier = 3.5 WHERE commandname = 'saber1hFlurry';
UPDATE command_table SET damage_multiplier = 4.5 WHERE commandname = 'saber1hFlurry2';  -- disputed
UPDATE command_table SET damage_multiplier = 1.5 WHERE commandname = 'saber2hHit1';
UPDATE command_table SET damage_multiplier = 2 WHERE commandname = 'saber2hHit2';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saber2hHit3';
UPDATE command_table SET damage_multiplier = 1.25 WHERE commandname = 'saber2hSweep1';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saber2hSweep2';
UPDATE command_table SET damage_multiplier = 3 WHERE commandname = 'saber2hSweep3';
UPDATE command_table SET damage_multiplier = 1.25 WHERE commandname = 'saber2hBodyHit1';
UPDATE command_table SET damage_multiplier = 1.75 WHERE commandname = 'saber2hBodyHit2';
UPDATE command_table SET damage_multiplier = 2.25 WHERE commandname = 'saber2hBodyHit3';
UPDATE command_table SET damage_multiplier = 3.5 WHERE commandname = 'saber2hFrenzy';
UPDATE command_table SET damage_multiplier = 4.5 WHERE commandname = 'saber2hPhantom';
UPDATE command_table SET damage_multiplier = 1.5 WHERE commandname = 'saberPolearmHit1';
UPDATE command_table SET damage_multiplier = 2 WHERE commandname = 'saberPolearmHit2';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saberPolearmHit3';
UPDATE command_table SET damage_multiplier = 1.5 WHERE commandname = 'saberPolearmSpinAttack1';
UPDATE command_table SET damage_multiplier = 2.5 WHERE commandname = 'saberPolearmSpinAttack2';
UPDATE command_table SET damage_multiplier = 3 WHERE commandname = 'saberPolearmSpinAttack3';
UPDATE command_table SET damage_multiplier = 1.25 WHERE commandname = 'saberPolearmLegHit1';
UPDATE command_table SET damage_multiplier = 1.75 WHERE commandname = 'saberPolearmLegHit2';
UPDATE command_table SET damage_multiplier = 2.25 WHERE commandname = 'saberPolearmLegHit3';
UPDATE command_table SET damage_multiplier = 3.5 WHERE commandname = 'saberPolearmDervish';
UPDATE command_table SET damage_multiplier = 4.5 WHERE commandname = 'saberPolearmDervish2';

-- Pistol, carbine, rifle, heavy weapons
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 1.5 WHERE commandname = 'rollShot';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 1.8 WHERE commandname = 'diveShot';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 1.5 WHERE commandname = 'kipUpShot';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.2 WHERE commandname = 'bodyShot1';
UPDATE command_table SET damage_multiplier = 2.1, delay_multiplier = 1.8 WHERE commandname = 'bodyShot2';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2.4 WHERE commandname = 'bodyShot3';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1 WHERE commandname = 'healthShot1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 1.9 WHERE commandname = 'healthShot2';
UPDATE command_table SET damage_multiplier = 2.8, delay_multiplier = 2.1 WHERE commandname = 'doubleTap';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 2.4 WHERE commandname = 'fanShot';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 4 WHERE commandname = 'stoppingShot';  -- disputed
UPDATE command_table SET damage_multiplier = 2.9, delay_multiplier = 1.8 WHERE commandname = 'pointBlankSingle2';
UPDATE command_table SET damage_multiplier = 4.3, delay_multiplier = 3 WHERE commandname = 'pointBlankArea2';
UPDATE command_table SET damage_multiplier = 2.9, delay_multiplier = 2.3 WHERE commandname = 'pistolMeleeDefense1';
UPDATE command_table SET damage_multiplier = 4.1, delay_multiplier = 2.5 WHERE commandname = 'pistolMeleeDefense2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.3 WHERE commandname = 'disarmingShot1';
UPDATE command_table SET damage_multiplier = 2.7, delay_multiplier = 2.5 WHERE commandname = 'disarmingShot2';
UPDATE command_table SET damage_multiplier = 4.2, delay_multiplier = 3.5 WHERE commandname = 'multiTargetPistolShot';
UPDATE command_table SET damage_multiplier = 6, delay_multiplier = 4 WHERE commandname = 'lastDitch';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.6 WHERE commandname = 'panicShot';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.4 WHERE commandname = 'lowBlow';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'bleedingShot';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2 WHERE commandname = 'eyeShot';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.3 WHERE commandname = 'torsoShot';  -- disputed
UPDATE command_table SET damage_multiplier = 3.3, delay_multiplier = 2 WHERE commandname = 'overChargeShot1';  -- disputed
UPDATE command_table SET damage_multiplier = 3.5, delay_multiplier = 2 WHERE commandname = 'overChargeShot2';  -- disputed
UPDATE command_table SET damage_multiplier = 3.7, delay_multiplier = 1.7 WHERE commandname = 'fullAutoSingle2';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 2 WHERE commandname = 'burstShot1';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 2.5 WHERE commandname = 'burstShot2';
UPDATE command_table SET damage_multiplier = 3.3, delay_multiplier = 2 WHERE commandname = 'scatterShot1';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 2.5 WHERE commandname = 'scatterShot2';
UPDATE command_table SET damage_multiplier = 2.3, delay_multiplier = 2 WHERE commandname = 'wildShot1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.5 WHERE commandname = 'wildShot2';
UPDATE command_table SET damage_multiplier = 2.3, delay_multiplier = 2 WHERE commandname = 'fullAutoArea1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.5 WHERE commandname = 'fullAutoArea2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'legShot2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.5 WHERE commandname = 'legShot3';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.3 WHERE commandname = 'chargeShot1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 3 WHERE commandname = 'chargeShot2';
UPDATE command_table SET damage_multiplier = 1, delay_multiplier = 1.6 WHERE commandname = 'actionShot1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 1.7 WHERE commandname = 'actionShot2';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 2 WHERE commandname = 'suppressionFire1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2.8 WHERE commandname = 'suppressionFire2';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 2.5 WHERE commandname = 'cripplingShot';  -- disputed
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2.3 WHERE commandname = 'confusionShot';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2 WHERE commandname = 'knockdownFire';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 1.5 WHERE commandname = 'underHandShot';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 2.5 WHERE commandname = 'sprayShot';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.5 WHERE commandname = 'headShot1';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 1.75 WHERE commandname = 'headShot2';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2 WHERE commandname = 'headShot3';
UPDATE command_table SET damage_multiplier = 1.5, delay_multiplier = 1.8 WHERE commandname = 'mindShot1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2 WHERE commandname = 'mindShot2';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 3 WHERE commandname = 'concealShot';
UPDATE command_table SET damage_multiplier = 2.5, delay_multiplier = 2 WHERE commandname = 'flurryShot1';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.3 WHERE commandname = 'flurryShot2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.1 WHERE commandname = 'flushingShot1';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 2.6 WHERE commandname = 'flushingShot2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2.1 WHERE commandname = 'startleShot1';
UPDATE command_table SET damage_multiplier = 4, delay_multiplier = 2.6 WHERE commandname = 'startleShot2';
UPDATE command_table SET damage_multiplier = 2, delay_multiplier = 2 WHERE commandname = 'strafeShot1';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 3.5 WHERE commandname = 'strafeShot2';  -- disputed
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 3 WHERE commandname = 'surpriseShot';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 4 WHERE commandname = 'flameSingle1';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 4 WHERE commandname = 'flameCone1';
UPDATE command_table SET damage_multiplier = 6, delay_multiplier = 4 WHERE commandname = 'flameCone2';
UPDATE command_table SET damage_multiplier = 8, delay_multiplier = 4 WHERE commandname = 'flameSingle2';  -- disputed
UPDATE command_table SET damage_multiplier = 4.8, delay_multiplier = 4 WHERE commandname = 'fireAcidSingle2';  -- disputed
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2 WHERE commandname = 'fireLightningSingle1';
UPDATE command_table SET damage_multiplier = 3, delay_multiplier = 2 WHERE commandname = 'fireLightningCone1';
UPDATE command_table SET damage_multiplier = 5, delay_multiplier = 2 WHERE commandname = 'fireLightningSingle2';

COMMIT;
