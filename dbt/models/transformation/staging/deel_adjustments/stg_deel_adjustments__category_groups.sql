-- stg_deel_adjustments__category_groups.sql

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
        id as category_group_id,
        -- Strings
        label as category_group_label
    -- Numerics
    -- Booleans
    -- Dates
    -- Timestamps
    -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustment_category_groups') }}
    where _fivetran_deleted = false
)

select *
from final
