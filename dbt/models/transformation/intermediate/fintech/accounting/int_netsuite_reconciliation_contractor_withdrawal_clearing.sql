-- int_netsuite_reconciliation_contractor_withdrawal_clearing

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
  )
}}

with load_ns as (
    select *
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number = '260402' -- IC Withdrawal Clearing account
        and reversal_date is null
),

ns_enriched as (
    select
        unique_key as ns_unique_key,
        replace(link_to_inv, 'https://admin.deel.network/invoices/single/', '') as ns_link_to_inv_invoice_id,
        transaction_id as ns_transaction_id,
        usd_amount as ns_amount_usd,
        lc_amount as ns_amount_lc,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        external_id as ns_external_id,
        external_id_prefix as ns_external_id_prefix,
        external_id_suffix as ns_external_id_suffix,
        journal_entry_id as ns_journal_entry_id,
        transaction_line_memo as ns_memo,
        created_by_email as ns_created_by_email,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        *

    from load_ns
),

ns_withdrawal_request as (
    select *
    from ns_enriched
    where ns_amount_usd > 0
),

ns_withdrawal_payment as (
    select *
    from ns_enriched
    where ns_amount_usd < 0
),

load_contractor_withdrawals as (
    select
        tms_financial_transaction_id,
        withdrawal_id,
        tms_reconciliation_id,
        tms_is_reconciled,
        final_withdrawal_amount_usd,
        final_withdrawal_amount,
        tms_transaction_date

    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
),

load_reconciliation_withdrawals as (
    select
        financial_transaction_id,
        withdrawal_id,
        reconciliation_id,
        is_reconciled,
        usd_amount,
        amount,
        created_at

    from {{ ref('int_reconciliation_withdrawals') }}
    where
        direction = 'OUTGOING'
        and is_processed = false
),

platform_withdrawal_request as (
    select
        p.tms_financial_transaction_id as platform_financial_transaction_id,
        p.withdrawal_id as platform_withdrawal_id,
        p.tms_reconciliation_id as platform_reconciliation_id,
        p.tms_is_reconciled,
        'withdrawal_request' as source,
        p.final_withdrawal_amount_usd as platform_amount_usd,
        p.final_withdrawal_amount as platform_amount_lc,
        p.tms_transaction_date as platform_at,
        p.tms_transaction_date::date as platform_date

    from load_contractor_withdrawals as p
),

platform_withdrawal_failed as (
    select
        p.financial_transaction_id as platform_financial_transaction_id,
        p.withdrawal_id as platform_withdrawal_id,
        p.reconciliation_id as platform_reconciliation_id,
        p.is_reconciled as tms_is_reconciled,
        'withdrawal_request_failed' as source,
        p.usd_amount as platform_amount_usd,
        p.amount as platform_amount_lc,
        p.created_at as platform_at,
        p.created_at::date as platform_date

    from load_reconciliation_withdrawals as p
),

platform_withdrawal_payment as (
    select
        p.tms_financial_transaction_id as platform_financial_transaction_id,
        p.withdrawal_id as platform_withdrawal_id,
        p.tms_reconciliation_id as platform_reconciliation_id,
        p.tms_is_reconciled,
        'withdrawal_payment' as source,
        -p.final_withdrawal_amount_usd as platform_amount_usd,
        -p.final_withdrawal_amount as platform_amount_lc,
        p.tms_transaction_date as platform_at,
        p.tms_transaction_date::date as platform_date

    from load_contractor_withdrawals as p
),

platform_withdrawal_payment_failed as (
    select
        p.financial_transaction_id as platform_financial_transaction_id,
        p.withdrawal_id as platform_withdrawal_id,
        p.reconciliation_id as platform_reconciliation_id,
        p.is_reconciled as tms_is_reconciled,
        'withdrawal_payment_failed' as source,
        -p.usd_amount as platform_amount_usd,
        -p.amount as platform_amount_lc,
        p.created_at as platform_at,
        p.created_at::date as platform_date

    from load_reconciliation_withdrawals as p
),

platform_request_unioned as (
    select * from platform_withdrawal_request
    union all
    select * from platform_withdrawal_failed
),

platform_payment_unioned as (
    select * from platform_withdrawal_payment
    union all
    select * from platform_withdrawal_payment_failed
),

platform_requeset_joined_netsuite as (
    select *
    from platform_request_unioned as p
        full outer join ns_withdrawal_request as ns
            on p.platform_reconciliation_id = ns.reconciliation_id
),

platform_payment_joined_netsuite as (
    select *
    from platform_payment_unioned as p
        full outer join ns_withdrawal_payment as ns
            on p.platform_reconciliation_id = ns.reconciliation_id
),

unioned as (
    select * from platform_requeset_joined_netsuite
    union all
    select * from platform_payment_joined_netsuite
),

unioned_enriched as (
    select
        round(platform_amount_usd - coalesce(ns_amount_usd, 0), 2) as diff_usd,
        abs(diff_usd) as abs_diff_usd,
        coalesce(abs(diff_usd) <= 5, false) as is_amount_consistent,
        iff(platform_date = ns_transaction_date, true, false) as is_date_consistent,
        case
            when tms_is_reconciled = false then 'Case 01: Not TMS reconciled'
            when ns_transaction_id is null then 'Case 02: Platform only'
            when platform_withdrawal_id is null
                then
                    case
                        when ns_is_ns_automated_creation = false then 'Case 02: NS only | Manual entry'
                        else 'Case 02: NS only'
                    end
            when is_amount_consistent = false then 'Case 03: USD Amount not matching'
            when is_amount_consistent = true then 'Case 04: USD amount matching'
        end as match_case_description,
        *

    from unioned
),

final as (
    select
        -- PK
        {{ dbt_utils.generate_surrogate_key(['platform_withdrawal_id', 'platform_financial_transaction_id', 'platform_reconciliation_id', 'source', 'ns_unique_key']) }}
            as unique_key,

        -- IDs
        platform_financial_transaction_id,
        platform_withdrawal_id,
        platform_reconciliation_id,
        ns_journal_entry_id,

        -- Strings
        match_case_description,
        source,
        ns_transaction_id,
        ns_link_to_inv_invoice_id,
        ns_external_id,
        ns_external_id_prefix,
        ns_external_id_suffix,
        ns_memo,
        ns_created_by_email,

        -- Numerics
        platform_amount_usd,
        platform_amount_lc,
        ns_amount_usd,
        ns_amount_lc,
        diff_usd,
        abs_diff_usd,

        -- Booleans
        tms_is_reconciled,
        is_amount_consistent,
        ns_is_ns_automated_creation,

        -- Dates
        ns_transaction_date,
        ns_posting_date,

        -- Timestamps
        platform_at

        -- Semi-structured data

    from unioned_enriched
)

select *
from final
