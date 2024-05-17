-- stg_deel_adjustments__categories.sql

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
        id as category_id,
        adjustment_category_group_id,
        organization_id,
        deel_adjustment_category_id,
        legacy_category_id,
        -- Strings
        label as adjustment_category_label,
        -- Numerics
        -- Booleans
        active as is_active
    -- Dates
    -- Timestamps
    -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustment_categories') }}
    where _fivetran_deleted = false
)

select *
from final
