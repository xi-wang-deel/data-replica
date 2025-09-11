-- stg_deel_hr_suite__activity_logs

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
        id as activity_logs_id,
        -- IDs
        subject_id,
        created_by_hris_organization_user_id,
        organization_id,

        -- Strings
        subject_type_slug,
        activity_type_slug,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at::timestamp_tz as updated_at,
        created_at::timestamp_tz as created_at,

        -- Semi-structured data
        parse_json(new_state::varchar) as new_state,
        parse_json(changed_fields::varchar) as changed_fields,
        parse_json(old_state::varchar) as old_state

        -- Other

    from {{ source('deel_hr_suite_stream', 'activity_logs') }}
    where "_meta/op" != 'd'
)

select *
from final
