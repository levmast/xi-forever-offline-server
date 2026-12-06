-- ---------------------------------------------------------------------------------------
-- levi: CatsEyeXI custom level 75 Runeist (RUN) and Geomancy (GEO) artifact armor
-- https://www.bg-wiki.com/ffxi/CatsEyeXI_Systems/Jobs
-- The base pieces become level 75 gear with CatsEye's stats. The +1/+2/+3/+4 versions are untouched.
-- Applied by dbtool (modules/init.txt lists levi/sql). Safe to run again.
-- ---------------------------------------------------------------------------------------
-- Item ids:  Runeist Bandeau 27787, Coat 27927, Mitons 28067, Trousers 28207, Bottes 28347
--            Geomancy Galero 27786, Tunic 27926, Mitaines 28066, Pants 28206, Sandals 28346
-- Mod ids:   1 DEF, 2 HP, 5 MP, 8 STR, 9 DEX, 10 VIT, 11 AGI, 12 INT, 13 MND, 14 CHR,
--            15-22 element MEVA (fire..dark), 27 ENMITY, 29 MDEF, 76 MOVE_SPEED_GEAR_BONUS,
--            115 ELEM skill, 116 DARK skill, 123 GEOMANCY_SKILL, 160 DMG, 161 DMGPHYS,
--            168 SPELLINTERRUPT, 170 FASTCAST, 339 REGEN_DURATION, 369 REFRESH,
--            1010 VALIANCE_VALLATION_DURATION, 1011 PFLUG, 1018 GAMBIT_DURATION,
--            1029 LIFE_CYCLE_EFFECT, 1132 CARDINAL_CHANT_BONUS
-- Damage taken mods use 100 = 1%.

UPDATE `item_equipment` SET `level` = 75, `ilevel` = 0
WHERE `itemId` IN (27787, 27927, 28067, 28207, 28347, 27786, 27926, 28066, 28206, 28346);

DELETE FROM `item_mods`     WHERE `itemId` IN (27787, 27927, 28067, 28207, 28347, 27786, 27926, 28066, 28206, 28346);
DELETE FROM `item_mods_pet` WHERE `itemId` IN (27787, 27927, 28067, 28207, 28347, 27786, 27926, 28066, 28206, 28346);

-- Runeist Bandeau: DEF 27, HP +27, DEX +5, Physical Damage Taken -3%, Regen Duration +3
INSERT INTO `item_mods` VALUES (27787,1,27),(27787,2,27),(27787,9,5),(27787,161,-300),(27787,339,3);

-- Runeist Coat: DEF 50, HP +20, MP +20, STR +5, VIT +5, Resist All Elements +10, enhances Valiance and Vallation
INSERT INTO `item_mods` VALUES (27927,1,50),(27927,2,20),(27927,5,20),(27927,8,5),(27927,10,5),
    (27927,15,10),(27927,16,10),(27927,17,10),(27927,18,10),(27927,19,10),(27927,20,10),(27927,21,10),(27927,22,10),
    (27927,1010,15);

-- Runeist Mitons: DEF 21, MP +22, DEX +3, VIT +3, Refresh +1, enhances Gambit (+10 s)
INSERT INTO `item_mods` VALUES (28067,1,21),(28067,5,22),(28067,9,3),(28067,10,3),(28067,369,1),(28067,1018,10);

-- Runeist Trousers: DEF 40, HP +15, MP +15, STR +7, Enmity +5, Damage Taken -3%
INSERT INTO `item_mods` VALUES (28207,1,40),(28207,2,15),(28207,5,15),(28207,8,7),(28207,27,5),(28207,160,-300);

-- Runeist Bottes: DEF 18, MP +18, VIT +6, Magic Defense Bonus +2, "Pflug" +10
-- (The server's Pflug ability does not read the PFLUG gear mod yet, so that part does nothing for now.)
INSERT INTO `item_mods` VALUES (28347,1,18),(28347,5,18),(28347,10,6),(28347,29,2),(28347,1011,10);

-- Geomancy Galero: DEF 25, MP +25, INT +5, Elemental Skill +15, enhances Cardinal Chant
INSERT INTO `item_mods` VALUES (27786,1,25),(27786,5,25),(27786,12,5),(27786,115,15),(27786,1132,25);

-- Geomancy Tunic: DEF 40, MP +35, Dark Skill +12, enhances Life Cycle
INSERT INTO `item_mods` VALUES (27926,1,40),(27926,5,35),(27926,116,12),(27926,1029,10);

-- Geomancy Mitaines: DEF 15, MP +16, INT +3, MND +4, Geomancy Skill +15, Luopan: Damage Taken -6%
INSERT INTO `item_mods` VALUES (28066,1,15),(28066,5,16),(28066,12,3),(28066,13,4),(28066,123,15);
INSERT INTO `item_mods_pet` VALUES (28066,160,-600,8);

-- Geomancy Pants: DEF 30, MP +20, Fast Cast +10%, Spell Interruption Rate -15%
INSERT INTO `item_mods` VALUES (28206,1,30),(28206,5,20),(28206,170,10),(28206,168,15);

-- Geomancy Sandals: DEF 12, MP +15, AGI +5, CHR +5, Movement Speed +12%
INSERT INTO `item_mods` VALUES (28346,1,12),(28346,5,15),(28346,11,5),(28346,14,5),(28346,76,12);
