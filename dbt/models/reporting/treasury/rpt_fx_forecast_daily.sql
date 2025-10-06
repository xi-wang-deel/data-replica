-- rpt_fx_forecast_daily

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'treasury',
    tags = ['hourly']
) }}

{% set rolling_offsets = {'one': 0, 'two': 1, 'three': 2, 'four': 3, 'five': 4, 'six': 5, 'seven': 6} %}

with date_spine as (
    select date
    from {{ ref('dim_date') }}
    where date between '2024-01-01' and dateadd('month', 6, current_date)
),

currency_spine as (
    select distinct currency
    from {{ ref('fx_forecast_consolidated') }}
),

date_currency_spine as (
    select
        d.date,
        c.currency
    from date_spine as d
        cross join currency_spine as c
),

fx_forecast_consolidated as (
    select
        -- Dimension
        forecast_date,
        currency,

        -- LC
        sum(iff(direction = 'OUTGOING', forecast_amount_lc, 0)) as fx_forecast_outgoing_amount_lc,
        sum(iff(direction = 'INCOMING', forecast_amount_lc, 0)) as fx_forecast_incoming_amount_lc,
        sum(signed_forecast_amount_lc) as fx_forecast_amount_lc,
        sum(iff(direction = 'OUTGOING', fact_amount_lc, 0)) as fx_fact_outgoing_amount_lc,
        sum(iff(direction = 'INCOMING', fact_amount_lc, 0)) as fx_fact_incoming_amount_lc,
        sum(signed_fact_amount_lc) as fx_fact_amount_lc,

        -- USD
        sum(iff(direction = 'OUTGOING', forecast_amount_usd, 0)) as fx_forecast_outgoing_amount_usd,
        sum(iff(direction = 'INCOMING', forecast_amount_usd, 0)) as fx_forecast_incoming_amount_usd,
        sum(signed_forecast_amount_usd) as fx_forecast_amount_usd,
        sum(iff(direction = 'OUTGOING', fact_amount_usd, 0)) as fx_fact_outgoing_amount_usd,
        sum(iff(direction = 'INCOMING', fact_amount_usd, 0)) as fx_fact_incoming_amount_usd,
        sum(signed_fact_amount_usd) as fx_fact_amount_usd,

        -- Rolling forecast and fact
        {% for key, value in rolling_offsets.items() %}
        sum({{ key }}_day_rolling_forecast_amount_usd) as {{ key }}_day_rolling_forecast_amount_usd,
        sum({{ key }}_day_rolling_fact_amount_usd) as {{ key }}_day_rolling_fact_amount_usd,
        {% endfor %}

    from {{ ref('fx_forecast_consolidated') }}
    group by all
),

cash_pooling_account as (
    select *
    from {{ ref('dim_treasury_account') }}
    where account_use = 'Cash Pooling - Deel Inc'
),

balance_per_day as (
    select *
    from {{ ref('fact_last_treasury_balance_per_day') }}
),

balance_cash_pooling as (
    select
        b.date,
        b.financial_account_id,
        b.currency,
        cp.name as account_name,
        b.usd_balance as cash_pooling_balance_usd,
        lag(b.usd_balance) over (partition by b.financial_account_id order by b.created_at) as cash_pooling_balance_previous_day_usd,
        cash_pooling_balance_usd - cash_pooling_balance_previous_day_usd as cash_polling_balance_dod_diff_usd,
        b.balance as cash_pooling_balance_lc,
        lag(b.balance) over (partition by b.financial_account_id order by b.created_at) as cash_pooling_balance_previous_day_lc,
        cash_pooling_balance_lc - cash_pooling_balance_previous_day_lc as cash_polling_balance_dod_diff_lc

    from balance_per_day as b
        inner join cash_pooling_account as cp on b.financial_account_id = cp.financial_account_id
),

