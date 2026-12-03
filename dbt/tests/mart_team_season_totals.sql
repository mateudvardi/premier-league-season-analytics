-- Each team must have a complete and internally consistent season.
select t.team_id
from {{ ref('dim_teams') }} as t
left join {{ ref('mart_team_season') }} as s on t.team_id = s.team_id
where (
    s.matches_played = 38
    and s.wins + s.draws + s.losses = s.matches_played
    and s.total_points = 3 * s.wins + s.draws
    and s.goal_difference = s.total_goals_scored - s.total_goals_conceded
    and s.clean_sheets between 0 and s.matches_played
    and s.win_percentage = round(100.0 * s.wins / nullif(s.matches_played, 0), 2)
) is not true

union all

-- A null team_id here indicates a league-wide failure.
select null as team_id
from (
    select
        count(*) as team_count,
        sum(total_goals_scored) as goals_scored,
        sum(total_goals_conceded) as goals_conceded
    from {{ ref('mart_team_season') }}
) as league_totals
where (team_count = 20 and goals_scored = 1115 and goals_conceded = 1115) is not true
