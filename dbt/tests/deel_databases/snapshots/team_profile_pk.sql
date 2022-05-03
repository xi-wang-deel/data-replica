select
    profile_id, 
    team_id
from {{ ref('team_profile_snapshot') }}
where dbt_valid_to is null
group by 1, 2
having count(*) > 1

      