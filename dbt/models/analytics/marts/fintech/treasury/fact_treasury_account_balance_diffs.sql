-- fact_treasury_account_balance_diffs.sql

{{
    config(
    materialized = "table",
    unique_key = "balance_diff_id",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["hourly"]
  )
}}

with date_spine as (
    select
        a.financial_account_id as financial_account_id,
        to_timestamp_tz(d.date) as date,
        a.opening_date,
        a.closing_date,
        a.currency_code,
        a.account_use

    from {{ ref('dim_date') }} as d
        cross join {{ ref('int_treasury_account') }} as a
    where
        d.date >= '2020-12-31'
        and d.date <= current_date()
        and d.date >= dateadd(day, -1, date_trunc(day, a.opening_date))
),

funding_tasks as (
    select distinct financial_account_id
    from {{ ref('stg_deel_treasury__funding_tasks') }}
    where
        product in ('GP', 'EOR')
),

funding_transfers_destination_transactions_month as (
    select
        destination_financial_account_id as financial_account_id,
        date_trunc(month, created_at) as created_month,
        count(*) as count_funding_transactions_month
    from {{ ref('stg_deel_treasury__transfers') }}
    where
        status = 'EXECUTED'
    group by all
),

funding_account_mappings as (
    select
        receiver_financial_account_id,
        min(created_at) as created_at
    from {{ ref('stg_deel_treasury__funding_account_mappings') }}
    group by all
),

last_treasury_balance as (
    select
        d.financial_account_id,
        d.date as date,
        ltb.balance,
        ltb.usd_balance,
        ltb.created_at,
        d.currency_code,
        d.account_use,
        min(d.date) over (partition by ltb.financial_account_id) as first_balance_date,
        lag(ltb.balance) over (partition by d.financial_account_id order by d.date asc) as opening_balance_local_currency,
        lag(ltb.balance) over (partition by d.financial_account_id order by d.date asc) as opening_balance_usd,
        lag(ltb.usd_balance) ignore nulls over (partition by d.financial_account_id order by d.date asc) as lag_usd_balance,
        case
            when ltb.balance is not null then ltb.usd_balance
            when d.date < first_balance_date then null
            when d.date > d.closing_date then null
            else lag_usd_balance
        end as closing_balance_usd_autofill,
        ft.financial_account_id is not null as is_eor_gp_account

    from date_spine as d
        left join {{ ref('fact_last_treasury_balance_per_day') }} as ltb --to be referenced to transformation model
            on
                date_trunc(day, d.date) = date_trunc(day, ltb.date)
                and d.financial_account_id = ltb.financial_account_id
        left join funding_tasks as ft
            on d.financial_account_id = ft.financial_account_id
    qualify
        d.date >= date_trunc(day, d.opening_date)
        and d.date >= '2021-01-01'
    order by 2
),

financial_transactions_diffs as (
    select
        financial_account_id,
        transactions_sum,
        balance_diff as tms_balance_diff,
        calculation_day
    from {{ ref('stg_deel_treasury__financial_account_balances_transaction_diffs') }}
),

notional_interest_daily_rates as (
    select
        currency,
        case
            when currency in ('GBP', 'HKD', 'ILS', 'ZAR') then 365
            else 360
        end as days_currency,
        credit_base_rate,
        debit_base_rate,
        date,
        max(date) over (partition by currency) = date as is_last_rate
    from {{ ref('stg_api__notional_interest_rates') }}
),

