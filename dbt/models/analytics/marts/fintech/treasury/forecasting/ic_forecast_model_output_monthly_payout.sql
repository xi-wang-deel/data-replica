-- ic_forecast_model_output_monthly_payout

{{
  config(
    materialized = 'table',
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
        forecast_month,

        -- Timestamps
        saved_at

        -- Semi-structured data

    from
        {{ ref("stg_deel_treasury__ic_forecast_model_output_monthly_payout") }}
)

select *
from final
