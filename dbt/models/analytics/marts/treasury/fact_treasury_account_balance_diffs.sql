-- fact_treasury_account_balance_diffs.sql

{{
    config(
    materialized = 'table',
    unique_key = 'balance_diff_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'treasury',
    tags = ['hourly']
  )
}}

with last_treasury_balance as (
    select
        financial_account_id,
        balance,
        date,
        created_at,
        lag(balance) over(partition by financial_account_id order by date asc) as opening_balance_local_currency
    from {{ ref('fact_last_treasury_balance_per_day') }}
    where financial_account_id is not null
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
        sum(case when ftt.direction = 'INCOMING' then ftt.amount end) as incoming_amount,
        sum(case when ftt.direction = 'OUTGOING' then ftt.amount end) as outgoing_amount,
        sum(iff(ftt.direction = 'INCOMING',1,0)) as total_incoming_transactions,
        sum(iff(ftt.direction = 'OUTGOING',1,0)) as total_outgoing_transactions,
        sum(iff(ftt.direction = 'INCOMING' and ftr.is_reconciled = TRUE, 1,0)) as total_incoming_is_reconciled,
        sum(iff(ftt.direction = 'OUTGOING' and ftr.is_reconciled = TRUE, 1,0)) as total_outgoing_is_reconciled,
        sum(case when ftt.direction = 'INCOMING' then ftt.amount end) as incoming_total_trs_lc,
        sum(case when ftt.direction = 'OUTGOING' then ftt.amount end) as outgoing_total_trs_lc,
        (incoming_amount - outgoing_amount) as trs_lc
    from {{ ref('fact_treasury_transactions') }} as ftt
        left join {{ ref('fact_treasury_reconciliations') }} as ftr
            on ftt.reconciliation_id = ftr.reconciliation_id
        and ftt.deleted_at is null
    group by 1,2
),

final as (
    select
        {{ dbt_utils.surrogate_key(['ltb.financial_account_id','ltb.date']) }} as balance_diff_id,
        ltb.financial_account_id,
        ltb.date,
        ltb.balance as closing_balance_local_currency,
        ltb.opening_balance_local_currency as opening_balance_local_currency,
        (ltb.balance - ltb.opening_balance_local_currency) as close_open_diff,
        t.incoming_amount,
        t.outgoing_amount,
        t.total_incoming_transactions,
        t.total_outgoing_transactions,
        t.total_transactions,
        t.total_incoming_is_reconciled,
        t.total_outgoing_is_reconciled,
        t.total_is_reconciled,
        t.trs_lc,
        ((ltb.balance - ltb.opening_balance_local_currency) - (t.incoming_total_trs_lc - t.outgoing_total_trs_lc)) as balance_diff,
        ftd.transactions_sum as tms_transactions_sum,
        ftd.balance_diff as tms_balance_diff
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
