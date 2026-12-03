select
    fixture_id,
    team_id
from {{ ref('fct_team_matches') }}
group by fixture_id, team_id
having count(*) > 1
