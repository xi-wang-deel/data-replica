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
        nullif(replace(amount_usd, ',', ''), '')::number as amount_usd,

        -- Booleans
        nullif(is_entry_valid, '')::boolean as is_entry_valid,

        -- Dates
        date::date as adjustment_date,

        -- Timestamps
        inserted_at::timestamp_tz as saved_at

        -- Semi-structured data

    from
        {{ source('google_sheets_inhouse_ingestion', 'liquidity_manual_adjustments') }}
)

select *
from final
