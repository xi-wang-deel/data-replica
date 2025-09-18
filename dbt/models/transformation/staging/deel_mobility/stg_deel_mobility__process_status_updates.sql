-- stg_deel_mobility__process_status_updates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as process_status_update_id,
        process_id,
        process_status_id,
        author_id,
        created_by as created_by_id,

        -- Strings
        note,

        -- Numerics
        sla_days,

        -- Booleans

        -- Dates
        null::date as estimated_completion_date,
        due_date::date as due_date,
        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'process_status_updates') }}
    where
        "_meta/op" != 'd'
)

select *
from final
