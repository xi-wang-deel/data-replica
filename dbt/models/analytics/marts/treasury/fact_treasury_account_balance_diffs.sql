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
        a.opening_date
    from {{ ref('dim_date') }} as d
        cross join {{ ref('dim_treasury_account') }} as a
    where
        d.date >= '2020-12-31'
        and d.date <= current_date()
        and d.date >= dateadd(day, -1, date_trunc(day, a.opening_date))
),

last_treasury_balance as (
    select
        d.financial_account_id,
        d.date as date,
        ltb.balance,
        ltb.created_at,
        lag(ltb.balance) over(partition by d.financial_account_id order by d.date asc) as opening_balance_local_currency
    from date_spine as d
        left join {{ ref('fact_last_treasury_balance_per_day') }} as ltb
            on ltb.date = d.date
            and d.financial_account_id = ltb.financial_account_id
    qualify
        d.date >= date_trunc(day, d.opening_date)
        and d.date >= '2021-01-01'
    order by 2
),

financial_transactions_diffs as (
    select
        financial_account_id,
        transactions_sum,
        balance_diff,
        calculation_day
    from {{ ref('stg_deel_treasury__financial_account_balances_transaction_diffs') }}
),

transactions_table as (
    select
        ftt.financial_account_id,
        date_trunc(day, ftt.created_at) as tr_day,
        sum(ftt.amount) as total_trs_lc,
        sum(iff(ftr.is_reconciled,1,0)) as total_is_reconciled,
        count(ftt.financial_transaction_id) as total_transactions,
        sum(case when ftt.direction = 'INCOMING' then ftt.amount else 0 end) as incoming_amount,
        sum(case when ftt.direction = 'OUTGOING' then ftt.amount else 0 end) as outgoing_amount,
        sum(iff(ftt.direction = 'INCOMING',1,0)) as total_incoming_transactions,
        sum(iff(ftt.direction = 'OUTGOING',1,0)) as total_outgoing_transactions,
        sum(iff(ftt.direction = 'INCOMING' and ftr.is_reconciled = TRUE, 1,0)) as total_incoming_is_reconciled,
        sum(iff(ftt.direction = 'OUTGOING' and ftr.is_reconciled = TRUE, 1,0)) as total_outgoing_is_reconciled,
        sum(case when ftt.direction = 'INCOMING' then ftt.amount end) as incoming_total_trs_lc,
        sum(case when ftt.direction = 'OUTGOING' then ftt.amount end) as outgoing_total_trs_lc,
        (incoming_amount - outgoing_amount) as trs_lc,
        max(ftt.uploaded_at) as time_last_uploaded_transaction
    from {{ ref('fact_treasury_transactions') }} as ftt
        left join {{ ref('fact_treasury_reconciliations') }} as ftr
        on ftt.reconciliation_id = ftr.reconciliation_id
        and ftt.deleted_at is null
    group by 1,2
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['ltb.financial_account_id','ltb.date']) }} as balance_diff_id,
        ltb.financial_account_id,

        -- Strings

        -- Numerics
        ltb.balance as closing_balance_local_currency,
        ltb.opening_balance_local_currency as opening_balance_local_currency,
        (ltb.balance - ltb.opening_balance_local_currency) as close_open_diff,
        coalesce(t.incoming_amount, 0) as incoming_amount,
        coalesce(t.outgoing_amount, 0) as outgoing_amount,
        coalesce(t.total_incoming_transactions,0) as total_incoming_transactions,
        coalesce(t.total_outgoing_transactions,0) as total_outgoing_transactions,
        coalesce(t.total_transactions, 0) as total_transactions,
        t.total_incoming_is_reconciled,
        t.total_outgoing_is_reconciled,
        coalesce(t.total_is_reconciled,0) as total_is_reconciled,
        coalesce(t.trs_lc,0) as net_amount,
        case
            when close_open_diff is null then NULL
            else (coalesce(close_open_diff,0) - coalesce(net_amount,0))
        end as balance_diff,
        ftd.transactions_sum as tms_transactions_sum,
        ftd.balance_diff as tms_balance_diff,

        -- Booleans

        -- Dates
        ltb.date as balance_at,

        -- Timestamps
        ltb.created_at,
        t.time_last_uploaded_transaction

    from last_treasury_balance as ltb
    left join financial_transactions_diffs as ftd
        on ltb.financial_account_id = ftd.financial_account_id
        and date_trunc(day, ltb.date) = date_trunc(day, ftd.calculation_day)
    left join transactions_table as t
        on ltb.financial_account_id = t.financial_account_id
    and date_trunc(day, ltb.date) = date_trunc(day, t.tr_day)
)

select *
from final
