{{ config(
    materialized = "table",
    schema = "base",
    tags = ["revenue"]
) }}

with eam_profiles as (
    select distinct 
        profile_id, 
        team_id 
    from {{ active_snapshot('team_profile_snapshot') }} 
    where 
        profile_id is not null 
        and team_id is not null

    union
    select distinct 
        contractor_profile_id, 
        team_id 
    from {{ active_snapshot('contract_snapshot') }}
    where 
        contractor_profile_id is not null 
        and team_id is not null

    union
    select distinct 
        client_profile_id, 
        team_id 
    from {{ active_snapshot('contract_snapshot') }}
    where 
        client_profile_id is not null 
        and team_id is not null
)

select 
    profile_id,
    team_id,
    count(*) over (partition by profile_id order by profile_id) as team_count
from
    eam_profiles