-- int_netsuite_reconciliation_contractor_payins

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with load_netsuite as ( /* ns transactions */
    select *
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('132001', '132000')
        and reversal_date is null
),

int_transactions as (
    select *
    from {{ ref('int_transactions') }}
),

int_contractor_withdrawals_fintech_margin as (
    select *
    from {{ ref('int_contractor_withdrawals_fintech_margin') }}
),

load_netsuite_fx_reevaluation as (
    select *
    from {{ ref('int_netsuite_fx_reevaluation') }}
    where
        account_number in ('132001', '132000')
        and reversal_date is null
),

netsuite_by_invoice as ( /* ns group by invoice_id */
    select
        invoice_id as ns_invoice_id,
        profile_id as ns_profile_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where
        invoice_id is not null
        and (
            external_id_prefix in ('INVOICE_PAID_TO_CONTRACTOR', 'INVOICE_PAID_TO_INTERNAL_CONTRACTOR', 'INVOICE_PAID_TO_VENDOR')
            or external_id_prefix is null
        )
    group by all
),

netsuite_payin_invoice_by_transaction_before_2023 as ( /* ns group by transaction_id */
    select
        iff(external_id like 'INVOICE_PAID_TO_CONTRACTOR:%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_transaction_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where
        transaction_date <= '2023-12-31'
        and external_id like 'INVOICE_PAID_TO_CONTRACTOR:%'
    group by all
),

netsuite_by_reconciliation as ( /* ns group by reconcilation and transaction */
    select
        profile_id as ns_profile_id,
        reconciliation_id as ns_reconciliation_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where reconciliation_id is not null
    group by all
),

netsuite_by_advance as ( /* ns group by transaction id */
    select
        iff(external_id like 'ADVANCE:%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_transaction_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where external_id like 'ADVANCE:%'
    group by all
),

netsuite_by_commision_microserve_transaction as ( /* ns group by transaction id */
    select
        iff(external_id like 'INVOICE_PAID_TO_CONTRACTOR:%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_transaction_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where
        external_id like 'INVOICE_PAID_TO_CONTRACTOR:%'
        and profile_id = 27323
    group by all
),

netsuite_by_paid_to_contractor_transaction as ( /* ns group by transaction id */
    select
        iff(external_id like 'INVOICE_PAID_TO_CONTRACTOR:%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_transaction_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where
        external_id like 'INVOICE_PAID_TO_CONTRACTOR:%'
    group by all
),

netsuite_by_cross_border_refund_transaction as ( /* ns group by transaction id */
    select
        ft.transaction_id as ns_transaction_id,
        tl.external_id as ns_external_id,
        tl.profile_id as ns_profile_id,
        tl.invoice_id as ns_invoice_id,
        tl.transaction_date as ns_transaction_date,
        tl.reversal_date as ns_reversal_date,
        tl.posting_date as ns_posting_date,
        tl.is_ns_automated_creation as ns_is_ns_automated_creation,
        sum(tl.lc_amount) as ns_amount_lc,
        round(sum(tl.usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(tl.journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(tl.transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(tl.currency), ',') as ns_currency,
        array_to_string(array_agg(tl.created_by_email), ',') as ns_created_by_email,
        tl.account_number as ns_account_number

    from load_netsuite as tl
        left join int_contractor_withdrawals_fintech_margin as wfm
            on tl.external_id = concat(wfm.withdrawal_id, 'manualup')
        left join int_transactions as ft
            on wfm.transaction_id = regexp_substr(ft.item_id, '\\d+')
    where
        tl.transaction_date is not null
        and ft.item_id ilike '%cross_border_refund%'
    group by all
),

load_contractor_balances as (
    select
        cb.transaction_id,
        cb.profile_id,
        cb.contract_id,
        cb.transaction_currency,
        cb.amount_usd,
        cb.amount_local_currency,
        cb.transaction_subtype,
        cb.contract_contractor_type,
        cb.paid_at,
        cb.accounting_transaction_at,
        date_trunc('day', cb.paid_at) as paid_date,
        cb.is_subledger_transaction,
        cb.is_contractor_blocked,
        ci.invoice_id,
        ci.paid_at as invoice_paid_at,
        date_trunc('day', ci.paid_at) as invoice_paid_date

    from {{ ref('int_contractor_balances') }} as cb
        left join {{ ref('int_fintech_child_invoices') }} as ci
            on cb.transaction_id = ci.contractor_tx_id
    where cb.transaction_type = 'pay_in'
),

unique_contractor_profile as (
    select distinct profile_id
    from load_contractor_balances
),

contractor_balances_funding_transaction as (
    select
        b.*,
        ft.reconciliation_id as tms_reconciliation_id,
        ft.transaction_created_at as tms_transaction_date

    from load_contractor_balances as b
        left join {{ ref('int_reconciliation_funding_transaction') }} as ft
            on b.transaction_id = ft.transaction_id
    where b.transaction_subtype = 'pay_in funding transaction'
),

payin_invoice as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        ns.ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        ns.ns_account_number,

        -- Strings
        'payin_invoice' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        ns.ns_is_ns_automated_creation,
        coalesce(b.profile_id = ns.ns_profile_id, false) as has_same_profile_id,
        null as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_invoice as ns
            on b.invoice_id = ns.ns_invoice_id
    where
        b.transaction_subtype = 'pay_in invoice'
        and (b.invoice_paid_at >= '2023-01-01' or (b.invoice_paid_at < '2023-01-01' and ns.ns_invoice_id is not null))
),

payin_invoice_reconciled_by_transaction as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        ns.ns_account_number,

        -- Strings
        'payin_invoice_reconciled_by_transaction' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        ns.ns_is_ns_automated_creation,
        coalesce(b.profile_id = ns.ns_profile_id, false) as has_same_profile_id,
        null as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join payin_invoice as p on b.invoice_id = p.invoice_id
        left join netsuite_payin_invoice_by_transaction_before_2023 as ns
            on b.transaction_id = ns.ns_transaction_id
    where
        b.transaction_subtype = 'pay_in invoice'
        and p.invoice_id is null -- Gets only records that we didn't reconcilied by invoice_id.
),

pay_in_commission_microverse as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        ns.ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        ns.ns_account_number,

        -- Strings
        'pay_in_commission_microverse' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        ns.ns_is_ns_automated_creation,
        coalesce(b.profile_id = ns.ns_profile_id, false) as has_same_profile_id,
        null as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_commision_microserve_transaction as ns
            on b.transaction_id = ns.ns_transaction_id
    where
        b.transaction_subtype = 'pay_in commission microverse'
),

payin_deel_advance as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        ns.ns_account_number,

        -- Strings
        'payin_deel_advance' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        ns.ns_is_ns_automated_creation,
        coalesce(b.profile_id = ns.ns_profile_id, false) as has_same_profile_id,
        null as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_advance as ns
            on b.transaction_id = ns.ns_transaction_id
    where b.transaction_subtype = 'pay_in deel advance'
),

payin_funding_transaction as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        b.tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        coalesce(nsa.ns_journal_entry_id, ns.ns_journal_entry_id) as ns_journal_entry_id,
        coalesce(nsa.ns_profile_id, ns.ns_profile_id) as ns_profile_id,
        nsa.ns_transaction_id as ns_transaction_id,
        null as ns_transaction_line_id,
        nsa.ns_external_id,
        coalesce(nsa.ns_list_transaction_id, ns.ns_list_transaction_id) as ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        ns.ns_account_number,

        -- Strings
        'payin_funding_transaction' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        coalesce(nsa.ns_currency, ns.ns_currency) as ns_currency,
        coalesce(nsa.ns_created_by_email, ns.ns_created_by_email) as ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        coalesce(nsa.ns_amount_lc, ns.ns_amount_lc) as ns_amount_lc,
        coalesce(nsa.ns_amount_usd, ns.ns_amount_usd) as ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) - coalesce(nsa.ns_amount_lc, ns.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) - coalesce(nsa.ns_amount_usd, ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        coalesce(nsa.ns_is_ns_automated_creation, ns.ns_is_ns_automated_creation) as ns_is_ns_automated_creation,
        coalesce(b.profile_id = coalesce(nsa.ns_profile_id, ns.ns_profile_id), false) as has_same_profile_id,
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        case
            when coalesce(nsa.ns_amount_usd, ns.ns_amount_usd) is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        coalesce(nsa.ns_transaction_date, ns.ns_transaction_date) as ns_transaction_date,
        coalesce(nsa.ns_posting_date, ns.ns_posting_date) as ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        b.tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

    from contractor_balances_funding_transaction as b
        left join netsuite_by_reconciliation as ns
            on b.tms_reconciliation_id = ns.ns_reconciliation_id
        left join netsuite_by_advance as nsa
            on b.transaction_id = nsa.ns_transaction_id
),

payin_null_subtype as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        ns.ns_transaction_id,
        null as ns_transaction_line_id,
        ns.ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        ns.ns_account_number,

        -- Strings

        'payin_null_subtype' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        coalesce(ns.ns_is_ns_automated_creation, false) as ns_is_ns_automated_creation,
        false as has_same_profile_id,
        null as is_tms_reconciled,
        false as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_paid_to_contractor_transaction as ns /* matches only a small portion of these transactions */
            on b.transaction_id = ns.ns_transaction_id
    where b.transaction_subtype is null
),

lc_pair_advance_in as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        null as ns_account_number,

        -- Strings

        'lc_pair_advance_in' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        null as ns_currency,
        null as ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        null as ns_amount_lc,
        null as ns_amount_usd,
        b.amount_local_currency as diff_lc,
        b.amount_usd as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        false as ns_is_ns_automated_creation,
        false as has_same_profile_id,
        null as is_tms_reconciled,
        false as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where
        b.transaction_subtype = 'lc_pair advance_in'
),

