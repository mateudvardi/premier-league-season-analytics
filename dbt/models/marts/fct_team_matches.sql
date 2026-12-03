WITH team_matches AS (
    SELECT
        fixture_id,
        home_team_id AS team_id,
        away_team_id AS opponent_id,
        'home' AS home_away,
        kickoff_at AS kickoff_time,
        home_goals AS goals_scored,
        away_goals AS goals_conceded
    FROM {{ ref('stg_fixtures') }}

    UNION ALL

    SELECT
        fixture_id,
        away_team_id AS team_id,
        home_team_id AS opponent_id,
        'away' AS home_away,
        kickoff_at AS kickoff_time,
        away_goals AS goals_scored,
        home_goals AS goals_conceded
    FROM {{ ref('stg_fixtures') }}
),
team_results AS (
    SELECT
        *,
        CASE
            WHEN goals_scored > goals_conceded THEN 'W'
            WHEN goals_scored = goals_conceded THEN 'D'
            ELSE 'L'
        END AS result
    FROM team_matches
)
SELECT
    *,
    CASE result
        WHEN 'W' THEN 3
        WHEN 'D' THEN 1
        ELSE 0
    END AS points
FROM team_results
