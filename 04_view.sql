-- ============================================
-- FILE: 04_view.sql
-- Project: League of Legends 2026 Analytics
-- Author: Qandeel Fatima
-- ============================================

-- Create view joining all tables for Power BI
-- This view is loaded directly into Power BI

CREATE VIEW v_lol AS
SELECT
    r.gameid,
    g.league,
    g.playoffs,
    g.date,
    g.patch,
    g.gamelength,
    p.playername,
    p.position,
    p.teamname,
    r.side,
    r.result,
    r.kills,
    r.deaths,
    r.assists,
    r.teamkills,
    r.firstblood,
    r.champion,
    r.damagetochampions,
    r.damageshare,
    r.totalgold,
    r.earnedgold,
    r.cspm,
    r.visionscore,
    r.goldat15,
    r.golddiffat15,
    r.csdiffat15,
    ROUND(AVG(r.kills + r.assists) /
    NULLIF(COALESCE(AVG(r.deaths), 1), 0), 2) AS kda
FROM lol_raw r
JOIN dim_games g ON r.gameid = g.gameid
JOIN dim_players p ON r.playername = p.playername
GROUP BY
    r.gameid, g.league, g.playoffs,
    g.date, g.patch, g.gamelength,
    p.playername, p.position, p.teamname,
    r.side, r.result, r.kills, r.deaths,
    r.assists, r.teamkills, r.firstblood,
    r.champion, r.damagetochampions,
    r.damageshare, r.totalgold, r.earnedgold,
    r.cspm, r.visionscore, r.goldat15,
    r.golddiffat15, r.csdiffat15;

-- Verify view
SELECT COUNT(*) FROM v_lol;
SELECT * FROM v_lol LIMIT 5;
