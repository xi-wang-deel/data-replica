-- stg_deel_time_tracking__schedule_days

{{ config(
    materialized = 'view',
    schema = 'deel_time_tracking',
    tags = ['hourly']
) }}


with final as (
    select

        -- Id's
        id as schedule_day_id,
        public_id as schedule_day_uuid,
        schedule_id,

        -- Strings
        "DAY" as day_of_week,
        "start" as start_time,
        "END" as end_time,

        -- Numerics
        work_hours,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        archived_at::timestamp_tz as archived_at

    from {{ source('deel_time_tracking_stream', 'schedule_days') }}
    where "_meta/op" != 'd'
)

select *
from final
