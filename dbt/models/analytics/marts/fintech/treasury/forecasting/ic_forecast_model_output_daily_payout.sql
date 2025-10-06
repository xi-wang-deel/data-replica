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
        iff(currency_code = 'USDC', 'USD', currency_code) as currency_code,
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

-- we create a dictionary to create the future forecasts, where the two day forecast is the sum of current row + next one
-- that's why the key value pairs all have a value of 1 less then the key, to use it in the wf + column name
-- one day forecast in the loop will compute to the same as selecting the current row value, in the window function
{% set forecast_dates = {'one': 0, 'two': 1, 'three': 2, 'four': 3, 'five': 4, 'six': 5, 'seven': 6, 'height': 7, 'nine': 8, 'ten': 9} %}

compute_forecasts as (
    select
        ic_payout_forecast_id,
        agg_type,
        agg_column,
        {% for key, value in forecast_dates.items() %}
            sum(one_day_forecast_usd)
                over (partition by agg_type, agg_column order by forecast_date rows between current row and {{ value }} following)
                as {{ key }}_day_forecast_usd,
            sum(one_day_actual_usd)
                over (partition by agg_type, agg_column order by forecast_date rows between current row and {{ value }} following)
                as {{ key }}_day_actual_usd
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from {{ ref('stg_deel_treasury__ic_forecast_model_output_daily_payout') }}
),

final as (
    select
        -- IDs
        po.ic_payout_forecast_id,

        -- Strings
        po.agg_type,
        po.agg_column,
        case
            when try_to_number(po.agg_column) = -1 then 'Alviere'
            else coalesce(ta.name, po.agg_column)
        end as agg_column_display_name,
        iff(po.agg_type = 'financial_account', ta.currency_code, reverse(split_part(reverse(po.agg_column), '_', 1))) as forecast_local_currency_code,
        coalesce(fx_forecast_date.fx_rate, fx_today_date.fx_rate) as fx_rate_to_lc,
        iff(fx_forecast_date.fx_rate is not null, 'forecast_date', 'today') as fx_rate_used,

        -- Numerics
        1.05 as manual_adjustment_buffer,
        {% for key, value in forecast_dates.items() %}
            cf.{{ key }}_day_forecast_usd,
            (cf.{{ key }}_day_forecast_usd * fx_rate_to_lc)::int as {{ key }}_day_forecast_lc,
            cf.{{ key }}_day_actual_usd,
            (cf.{{ key }}_day_actual_usd * fx_rate_to_lc)::int as {{ key }}_day_actual_lc,
            {% for key2, value2 in forecast_dates.items() %}
                {% if value2 <= value %}
                    abs(
                        min(iff(
                            po.forecast_date >= dateadd('month', -6, current_date),

                            cf.{{ key }}_day_forecast_usd
                            - cf.{{ key2 }}_day_actual_usd, 0
                        ))
                            over (partition by po.agg_type, po.agg_column order by po.forecast_date)
                    ) * manual_adjustment_buffer
                        as buffer_{{ key }}_day_forecast_{{ key2 }}_day_actual_usd,
                {% endif %}
            {% endfor %}
        {% endfor %}

        -- Booleans

        -- Dates
        po.forecast_date,

        -- Timestamps
        po.saved_at

        -- Semi-structured data

    from
        {{ ref('stg_deel_treasury__ic_forecast_model_output_daily_payout') }} as po
        left join compute_forecasts as cf
            on po.ic_payout_forecast_id = cf.ic_payout_forecast_id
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
