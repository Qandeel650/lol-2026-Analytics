-- ============================================
-- FILE: 05_analysis.sql
-- Project: League of Legends 2026 Analytics
-- Author: Qandeel Fatima
-- ============================================

-- ============================================
-- ANALYSIS 1: Best Players by KDA
-- Blue side vs Red side comparison
-- ============================================
SELECT
    playername,
    side,
    ROUND(AVG(kills + assists) /
    NULLIF(COALESCE(AVG(deaths), 1), 0), 2) AS kda
FROM lol_raw
GROUP BY playername, side
ORDER BY kda DESC
LIMIT 10;

-- Result:
-- kingpo54    Blue  20.50  <- Overall best
-- P11 Keyross Red   20.00
-- Broxah      Red   20.00
-- Icy         Red   20.00

-- ============================================
-- ANALYSIS 2: Most Picked Champions
-- ============================================
SELECT
    champion,
    COUNT(*) AS total_picks
FROM lol_raw
GROUP BY champion
ORDER BY total_picks DESC
LIMIT 10;

-- Result:
-- Xin Zhao   1,393
-- Ryze       1,319
-- Yunara     1,306
-- Ezreal     1,257
-- Jarvan IV  1,223

-- ============================================
-- ANALYSIS 3: Most Banned Champions
-- Uses UNION ALL to combine all 5 ban columns
-- ============================================
WITH banned AS (
    SELECT ban1 AS champion FROM lol_raw WHERE ban1 IS NOT NULL
    UNION ALL
    SELECT ban2 FROM lol_raw WHERE ban2 IS NOT NULL
    UNION ALL
    SELECT ban3 FROM lol_raw WHERE ban3 IS NOT NULL
    UNION ALL
    SELECT ban4 FROM lol_raw WHERE ban4 IS NOT NULL
    UNION ALL
    SELECT ban5 FROM lol_raw WHERE ban5 IS NOT NULL
)
SELECT
    champion,
    COUNT(*) AS total_bans
FROM banned
GROUP BY champion
ORDER BY total_bans DESC
LIMIT 10;

-- Result:
-- Orianna   15,045  <- Most feared champion
-- Varus     11,205
-- Rumble     9,680
-- Karma      8,515
-- Jarvan IV  8,135  <- In BOTH pick and ban list!

-- ============================================
-- ANALYSIS 4: Win Rate by Side
-- ============================================
SELECT
    side,
    ROUND(AVG(result) * 100, 2) AS win_rate
FROM lol_raw
GROUP BY side
ORDER BY win_rate DESC;

-- Result:
-- Blue  52.55%  <- Strategic advantage
-- Red   47.45%

-- ============================================
-- ANALYSIS 5: Teams with Highest Gold but Lost
-- Gold advantage does not guarantee victory
-- ============================================
SELECT
    teamname,
    ROUND(AVG(earnedgold), 2) AS avg_gold_in_loss
FROM lol_raw
WHERE result = 0
GROUP BY teamname
ORDER BY avg_gold_in_loss DESC
LIMIT 10;

-- Result:
-- Golden Lions             9,971
-- Karmine Corp Blue Stars  9,856
-- Witchcraft               9,838

-- Deep dive on Golden Lions
SELECT
    teamname,
    ROUND(AVG(earnedgold), 2) AS avg_gold,
    ROUND(AVG(kills), 2)      AS avg_kills,
    ROUND(AVG(deaths), 2)     AS avg_deaths,
    ROUND(AVG(visionscore), 2) AS avg_vision
FROM lol_raw
WHERE result = 0
AND teamname = 'Golden Lions'
GROUP BY teamname;

-- Finding: 9,971 gold but 4.53 kills vs 5.47 deaths
-- High farm, poor teamfighting = losses

-- ============================================
-- ANALYSIS 6: Most Wins by Team
-- ============================================
SELECT
    teamname,
    SUM(result) AS total_wins
FROM lol_raw
GROUP BY teamname
ORDER BY total_wins DESC
LIMIT 10;

-- Result:
-- Bilibili Gaming              315  <- Dominant team
-- Berlin International Gaming  265
-- JD Gaming                    255
-- T1 Esports Academy           250
-- G2 Esports                   240

-- ============================================
-- ANALYSIS 7: League Performance
-- KDA and Vision Score by region
-- ============================================
SELECT
    league,
    ROUND(AVG(kills + assists) / NULLIF(AVG(deaths), 0), 2) AS league_kda,
    ROUND(AVG(visionscore), 2) AS avg_vision
FROM lol_raw
GROUP BY league
ORDER BY league_kda DESC;

-- Result:
-- AC    3.44  64.46  <- Best KDA
-- LCS   3.38  62.67  <- Lowest vision
-- LPL   3.33  67.79  <- Best vision (China)
-- LCK   3.29  64.04  <- Lowest KDA

-- ============================================
-- BONUS: JOIN Query Example
-- Player KDA with league info using star schema
-- ============================================
SELECT
    p.playername,
    p.position,
    g.league,
    ROUND(AVG(r.kills + r.assists) /
    NULLIF(AVG(r.deaths), 0), 2) AS kda
FROM lol_raw r
JOIN dim_games g ON r.gameid = g.gameid
JOIN dim_players p ON r.playername = p.playername
GROUP BY p.playername, p.position, g.league
ORDER BY kda DESC
LIMIT 10;
