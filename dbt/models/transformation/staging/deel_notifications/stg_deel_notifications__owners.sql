-- stg_deel_notifications__owners

{{ config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
) }}

with final as (

    select
        id as owner_id,
        github_team as owner_team,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from {{ source('deel_notifications_stream', 'owners') }}
    where "_meta/op" != 'd'

)

select *
from final