treasury_transaction as (
    select
        date_trunc('day', created_at) as created_day,
        financial_account_id,
        currency,
        sum(iff(direction = 'OUTGOING', usd_amount, 0)) as cash_pooling_outgoing_transaction_amount_usd,
        sum(iff(direction = 'INCOMING', usd_amount, 0)) as cash_pooling_incoming_transaction_amount_usd,
        cash_pooling_incoming_transaction_amount_usd - cash_pooling_outgoing_transaction_amount_usd as cash_pooling_transaction_amount_usd,
        sum(iff(direction = 'OUTGOING', amount, 0)) as cash_pooling_outgoing_transaction_amount_lc,
        sum(iff(direction = 'INCOMING', amount, 0)) as cash_pooling_incoming_transaction_amount_lc,
        cash_pooling_incoming_transaction_amount_lc - cash_pooling_outgoing_transaction_amount_lc as cash_pooling_transaction_amount_lc

    from {{ ref('fact_treasury_transactions') }}
    where created_at >= '2024-01-01'
    group by all
),

daily_balance_with_transaction as (
    select
        b.date,
        b.currency,
        array_agg(b.account_name) as cash_pooling_list_account_name,
        array_agg(b.financial_account_id) as cash_pooling_list_financial_account_id,
        sum(b.cash_pooling_balance_usd) as cash_pooling_balance_usd,
        sum(b.cash_pooling_balance_previous_day_usd) as cash_pooling_balance_previous_day_usd,
        sum(b.cash_polling_balance_dod_diff_usd) as cash_polling_balance_dod_diff_usd,
        sum(t.cash_pooling_outgoing_transaction_amount_usd) as cash_pooling_outgoing_transaction_amount_usd,
        sum(t.cash_pooling_incoming_transaction_amount_usd) as cash_pooling_incoming_transaction_amount_usd,
        sum(t.cash_pooling_transaction_amount_usd) as cash_pooling_transaction_amount_usd,
        sum(b.cash_pooling_balance_lc) as cash_pooling_balance_lc,
        sum(b.cash_pooling_balance_previous_day_lc) as cash_pooling_balance_previous_day_lc,
        sum(b.cash_polling_balance_dod_diff_lc) as cash_polling_balance_dod_diff_lc,
        sum(t.cash_pooling_outgoing_transaction_amount_lc) as cash_pooling_outgoing_transaction_amount_lc,
        sum(t.cash_pooling_incoming_transaction_amount_lc) as cash_pooling_incoming_transaction_amount_lc,
        sum(t.cash_pooling_transaction_amount_lc) as cash_pooling_transaction_amount_lc

    from balance_cash_pooling as b
        left join treasury_transaction as t on b.date = t.created_day and b.financial_account_id = t.financial_account_id
    group by all
),

forecast_with_balance_and_transaction as (
    select
        -- Dimensions
        d.date,
        d.currency,

        -- Forecast LC
        f.fx_forecast_outgoing_amount_lc,
        f.fx_forecast_incoming_amount_lc,
        f.fx_forecast_amount_lc,
        f.fx_fact_outgoing_amount_lc,
        f.fx_fact_incoming_amount_lc,
        f.fx_fact_amount_lc,

        -- Forecast USD
        f.fx_forecast_outgoing_amount_usd,
        f.fx_forecast_incoming_amount_usd,
        f.fx_forecast_amount_usd,
        f.fx_fact_outgoing_amount_usd,
        f.fx_fact_incoming_amount_usd,
        f.fx_fact_amount_usd,

        -- Rolling forecast and fact
        {% for key, value in rolling_offsets.items() %}
            f.{{ key }}_day_rolling_forecast_amount_usd,
            f.{{ key }}_day_rolling_fact_amount_usd,
        {% endfor %}

        -- Cash Pooling
        b.cash_pooling_list_account_name,
        b.cash_pooling_list_financial_account_id,
        b.cash_pooling_balance_usd,
        b.cash_pooling_balance_previous_day_usd,
        b.cash_polling_balance_dod_diff_usd,
        b.cash_pooling_outgoing_transaction_amount_usd,
        b.cash_pooling_incoming_transaction_amount_usd,
        b.cash_pooling_transaction_amount_usd,
        b.cash_pooling_balance_lc,
        b.cash_pooling_balance_previous_day_lc,
        b.cash_polling_balance_dod_diff_lc,
        b.cash_pooling_outgoing_transaction_amount_lc,
        b.cash_pooling_incoming_transaction_amount_lc,
        b.cash_pooling_transaction_amount_lc

    from date_currency_spine as d
        left join fx_forecast_consolidated as f on d.date = f.forecast_date and d.currency = f.currency
        left join daily_balance_with_transaction as b on d.date = b.date and d.currency = b.currency
),

