with team_stats as (
    select
        t.team_id,
        t.team_name,
        count(*) as matches_played,
        count(case when m.result = 'W' then 1 end) as wins,
        count(case when m.result = 'D' then 1 end) as draws,
        count(case when m.result = 'L' then 1 end) as losses,
        sum(m.goals_scored) as total_goals_scored,
        sum(m.goals_conceded) as total_goals_conceded,
        count(case when m.goals_conceded = 0 then 1 end) as clean_sheets,
        sum(m.points) as total_points
    from {{ ref('dim_teams') }} as t
    join {{ ref('fct_team_matches') }} as m
        on t.team_id = m.team_id
    group by t.team_id, t.team_name
)

select
    *,
    total_goals_scored - total_goals_conceded as goal_difference,
    round(wins * 100.0 / matches_played, 2) as win_percentage,
    round(total_points::numeric / matches_played, 2) as points_per_game,
    round(total_goals_scored::numeric / matches_played, 2) as goals_per_game,
    round(total_goals_conceded::numeric / matches_played, 2) as goals_conceded_per_game
from team_stats
order by total_points desc