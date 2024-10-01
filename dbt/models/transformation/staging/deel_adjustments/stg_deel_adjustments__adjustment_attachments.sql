-- stg_deel_adjustments__adjustment_attachments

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
        id as unique_key,
        adjustment_id,
        attachment_id
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustment_attachments') }}
    where _fivetran_deleted = false

)

select *
from final
