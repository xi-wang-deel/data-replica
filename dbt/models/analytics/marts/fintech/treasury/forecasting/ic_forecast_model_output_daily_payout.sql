-- ic_forecast_model_output_daily_payout

{{
  config(
    materialized = 'view',
    unique_key = 'ic_payout_forecast_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with load_treasury_account as (
    select
        financial_account_id,
        name

    from {{ ref('dim_treasury_account') }}
),

final as (
    select
        -- IDs
        po.ic_payout_forecast_id,

        -- Strings
        po.agg_type,
        po.agg_column as agg_column,
        case
            when try_to_number(agg_column) = -1 then 'Alviere'
            else coalesce(ta.name, agg_column)
        end as agg_column_display_name,

        -- Numerics
        po.one_day_forecast_usd,
        po.three_day_forecast_usd,
        po.one_day_actual_usd,
        po.three_day_actual_usd,

        -- Booleans

        -- Dates
        po.forecast_date,

        -- Timestamps
        po.saved_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_treasury__ic_forecast_model_output_daily_payout') }} as po
        left join load_treasury_account as ta
            on
                iff(po.agg_type = 'financial_account', po.agg_column, null) = ta.financial_account_id
)

select *
from final
