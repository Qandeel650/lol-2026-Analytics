# 🎮 League of Legends 2026 — Competitive Analytics

![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-4479A1?style=for-the-badge&logo=mysql&logoColor=white)

## 📌 Project Overview

A full end-to-end data analytics project on the **2026 League of Legends competitive dataset**, covering professional matches across multiple global leagues. The project involves raw data ingestion, cleaning, star schema design in PostgreSQL, exploratory analysis using advanced SQL, and an interactive two-page Power BI dashboard.

---

## 📊 Dashboard Preview

### Page 1 — Match Overview
![Dashboard Page 1](dashboard/lol_dash1.png)

### Page 2 — Player & Champion Analysis
![Dashboard Page 2](dashboard/lol_dash2.png)

---

## 🗂️ Dataset

| Property | Details |
|---|---|
| Source | Kaggle — 2026 League of Legends Dataset |
| Raw Rows | 57,708 |
| Clean Rows | 48,090 (player rows only) |
| Columns Used | 35 (selected from 150+) |
| Coverage | Multiple professional leagues worldwide |

---

## 🛠️ Tools Used

| Tool | Purpose |
|---|---|
| PostgreSQL | Data storage, cleaning, star schema, EDA |
| SQL | JOINs, CTEs, Window Functions, aggregations |
| Power BI | Interactive dashboard and visualization |
| DAX | Calculated measures (KDA, Win Rate, KPIs) |
| Excel | Initial column selection and data preview |

---

## 🏗️ Database Design — Star Schema

```
         dim_games
             |
dim_players ─── fact_performance (lol_raw) ─── dim_champions
                         |
                     fact_bans
```

| Table | Description | Rows |
|---|---|---|
| `lol_raw` | Main fact table — player performance per game | 48,090 |
| `dim_games` | Game metadata — league, date, patch, gamelength | 4,809 |
| `dim_players` | Player info — name, position, team, side | 4,531 |
| `dim_champions` | Unique champion list | — |
| `fact_bans` | Champion bans per game per team | — |

---

## 🧹 Data Cleaning Steps

```sql
-- Step 1: Check total rows
SELECT COUNT(*) FROM lol_raw;

-- Step 2: Identify team summary rows (no playername)
SELECT COUNT(*) FROM lol_raw WHERE playername IS NULL;

-- Step 3: Remove team summary rows (not player rows)
DELETE FROM lol_raw WHERE playername IS NULL;

-- Step 4: Check nulls across all columns
SELECT COUNT(*) AS total_rows,
       COUNT(playername) AS has_player,
       COUNT(result) AS has_result,
       COUNT(champion) AS has_champion
FROM lol_raw;

-- Step 5: Drop irrelevant columns
ALTER TABLE lol_raw DROP COLUMN playerid;
ALTER TABLE lol_raw DROP COLUMN teamid;

-- Step 6: Validate categorical columns
SELECT DISTINCT position FROM lol_raw;
SELECT DISTINCT side FROM lol_raw;
SELECT DISTINCT result FROM lol_raw;

-- Step 7: Check duplicates
SELECT gameid, participantid, playername, COUNT(*)
FROM lol_raw
GROUP BY gameid, participantid, playername
HAVING COUNT(*) > 1;
```

**Cleaning Results:**
```
Original rows      → 57,708
Team rows removed  → 9,618
Duplicates found   → 0
Final clean rows   → 48,090
```

---

## 📐 Star Schema Creation

```sql
-- Dimension: Games
CREATE TABLE dim_games AS
SELECT DISTINCT gameid, league, playoffs,
                date, patch, gamelength
FROM lol_raw;

-- Dimension: Players
CREATE TABLE dim_players AS
SELECT DISTINCT playername, teamname,
                position, side
FROM lol_raw;

-- Dimension: Champions
CREATE TABLE dim_champions AS
SELECT DISTINCT champion
FROM lol_raw
WHERE champion IS NOT NULL;

-- Fact: Bans
CREATE TABLE fact_bans AS
SELECT DISTINCT gameid, teamname,
                ban1, ban2, ban3, ban4, ban5
FROM lol_raw;
```

---

## 🔍 Exploratory Analysis (EDA)

### 1. Best Players by KDA (Blue vs Red Side)
```sql
SELECT
    playername,
    side,
    ROUND(AVG(kills + assists) /
    NULLIF(COALESCE(AVG(deaths), 1), 0), 2) AS kda
FROM lol_raw
GROUP BY playername, side
ORDER BY kda DESC
LIMIT 10;
```

**Result:**
| Player | Side | KDA |
|---|---|---|
| kingpo54 | Blue | 20.50 |
| P11 Keyross | Red | 20.00 |
| Broxah | Red | 20.00 |
| Icy | Red | 20.00 |

---

### 2. Most Picked Champions
```sql
SELECT champion, COUNT(*) AS total_picks
FROM lol_raw
GROUP BY champion
ORDER BY total_picks DESC
LIMIT 10;
```

**Result:**
| Champion | Picks |
|---|---|
| Xin Zhao | 1,393 |
| Ryze | 1,319 |
| Yunara | 1,306 |
| Ezreal | 1,257 |
| Jarvan IV | 1,223 |

