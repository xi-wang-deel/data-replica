-- int_fintech_payout_failed_and_returned

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_treasury_transactions as (
    select *
    from {{ ref('int_treasury_transactions') }}
),

int_treasury_reconciliations as (
    select *
    from {{ ref('int_treasury_reconciliations') }}
),

int_payslip_enriched as (
    select *
    from {{ ref('int_payslip_enriched') }}
    where payslip_deleted_at is null
),

int_refund_statements as (
    select *
    from {{ ref('int_refund_statements') }}
),

int_treasury_reconciliations_returned_payouts as (
    /* Distinct is needed because there are aggregated reconciliations (1 rec, many transactions), but all should have the same direction */
    select distinct r.*
    from int_treasury_reconciliations as r
        left join int_treasury_transactions as t
            on r.reconciliation_id = t.reconciliation_id
    where
        r.is_processed = false
        and r.deel_platform_type in ('Withdrawal', 'ClientRefund', 'Payslip', 'LiabilityReportItem')
        and t.direction = 'OUTGOING'
),

int_treasury_account as (
    select *
    from {{ ref('int_treasury_account') }}
),

fact_withdrawals as (
    select *
    from {{ ref('fact_withdrawals') }}
),

final as ( /*join the payout financial transaction with return_id with the returned/failed financial transaction*/
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tt.financial_transaction_id', 'tt2.financial_transaction_id']) }} as unique_key,
        tt.financial_transaction_id as financial_transaction_id_payout,
        rr.reconciliation_id as reconciliation_id_payout,
        rr.deel_platform_id as document_id,
        tt2.financial_transaction_id as financial_transaction_id_return,
        rr2.reconciliation_id as reconciliation_id_return,
        -- Strings
        rr.deel_platform_type as document_type,
        coalesce(w.status, pe.payslip_status, rs.status) as document_status,

        acc.name as bank_account_payout,
        tt.direction as direction_payout,
        rr.type as tms_type_payout,
        tt.currency as currency_payout,

        rr2.deel_platform_type as document_type_return,
        tt2.direction as direction_return,
        rr2.type as tms_type_return,
        tt2.currency as currency_return,

        -- Numerics
        tt.amount as amount_payout_lc,
        tt.usd_amount as amount_payout_usd,
        tt.fee as fixed_fee_payout_lc,

        tt2.amount as amount_return_lc,
        tt2.usd_amount as amount_return_usd,
        tt2.fee as fixed_fee_return_lc,

        fixed_fee_payout_lc + fixed_fee_return_lc as cost_estimation_lc,
        tt.amount - tt2.amount as total_cost_lc,
        div0(tt2.usd_amount, tt2.amount) * total_cost_lc as total_cost_usd,
        round(div0(total_cost_usd, amount_payout_usd), 3) as perc_total_cost_usd,
        datediff(day, tt.created_at, tt2.created_at) as days_payout_return,

        -- Booleans
        rr.deel_platform_type = rr2.deel_platform_type as is_doc_type_consistent,
        rr.deel_platform_id = rr2.deel_platform_id as is_doc_id_consistent,
        tt.currency = tt2.currency as is_currency_consistent,
        tt.financial_account_id = tt2.financial_account_id as is_bank_account_consistent,
        -- Dates
        -- Timestamps
        tt.created_at as created_at_payout,
        tt2.created_at as created_at_return
        -- Semi-structured data

    from int_treasury_reconciliations_returned_payouts as rr
        left join int_treasury_transactions as tt
            on rr.reconciliation_id = tt.reconciliation_id
        left join int_treasury_reconciliations as rr2
            on rr.return_id = rr2.reconciliation_id
        left join int_treasury_transactions as tt2
            on rr2.reconciliation_id = tt2.reconciliation_id
        left join int_treasury_account as acc
            on tt.financial_account_id = acc.financial_account_id

        /*capture the document status*/
        left join fact_withdrawals as w
            on
                rr.deel_platform_type in ('Withdrawal')
                and rr.deel_platform_id = w.withdrawal_id
        left join int_payslip_enriched as pe
            on
                rr.deel_platform_type in ('Payslip')
                and rr.deel_platform_id = pe.payslip_id
        left join int_refund_statements as rs
            on
                rr.deel_platform_type in ('ClientRefund')
                and rr.deel_platform_id = rs.invoice_id
)

select *
from final
