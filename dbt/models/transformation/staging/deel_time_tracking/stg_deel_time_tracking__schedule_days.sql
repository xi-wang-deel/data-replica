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
        "START" as start_time,
        "END" as end_time,

        -- Numerics
        work_hours,

        -- Timestamps
        created_at,
        updated_at,
        archived_at

    from {{ source('deel_time_tracking', 'schedule_days') }}
    where _fivetran_deleted = false
)

select *
from final
