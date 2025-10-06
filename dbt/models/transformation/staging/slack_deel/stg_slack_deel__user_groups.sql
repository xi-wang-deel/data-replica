-- stg_slack_deel__user_groups

{{
  config(
    materialized = 'view',
    schema = 'slack_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as user_group_id,
        team_id as slack_team_id,
        created_by as user_group_created_by_id,
        updated_by as user_group_updated_by_id,

        -- Strings
        handle as user_group_handle,
        name as user_group_name,
        description as user_group_description,

        -- Numerics
        user_count as users_in_group_count,

        -- Booleans
        is_external,
        is_user_group,

        -- Dates
        -- Timestamps
        date_create as created_at,
        date_delete as deleted_at,
        date_update as updated_at

        -- JSON

    from
        {{ source('slack', 'user_group') }}

    where _fivetran_deleted = false
)

select *
from final
