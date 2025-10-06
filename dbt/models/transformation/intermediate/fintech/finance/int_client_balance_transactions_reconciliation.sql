-- int_client_balance_transactions_reconciliation

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_client_balance_transactions as (
    select *
    from {{ ref('int_client_balance_transactions') }}
    where
        cancelled_at is null
        and available_at is not null
),

int_invoice_payments_allocation as (
    select distinct payments_transaction_id
    from {{ ref('int_invoice_payments_allocation') }}
),

int_fintech_parent_invoices as (
    select *
    from {{ ref('int_fintech_parent_invoices') }}
    where
        unique_invoice_filter = true
),

int_fintech_child_invoices as (
    select *
    from {{ ref('int_fintech_child_invoices') }}
),

credit_notes__credit_statement as (
    select *
    from {{ ref('int_credit_notes') }}
    where
        type = 'CREDIT_STATEMENT'
),

base_client_withdrawals as ( /* client withdrawals */
    select *
    from {{ ref('int_client_withdrawals_refund') }}
),

int_treasury_transactions as (
    select *
    from {{ ref('int_treasury_transactions') }}
    where is_grouped_reconciliation = false
),

int_treasury_reconciliations as (
    select *
    from {{ ref('int_treasury_reconciliations') }}
),

int_fintech_refund_payin as (
    select
        invoice_id,
        reconciliation_id
    from {{ ref('int_fintech_refund_payin') }}
    where
        unique_invoice_filter = true
),

int_client_balance_transactions_netting as ( /* these are pay-in and pay-out transactions that will net = 0; used in the product to show that it's a payment advance to the client */
    select
        adjusted_item_id,
        currency,
        sum(amount) as transactions_netting_amount_diff_lc,
        sum(amount_usd) as transactions_netting_amount_diff_usd,
        count(distinct adjusted_type) as count_adjusted_type
    from {{ ref('int_client_balance_transactions') }}
    where
        idempotency_key like '%FutureEORBalance%'
    group by all
),

