-- stg_deel_treasury__ic_forecast_model_output_daily_payout.sql

{{
  config(
    materialized = 'view',
    unique_key = 'ic_payout_forecast_id',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        ic_payout_forecast_id,

        -- Strings
        agg_type,
        agg_column,

        -- Numerics
        one_day_forecast_usd,
        three_day_forecast_usd,
        one_day_actual_usd,
        three_day_actual_usd,

        -- Booleans

        -- Dates
        forecast_day::date as forecast_date,

        -- Timestamps
        saved_at

        -- Semi-structured data


    from
        {{ source('machine_learning_deel', 'ic_forecast_model_output_daily_payout') }}
)

select *
from final
