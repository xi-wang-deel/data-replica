-- stg_deel_adjustments__vendors.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_adjustments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as vendor_id,
        -- Strings
        name
    -- Numerics
    -- Booleans
    -- Dates
    -- Timestamps
    -- Semi-structured data
    from
        {{ source('deel_adjustments', 'vendors') }}
    where _fivetran_deleted = false
)

select *
from final
