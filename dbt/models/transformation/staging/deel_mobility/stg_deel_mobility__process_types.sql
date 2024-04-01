-- stg_deel_mobility__process_types.sql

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
        id as process_type_id,

        -- Strings
        name as process_type_name,
        friendly_name as process_type_friendly_name,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'process_types') }}
    where
        _fivetran_deleted = false
)

select *
from final