---

### 3. Most Banned Champions
```sql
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
SELECT champion, COUNT(*) AS total_bans
FROM banned
GROUP BY champion
ORDER BY total_bans DESC
LIMIT 10;
```

**Result:**
| Champion | Bans |
|---|---|
| Orianna | 15,045 |
| Varus | 11,205 |
| Rumble | 9,680 |
| Karma | 8,515 |
| Jarvan IV | 8,135 |

---

### 4. Blue vs Red Side Win Rate
```sql
SELECT
    side,
    ROUND(AVG(result) * 100, 2) AS win_rate
FROM lol_raw
GROUP BY side
ORDER BY win_rate DESC;
```

**Result:**
| Side | Win Rate |
|---|---|
| 🔵 Blue | 52.55% |
| 🔴 Red | 47.45% |

> Blue side holds a consistent **4.7% strategic advantage** due to last pick in champion select.

---

### 5. Teams with Highest Gold but Still Lost
```sql
SELECT
    teamname,
    ROUND(AVG(earnedgold), 2) AS avg_gold_in_loss
FROM lol_raw
WHERE result = 0
GROUP BY teamname
ORDER BY avg_gold_in_loss DESC
LIMIT 10;
```

**Result:**
| Team | Avg Gold in Loss |
|---|---|
| Golden Lions | 9,971 |
| Karmine Corp Blue Stars | 9,856 |
| Witchcraft | 9,838 |

> **Key Insight:** Golden Lions averaged 4.53 kills vs 5.47 deaths despite highest gold — proving **gold advantage alone does not guarantee victory**.

---

### 6. Most Wins by Team
```sql
SELECT teamname, SUM(result) AS total_wins
FROM lol_raw
GROUP BY teamname
ORDER BY total_wins DESC
LIMIT 10;
```

**Result:**
| Team | Wins |
|---|---|
| Bilibili Gaming | 315 |
| Berlin International Gaming | 265 |
| JD Gaming | 255 |
| T1 Esports Academy | 250 |
| G2 Esports | 240 |

---

### 7. League Performance — KDA & Vision Score
```sql
SELECT
    league,
    ROUND(AVG(kills + assists) / NULLIF(AVG(deaths), 0), 2) AS league_kda,
    ROUND(AVG(visionscore), 2) AS avg_vision
FROM lol_raw
GROUP BY league
ORDER BY league_kda DESC;
```

**Result:**
| League | KDA | Vision Score |
|---|---|---|
| AC | 3.44 | 64.46 |
| LCS | 3.38 | 62.67 |
| LPL | 3.33 | 67.79 |
| LCK | 3.29 | 64.04 |

> **LPL (China) leads in vision score** — demonstrating superior map control across all regions.

---

## 📈 Power BI Dashboard

### Page 1 — Match Overview
- 4 KPI Cards: Total Games, Total Players, Win Rate, Avg KDA
- Bar Chart: Win Rate by Team (Top 10)
- Donut Chart: Blue vs Red Side Win Rate
- Slicer: League dropdown filter

### Page 2 — Player & Champion Analysis
- Bar Chart: Top 10 Players by Avg KDA
- Treemap: Most Picked Champions
- Bar Chart: Avg KDA by League
- Bar Chart: Highest Earned Gold in Losses (Top 10)
- Slicer: Position dropdown filter

### DAX Measures Used
```
Total Games   = DISTINCTCOUNT(v_lol[gameid])
Total Players = DISTINCTCOUNT(v_lol[playername])
Win Rate      = ROUND(AVERAGE(v_lol[result]) * 100, 2)
Avg KDA       = ROUND(AVERAGE(v_lol[kda]), 2)
```

---

## 💡 Key Findings

| # | Finding |
|---|---|
| 1 | Blue side wins 52.55% vs Red 47.45% — consistent strategic advantage |
| 2 | Orianna is the most banned champion with 15,045 bans |
| 3 | Jarvan IV appears in BOTH most picked AND most banned lists |
| 4 | Bilibili Gaming dominates 2026 with 315 wins |
| 5 | Golden Lions earn highest gold in losses but die more than they kill |
| 6 | LPL (China) leads all regions in map vision control |
| 7 | kingpo54 is the highest KDA player at 20.50 |

---

## 📁 Repository Structure

```
lol-2026-analytics/
├── README.md
├── sql/
│   ├── 01_create_table.sql
│   ├── 02_cleaning.sql
│   ├── 03_star_schema.sql
│   ├── 04_view.sql
│   └── 05_analysis.sql
└── dashboard/
    ├── lol_dash1.png
    └── lol_dash2.png
```

---

## 👩‍💻 Author

**Qandeel Fatima**
Data Analyst | PostgreSQL | Power BI | SQL

[![LinkedIn](https://img.shields.io/badge/LinkedIn-0077B5?style=for-the-badge&logo=linkedin&logoColor=white)](https://linkedin.com/in/qandeel-fatima-69879a272)

---

*This project is part of my data analytics portfolio. Feel free to explore the SQL queries and dashboard!*
