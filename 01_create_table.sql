-- ============================================
-- FILE: 01_create_table.sql
-- Project: League of Legends 2026 Analytics
-- Author: Qandeel Fatima
-- ============================================

-- Create database (run as superuser)
-- CREATE DATABASE lol_2026;

-- Grant permissions
-- GRANT ALL PRIVILEGES ON DATABASE lol_2026 TO Analyst;
-- ALTER DATABASE lol_2026 OWNER TO Analyst;

-- Create raw data table
CREATE TABLE lol_raw (
    gameid            VARCHAR(100),
    league            VARCHAR(50),
    playoffs          INTEGER,
    date              DATE,
    gamelength        INTEGER,
    patch             VARCHAR(20),
    participantid     INTEGER,
    side              VARCHAR(10),
    position          VARCHAR(10),
    playername        VARCHAR(100),
    teamname          VARCHAR(100),
    result            INTEGER,
    kills             INTEGER,
    deaths            INTEGER,
    assists           INTEGER,
    teamkills         INTEGER,
    firstblood        INTEGER,
    champion          VARCHAR(50),
    ban1              VARCHAR(50),
    ban2              VARCHAR(50),
    ban3              VARCHAR(50),
    ban4              VARCHAR(50),
    ban5              VARCHAR(50),
    damagetochampions INTEGER,
    damageshare       NUMERIC(5,4),
    totalgold         INTEGER,
    earnedgold        INTEGER,
    cspm              NUMERIC(6,2),
    visionscore       INTEGER,
    goldat15          INTEGER,
    golddiffat15      INTEGER,
    csdiffat15        NUMERIC(6,2)
);
