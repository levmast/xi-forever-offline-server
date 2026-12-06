-- ---------------------------------------------------------------------------------------
-- levi: Scholar, Dancer, Geomancer and Rune Fencer the CatsEyeXI way
-- https://www.bg-wiki.com/ffxi/CatsEyeXI_Systems/Jobs
-- Applied by dbtool (modules/init.txt lists levi/sql). Safe to run again.
-- ---------------------------------------------------------------------------------------

-- Scholar: Stratagem charges scale up to 5 at level 75 (recast id 231, job 20).
--   Lv10: 1 charge / 4:00, Lv30: 2 / 2:00, Lv50: 3 / 1:20, Lv65: 4 / 1:00, Lv75: 5 / 0:48
--   (The client shows at most 4 charges; the 5th still works.)
DELETE FROM `abilities_charges` WHERE `recastId` = 231 AND `job` = 20;
INSERT INTO `abilities_charges` VALUES (231, 20, 10, 1, 240, 0);
INSERT INTO `abilities_charges` VALUES (231, 20, 30, 2, 120, 0);
INSERT INTO `abilities_charges` VALUES (231, 20, 50, 3,  80, 0);
INSERT INTO `abilities_charges` VALUES (231, 20, 65, 4,  60, 0);
INSERT INTO `abilities_charges` VALUES (231, 20, 75, 5,  48, 0);

-- Geomancer (21) and Rune Fencer (22) without Seekers of Adoulin: their own job abilities
-- and spells lose the SOA content tag, so they work while ENABLE_SOA = 0. Adoulin itself stays off.
UPDATE `abilities` SET `content_tag` = NULL WHERE `job` IN (21, 22) AND `content_tag` = 'SOA';

-- spell_list.jobs holds one byte per job (byte 21 = GEO, byte 22 = RUN): a non-zero byte means the job learns it.
UPDATE `spell_list` SET `content_tag` = NULL
WHERE `content_tag` = 'SOA'
  AND (ASCII(SUBSTRING(`jobs`, 21, 1)) > 0 OR ASCII(SUBSTRING(`jobs`, 22, 1)) > 0)
  AND `spellid` NOT BETWEEN 896 AND 1023; -- (trusts list every job; they keep their own tags)

-- CatsEye spell levels that differ from retail (all others match):
--   RUN Crusade 74 (retail 88); GEO Indi-Haste, Indi-Frailty, Geo-Haste, Geo-Frailty 74 (from the GEO AF quest)
UPDATE `spell_list` SET `jobs` = INSERT(`jobs`, 22, 1, CHAR(74)) WHERE `spellid` = 476;
UPDATE `spell_list` SET `jobs` = INSERT(`jobs`, 21, 1, CHAR(74)) WHERE `spellid` IN (771, 788, 801, 818);
