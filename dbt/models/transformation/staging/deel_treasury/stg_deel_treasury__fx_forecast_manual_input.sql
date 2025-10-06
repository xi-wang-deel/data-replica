-- stg_deel_treasury__fx_forecast_manual_input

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
        forecast_type,
        direction,
        currency,

        -- Numerics
        nullif(forecast_amount_lc, '')::number as forecast_amount_lc,
        nullif(forecast_amount_usd, '')::number as forecast_amount_usd,
        nullif(fact_amount_lc, '')::number as fact_amount_lc,
        nullif(fact_amount_usd, '')::number as fact_amount_usd,

        -- Booleans

        -- Dates
        date::date as forecast_date,

        -- Timestamps
        forecasted_at::timestamp as forecasted_at,
        inserted_at::timestamp_tz as saved_at

        -- Semi-structured data

    from
        {{ source('google_sheets_inhouse_ingestion', 'fx_forecast_manual_input') }}
)

select *
from final
