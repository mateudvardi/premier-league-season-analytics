with streak_groups as (
    select
        team_id,
        kickoff_time::date as match_date,
        result,

        sum(case when result = 'W' then 0 else 1 end) over (
            partition by team_id
            order by kickoff_time
            rows between unbounded preceding and current row
        ) as winning_group,

        sum(case when result = 'L' then 0 else 1 end) over (
            partition by team_id
            order by kickoff_time
            rows between unbounded preceding and current row
        ) as losing_group,

        sum(case when result in ('W', 'D') then 0 else 1 end) over (
            partition by team_id
            order by kickoff_time
            rows between unbounded preceding and current row
        ) as unbeaten_group,

        sum(case when result in ('L', 'D') then 0 else 1 end) over (
            partition by team_id
            order by kickoff_time
            rows between unbounded preceding and current row
        ) as winless_group

    from {{ ref('fct_team_matches') }}
),

winning_streaks as (
    select
        team_id,
        winning_group,
        count(*) as streak_length,
        min(match_date) as streak_start,
        max(match_date) as streak_end
    from streak_groups
    where result = 'W'
    group by team_id, winning_group
),

losing_streaks as (
    select
        team_id,
        losing_group,
        count(*) as streak_length,
        min(match_date) as streak_start,
        max(match_date) as streak_end
    from streak_groups
    where result = 'L'
    group by team_id, losing_group
),

unbeaten_streaks as (
    select
        team_id,
        unbeaten_group,
        count(*) as streak_length,
        min(match_date) as streak_start,
        max(match_date) as streak_end
    from streak_groups
    where result in ('W', 'D')
    group by team_id, unbeaten_group
),

winless_streaks as (
    select
        team_id,
        winless_group,
        count(*) as streak_length,
        min(match_date) as streak_start,
        max(match_date) as streak_end
    from streak_groups
    where result in ('L', 'D')
    group by team_id, winless_group
),

ranked_winning as (
    select
        *,
        row_number() over (
            partition by team_id
            order by streak_length desc, streak_start asc
        ) as streak_rank
    from winning_streaks
),

ranked_losing as (
    select
        *,
        row_number() over (
            partition by team_id
            order by streak_length desc, streak_start asc
        ) as streak_rank
    from losing_streaks
),

ranked_unbeaten as (
    select
        *,
        row_number() over (
            partition by team_id
            order by streak_length desc, streak_start asc
        ) as streak_rank
    from unbeaten_streaks
),

ranked_winless as (
    select
        *,
        row_number() over (
            partition by team_id
            order by streak_length desc, streak_start asc
        ) as streak_rank
    from winless_streaks
)

select
    t.team_id,
    t.team_name,

    w.streak_length as longest_winning_streak,
    w.streak_start as winning_streak_start,
    w.streak_end as winning_streak_end,

    l.streak_length as longest_losing_streak,
    l.streak_start as losing_streak_start,
    l.streak_end as losing_streak_end,

    u.streak_length as longest_unbeaten_streak,
    u.streak_start as unbeaten_streak_start,
    u.streak_end as unbeaten_streak_end,

    wl.streak_length as longest_winless_streak,
    wl.streak_start as winless_streak_start,
    wl.streak_end as winless_streak_end

from {{ ref('dim_teams') }} as t

join ranked_winning as w
    on t.team_id = w.team_id
    and w.streak_rank = 1

join ranked_losing as l
    on t.team_id = l.team_id
    and l.streak_rank = 1

join ranked_unbeaten as u
    on t.team_id = u.team_id
    and u.streak_rank = 1

join ranked_winless as wl
    on t.team_id = wl.team_id
    and wl.streak_rank = 1