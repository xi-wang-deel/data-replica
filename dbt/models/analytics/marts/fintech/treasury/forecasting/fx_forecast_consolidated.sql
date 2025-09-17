-- fx_forecast_consolidated

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

{% set rolling_offsets = {'one': 0, 'two': 1, 'three': 2, 'four': 3, 'five': 4, 'six': 5, 'seven': 6} %}

with ic_payment as (
    select *

    from {{ ref('fx_forecast_ic_payment') }}
    where forecast_type not in ('ic_payout', 'ic_payin')
),

eor_payroll as (
    select *

    from {{ ref('fx_forecast_eor') }}
    where forecast_type not in ('eor_salary_payin', 'eor_liability_payin')
),

gp_payroll as (
    select *

    from {{ ref('fx_forecast_gp') }}
    where forecast_type not in ('gp_salary_payin', 'gp_liability_payin')
),

peo_payroll as (
    select *

    from {{ ref('fx_forecast_peo') }}
    where forecast_type not in ('peo_salary_payin')
),

open_fx_orders as (
    select *

    from {{ ref('fx_forecast_open_orders') }}
),

manual_input as (
    select
        {{ dbt_utils.generate_surrogate_key(['unique_key', 'forecast_type', 'currency']) }} as unique_key,
        forecast_type,
        direction,
        currency,
        forecast_date,
        forecast_amount_lc,
        forecast_amount_usd,
        fact_amount_lc,
        fact_amount_usd

    from {{ ref('stg_deel_treasury__fx_forecast_manual_input') }}
),

unioned_heuristic as (
    select *
    from ic_payment
    union all
    select *
    from eor_payroll
    union all
    select *
    from gp_payroll
    union all
    select *
    from peo_payroll
    union all
    select *
    from open_fx_orders
),

filter_ml_forecast as (
    select
        *
    from unioned_heuristic
    where forecast_type not in (select distinct forecast_type from manual_input)
),

unioned as (
    select
        'heuristic' as forecast_source,
        *
    from filter_ml_forecast
    union all
    select
        'machine_learning' as forecast_source,
        *
    from manual_input
),

forecast_type_aggregated as (
    select
        *,
        case
            when forecast_type in ('eor_salary_payin', 'eor_liability_payin') then 'eor_payin'
            when forecast_type in ('gp_salary_payin', 'gp_liability_payin') then 'gp_payin'
            when forecast_type in ('peo_salary_payin', 'peo_liability_payin') then 'peo_payin'
            when forecast_type in ('eor_salary_payout', 'eor_liability_payout') then 'eor_payout'
            when forecast_type in ('gp_salary_payout', 'gp_liability_payout') then 'gp_payout'
            when forecast_type in ('peo_salary_payout', 'peo_liability_payout') then 'peo_payout'
        end as forecast_type_aggregated

    from unioned
),

compute_signed_forecast as (
    select
        *,
        iff(direction = 'OUTGOING', forecast_amount_lc * -1, forecast_amount_lc) as signed_forecast_amount_lc,
        iff(direction = 'OUTGOING', forecast_amount_usd * -1, forecast_amount_usd) as signed_forecast_amount_usd,
        iff(direction = 'OUTGOING', fact_amount_lc * -1, fact_amount_lc) as signed_fact_amount_lc,
        iff(direction = 'OUTGOING', fact_amount_usd * -1, fact_amount_usd) as signed_fact_amount_usd

    from forecast_type_aggregated
),

compute_rolling_forecast as (
    select
        *,
        {% for key, value in rolling_offsets.items() %}
            sum(forecast_amount_usd) over (partition by forecast_type, direction, currency order by forecast_date rows between current row and {{ value }} following) as {{ key }}_day_rolling_forecast_amount_usd,
            sum(fact_amount_usd) over (partition by forecast_type, direction, currency order by forecast_date rows between current row and {{ value }} following) as {{ key }}_day_rolling_fact_amount_usd,
        {% endfor %}

    from compute_signed_forecast
),

final as (
    select
        -- IDs
        unique_key,

        -- Strings
        forecast_type,
        forecast_source,
        direction,
        currency,
        forecast_type_aggregated,

        -- Numerics
        forecast_amount_lc,
        forecast_amount_usd,
        signed_forecast_amount_lc,
        signed_forecast_amount_usd,
        fact_amount_lc,
        fact_amount_usd,
        signed_fact_amount_lc,
        signed_fact_amount_usd,
        {% for key, value in rolling_offsets.items() %}
            {{ key }}_day_rolling_forecast_amount_usd,
            {{ key }}_day_rolling_fact_amount_usd,
        {% endfor %}

        -- Booleans

        -- Dates
        forecast_date

        -- Timestamps

        -- Semi-structured data

    from compute_rolling_forecast
)

select * from final
