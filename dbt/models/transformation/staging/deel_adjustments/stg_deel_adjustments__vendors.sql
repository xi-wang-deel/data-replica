-- stg_deel_adjustments__vendors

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
        {{ source('deel_adjustments_stream', 'vendors') }}
    where "_meta/op" != 'd'
)

select *
from final
