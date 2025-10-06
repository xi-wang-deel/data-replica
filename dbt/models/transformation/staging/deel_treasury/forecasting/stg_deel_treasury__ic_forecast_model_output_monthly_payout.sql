-- stg_deel_treasury__ic_forecast_model_output_monthly_payout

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
        {{ dbt_utils.generate_surrogate_key(['agg_type', 'agg_column', 'forecast_month']) }} as unique_key,

        -- Strings
        agg_type,
        agg_column,

        -- Numerics
        sum_one_day_forecast_usd,
        sum_one_day_actual_usd,
        sum_one_day_absolute_error_usd,
        pct_mean_one_day_absolute_percentual_error,
        pct_min_one_day_percentual_error,
        pct_p05_one_day_percentual_error,
        pct_p10_one_day_percentual_error,
        min_one_day_error_usd,
        p05_one_day_error_usd,
        p10_one_day_error_usd,
        sum_three_day_forecast_usd,
        sum_three_day_actual_usd,
        sum_three_day_absolute_error_usd,
        pct_mean_three_day_absolute_percentual_error,
        pct_min_three_day_percentual_error,
        pct_p05_three_day_percentual_error,
        pct_p10_three_day_percentual_error,
        min_three_day_error_usd,
        p05_three_day_error_usd,
        p10_three_day_error_usd,
        last_month_min_one_day_error_usd,
        pct_last_month_min_one_day_percentual_error,
        last_month_min_three_day_error_usd,
        pct_last_month_min_three_day_percentual_error,
        last_three_months_min_one_day_error_usd,
        pct_last_three_months_min_one_day_percentual_error,
        last_three_months_min_three_day_error_usd,
        pct_last_three_months_min_three_day_percentual_error,

        -- Booleans

        -- Dates
        forecast_month::date as forecast_month,

        -- Timestamps
        saved_at

        -- Semi-structured data


    from
        {{ source('machine_learning_deel', 'ic_forecast_model_output_monthly_payout') }}
)

select *
from final
