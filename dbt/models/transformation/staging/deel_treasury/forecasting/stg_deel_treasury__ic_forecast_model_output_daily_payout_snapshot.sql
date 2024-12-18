-- stg_deel_treasury__ic_forecast_model_output_daily_payout_snapshot

{{
  config(
    materialized = 'view',
    unique_key = 'ic_payout_forecast_snapshot_id',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ic_payout_forecast_id', 'snapshot_saved_date']) }} as ic_payout_forecast_snapshot_id,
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
        snapshot_saved_date::date as snapshot_saved_date,

        -- Timestamps
        saved_at

        -- Semi-structured data


    from
        {{ source('machine_learning_deel', 'ic_forecast_model_output_daily_payout_snapshot') }}
)

select *
from final
-- hot fix as saved date is returning two records for the same date with only a few hours difference
qualify row_number() over (partition by ic_payout_forecast_snapshot_id order by saved_at desc) = 1
