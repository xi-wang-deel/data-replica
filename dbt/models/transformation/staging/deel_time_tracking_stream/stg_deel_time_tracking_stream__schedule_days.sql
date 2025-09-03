-- stg_deel_time_tracking_stream__schedule_days

{{
  config(
    materialized = 'view',
    schema = 'deel_time_tracking_stream',
    tags = ['ddd_source', 'estuary_staging'],
    enabled = false,
  )
}}

with final as (
    select
        -- Primary Key
        id as schedule_day_id,

        -- IDs
        public_id,
        schedule_id,

        -- Strings
        "DAY",
        "_meta/op" as meta_op,
        end as shift_end,
        "start" as shift_start,

        -- Numerics
        work_hours,

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

        -- Other
        created_at,
        flow_published_at,
        updated_at,
        archived_at

    from {{ source('deel_time_tracking_stream', 'schedule_days_live') }}
    where "_meta/op" != 'd'
)

select *
from final