pay_in_refund_to_contractor as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        null as ns_account_number,

        -- Strings

        'pay_in_refund_to_contractor' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        null as ns_currency,
        null as ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        null as ns_amount_lc,
        null as ns_amount_usd,
        b.amount_local_currency as diff_lc,
        b.amount_usd as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        false as ns_is_ns_automated_creation,
        false as has_same_profile_id,
        null as is_tms_reconciled,
        false as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where b.transaction_subtype = 'pay_in refund to contractor'
),

pay_in_alviere_migration as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        null as ns_account_number,

        -- Strings

        'pay_in_alviere_migration' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        null as ns_currency,
        null as ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        null as ns_amount_lc,
        null as ns_amount_usd,
        b.amount_local_currency as diff_lc,
        b.amount_usd as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        false as ns_is_ns_automated_creation,
        false as has_same_profile_id,
        null as is_tms_reconciled,
        false as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where b.transaction_subtype = 'pay_in alviere migration'
),

pay_in_cross_border_refund as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        nt.ns_journal_entry_id,
        nt.ns_profile_id,
        nt.ns_transaction_id,
        null as ns_transaction_line_id,
        nt.ns_external_id,
        nt.ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        nt.ns_account_number,

        -- Strings

        'pay_in_cross_border_refund' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        nt.ns_currency,
        nt.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        nt.ns_amount_lc,
        nt.ns_amount_usd,
        round(coalesce(b.amount_local_currency, 0) + coalesce(nt.ns_amount_lc, 0), 2) as diff_lc,
        round(coalesce(b.amount_usd, 0) + coalesce(nt.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        nt.ns_is_ns_automated_creation,
        coalesce(b.profile_id = nt.ns_profile_id, false) as has_same_profile_id,
        null as is_tms_reconciled,
        case
            when nt.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        nt.ns_transaction_date,
        nt.ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_cross_border_refund_transaction as nt
            on b.transaction_id = nt.ns_transaction_id
    where b.transaction_subtype = 'pay_in cross border refund'
),

unioned_platform as ( /* union of all logic */
    select *
    from pay_in_refund_to_contractor
    union all
    select *
    from payin_null_subtype
    union all
    select *
    from payin_invoice_reconciled_by_transaction
    union all
    select *
    from pay_in_commission_microverse
    union all
    select *
    from payin_funding_transaction
    union all
    select *
    from payin_invoice
    union all
    select *
    from payin_deel_advance
    union all
    select *
    from lc_pair_advance_in
    union all
    select *
    from pay_in_alviere_migration
    union all
    select *
    from pay_in_cross_border_refund
),

payin_transaction_not_implemented as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        null as ns_account_number,

        -- Strings

        'payin_transaction_not_implemented' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        null as ns_currency,
        null as ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        null as ns_amount_lc,
        null as ns_amount_usd,
        b.amount_local_currency as diff_lc,
        b.amount_usd as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        false as ns_is_ns_automated_creation,
        false as has_same_profile_id,
        null as is_tms_reconciled,
        false as is_amount_consistent,
        null as is_valid_child_invoice,
        b.is_subledger_transaction,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.invoice_paid_date,
        b.paid_date,
        b.accounting_transaction_at::date as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join unioned_platform as p on b.transaction_id = p.transaction_id
    where p.transaction_id is null
),

