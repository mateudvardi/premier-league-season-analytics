with venue_totals as (
    select
        team_id,
        count(*) as venue_rows,
        count(case when venue = 'home' and total_games = 19 then 1 end) as home_rows,
        count(case when venue = 'away' and total_games = 19 then 1 end) as away_rows,
        sum(total_games) as matches_played,
        sum(wins) as wins,
        sum(draws) as draws,
        sum(losses) as losses,
        sum(total_points) as total_points,
        sum(total_goals_scored) as total_goals_scored,
        sum(total_goals_conceded) as total_goals_conceded,
        sum(clean_sheets) as clean_sheets
    from {{ ref('mart_team_venue') }}
    group by team_id
)

select s.team_id
from {{ ref('mart_team_season') }} as s
left join venue_totals as v on s.team_id = v.team_id
where (
    v.venue_rows = 2
    and v.home_rows = 1
    and v.away_rows = 1
    and v.matches_played = s.matches_played
    and v.wins = s.wins
    and v.draws = s.draws
    and v.losses = s.losses
    and v.total_points = s.total_points
    and v.total_goals_scored = s.total_goals_scored
    and v.total_goals_conceded = s.total_goals_conceded
    and v.clean_sheets = s.clean_sheets
) is not true
