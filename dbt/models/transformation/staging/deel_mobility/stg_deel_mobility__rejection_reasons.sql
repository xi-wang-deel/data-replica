-- stg_deel_mobility__rejection_reasons.sql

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
        id as rejection_reason_id,


        -- Strings
        name as rejection_reason_name,
        description,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'rejection_reasons') }}
    where
        _fivetran_deleted = false
)

select *
from final