netsuite_transaction_in_platform as (
    select f.value::string as ns_transaction_id

    from unioned_platform as u,
        lateral flatten(input => split(u.ns_list_transaction_id, ',')) as f
),

transaction_netsuite_only as (
    select
    -- IDs
        null as transaction_id,
        null as profile_id,
        null as contract_id,
        null as invoice_id,
        ns.reconciliation_id as tms_reconciliation_id,
        ns.invoice_id as ns_invoice_id,
        pfr.financial_transaction_id_payout as failed_payout_financial_transaction_id,
        pfr.financial_transaction_id_return as return_financial_transaction_id,
        ns.journal_entry_id as ns_journal_entry_id,
        ns.profile_id as ns_profile_id,
        ns.transaction_id as ns_transaction_id,
        ns.unique_key as ns_transaction_line_id,
        ns.external_id as ns_external_id,
        ns.transaction_id::varchar as ns_list_transaction_id,
        iff(ns.external_id like 'ADVANCE%', regexp_substr(ns.external_id, '[0-9]+')::int, null) as ns_advance_id,
        iff(ns.external_id like 'INVOICE_PAID_TO_CONTRACTOR%', regexp_substr(ns.external_id, '[0-9]+')::int, null)
            as ns_invoice_paid_to_contractor_id,
        ns.account_number as ns_account_number,

        -- Strings
        'netsuite_only' as source,
        null as transaction_currency,
        null as contract_contractor_type,
        ns.currency as ns_currency,
        ns.created_by_email as ns_created_by_email,

        -- Numerics
        null as amount_lc,
        null as amount_usd,
        ns.lc_amount as ns_amount_lc,
        ns.usd_amount as ns_amount_usd,
        -ns.lc_amount as diff_lc,
        -ns.usd_amount as diff_usd,

        -- Booleans
        null as is_contractor_blocked,
        ns.is_ns_automated_creation as ns_is_ns_automated_creation,
        null as has_same_profile_id,
        null as is_tms_reconciled,
        null as is_amount_consistent,
        iff(i.invoice_id is not null, true, false) as is_valid_child_invoice,
        null as is_subledger_transaction,

        -- Dates
        ns.transaction_date as ns_transaction_date,
        ns.posting_date as ns_posting_date,
        ns.reversal_date as ns_reversal_date,
        null as invoice_paid_date,
        null as paid_date,
        null as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        null as invoice_paid_at,
        null as paid_at

        -- Semi-structured data

    from load_netsuite as ns
        left join netsuite_transaction_in_platform as t on ns.transaction_id = t.ns_transaction_id
        left join {{ ref('int_child_invoices') }} as i
            on
                ns.invoice_id = i.invoice_id
        left join {{ ref('int_fintech_payout_failed_and_returned') }} as pfr
            on
                ns.reconciliation_id = pfr.reconciliation_id_return
    where
        t.ns_transaction_id is null
        and ns.usd_amount > 0
),

