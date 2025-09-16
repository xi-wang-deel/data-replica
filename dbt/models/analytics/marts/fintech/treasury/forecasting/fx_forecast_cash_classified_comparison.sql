-- fx_forecast_cash_classified_comparison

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

with cash_classified as (
    select
        tcc.created_at::date as date,
        tcc.currency,
        tcc.direction,
        tcc.fx_forecast_allocation,
        sum(abs(tcc.amount_usd)) as tms_cash_amount_usd

    from {{ ref('int_treasury_cash_classified') }} as tcc
    left join {{ ref('int_treasury_reconciliations') }} as r
        on r.reconciliation_id = tcc.reconciliation_id
    where tcc.created_at >= '2023-01-01'
        and tcc.cash_category_l1 != 'intercompany'
        and r.is_processed != false
        and tcc.fx_forecast_allocation != 'forecast_out_of_scope'
    group by all
),

forecast_type_aggregated as (
    select
        forecast_date,
        direction,
        currency,
        case
            when forecast_type in ('eor_salary_payin', 'eor_liability_payin', 'deposit') then 'eor_payin'
            when forecast_type in ('gp_salary_payin', 'gp_liability_payin') then 'gp_payin'
            when forecast_type in ('peo_salary_payin', 'peo_liability_payin') then 'gp_payin'
            when forecast_type in ('eor_salary_payout', 'eor_liability_payout') then 'eor_payout'
            when forecast_type in ('gp_salary_payout', 'gp_liability_payout') then 'gp_payout'
            when forecast_type in ('peo_salary_payout', 'peo_liability_payout') then 'gp_payout'
            else forecast_type
        end as forecast_type_aggregated,
        sum(forecast_amount_usd) as forecast_amount_usd,
        sum(fact_amount_usd) as fact_amount_usd

    from {{ ref('fx_forecast_consolidated') }}
    group by all
),

join_cash_classified as (
    select
        coalesce(f.forecast_date, c.date) as forecast_date,
        coalesce(f.currency, c.currency) as currency,
        coalesce(f.direction, c.direction) as direction,
        coalesce(f.forecast_type_aggregated, c.fx_forecast_allocation) as forecast_type_aggregated,
        f.forecast_amount_usd,
        f.fact_amount_usd,
        c.tms_cash_amount_usd

    from forecast_type_aggregated as f
    full outer join cash_classified as c
        on c.date = f.forecast_date
            and c.direction = f.direction
            and c.currency = f.currency
            and c.fx_forecast_allocation = f.forecast_type_aggregated
),

compute_rolling_forecast as (
    select
        *,
        {% for key, value in rolling_offsets.items() %}
            sum(forecast_amount_usd) over (partition by forecast_type_aggregated, direction, currency order by forecast_date rows between current row and {{ value }} following) as {{ key }}_day_rolling_forecast_amount_usd,
            sum(fact_amount_usd) over (partition by forecast_type_aggregated, direction, currency order by forecast_date rows between current row and {{ value }} following) as {{ key }}_day_rolling_fact_amount_usd,
            sum(tms_cash_amount_usd) over (partition by forecast_type_aggregated, direction, currency order by forecast_date rows between current row and {{ value }} following) as {{ key }}_day_rolling_tms_cash_amount_usd,
        {% endfor %}

    from join_cash_classified
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['forecast_type_aggregated', 'forecast_date', 'direction', 'currency']) }} as unique_key,

        -- Strings
        forecast_type_aggregated,
        direction,
        currency,

        -- Numerics
        forecast_amount_usd,
        fact_amount_usd,
        tms_cash_amount_usd,
        {% for key, value in rolling_offsets.items() %}
            {{ key }}_day_rolling_forecast_amount_usd,
            {{ key }}_day_rolling_fact_amount_usd,
            {{ key }}_day_rolling_tms_cash_amount_usd,
        {% endfor %}

        -- Booleans

        -- Dates
        forecast_date

        -- Timestamps

        -- Semi-structured data

    from compute_rolling_forecast
)

select *
from final

