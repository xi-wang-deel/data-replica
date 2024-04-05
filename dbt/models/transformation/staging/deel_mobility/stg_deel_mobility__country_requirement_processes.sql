-- stg_deel_mobility__country_requirement_processes.sql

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
        id as country_requirement_process_id,
        country_requirement_id,
        process_type_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'country_requirement_processes') }}
    where
        _fivetran_deleted = false
)

select *
from final