netsuite_only_fx_reevaluation as (
    select
        -- IDs
        null as transaction_id,
        null as profile_id,
        null as contract_id,
        null as invoice_id,
        null as tms_reconciliation_id,
        null as ns_invoice_id,
        null as failed_payout_financial_transaction_id,
        null as return_financial_transaction_id,
        journal_entry_id::varchar as ns_journal_entry_id,
        profile_id::varchar as ns_profile_id,
        transaction_id::varchar as ns_transaction_id,
        transaction_line_id as ns_transaction_line_id,
        null as ns_external_id,
        ns_transaction_id::varchar as ns_list_transaction_id,
        null as ns_advance_id,
        null as ns_invoice_paid_to_contractor_id,
        account_number as ns_account_number,

        -- Strings
        'netsuite_only_fx_reevaluation' as source,
        null as transaction_currency,
        null as contract_contractor_type,
        transaction_currency as ns_currency,
        null as ns_created_by_email,

        -- Numerics
        null as amount_lc,
        null as amount_usd,
        null as ns_amount_lc,
        usd_amount as ns_amount_usd,
        null as diff_lc,
        -usd_amount as diff_usd,

        -- Booleans
        null as is_contractor_blocked,
        true as ns_is_ns_automated_creation,
        null as has_same_profile_id,
        null as is_tms_reconciled,
        null as is_amount_consistent,
        null as is_valid_child_invoice,
        null as is_subledger_transaction,

        -- Dates
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        null as ns_reversal_date,
        null as invoice_paid_date,
        null as paid_date,
        null as platform_date,
        null as tms_transaction_date,

        -- Timestamps
        null as invoice_paid_at,
        null as paid_at

        -- Semi-structured data

    from load_netsuite_fx_reevaluation
    where usd_amount > 0
),

