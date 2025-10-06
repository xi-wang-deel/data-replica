-- stg_deel_notifications__owners

{{ config(
    materialized = 'view',
    schema = 'deel_notifications',
    tags = ['bi_daily']
) }}

with final as (

    select
        id as owner_id,
        slack_user_group_id as owner_slack_group_id,
        github_team as owner_team,
        slack_team as owner_slack_team,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    from {{ source('deel_notifications_stream', 'owners') }}
    where "_meta/op" != 'd'

)

select *
from final
