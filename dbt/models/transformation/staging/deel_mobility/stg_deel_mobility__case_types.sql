-- stg_deel_mobility__case_types.sql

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
        id as case_type_id,

        -- Strings
        name as case_type_name,
        friendly_name as case_type_friendly_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_mobility', 'case_types') }}
    where
        _fivetran_deleted = false
)

select *
from final
