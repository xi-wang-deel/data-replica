-- ic_forecast_model_output_daily_payout

{{
  config(
    materialized = 'table',
    unique_key = 'ic_payout_forecast_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with load_treasury_account as (
    select
        financial_account_id,
        currency_code,
        name

    from {{ ref('dim_treasury_account') }}
),

load_forex as (
    select
        conversion_date,
        to_currency,
        fx_rate

    from {{ ref('int_forex') }}
    where from_currency = 'USD'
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
        iff(po.agg_type = 'financial_account', ta.currency_code, reverse(split_part(reverse(agg_column), '_', 1))) as forecast_local_currency_code,
        coalesce(fx_forecast_date.fx_rate, fx_today_date.fx_rate) as fx_rate_to_lc,
        iff(fx_forecast_date.fx_rate is not null, 'forecast_date', 'today') as fx_rate_used,

        -- Numerics
        1.05 as manual_adjustment_buffer,
        po.one_day_forecast_usd,
        po.three_day_forecast_usd,
        po.one_day_actual_usd,
        po.three_day_actual_usd,
        (po.one_day_forecast_usd * fx_rate_to_lc)::int as one_day_forecast_lc,
        (po.three_day_forecast_usd * fx_rate_to_lc)::int as three_day_forecast_lc,
        (po.one_day_actual_usd * fx_rate_to_lc)::int as one_day_actual_lc,
        (po.three_day_actual_usd * fx_rate_to_lc)::int as three_day_actual_lc,
        abs(
            min(iff(po.forecast_date >= '2024-04-01', po.one_day_forecast_usd - po.one_day_actual_usd, 0))
                over (partition by po.agg_type, po.agg_column order by po.forecast_date)
        ) * manual_adjustment_buffer
            as buffer_one_day_forecast_one_day_actual_usd,
        abs(
            min(iff(po.forecast_date >= '2024-04-01', one_day_forecast_lc - one_day_actual_lc, 0))
                over (partition by po.agg_type, po.agg_column order by po.forecast_date)
        ) * manual_adjustment_buffer
            as buffer_one_day_forecast_one_day_actual_lc,
        abs(
            min(iff(po.forecast_date >= '2024-04-01', po.three_day_forecast_usd - po.one_day_actual_usd, 0))
                over (partition by po.agg_type, po.agg_column order by po.forecast_date)
        ) * manual_adjustment_buffer
            as buffer_three_day_forecast_one_day_actual_usd,
        abs(
            min(iff(po.forecast_date >= '2024-04-01', three_day_forecast_lc - one_day_actual_lc, 0))
                over (partition by po.agg_type, po.agg_column order by po.forecast_date)
        ) * manual_adjustment_buffer
            as buffer_three_day_forecast_one_day_actual_lc,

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
        left join
            load_forex as fx_forecast_date
            on
                forecast_local_currency_code = fx_forecast_date.to_currency
                and po.forecast_date = fx_forecast_date.conversion_date
        left join
            load_forex as fx_today_date
            on
                forecast_local_currency_code = fx_today_date.to_currency
                and current_date = fx_today_date.conversion_date
)

select *
from final
