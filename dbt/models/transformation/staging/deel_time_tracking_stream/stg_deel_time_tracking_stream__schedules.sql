-- stg_deel_time_tracking_stream__schedules

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as schedule_id,

        -- IDs
        public_id,
        organization_id,
        original_schedule_id,

        -- Strings
        "_meta/op" as meta_op,
        name,
        employment_type,

        -- Numerics
        work_hours_per_week,
        daily_break_hours,

        -- Booleans
        is_default,
        readonly,

        -- Dates

        -- Timestamps

        -- Semi-structured data
        worker_types,
        config,
        country_codes,

        -- Other
        archived_at,
        flow_published_at,
        created_at,
        updated_at

    from {{ source('deel_time_tracking_stream', 'schedules_live') }}
    where "_meta/op" != 'd'
)

select *
from final
