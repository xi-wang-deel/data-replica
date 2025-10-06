-- fx_forecast_open_orders

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with load_fx_orders as (
    select *
    from {{ ref('fact_fx_orders') }}
    where value_date >= current_date
),

load_forex as (
    select
        *,
        row_number() over (partition by from_currency, to_currency order by conversion_date desc) as rn_last_available_date

    from {{ ref('int_forex') }}
    -- Fetch the last record available for each currency
    qualify rn_last_available_date = 1
),

incoming_fx_orders as (
    select
        'fx_orders_incoming' as forecast_type,
        'INCOMING' as direction,
        fx.destination_currency_code as currency,
        fx.value_date::date as forecast_date,
        sum(fx.destination_amount) as forecast_amount_lc,
        sum(case
            when fx.destination_currency_code != 'USD' then fx.destination_amount / forex.fx_rate
            else fx.destination_amount
        end) as forecast_amount_usd,
        forecast_amount_lc as fact_amount_lc,
        forecast_amount_usd as fact_amount_usd

    from load_fx_orders as fx
        left join load_forex as forex on fx.destination_currency_code = forex.to_currency
    group by all
),

outgoing_fx_orders as (
    select
        'fx_orders_outgoing' as forecast_type,
        'OUTGOING' as direction,
        fx.source_currency_code as currency,
        fx.value_date::date as forecast_date,
        sum(fx.source_amount) as forecast_amount_lc,
        sum(case
            when fx.source_currency_code != 'USD' then fx.source_amount / forex.fx_rate
            else fx.source_amount
        end) as forecast_amount_usd,
        forecast_amount_lc as fact_amount_lc,
        forecast_amount_usd as fact_amount_usd

    from load_fx_orders as fx
        left join load_forex as forex on fx.source_currency_code = forex.to_currency
    group by all
),

unioned as (
    select *
    from outgoing_fx_orders
    union all
    select *
    from incoming_fx_orders
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['forecast_type', 'direction', 'currency', 'forecast_date']) }} as unique_key,
        *
    from unioned
)

select *
from final