transactions_table as (
    select
        ftt.financial_account_id,
        date_trunc(day, ftt.created_at) as tr_day,
        sum(ftt.amount) as total_trs_lc,
        sum(iff(ftr.is_reconciled, 1, 0)) as total_is_reconciled,
        count(ftt.financial_transaction_id) as total_transactions,
        sum(case when ftt.direction = 'INCOMING' then ftt.amount else 0 end) as incoming_amount,
        sum(case when ftt.direction = 'OUTGOING' then ftt.amount else 0 end) as outgoing_amount,
        sum(iff(ftt.direction = 'INCOMING', 1, 0)) as total_incoming_transactions,
        sum(iff(ftt.direction = 'OUTGOING', 1, 0)) as total_outgoing_transactions,
        sum(iff(ftt.direction = 'INCOMING' and ftr.is_reconciled = true, 1, 0)) as total_incoming_is_reconciled,
        sum(iff(ftt.direction = 'OUTGOING' and ftr.is_reconciled = true, 1, 0)) as total_outgoing_is_reconciled,
        sum(case when ftt.direction = 'INCOMING' then ftt.amount end) as incoming_total_trs_lc,
        sum(case when ftt.direction = 'OUTGOING' then ftt.amount end) as outgoing_total_trs_lc,
        (incoming_amount - outgoing_amount) as trs_lc,
        max(ftt.uploaded_at) as time_last_uploaded_transaction
    from {{ ref('int_treasury_transactions') }} as ftt
        left join {{ ref('int_treasury_reconciliations') }} as ftr
            on
                ftt.reconciliation_id = ftr.reconciliation_id
                and ftt.deleted_at is null
    group by 1, 2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ltb.financial_account_id','ltb.date']) }} as balance_diff_id,
        ltb.financial_account_id,

        -- Strings
        ltb.currency_code,

        -- Numerics
        ltb.opening_balance_local_currency as opening_balance_local_currency,
        ltb.opening_balance_usd as opening_balance_usd,
        ltb.balance as closing_balance_local_currency,
        ltb.usd_balance as closing_balance_usd,
        ltb.closing_balance_usd_autofill,
        coalesce(ni.credit_base_rate, nim.credit_base_rate) / 100 as interest_credit_rate,
        coalesce(ni.debit_base_rate, nim.debit_base_rate) / 100 as interest_debit_rate,
        coalesce(ni.days_currency, nim.days_currency) as days_interest_currency,
        case
            when
                ltb.account_use = 'Cash Pooling - Deel Inc'
                /*
                for 'FX cash pooling' accounts, if the account balance is negative, we we'll use the credit rate instead of the debit rate
                these are accounts that we'll have a 'discount' if the balance is negative
                */
                and (ltb.closing_balance_usd_autofill > 0 or ltb.financial_account_id in (5547))
                then interest_credit_rate * ltb.closing_balance_usd_autofill / nullif(days_interest_currency, 0)
            when
                ltb.account_use = 'Cash Pooling - Deel Inc' and ltb.closing_balance_usd_autofill < 0
                then interest_debit_rate * ltb.closing_balance_usd_autofill / nullif(days_interest_currency, 0)
            else 0
        end as notional_pool_interest_usd,
        (ltb.balance - ltb.opening_balance_local_currency) as close_open_diff,
        coalesce(t.incoming_amount, 0) as incoming_amount,
        coalesce(t.outgoing_amount, 0) as outgoing_amount,
        coalesce(t.total_incoming_transactions, 0) as total_incoming_transactions,
        coalesce(t.total_outgoing_transactions, 0) as total_outgoing_transactions,
        coalesce(t.total_transactions, 0) as total_transactions,
        t.total_incoming_is_reconciled,
        t.total_outgoing_is_reconciled,
        coalesce(t.total_is_reconciled, 0) as total_is_reconciled,
        coalesce(t.trs_lc, 0) as net_amount,
        case
            when close_open_diff is null then null
            else (coalesce(close_open_diff, 0) - coalesce(net_amount, 0))
        end as balance_diff,
        balance_diff * closing_balance_usd / nullif(closing_balance_local_currency, 0) as balance_diff_usd,
        ftd.transactions_sum as tms_transactions_sum,
        ftd.tms_balance_diff,

        -- Booleans
        ltb.is_eor_gp_account,
        fa.receiver_financial_account_id is not null and ltb.is_eor_gp_account = true as is_eor_gp_account_fundable,
        dtm.count_funding_transactions_month > 0 and is_eor_gp_account_fundable = true as is_eor_gp_account_funded,

        -- Dates
        ltb.date as balance_at,

        -- Timestamps
        ltb.created_at,
        t.time_last_uploaded_transaction

    from last_treasury_balance as ltb
        left join financial_transactions_diffs as ftd
            on
                ltb.financial_account_id = ftd.financial_account_id
                and date_trunc(day, ltb.date) = date_trunc(day, ftd.calculation_day)
        left join transactions_table as t
            on
                ltb.financial_account_id = t.financial_account_id
                and date_trunc(day, ltb.date) = date_trunc(day, t.tr_day)
        left join notional_interest_daily_rates as ni
            on
                ltb.currency_code = ni.currency
                and date_trunc(day, ni.date) = date_trunc(day, ltb.date)
        left join notional_interest_daily_rates as nim
            on
                ltb.currency_code = nim.currency
                and date_trunc(day, nim.date) < date_trunc(day, ltb.date)
                and nim.is_last_rate = true
        left join funding_account_mappings as fa
            on
                ltb.financial_account_id = fa.receiver_financial_account_id
                and ltb.date >= fa.created_at
        left join funding_transfers_destination_transactions_month as dtm
            on
                ltb.financial_account_id = dtm.financial_account_id
                and date_trunc(month, ltb.date) = date_trunc(month, dtm.created_month)
)

select *
from final
qualify row_number() over (partition by balance_diff_id order by balance_at desc) = 1
