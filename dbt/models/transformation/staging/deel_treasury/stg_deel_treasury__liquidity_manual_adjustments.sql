-- stg_deel_treasury__liquidity_manual_adjustments

{{
  config(
    materialized = 'view',
    unique_key = 'unique_key',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        _row as unique_key,

        -- Strings
        modifier_email,
        manual_adjustment_reason,

        -- Numerics
        amount_usd,

        -- Booleans
        is_entry_valid,

        -- Dates
        date as adjustment_date,

        -- Timestamps
        _fivetran_synced as saved_at

        -- Semi-structured data

    from
        {{ source('google_sheets', 'liquidity_manual_adjustments') }}
)

select *
from final
