select
    fixture_id,
    (payload #>> '{fixture,date}')::timestamptz as kickoff_at,
    (payload #>> '{teams,home,id}')::bigint as home_team_id,
    (payload #>> '{teams,away,id}')::bigint as away_team_id,
    (payload #>> '{goals,home}')::integer as home_goals,
    (payload #>> '{goals,away}')::integer as away_goals,
    (payload #>> '{fixture,venue,name}') as venue,
    (payload #>> '{teams,home,name}') as home_team_name,
    (payload #>> '{teams,away,name}') as away_team_name
from {{ source('raw', 'fixtures') }}
