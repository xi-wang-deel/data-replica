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
        name as process_status_name,
        friendly_name as process_status_friendly_name,
        kind as process_status_kind,
        description as process_status_description,

        -- Numerics
        "ORDER" as process_status_order,

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'process_statuses') }}
    where
        _fivetran_deleted = false
)

select *
from final
