SELECT DISTINCT
    home_team_id as team_id,
    home_team_name as team_name
FROM {{ ref('stg_fixtures')}}

