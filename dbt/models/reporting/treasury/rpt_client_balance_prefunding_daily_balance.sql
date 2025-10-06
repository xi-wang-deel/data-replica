-- rpt_client_balance_prefunding_daily_balance

{{
  config(
    materialized = 'table',
    unique_key = 'prefunding_balance_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['daily']
  )
}}

with orgs_with_prefunding as ( -- first pre-funding transaction per organization_id | currency
    select
        organization_id,
        currency,
        min(created_at) as first_prefunding_at
    from {{ ref('client_balance_transactions') }}
    where
        type = 'ONE_OFF_FUNDING'
    group by all
),

base_balances as ( -- EOD balance per organization | currency
    select
        organization_id,
        created_at,
        type,
        currency,
        amount,
        balance_lc,
        amount_usd,
        balance_usd,
        is_eod_balance
    from
        {{ ref('int_client_balance_prefunding_transactions') }}
    where
        is_eod_balance = true
),

base_date_org as ( --cross join all organization_id | currency per date
    select
        dd.date as balance_date,
        org.organization_id,
        org.currency
    from {{ ref('dim_date') }} as dd
        cross join orgs_with_prefunding as org
    where
        dd.date >= date_trunc(day, org.first_prefunding_at)
        and dd.date <= current_date
),

prefunding_balance_eod as ( -- calculate EOD balances for all org | currency
    select
        bd.balance_date,
        bd.organization_id,
        bd.currency,
        round(coalesce(
            bb.balance_usd,
            lag(bb.balance_usd) ignore nulls over (partition by bd.organization_id, bd.currency order by bd.balance_date asc)
        ), 2) as balance_eod_usd
    from base_date_org as bd
        left join base_balances as bb
            on
                bd.balance_date = date_trunc(day, bb.created_at)
                and bd.organization_id = bb.organization_id
                and bd.currency = bb.currency
),

base_notional_pool as ( -- notional pool interest rates
    select
        currency,
        case
            when currency in ('GBP', 'HKD', 'ILS', 'ZAR') then 365
            else 360
        end as days_currency,
        credit_base_rate as credit_base_rate_,
        debit_base_rate,
        date,
        max(date) over (partition by currency) = date as is_last_rate
    from {{ ref('stg_api__notional_interest_rates') }}
),

final as (
    select
    -- IDs
        {{ dbt_utils.generate_surrogate_key(['b.organization_id', 'b.currency', 'b.balance_date']) }} as prefunding_balance_id,
        b.organization_id,
        -- Strings
        b.currency,
        -- Numerics
        b.balance_eod_usd,
        coalesce(ni.days_currency, nim.days_currency) as ratio_days_currency,
        coalesce(ni.credit_base_rate_, nim.credit_base_rate_) / 100 as credit_base_rate,
        round(credit_base_rate * b.balance_eod_usd / nullif(ratio_days_currency, 0), 1) as projected_interest_revenue_usd,
        -- Booleans
        -- Dates
        b.balance_date
    -- Timestamps
    -- Semi-structured data
    from prefunding_balance_eod as b
        left join base_notional_pool as ni
            on
                b.currency = ni.currency
                and date_trunc(day, ni.date) = date_trunc(day, b.balance_date)
        left join base_notional_pool as nim
            on
                b.currency = nim.currency
                and date_trunc(day, nim.date) < date_trunc(day, b.balance_date)
                and nim.is_last_rate = true
)


select * from final
qualify row_number() over (partition by prefunding_balance_id order by balance_eod_usd desc) = 1
