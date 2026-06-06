-- ============================================
-- FILE: 02_cleaning.sql
-- Project: League of Legends 2026 Analytics
-- Author: Qandeel Fatima
-- ============================================

-- STEP 1: Check total rows after import
SELECT COUNT(*) AS total_rows FROM lol_raw;
-- Result: 57,708

-- STEP 2: Check nulls across all columns
SELECT
    COUNT(*) AS total_rows,
    COUNT(gameid) AS has_gameid,
    COUNT(league) AS has_league,
    COUNT(playoffs) AS has_playoffs,
    COUNT(date) AS has_date,
    COUNT(gamelength) AS has_gamelength,
    COUNT(patch) AS has_patch,
    COUNT(participantid) AS has_participantid,
    COUNT(side) AS has_side,
    COUNT(position) AS has_position,
    COUNT(playername) AS has_playername,
    COUNT(teamname) AS has_teamname,
    COUNT(result) AS has_result,
    COUNT(kills) AS has_kills,
    COUNT(deaths) AS has_deaths,
    COUNT(assists) AS has_assists,
    COUNT(teamkills) AS has_teamkills,
    COUNT(firstblood) AS has_firstblood,
    COUNT(champion) AS has_champion,
    COUNT(damagetochampions) AS has_damage,
    COUNT(damageshare) AS has_damageshare,
    COUNT(totalgold) AS has_totalgold,
    COUNT(earnedgold) AS has_earnedgold,
    COUNT(cspm) AS has_cspm,
    COUNT(visionscore) AS has_visionscore,
    COUNT(goldat15) AS has_goldat15,
    COUNT(golddiffat15) AS has_golddiffat15,
    COUNT(csdiffat15) AS has_csdiffat15
FROM lol_raw;

-- STEP 3: Investigate null playername rows
-- These are team summary rows not individual player rows
SELECT DISTINCT position
FROM lol_raw
WHERE playername IS NULL;

-- Preview null rows
SELECT * FROM lol_raw
WHERE playername IS NULL
LIMIT 5;

-- Count team summary rows
SELECT COUNT(*) FROM lol_raw
WHERE playername IS NULL;
-- Result: 9,618 team rows

-- STEP 4: Delete team summary rows
-- Keep only individual player rows
DELETE FROM lol_raw
WHERE playername IS NULL;

-- Verify deletion
SELECT COUNT(*) FROM lol_raw;
-- Result: 48,090

-- STEP 5: Drop irrelevant columns
ALTER TABLE lol_raw DROP COLUMN playerid;
ALTER TABLE lol_raw DROP COLUMN teamid;

-- STEP 6: Validate categorical columns
-- Position should only have 5 values
SELECT DISTINCT position FROM lol_raw ORDER BY position;
-- Expected: BOT, JNG, MID, SUP, TOP

-- Side should only be Blue or Red
SELECT DISTINCT side FROM lol_raw;
-- Expected: Blue, Red

-- Result should only be 0 or 1
SELECT DISTINCT result FROM lol_raw;
-- Expected: 0, 1

-- STEP 7: Check for duplicate rows
SELECT gameid, participantid, playername, COUNT(*)
FROM lol_raw
GROUP BY gameid, participantid, playername
HAVING COUNT(*) > 1;
-- Result: 0 duplicates

-- STEP 8: Final row count verification
SELECT COUNT(*) AS final_clean_rows FROM lol_raw;
-- Result: 48,090

-- ============================================
-- CLEANING SUMMARY:
-- Original rows      : 57,708
-- Team rows removed  : 9,618
-- Duplicates removed : 0
-- Final clean rows   : 48,090
-- ============================================
