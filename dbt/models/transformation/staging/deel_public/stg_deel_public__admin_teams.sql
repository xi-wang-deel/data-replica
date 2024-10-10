-- stg_deel_public__admin_teams.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        id as admin_team_id,
        name as admin_team_name,
        created_at,
        updated_at

    from {{ source('deel_public', 'admin_teams') }}
    where _fivetran_deleted = false
)

select *
from final
