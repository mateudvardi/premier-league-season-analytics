# Engineering Decisions

This log records the design choices behind Premier League Season Analytics. The [final project state](PROJECT_STATE.md) records the deliverables and verification results.

## Decision 001 · Use ELT

Extract and validate fixture data with Python, load the raw payloads into PostgreSQL, and transform them with dbt Core. Keeping the original payloads allows the SQL models to be revised and rebuilt from saved data.

## Decision 002 · Store raw fixtures in PostgreSQL

Use PostgreSQL for raw storage and analytics. Store each fixture payload as JSONB so dbt can extract typed fields with SQL while the original API structure remains available.

## Decision 003 · Manage SQL transformations with dbt Core

Use dbt Core to define model dependencies, build the analytics views in order, and run tests against the resulting data.

## Decision 004 · Deliver the dashboard in Power BI

Use Power BI to let readers select any of the 20 teams, review season totals, compare home and away results, and inspect the four longest streaks and their dates. The [Power BI report](../premier_league_2024_25_dashboard.pbix) is the dashboard deliverable.

## Decision 005 · Limit analysis to the 2024/25 Premier League season

Use one completed season with a known scope of 20 teams and 380 fixtures. This makes team and match coverage verifiable. Calculate streaks within the season and report results, points, goals, goal difference, clean sheets, and home and away performance.

## Decision 006 · Use goals for completed fixture scores

Use `goals.home` and `goals.away` after confirming the fixture status is `FT`. Both values matched `score.fulltime` in all 380 saved fixtures.

## Decision 007 · Use API-Football as the fixture source

Use the `/fixtures` endpoint with league `39` and season `2024`. The saved response contains one home fixture for each ordered pair of teams and includes the team IDs, scores, statuses, and kickoff timestamps needed for the analysis.

## Decision 008 · Upsert raw fixtures by fixture ID

Use `fixture_id` as the primary key in `raw.fixtures`. Insert new fixtures and update existing fixtures by replacing the full payload and refreshing `loaded_at`. This preserves one stored row per fixture while allowing refreshed API data to be loaded.

## Decision 009 · Keep raw schema setup in SQL

Define the `raw` schema and `fixtures` table in a versioned SQL script. Python loads the existing table, and dbt reads it as a source. [Raw schema definition](../sql/001_create_raw_fixtures.sql)

## Decision 010 · Model results at the grain each analysis needs

Keep `stg_fixtures` at one row per fixture and `dim_teams` at one row per team. Use `fct_team_matches` to represent each fixture from both teams' perspectives so goals for and against, results, and points can be aggregated consistently.

Use `mart_team_season` and `mart_team_streaks` at one row per team. Use `mart_team_venue` at one row per team and venue so the dashboard can compare home and away results.

## Decision 011 · Choose the earliest streak when lengths tie

Order each team's matches by kickoff and count consecutive qualifying results. Wins qualify for a winning streak, losses for a losing streak, wins and draws for an unbeaten streak, and draws and losses for a winless streak. For each type, report the longest run and its first and last match dates. If runs have equal length, use the earliest start.

## Decision 012 · Validate the reporting models with dbt tests

Define reusable column tests in schema YAML and use SQL data tests for season totals, home and away reconciliation, and streak coverage, bounds, and date order. The recorded PostgreSQL build on 3 December 2026 built all six views and passed all 23 data tests.
