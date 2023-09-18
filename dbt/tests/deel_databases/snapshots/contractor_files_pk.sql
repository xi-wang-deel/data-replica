{{ config(
    enabled = false
) }}

select
    profile_id, 
    requirement_id
from {{ ref('contractor_files_snapshot') }}
where dbt_valid_to is null
group by 1, 2
having count(*) > 1
