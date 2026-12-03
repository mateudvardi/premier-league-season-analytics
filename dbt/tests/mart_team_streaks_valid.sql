select t.team_id
from {{ ref('mart_team_season') }} as t
left join {{ ref('mart_team_streaks') }} as s on t.team_id = s.team_id
where (
    s.longest_winning_streak between 1 and t.wins
    and s.longest_losing_streak between 1 and t.losses
    and s.longest_unbeaten_streak between s.longest_winning_streak and t.wins + t.draws
    and s.longest_winless_streak between s.longest_losing_streak and t.losses + t.draws
    and s.winning_streak_start <= s.winning_streak_end
    and s.losing_streak_start <= s.losing_streak_end
    and s.unbeaten_streak_start <= s.unbeaten_streak_end
    and s.winless_streak_start <= s.winless_streak_end
) is not true
