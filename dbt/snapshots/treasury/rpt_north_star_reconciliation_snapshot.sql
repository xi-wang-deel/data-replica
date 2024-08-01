{% snapshot north_star_reconciliation_snapshot %}

{{ config(
    tags = ['daily', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_treasury',
    strategy = 'check',
    unique_key = 'date',
    check_cols = 'all'
  )
}}

with base_reconiliation as (
    select
        count(distinct iff(reconciliations.is_reconciled = true, all_transactions.financial_transaction_id, 0)) as count_reconciliations_reconciled,
        count(distinct reconciliations.reconciliation_id) as count_reconciliations,
        count(distinct all_transactions.financial_transaction_id) as count_transactions,
        count_reconciliations_reconciled / count_transactions as perc_reconciled
    from {{ ref('fact_treasury_transactions') }} as all_transactions
        left join {{ ref('fact_treasury_reconciliations') }} as reconciliations
            on all_transactions.reconciliation_id = reconciliations.reconciliation_id
        left join {{ ref('dim_treasury_account') }} as treasury_account
            on all_transactions.financial_account_id = treasury_account.financial_account_id
    where
        all_transactions.created_at  >= dateadd('day', -90, current_date())
        and all_transactions.created_at  < dateadd('day', 76, dateadd('day', -90, current_date()))
        and coalesce(treasury_account.is_subledger_account, false) = false
),

base_false_positives as (
    select
        count(distinct reconciliations.financial_transaction_id) as count_transactions_false_positive
    from {{ ref('rpt_false_positive_reconciliations') }} as reconciliations
        left join {{ ref('dim_treasury_account') }} as treasury_account
            on reconciliations.financial_account_id = treasury_account.financial_account_id
    where
        reconciliations.created_at >= dateadd('day', -90, current_date())
        and reconciliations.created_at < dateadd('day', 76, dateadd('day', -90, current_date()))
        and coalesce(treasury_account.is_subledger_account, false) = false
),

base_balance_diff as (
    select
        sum(iff(case
                    when fact_treasury_account_balance_diffs.balance_diff is null then 'balance_diff is null'
                    when abs(fact_treasury_account_balance_diffs.balance_diff) < 1 then 'abs(balance_diff) < 1'
                    else 'abs(balance_diff) >= 1'
                end = 'abs(balance_diff) < 1',
                1,
                0
                )
            ) / count(1) as balance_percentage
    from
        {{ ref('fact_treasury_account_balance_diffs') }} as fact_treasury_account_balance_diffs
        left join {{ ref('dim_treasury_account') }} as treasury_account
            on fact_treasury_account_balance_diffs.financial_account_id = treasury_account.financial_account_id
    where
        (
        fact_treasury_account_balance_diffs.balance_at >= dateadd('day', -90, current_date())
        and fact_treasury_account_balance_diffs.balance_at < dateadd('day', 76, dateadd('day', -90, current_date()))
        )

        and

        iff(
            (treasury_account.account_status = 'Close' and fact_treasury_account_balance_diffs.balance_at <= treasury_account.closing_date)
            or
            (treasury_account.account_status != 'Close' or treasury_account.account_status is null),
            true,
            false
          )

        and coalesce(treasury_account.is_subledger_account, false) = false
)

select
    perc_reconciled as reconciliation_percentage,
    (1 - count_transactions_false_positive / count_transactions) as false_positive_percentage,
    balance_percentage,
    round((perc_reconciled + false_positive_percentage + balance_percentage) / 3, 4) as north_star,
    current_date as date

from base_reconiliation
    cross join base_false_positives
    cross join base_balance_diff

{% endsnapshot %}