int_fee_balance_transactions as (
    select
        fee_balance_transaction_id,
        type,
        amount
    from {{ ref('int_fee_balance_transactions') }}
    where
        type in (
            'PREPAID_BILLING_EXPIRED_CREDIT', 'PREPAID_BILLING_DEBIT', 'DEEL_CREDIT_SPENDING', 'DEEL_CREDIT_EXPIRED_CREDIT',
            'PREPAID_BILLING_FUNDING'
        )
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

int_client_balance_transactions_cumulative as ( /*calculate cumulative sum and flags (is_current_balance and is_eod_balance) */
    select
        *,
        sum(amount) over (partition by organization_id, currency order by created_at) as cumulative_sum_amount_local_currency,
        cumulative_sum_amount_local_currency * div0(amount_usd, amount) as cumulative_sum_amount_usd,
        case
            when type in ('EOR_FUNDING_PAY_IN', 'EOR_FUNDING_PAY_OUT') then 'eor_early_invoicing'
            else 'general_funds'
        end as balance_type,
        sum(case when balance_type = 'general_funds' then amount else 0 end)
            over (partition by organization_id, currency order by created_at)
            as general_funds_local_currency,
        general_funds_local_currency * div0(amount_usd, amount) as general_funds_usd,
        sum(case when balance_type = 'eor_early_invoicing' then amount else 0 end)
            over (partition by organization_id, currency order by created_at)
            as eor_early_invoicing_funds_local_currency,
        eor_early_invoicing_funds_local_currency * div0(amount_usd, amount) as eor_early_invoicing_funds_usd,
        row_number() over (partition by organization_id, currency order by created_at desc) = 1 as is_current_balance,
        row_number()
            over (
                partition by organization_id, currency, created_at::date
                order by
                    created_at desc,
                    amount desc
            )
        = 1 as is_eod_balance
    from int_client_balance_transactions
),

client_balance_transactions_joined as ( /*join int_client_balance_transactions with all models*/
    select
        cb.client_balance_transaction_id,
        cb.organization_id,
        cb.item_id,
        cb.adjusted_item_id,
        cb.payments_transaction_id,
        cb.client_balance_transaction_oid,
        cb.idempotency_key,
        cb.currency,
        cb.type,
        case
            when cb.adjusted_type in ('EOR_FUNDING_PAY_OUT') and cs.invoice_id is not null then 'EOR_FUNDING_PAY_OUT_REFUND'
            when cb.type = 'MANUAL_ADJUSTMENT' and cb.item_id = -101 then 'REFUND_OFF_PLATFORM_DEPOSIT'
            when cb.type = 'MANUAL_ADJUSTMENT' and cb.item_id = -102 then 'REFUND_OFF_PLATFORM_TAX_CN'
            when cb.type = 'MANUAL_ADJUSTMENT' and cb.item_id = -110 and io.client_balance_transaction_id is not null
                then 'INTER_ORG_GB_TRANSFER'
            when
                cb.type in ('MANUAL_ADJUSTMENT', 'EOR_FUNDING_PAY_OUT')
                and coalesce(cb_funding.client_balance_transaction_id, cb_funding_reverse.client_balance_transaction_id) is not null
                then 'EORB_GB_TRANSFER'
            when cb.adjusted_type = 'MANUAL_ADJUSTMENT' and coalesce(fbta.fee_balance_transaction_id, fbtb.fee_balance_transaction_id) is not null
                then 'DBC_FUNDING_GB_TRANSFER'
            when
                cb.adjusted_type = 'MANUAL_ADJUSTMENT'
                and ((itt.direction = 'INCOMING' and cb.amount > 0) or (itt.direction = 'OUTGOING' and cb.amount < 0))
                and itr.reconciliation_id is not null and itr.deel_platform_type is null and itr.return_id is null
                then 'EXPLAINED_TMS_TRANSACTION'
            else cb.adjusted_type
        end as adjusted_type,
        cb.amount,
        cb.amount_usd,
        cb.cumulative_sum_amount_local_currency,
        cb.cumulative_sum_amount_usd,
        cb.general_funds_local_currency,
        cb.general_funds_usd,
        cb.eor_early_invoicing_funds_local_currency,
        cb.eor_early_invoicing_funds_usd,
        cb.is_current_balance,
        cb.is_eod_balance,
        cb.available_at,
        cb.created_at,
        w.financial_transaction_id,
        w.initial_withdrawal_currency as withdrawal_settlement_currency,
        w.revenue_usd,
        w.revenue_lc,
        w.tms_fee_usd,
        w.extra_cost_usd,
        pa.payments_transaction_id is not null as is_payments_transaction_allocations,
        fi.invoice_id is not null as is_payin,
        ci.invoice_id is not null or coalesce(ci.type = 'EOR_FUNDING_STATEMENT', false) as is_child_invoice,
        w.financial_transaction_id is not null as is_tms_withdrawal,
        fmr.invoice_id is not null as is_refund_invoice,
        cs.invoice_id is not null as is_credit_note,
        coalesce(tr.count_adjusted_type > 1, false) as is_netting_payment,
        coalesce(fbta.fee_balance_transaction_id, fbtb.fee_balance_transaction_id) is not null as is_fee_balance_transaction,
        itr.reconciliation_id is not null
        and ((itt.direction = 'INCOMING' and cb.amount > 0) or (itt.direction = 'OUTGOING' and cb.amount < 0)) as is_paired_with_explained_tms,
        io.client_balance_transaction_id is not null as is_paired_with_inter_org_cbt,
        cb_funding.client_balance_transaction_id is not null
        or cb_funding_reverse.client_balance_transaction_id is not null as is_paired_with_funding_cbt,
        ci.amount as child_invoice_amount_lc,
        ci.amount_usd as child_invoice_amount_usd,
        w.amount_diff as tms_withdrawal_amount_diff,
        cs.amount as credit_statement_amount_lc,
        cs.amount_usd as credit_statement_amount_usd,
        tr.transactions_netting_amount_diff_lc,
        tr.transactions_netting_amount_diff_usd,
        coalesce(fbta.amount, fbtb.amount) as fee_balance_transaction_amount,
        itt.amount as explained_tms_amount_lc,
        itt.usd_amount as explained_tms_amount_usd,
        coalesce(cb_funding.amount, cb_funding_reverse.amount, io.amount) as cbt_reconciliation_amount_lc,
        coalesce(cb_funding.amount_usd, cb_funding_reverse.amount_usd, io.amount_usd) as cbt_reconciliation_amount_usd,
        case
            when cb.adjusted_item_id = -100 then false
            else count(*) over (partition by cb.adjusted_type, cb.adjusted_item_id) > 1
        end as is_possible_duplicated_movement,
        cb.currency = ci.currency and is_child_invoice as is_child_invoice_currency_consistent,
        cb.currency = w.final_withdrawal_currency and is_tms_withdrawal as is_withdrawal_currency_consistent,
        cb.currency = cs.currency and is_credit_note as is_credit_note_currency_consistent,
        cb.currency = tr.currency and is_netting_payment as is_cbt_netting_currency_consistent,
        cb.currency = 'USD' and is_fee_balance_transaction as is_fee_bt_currency_consistent,
        cb.currency = itt.currency and is_paired_with_explained_tms as is_explained_tms_currency_consistent,
        cb.currency = io.currency and is_paired_with_inter_org_cbt as is_inter_org_cbt_currency_consistent,
        cb.currency = coalesce(cb_funding.currency, cb_funding_reverse.currency) and is_paired_with_funding_cbt as is_funding_cbt_currency_consistent
    from int_client_balance_transactions_cumulative as cb
        left join int_invoice_payments_allocation as pa
            on
                cb.adjusted_item_id = pa.payments_transaction_id
                and cb.adjusted_type = 'BALANCE_TRANSFER'

        left join int_fintech_parent_invoices as fi
            on
                cb.adjusted_item_id = fi.invoice_id
                and cb.adjusted_type in ('OVERPAYMENT', 'PAYMENT', 'EOR_FUNDING_PAY_OUT')

        left join credit_notes__credit_statement as cs
            on
                cb.adjusted_item_id = cs.invoice_id
                and cb.adjusted_type in ('EOR_FUNDING_PAY_OUT')
                and fi.invoice_id is null /* will try to join with credit notes if the join with the payment statement didn't work */

        left join int_fintech_child_invoices as ci
            on
                cb.adjusted_item_id = ci.invoice_id
                and cb.adjusted_type in ('EOR_FUNDING_PAY_IN', 'ONE_OFF_FUNDING', 'EOR_FUNDING_TO_GB_TRANSFER')

        left join base_client_withdrawals as w
            on
                cb.adjusted_item_id = w.withdrawal_id
                and cb.adjusted_type in ('WITHDRAWAL')

        left join int_fintech_refund_payin as fmr
            on
                cb.adjusted_item_id = fmr.invoice_id
                and cb.adjusted_type in ('REFUND', 'DEPOSIT_REFUND', 'MANUAL_ADJUSTMENT')

        left join int_client_balance_transactions_netting as tr
            on
                cb.adjusted_item_id = tr.adjusted_item_id
                and cb.adjusted_type in ('EOR_FUNDING_PAY_IN_NETTING', 'EOR_FUNDING_PAY_OUT_NETTING')

        left join int_fee_balance_transactions as fbta
            on
                cb.adjusted_item_id = fbta.fee_balance_transaction_id
                and cb.adjusted_type in ('MANUAL_ADJUSTMENT')
                and cb.amount > 0
                and fbta.type in ('PREPAID_BILLING_EXPIRED_CREDIT', 'PREPAID_BILLING_DEBIT', 'DEEL_CREDIT_SPENDING', 'DEEL_CREDIT_EXPIRED_CREDIT')

        left join int_fee_balance_transactions as fbtb
            on
                cb.adjusted_item_id = fbtb.fee_balance_transaction_id
                and cb.adjusted_type in ('MANUAL_ADJUSTMENT')
                and cb.amount < 0
                and fbtb.type = 'PREPAID_BILLING_FUNDING'

        left join int_client_balance_transactions_cumulative as cb_funding
            on
                cb.client_balance_transaction_id - cb_funding.client_balance_transaction_id = 1
                and cb.adjusted_type in ('MANUAL_ADJUSTMENT', 'EOR_FUNDING_PAY_IN')
                and cb_funding.adjusted_type in ('MANUAL_ADJUSTMENT', 'EOR_FUNDING_PAY_OUT')
                and cb.adjusted_type <> cb_funding.adjusted_type
                and cb.item_id = cb_funding.item_id
                and cb.item_id = -103
                and cb.organization_id = cb_funding.organization_id
                and cb.created_at::date = cb_funding.created_at::date

        left join int_client_balance_transactions_cumulative as cb_funding_reverse
            on
                cb_funding_reverse.client_balance_transaction_id - cb.client_balance_transaction_id = 1
                and cb_funding_reverse.adjusted_type in ('MANUAL_ADJUSTMENT', 'EOR_FUNDING_PAY_IN')
                and cb.adjusted_type in ('MANUAL_ADJUSTMENT', 'EOR_FUNDING_PAY_OUT')
                and cb.adjusted_type <> cb_funding_reverse.adjusted_type
                and cb.item_id = cb_funding_reverse.item_id
                and cb.item_id = -103
                and cb.organization_id = cb_funding_reverse.organization_id
                and cb.created_at::date = cb_funding_reverse.created_at::date

        left join int_treasury_transactions as itt
            on
                cb.item_id = itt.reconciliation_id
                and cb.adjusted_type = 'MANUAL_ADJUSTMENT'

        left join int_treasury_reconciliations as itr
            on
                cb.item_id = itr.reconciliation_id
                and cb.adjusted_type = 'MANUAL_ADJUSTMENT'
                and itr.type = 'Third Party'
                and itr.deel_platform_type is null
                and itr.return_id is null

        left join int_client_balance_transactions_cumulative as io
            on
                abs(cb.client_balance_transaction_id - io.client_balance_transaction_id) = 1
                and cb.adjusted_type = 'MANUAL_ADJUSTMENT'
                and cb.item_id = io.item_id
                and cb.item_id = -110
),

client_balance_transactions_enriched as (
    select
        cb.*,
        iff(cb.currency in ('USD', 'USDC'), 1, conversion.fx_rate)::numeric(38, 8) as conversion_rate
    from client_balance_transactions_joined as cb
        left join conversion
            on
                cb.currency = conversion.to_currency
                and cb.created_at::date = conversion.conversion_date
),

client_balance_transactions_final as (
    select
        *,
        is_payments_transaction_allocations
        or is_payin
        or is_tms_withdrawal
        or is_refund_invoice
        or is_child_invoice
        or is_credit_note
        or is_netting_payment
        or is_fee_balance_transaction
        or is_paired_with_explained_tms
        or adjusted_type in ('REFUND_OFF_PLATFORM_DEPOSIT', 'REFUND_OFF_PLATFORM_TAX_CN') as is_paired_outside,
        case
            when adjusted_type = 'DBC_FUNDING_GB_TRANSFER' then 'dbc_balance'
            when adjusted_type in ('REFUND_OFF_PLATFORM_DEPOSIT', 'REFUND_OFF_PLATFORM_TAX_CN') then 'not_applicable'
            when adjusted_type in ('EORB_GB_TRANSFER', 'INTER_ORG_GB_TRANSFER') and is_paired_outside = false
                then 'client_balance_transactions_reconciliation'
            when adjusted_type in ('BALANCE_TRANSFER') then 'payments_transaction_allocations'
            when adjusted_type in ('EOR_FUNDING_PAY_OUT_REFUND') then 'dim_credit_notes'
            when adjusted_type in ('OVERPAYMENT', 'PAYMENT', 'EOR_FUNDING_PAY_OUT') then 'fintech__margin_payin'
            when adjusted_type in ('WITHDRAWAL') then 'tms_withdrawals'
            when adjusted_type in ('REFUND', 'DEPOSIT_REFUND', 'MANUAL_ADJUSTMENT') then 'fintech_margin_refund_payin'
            when adjusted_type in ('EOR_FUNDING_PAY_IN', 'ONE_OFF_FUNDING', 'EOR_FUNDING_TO_GB_TRANSFER') then 'fintech_child_invoices'
            when adjusted_type in ('EOR_FUNDING_PAY_IN_NETTING', 'EOR_FUNDING_PAY_OUT_NETTING') then 'client_balance_netting'
            when adjusted_type in ('EXPLAINED_TMS_TRANSACTION') then 'fact_treasury_transactions'
        end as join_type,
        is_paired_outside
        or is_paired_with_funding_cbt
        or is_paired_with_inter_org_cbt as is_paired,

        is_child_invoice_currency_consistent
        or is_withdrawal_currency_consistent
        or is_credit_note_currency_consistent
        or is_cbt_netting_currency_consistent
        or is_fee_bt_currency_consistent
        or is_explained_tms_currency_consistent
        or is_funding_cbt_currency_consistent
        or is_inter_org_cbt_currency_consistent as is_currency_consistent,

        case
        /* only calculate the amount_diff for TMS; the other models already have a formula to calculate the amount diff */
            when is_currency_consistent = false then null
            when
                is_paired
                and join_type in ('payments_transaction_allocations', 'fintech__margin_payin', 'fintech_margin_refund_payin', 'not_applicable')
                then 0
            when join_type = 'fintech_child_invoices' then abs(amount) - abs(child_invoice_amount_lc)
            when join_type = 'tms_withdrawals' then tms_withdrawal_amount_diff
            when join_type = 'dim_credit_notes' then abs(amount) - abs(credit_statement_amount_lc)
            when join_type = 'client_balance_netting' then transactions_netting_amount_diff_lc
            when join_type = 'dbc_balance' then abs(amount + fee_balance_transaction_amount * conversion_rate)
            when join_type = 'client_balance_transactions_reconciliation' then abs(amount + cbt_reconciliation_amount_lc)
            when join_type = 'fact_treasury_transactions' then abs(amount) - abs(explained_tms_amount_lc)
        end as amount_diff_lc,
        case
            when is_currency_consistent then round(amount_diff_lc / conversion_rate, 2)
            when
                is_paired
                and join_type in ('payments_transaction_allocations', 'fintech__margin_payin', 'fintech_margin_refund_payin', 'not_applicable')
                then 0
            when join_type = 'fintech_child_invoices' then abs(amount_usd) - abs(child_invoice_amount_usd)
            when join_type = 'tms_withdrawals' then round(tms_withdrawal_amount_diff / conversion_rate, 2)
            when join_type = 'dim_credit_notes' then abs(amount_usd) - abs(credit_statement_amount_usd)
            when join_type = 'client_balance_netting' then transactions_netting_amount_diff_usd
            when join_type = 'dbc_balance' then abs(amount_usd + fee_balance_transaction_amount)
            when join_type = 'client_balance_transactions_reconciliation' then abs(amount_usd + cbt_reconciliation_amount_usd)
            when join_type = 'fact_treasury_transactions' then abs(amount_usd) - abs(explained_tms_amount_usd)
        end as amount_diff_usd,
        coalesce(abs(amount_diff_usd) < 1, false) as is_amount_consistent_usd
    from client_balance_transactions_enriched
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['client_balance_transaction_id' , 'financial_transaction_id']) }}
            as unique_key,
        client_balance_transaction_id,
        organization_id,
        item_id,
        adjusted_item_id,
        client_balance_transaction_oid,
        idempotency_key,
        payments_transaction_id,
        financial_transaction_id,
        -- Strings
        currency,
        type,
        adjusted_type,
        join_type,
        withdrawal_settlement_currency,
        -- Numerics
        amount,
        amount_usd,
        revenue_lc,
        revenue_usd,
        tms_fee_usd,
        extra_cost_usd,
        cumulative_sum_amount_local_currency,
        cumulative_sum_amount_usd,
        general_funds_local_currency,
        general_funds_usd,
        eor_early_invoicing_funds_local_currency,
        eor_early_invoicing_funds_usd,
        round(amount_diff_lc, 2) as amount_diff_lc,
        round(amount_diff_usd, 2) as amount_diff_usd,
        -- Booleans
        is_current_balance,
        is_eod_balance,
        is_paired,
        is_currency_consistent,
        is_amount_consistent_usd,
        is_possible_duplicated_movement,
        -- Dates

        -- Timestamps
        available_at,
        created_at
        -- Semi-structured data
    from client_balance_transactions_final
)

select *
from final
