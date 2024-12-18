-- stg_deel_treasury__ic_forecast_model_output_daily_payin_snapshot

{{
  config(
    materialized = 'view',
    unique_key = 'ic_payin_forecast_snapshot_id',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ic_payin_forecast_id', 'snapshot_saved_date']) }} as ic_payin_forecast_snapshot_id,
        ic_payin_forecast_id,

        -- Strings
        agg_type,
        agg_column,
        payment_cycle_scale,
        contract_type,
        forecast_type,


        -- Numerics
        forecast_usd,

        -- Booleans
        is_eom_peak_heuristic,

        -- Dates
        forecast_day::date as forecast_date,
        train_start_date::date as train_start_date,
        train_end_date::date as train_end_date,
        batch_forecast_start_date::date as batch_forecast_start_date,
        batch_forecast_end_date::date as batch_forecast_end_date,
        snapshot_saved_date::date as snapshot_saved_date,

        -- Timestamps
        saved_at

        -- Semi-structured data

    from
        {{ source('machine_learning_deel', 'ic_forecast_model_output_daily_payin_snapshot') }}
)

select *
from final
-- hot fix as saved date is returning two records for the same date with only a few hours difference
qualify row_number() over (partition by ic_payin_forecast_snapshot_id order by saved_at desc) = 1
