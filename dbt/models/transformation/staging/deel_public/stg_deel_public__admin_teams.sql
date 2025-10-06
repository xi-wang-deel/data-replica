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
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

    from {{ source('deel_public_stream', 'admin_teams') }}
    where "_meta/op" != 'd'
)

select *
from final
