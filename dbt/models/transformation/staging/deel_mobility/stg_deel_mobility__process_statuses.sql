-- stg_deel_mobility__process_statuses.sql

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
        id as process_status_id,
        process_type_id,

        -- Strings
        friendly_name as process_status_friendly_name,
        kind as process_status_kind,
        description as process_status_description,

        -- Numerics
        "order" as process_status_order,

        -- Booleans

        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'process_statuses') }}
    where
        "_meta/op" != 'd'
)

select *
from final
