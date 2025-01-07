-- liquidity_manual_adjustments

{{
  config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        unique_key,

        -- Strings
        modifier_email,
        manual_adjustment_reason,

        -- Numerics
        amount_usd,

        -- Booleans
        is_entry_valid,

        -- Dates
        adjustment_date,

        -- Timestamps
        saved_at

        -- Semi-structured data

    from {{ ref('stg_deel_treasury__liquidity_manual_adjustments') }}
)

select *
from final
