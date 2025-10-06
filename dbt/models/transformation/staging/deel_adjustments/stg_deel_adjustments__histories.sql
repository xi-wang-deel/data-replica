-- stg_deel_adjustments__histories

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
        created_at::timestamp_tz as created_at,
        date_of_adjustment::timestamp_tz as date_of_adjustment
    -- Semi-structured data
    from
        {{ source('deel_adjustments_stream', 'adjustment_histories') }}
    where "_meta/op" != 'd'
)

select *
from final
