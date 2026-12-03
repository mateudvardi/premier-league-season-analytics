# Premier League Season Analytics

An interactive Power BI dashboard covering all 20 teams and 380 matches in the 2024/25 Premier League season. Select a team to see its season totals, compare home and away performance, and explore its longest runs of results.

## Dashboard

![Power BI dashboard showing Brentford’s 2024/25 season](docs/premier_league_dashboard.png)

- How did a team’s points, goals, and clean sheets differ between home and away matches?
- What were its longest winning, losing, unbeaten, and winless streaks, and when did they happen?

**Example finding.** Brentford scored 40 goals and earned 31 points at home, compared with 26 goals and 25 points away. It kept seven clean sheets away and one at home. Both splits cover 19 matches.

## Data pipeline

`API-Football → Python → PostgreSQL → dbt Core → Power BI`

Python loads fixture data into PostgreSQL as JSONB. dbt extracts fixture fields, turns each match into one row per team, and builds three reporting views for season totals, home and away splits, and streaks. dbt tests cover team and fixture keys, season totals, home and away reconciliation, and streak bounds.

The [Power BI report](premier_league_2024_25_dashboard.pbix) is available in the repository. See the [project state](docs/PROJECT_STATE.md) for validation details.

## Reproduce the pipeline

1. Install the Python packages `requests`, `psycopg[binary]`, and `dbt-postgres` in a virtual environment.
2. Create your own account in the [API-Football dashboard](https://dashboard.api-football.com/register). After signing in, go to **Account → My Access** and copy your API key. Keep it out of Git and use the same terminal for the commands below. The Python script reads the key from the `API_SPORTS_KEY` environment variable in that terminal.

   From the folder containing this README, run these commands in **PowerShell**. Replace `paste-your-key-here` with your own API key.

   ```powershell
   $env:API_SPORTS_KEY = 'paste-your-key-here'
   New-Item -ItemType Directory -Force data | Out-Null
   python ingestion/fetch_fixtures.py
   ```

   The script saves the fixture snapshot to `data/fixtures_2024.json`. Set the variable again if you open a new terminal. An API key is only needed to fetch fixtures. You can view the screenshot or open the published Power BI report without one.
3. Create the local `premier_league` PostgreSQL database and apply `sql/001_create_raw_fixtures.sql`. Run `python ingestion/load_fixtures.py` and enter the database password when prompted.
4. Configure a local dbt PostgreSQL profile named `premier_league` for that database and set its schema to `analytics`. Run `dbt build --project-dir dbt`. The verified build created six views and passed 23 tests.
