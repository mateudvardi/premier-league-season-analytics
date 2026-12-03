# Premier League Season Analytics — Project State

## Final status

The 2024/25 Premier League analytics project is complete and ready to share. It covers all 20 teams and 380 completed fixtures, from API ingestion through an interactive Power BI report.

The project was published to a [public GitHub repository](https://github.com/mateudvardi/premier-league-season-analytics) on 3 December 2026. All 24 files on `main` were verified against the prepared upload.

- [Power BI report](../premier_league_2024_25_dashboard.pbix)
- [Project README](../README.md) with the [dashboard screenshot](premier_league_dashboard.png)
- [Engineering decisions](DECISIONS.md)

## Data pipeline

`API-Football → Python → PostgreSQL raw schema → dbt Core → Power BI`

Python fetches and validates API-Football fixtures for league 39 and season 2024. The fetch script generates `data/fixtures_2024.json` with 380 unique completed fixtures, full-time scores, and timezone-aware kickoffs. PostgreSQL stores one JSONB payload per fixture in `raw.fixtures`. The loader upserts by fixture ID and refreshes the load timestamp.

## dbt models

| Model | Grain | Output |
|---|---|---|
| `stg_fixtures` | One row per fixture | Typed kickoff, scores, team identifiers and names, and stadium |
| `dim_teams` | One row per team | Team identifiers and names |
| `fct_team_matches` | One row per team per fixture | Venue, goals for and against, result, and points |
| `mart_team_season` | One row per team | Season totals, goal difference, clean sheets, and win percentage |
| `mart_team_venue` | One row per team and venue | Home and away performance |
| `mart_team_streaks` | One row per team | Longest winning, losing, unbeaten, and winless streaks with start and end dates. The earliest run wins a tie. |

Power BI lets readers select a team, view its season totals, compare home and away performance, and inspect its four longest streaks.

## Verification

- On 3 December 2026, `dbt build` completed in PostgreSQL. All six views built and all 23 data tests passed, with zero warnings, errors, or skips. The tests cover keys, team coverage, season totals, home and away reconciliation, and streak bounds and dates. The run is recorded in `dbt/target/run_results.json` and `dbt/logs/dbt.log`.
- The raw load was checked in PostgreSQL at 380 rows. The team dimension had 20 rows, and the match fact had 760 rows, with 38 per team split evenly between home and away.
- The project owner checked values in Power BI. An independent calculation from the saved fixtures matched the Brentford screenshot across both 19-match splits. Brentford scored 40 goals, earned 31 points, and kept one clean sheet at home. Away, it scored 26 goals, earned 25 points, and kept seven clean sheets.
- The saved fixtures provide additional reference values. The league recorded 1,115 goals, and Liverpool's longest unbeaten run lasted 26 matches, from 21 September 2024 through 2 April 2025.

