-- stg_deel_adjustments__histories.sql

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
        id as adjustment_history_id,
        adjustment_id,
        adjustment_category_id,
        editor_profile_id,
        -- Strings
        status,
        title,
        description,
        original_currency,
        vendor_name,
        -- Numerics
        amount,
        original_currency_amount,
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        date_of_adjustment
    -- Semi-structured data
    from
        {{ source('deel_adjustments', 'adjustment_histories') }}
    where _fivetran_deleted = false
)

select *
from final