unioned_platform_and_netsuite as (
    select *
    from netsuite_only_fx_reevaluation
    union all
    select *
    from payin_transaction_not_implemented
    union all
    select *
    from unioned_platform
    union all
    select *
    from transaction_netsuite_only
),

joined_platform_profile_id as (
    select
        u.*,
        iff(p.profile_id is not null, true, false) as is_netsuite_profile_in_contractor_balance

    from unioned_platform_and_netsuite as u
        left join unique_contractor_profile as p on u.ns_profile_id = p.profile_id
),

date_match as (
    select
        coalesce(ns_transaction_date::date = platform_date::date, false) as is_date_match,
        *

    from joined_platform_profile_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id',
                                            'invoice_id',
                                            'tms_reconciliation_id',
                                            'failed_payout_financial_transaction_id',
                                            'return_financial_transaction_id',
                                            'ns_transaction_line_id',
                                            'ns_journal_entry_id',
                                            'ns_transaction_id']) }} as unique_key,
        transaction_id,
        profile_id,
        contract_id,
        invoice_id,
        tms_reconciliation_id,
        ns_invoice_id,
        failed_payout_financial_transaction_id,
        return_financial_transaction_id,
        ns_journal_entry_id,
        ns_profile_id,
        ns_transaction_id,
        ns_transaction_line_id,
        ns_external_id,
        ns_list_transaction_id,
        ns_advance_id,
        ns_invoice_paid_to_contractor_id,
        ns_account_number,

        -- Strings
        source,
        transaction_currency,
        contract_contractor_type,
        ns_currency,
        ns_created_by_email,
        case
            when source = 'payin_funding_transaction' and is_tms_reconciled = false then 'Case 01: Not TMS Reconciled'
            when ns_journal_entry_id is null
                then
                    case
                        when profile_id = 156661 then 'Case 02.00: Missing in NS (profile_id: 156661)'
                        when is_subledger_transaction = true then 'Case 02.99: Missing in NS (others) | is_subledger = TRUE'
                        else 'Case 02.01: Missing in NS (others)'
                    end
            when transaction_currency = ns_currency
                then -- Compares USD & LC amount
                    case
                    -- LC Amount not matching
                        when
                            abs(diff_lc) > 10 and has_same_profile_id = true
                            then 'Case 03: LC Amount Not Matching | Currency matching | Same profile'
                        when
                            abs(diff_lc) > 10 and has_same_profile_id = false
                            then 'Case 04: LC Amount Not Matching | Currency matching | Not matching profile'
                        -- LC Amount Matching - USD Amount Not Matching
                        when
                            abs(diff_usd) > 10 and has_same_profile_id = true
                            then 'Case 05: LC Amount Matching & USD Amount Not Matching | Currency matching | Same profile'
                        when
                            abs(diff_usd) > 10 and has_same_profile_id = false
                            then 'Case 06: LC Amount Matching & USD Amount Not Matching | Currency matching | Not matching profile'
                        -- LC Amount Matching - USD Matching
                        when has_same_profile_id = true
                            then
                                case
                                    when is_subledger_transaction = true
                                        then
                                            'Case 07.99: LC Amount Matching & USD Amount Matching'
                                            || ' | Currency matching | Same profile | is_subledger = TRUE'
                                    else 'Case 07.00: LC Amount Matching & USD Amount Matching | Currency matching | Same profile'
                                end
                        when
                            has_same_profile_id = false
                            then 'Case 08: LC Amount Matching & USD Amount Matching | Currency matching | Not matching profile'
                    end
            when transaction_currency != ns_currency
                then -- Compares only USD amount
                    case
                    -- USD Amount Not Matching
                        when
                            abs(diff_usd) > 10 and has_same_profile_id = true
                            then 'Case 09: USD Amount Not Matching | Currency not matching | Same profile'
                        when
                            abs(diff_usd) > 10 and has_same_profile_id = false
                            then 'Case 10: USD Amount Not Matching | Currency not matching | Not matching profile'
                        -- USD Amount matching
                        when has_same_profile_id = true then 'Case 11: USD Amount Matching | Currency not matching | Same profile'
                        when has_same_profile_id = false then 'Case 12: USD Amount Matching | Currency not matching | Not matching profile'
                    end
            when source = 'netsuite_only' and return_financial_transaction_id is not null then 'Case 15: Failed withdrawal match'
            when source = 'netsuite_only' and is_netsuite_profile_in_contractor_balance = false
                then
                    case
                        when ns_is_ns_automated_creation = false then 'Case 16.00: Netsuite profile_id not in contractor balance (manual upload)'
                        when ns_profile_id = 94040 then 'Case 16.01: Netsuite profile_id not in contractor balance (shield profile)'
                        when
                            ns_external_id like 'INVOICE_PAID_TO_CONTRACTOR:%' and ns_invoice_id is null
                            then 'Case 16.01: Netsuite profile_id not in contractor balance (invoice_id missing)'
                        else 'Case 16.02: Netsuite profile_id not in contractor balance (others)'
                    end
            when
                source = 'netsuite_only' and ns_external_id like 'INVOICE_PAID_TO_CONTRACTOR:%' and ns_invoice_id is null
                then 'Case 30: INVOICE_PAID_TO_CONTRACTOR missing invoice_id'
            when source = 'netsuite_only' and is_valid_child_invoice = false then 'Case 90: Invalid child invoice_id'
            when source = 'netsuite_only_fx_reevaluation' then 'Case 98: Automated fx reevaluation'
            else 'Case 99: other'
        end as match_case_description,

        -- Numerics
        amount_lc,
        amount_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,

        -- Booleans
        is_contractor_blocked,
        ns_is_ns_automated_creation,
        has_same_profile_id,
        is_tms_reconciled,
        is_amount_consistent,
        is_date_match,

        -- Dates
        ns_transaction_date,
        ns_posting_date,
        ns_reversal_date,
        platform_date,
        invoice_paid_date,
        paid_date,
        tms_transaction_date,

        -- Timestamps
        invoice_paid_at,
        paid_at

        -- Semi-structured data

    from date_match
)

select *
from final