last_balance as (
    select
        currency,
        date,
        cash_pooling_balance_usd,
        cash_pooling_balance_lc,
        row_number() over (partition by currency order by date desc) as rn_last_date

    from forecast_with_balance_and_transaction
    where cash_pooling_balance_usd != 0
    -- Get the last balance available from balance table
    qualify rn_last_date = 1
),

forecasted_balance as (
    select
        f.currency,
        f.date,
        sum(f.fx_forecast_amount_usd) over (partition by f.currency order by f.date) as fx_forecast_rolling_amount_usd,
        b.cash_pooling_balance_usd + fx_forecast_rolling_amount_usd as fx_forecast_balance_amount_usd,
        sum(f.fx_forecast_amount_lc) over (partition by f.currency order by f.date) as fx_forecast_rolling_amount_lc,
        b.cash_pooling_balance_lc + fx_forecast_rolling_amount_lc as fx_forecast_balance_amount_lc

    from forecast_with_balance_and_transaction as f
        left join last_balance as b on f.currency = b.currency
    where f.date > b.date
),

forecast_with_future_balance as (
    select
        f.*,
        coalesce(fb.fx_forecast_rolling_amount_usd, 0) as fx_forecast_rolling_amount_usd,
        coalesce(fb.fx_forecast_balance_amount_usd, 0) as fx_forecast_balance_amount_usd,
        coalesce(fb.fx_forecast_rolling_amount_lc, 0) as fx_forecast_rolling_amount_lc,
        coalesce(fb.fx_forecast_balance_amount_lc, 0) as fx_forecast_balance_amount_lc

    from forecast_with_balance_and_transaction as f
        left join forecasted_balance as fb on f.date = fb.date and f.currency = fb.currency
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date', 'currency']) }} as unique_key,

        -- Dates
        date,

        -- Strings
        currency,

        -- Numerics
        fx_forecast_outgoing_amount_lc,
        fx_forecast_incoming_amount_lc,
        fx_forecast_amount_lc,
        fx_fact_outgoing_amount_lc,
        fx_fact_incoming_amount_lc,
        fx_fact_amount_lc,
        fx_forecast_rolling_amount_lc,
        fx_forecast_balance_amount_lc,
        fx_forecast_outgoing_amount_usd,
        fx_forecast_incoming_amount_usd,
        fx_forecast_amount_usd,
        {% for key, value in rolling_offsets.items() %}
            {{ key }}_day_rolling_forecast_amount_usd,
            {{ key }}_day_rolling_fact_amount_usd,
        {% endfor %}
        fx_fact_outgoing_amount_usd,
        fx_fact_incoming_amount_usd,
        fx_fact_amount_usd,
        fx_forecast_rolling_amount_usd,
        fx_forecast_balance_amount_usd,
        cash_pooling_balance_usd,
        cash_pooling_balance_previous_day_usd,
        cash_polling_balance_dod_diff_usd,
        cash_pooling_outgoing_transaction_amount_usd,
        cash_pooling_incoming_transaction_amount_usd,
        cash_pooling_transaction_amount_usd,
        cash_pooling_balance_lc,
        cash_pooling_balance_previous_day_lc,
        cash_polling_balance_dod_diff_lc,
        cash_pooling_outgoing_transaction_amount_lc,
        cash_pooling_incoming_transaction_amount_lc,
        cash_pooling_transaction_amount_lc,

        -- Booleans

        -- Timestamps

        -- Semi-structured data
        cash_pooling_list_financial_account_id,
        cash_pooling_list_account_name


    from forecast_with_future_balance
)

select * from final
