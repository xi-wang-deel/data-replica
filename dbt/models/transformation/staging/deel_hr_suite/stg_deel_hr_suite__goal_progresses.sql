-- stg_deel_hr_suite__goal_progresses

{{
  config(
    materialized = 'view',
    schema = 'deel_hr_suite',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key
        id as goal_progress_id,

        -- IDs
        created_by_hris_organization_user_id,
        goal_id,
        goal_progress_config_id,

        -- Strings
        value,

        -- Numerics
        try_cast(normalized_value_percentage::varchar as number(5, 2)) as normalized_value_percentage,

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_hr_suite_stream', 'goal_progresses') }}
    where "_meta/op" != 'd'
)

select *
from final
