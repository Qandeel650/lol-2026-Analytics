-- ============================================
-- FILE: 03_star_schema.sql
-- Project: League of Legends 2026 Analytics
-- Author: Qandeel Fatima
-- ============================================

-- STAR SCHEMA DESIGN:
--
--          dim_games
--              |
-- dim_players -- lol_raw (fact) -- dim_champions
--                    |
--                fact_bans

-- ============================================
-- DIMENSION TABLE 1: Games
-- One row per unique game
-- ============================================
CREATE TABLE dim_games AS
SELECT DISTINCT
    gameid,
    league,
    playoffs,
    date,
    patch,
    gamelength
FROM lol_raw;

-- Verify
SELECT COUNT(*) FROM dim_games;
-- Result: 4,809 unique games

-- ============================================
-- DIMENSION TABLE 2: Players
-- One row per unique player
-- ============================================
CREATE TABLE dim_players AS
SELECT DISTINCT
    playername,
    teamname,
    position,
    side
FROM lol_raw;

-- Verify
SELECT COUNT(*) FROM dim_players;
-- Result: 4,531 unique players

-- ============================================
-- DIMENSION TABLE 3: Champions
-- One row per unique champion
-- ============================================
CREATE TABLE dim_champions AS
SELECT DISTINCT champion
FROM lol_raw
WHERE champion IS NOT NULL;

-- Verify
SELECT COUNT(*) FROM dim_champions;

-- ============================================
-- FACT TABLE: Bans
-- Champion bans per game per team
-- ============================================
CREATE TABLE fact_bans AS
SELECT DISTINCT
    gameid,
    teamname,
    ban1,
    ban2,
    ban3,
    ban4,
    ban5
FROM lol_raw;

-- Verify
SELECT COUNT(*) FROM fact_bans;

-- ============================================
-- MAIN FACT TABLE: lol_raw
-- Contains all player performance metrics
-- Links to all dimension tables via:
--   gameid    → dim_games
--   playername → dim_players
--   champion  → dim_champions
-- ============================================
