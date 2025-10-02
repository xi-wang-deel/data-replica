-- int_netsuite_reconciliation_contractor_withdrawals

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

int_credit_notes as (
    select distinct
        coalesce(cn1.parent_invoice_id, cn2.parent_invoice_id) as parent_invoice_id,
        cn1.invoice_id
    from {{ ref('int_credit_notes') }} as cn1
        left join {{ ref('int_credit_notes') }} as cn2
            on
                abs(cn1.invoice_id - cn2.invoice_id) <= 2
                and cn1.recipient_legal_entity_id = cn2.sender_legal_entity_id
                and cn2.parent_invoice_id is not null
    qualify row_number() over (partition by cn1.invoice_id order by coalesce(cn1.parent_invoice_id, cn2.parent_invoice_id)) = 1
),

netsuite_by_reconciliation as ( /* ns group by reconcilation and transaction */
    select
        profile_id as ns_profile_id,
        reconciliation_id as ns_reconciliation_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        boolor_agg(is_ns_automated_creation) as ns_is_ns_automated_creation,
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

netsuite_by_repayment as ( /* ns group by repayment and transaction */
    select
        iff(external_id like 'CLIENT_BALANCE_REFUND%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_repayment_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_id as ns_transaction_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        boolor_agg(is_ns_automated_creation) as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where external_id like 'CLIENT_BALANCE_REFUND:%'
    group by all
),

netsuite_by_payout_fee as ( /* ns group by early payout fee id and transaction */
    select
        iff(external_id like 'EARLY_PAYOUT_FEE%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_payout_fee_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_id as ns_transaction_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        boolor_agg(is_ns_automated_creation) as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where external_id like 'EARLY_PAYOUT_FEE:%'
    group by all
),

netsuite_by_advance_repayment as ( /* ns group by early payout fee id and transaction */
    select
        iff(external_id like 'ADVANCE_REPAYMENT%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_advance_repayment_id,
        external_id as ns_external_id,
        profile_id as ns_profile_id,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        boolor_agg(is_ns_automated_creation) as ns_is_ns_automated_creation,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id,
        array_to_string(array_agg(currency), ',') as ns_currency,
        array_to_string(array_agg(created_by_email), ',') as ns_created_by_email,
        account_number as ns_account_number

    from load_netsuite
    where external_id like 'ADVANCE_REPAYMENT:%'
    group by all
),

load_contractor_balances as (  /* contractor balances joined with withdrawals and transaction */
    select distinct
        b.*,
        m.tms_reconciliation_id,
        m.tms_transaction_date,
        iff(b.contract_id = -218, try_cast(ft.item_id as int), ft.invoice_id) as invoice_id, /* for this contract, the invoice_id is null in int_transactions */
        cn.parent_invoice_id as refund_statement_id,
        count(iff(b.transaction_subtype = 'pay_out deel advance', b.transaction_id, null))
            over (partition by b.advance_id)
            as count_transaction_per_payout_deel_advance

    from {{ ref('int_contractor_balances') }} as b
        left join {{ ref('int_contractor_withdrawals_fintech_margin') }} as m
            on b.transaction_id = m.transaction_id
        left join {{ ref('int_transactions') }} as ft
            on b.transaction_id = ft.transaction_id
        left join int_credit_notes as cn
            on iff(b.contract_id = -218, try_cast(ft.item_id as int), ft.invoice_id) = cn.invoice_id
    where b.transaction_type = 'pay_out'
),

unique_contractor_profile as (
    select distinct profile_id
    from load_contractor_balances
),

contractor_balance_deel_advance_fee_grouped as (
    select
        advance_id,
        profile_id,
        sum(amount_usd) as amount_usd,
        sum(amount_local_currency) as amount_local_currency

    from load_contractor_balances
    where transaction_subtype = 'deel advanceFee'
    group by all
),

contractor_balances_deel_advance as (
    select
        da.*,
        coalesce(da.amount_usd, 0)
        + coalesce(div0(dafe.amount_usd, da.count_transaction_per_payout_deel_advance), 0) as deel_advance_payout_and_fee_amount_usd,
        coalesce(da.amount_local_currency, 0)
        + coalesce(div0(dafe.amount_local_currency, da.count_transaction_per_payout_deel_advance), 0) as deel_advance_payout_and_fee_amount

    from load_contractor_balances as da
        left join contractor_balance_deel_advance_fee_grouped as dafe
            on da.advance_id = dafe.advance_id and da.profile_id = dafe.profile_id
    where da.transaction_subtype = 'pay_out deel advance'
),

payout_withdrawals as (  /* source: payout_withdrawals -  contractor withdrawals joined with tms */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        ns.ns_account_number,

        -- Strings
        'payout_withdrawals' as source,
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
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        iff(count(distinct b.tms_reconciliation_id) over (partition by b.transaction_id) > 1, true, false) as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_reconciliation as ns
            on b.tms_reconciliation_id = ns.ns_reconciliation_id
    where
        b.transaction_subtype in ('pay_out withdrawal', 'pay_out unretrievable withdrawal', 'pay_out withdrawal not_paid_or_cancelled')
),

payout_client_refund as ( /* source: payout_client_refund - refunds joined with netsuite by internal_org_id repayment */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        ns.ns_transaction_id,
        null as ns_transaction_line_id,
        ns.ns_external_id,
        ns.ns_list_transaction_id,
        ns.ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        ns.ns_account_number,

        -- Strings
        'payout_client_refund' as source,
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
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_repayment as ns
            on
                b.profile_id = ns.ns_profile_id
                and b.refund_statement_id = ns.ns_repayment_id
    where b.contract_id = -218
),

early_payout_revenue as ( /* source: early_payout_revenues -  */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        ns.ns_transaction_id,
        null as ns_transaction_line_id,
        ns.ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_repayment_id,
        ns.ns_payout_fee_id,
        null as ns_advance_repayment_id,
        ns.ns_account_number,

        -- Strings
        'early_payout_revenue' as source,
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
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_payout_fee as ns
            on b.profile_id = ns.ns_profile_id and b.transaction_id = ns.ns_payout_fee_id
    where b.contract_id = -204
),

deel_advance_payout_and_fee as ( /* source: deel_advance_payout_and_fee -  */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        ns.ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        ns.ns_advance_repayment_id,
        ns.ns_account_number,

        -- Strings
        'deel_advance_payout_and_fee' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.deel_advance_payout_and_fee_amount as amount_lc,
        b.deel_advance_payout_and_fee_amount_usd as amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        round(b.deel_advance_payout_and_fee_amount - coalesce(ns.ns_amount_lc, 0), 2) as diff_lc,
        round(b.deel_advance_payout_and_fee_amount_usd - coalesce(ns.ns_amount_usd, 0), 2) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        ns.ns_is_ns_automated_creation,
        coalesce(b.profile_id = ns.ns_profile_id, false) as has_same_profile_id,
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from contractor_balances_deel_advance as b
        left join netsuite_by_advance_repayment as ns
            on b.profile_id = ns.ns_profile_id and b.transaction_id = ns.ns_advance_repayment_id
),

payout_null_subtype as ( /* source: payout_null_subtype  */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        null as ns_account_number,

        -- Strings
        'payout_null_subtype' as source,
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
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where
        b.transaction_subtype is null
        and (b.contract_id not in (-204, -218) or b.contract_id is null)
),

lc_pair_advance_out as ( /* source: lc_pair_advance_out  */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        null as ns_account_number,

        -- Strings
        'lc_pair_advance_out' as source,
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
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where
        b.transaction_subtype = 'lc_pair advance_out'
),

pay_out_manual_deduction_from_contractor as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        null as ns_account_number,

        -- Strings
        'pay_out_manual_deduction_from_contractor' as source,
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
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where
        b.transaction_subtype = 'pay_out manual deduction from contractor'
),

pay_out_alviere_migration as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        null as ns_account_number,

        -- Strings
        'pay_out_alviere_migration' as source,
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
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
    where
        b.transaction_subtype = 'pay_out alviere migration'
),

pay_out_nium_card_fee as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        ns.ns_journal_entry_id,
        ns.ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        ns.ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        ns.ns_account_number,

        -- Strings
        'pay_out_nium_card_fee_recovery' as source,
        b.transaction_currency,
        b.contract_contractor_type,
        ns.ns_currency,
        ns.ns_created_by_email,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        b.amount_local_currency - coalesce(ns.ns_amount_lc, 0) as diff_lc,
        b.amount_usd - coalesce(ns.ns_amount_usd, 0) as diff_usd,

        -- Booleans
        b.is_contractor_blocked,
        ns.ns_is_ns_automated_creation,
        coalesce(b.profile_id = ns.ns_profile_id, false) as has_same_profile_id,
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        case
            when ns.ns_amount_usd is null then false
            else coalesce(abs(diff_usd) <= 15, false)
        end as is_amount_consistent,
        iff(count(distinct b.tms_reconciliation_id) over (partition by b.transaction_id) > 1, true, false) as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        ns.ns_transaction_date,
        ns.ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join {{ ref('int_treasury_reconciliations') }} as r
            on
                b.withdrawal_id = r.deel_platform_id
                and r.deel_platform_type = 'Withdrawal'
        left join netsuite_by_reconciliation as ns
            on r.reconciliation_id = ns.ns_reconciliation_id
    where
        b.transaction_subtype = 'pay_out nium card fee recovery'
),

unioned_platform as ( /* union of all logic */
    select *
    from payout_null_subtype
    union all
    select *
    from payout_withdrawals
    union all
    select *
    from payout_client_refund
    union all
    select *
    from early_payout_revenue
    union all
    select *
    from deel_advance_payout_and_fee
    union all
    select *
    from lc_pair_advance_out
    union all
    select *
    from pay_out_manual_deduction_from_contractor
    union all
    select *
    from pay_out_alviere_migration
    union all
    select *
    from pay_out_nium_card_fee
),

payout_transaction_not_implemented as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.contract_id,
        b.tms_reconciliation_id,
        null as failed_payout_financial_transaction_id,
        null as ns_journal_entry_id,
        null as ns_profile_id,
        null as ns_transaction_id,
        null as ns_transaction_line_id,
        null as ns_external_id,
        null as ns_list_transaction_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,
        null as ns_account_number,

        -- Strings
        'payout_transaction_not_implemented' as source,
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
        false as is_withdrawal_with_many_reconciliations,
        null as is_netsuite_only_with_existing_reconciliation,
        null as is_netsuite_only_with_failed_withdrawal,
        b.is_subledger_transaction,
        b.is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        null as ns_transaction_date,
        null as ns_posting_date,
        null as ns_reversal_date,
        b.tms_transaction_date,
        b.accounting_transaction_at::date as platform_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join unioned_platform as p on b.transaction_id = p.transaction_id
    where
        p.transaction_id is null
        and b.transaction_subtype != 'deel advanceFee'
),

netsuite_transaction_in_platform as (
    select f.value::string as ns_transaction_id

    from unioned_platform as u,
        lateral flatten(input => split(u.ns_list_transaction_id, ',')) as f
),

transaction_multiple_pairings as ( /* transaction + reconciliation pairs that have links to multiple ns JEs */
    select
        transaction_id,
        tms_reconciliation_id
    from unioned_platform
    group by all
    having count(distinct ns_journal_entry_id) > 1
),

transaction_netsuite_only as (
    select
    -- IDs
        null as transaction_id,
        null as profile_id,
        null as contract_id,
        ns.reconciliation_id as tms_reconciliation_id,
        pfr.financial_transaction_id_payout as failed_payout_financial_transaction_id,
        ns.journal_entry_id as ns_journal_entry_id,
        ns.profile_id as ns_profile_id,
        ns.transaction_id as ns_transaction_id,
        ns.unique_key as ns_transaction_line_id,
        ns.external_id as ns_external_id,
        ns.transaction_id::varchar as ns_list_transaction_id,
        iff(ns.external_id like 'CLIENT_BALANCE_REFUND%', regexp_substr(ns.external_id, '[0-9]+')::int, null) as ns_repayment_id,
        iff(ns.external_id like 'EARLY_PAYOUT_FEE%', regexp_substr(ns.external_id, '[0-9]+')::int, null) as ns_payout_fee_id,
        iff(ns.external_id like 'ADVANCE_REPAYMENT%', regexp_substr(ns.external_id, '[0-9]+')::int, null) as ns_advance_repayment_id,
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
        false as is_withdrawal_with_many_reconciliations,
        iff(r.reconciliation_id is not null, true, false) as is_netsuite_only_with_existing_reconciliation,
        iff(w.status in ('cancelled', 'failed'), true, false) as is_netsuite_only_with_failed_withdrawal,
        null as is_subledger_transaction,
        null as is_withdrawal_status_not_paid_or_cancelled,

        -- Dates
        ns.transaction_date as ns_transaction_date,
        ns.posting_date as ns_posting_date,
        ns.reversal_date as ns_reversal_date,
        null as tms_transaction_date,
        null::date as platform_date,

        -- Timestamps
        null as paid_at

        -- Semi-structured data

    from load_netsuite as ns
        left join netsuite_transaction_in_platform as t on ns.transaction_id = t.ns_transaction_id
        left join {{ ref('int_fintech_payout_failed_and_returned') }} as pfr
            on
                ns.reconciliation_id = pfr.reconciliation_id_payout
        left join {{ ref('int_treasury_reconciliations') }} as r
            on
                ns.reconciliation_id = r.reconciliation_id
        left join {{ ref('fact_withdrawals') }} as w
            on
                w.withdrawal_id::varchar = ns.external_id_suffix::varchar
                and ns.external_id_prefix = 'CONTRACTOR_WITHDRAWAL_REQUEST'
    where
        t.ns_transaction_id is null
        and ns.usd_amount < 0
),

unioned_platform_and_netsuite as (
    select *
    from payout_transaction_not_implemented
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
        iff(tmp.transaction_id is not null, true, false) as is_multi_paired_transaction,
        iff(p.profile_id is not null, true, false) as is_netsuite_profile_in_contractor_balance

    from unioned_platform_and_netsuite as u
        left join unique_contractor_profile as p on u.ns_profile_id = p.profile_id
        left join transaction_multiple_pairings as tmp
            on
                u.transaction_id = tmp.transaction_id
                and u.tms_reconciliation_id = tmp.tms_reconciliation_id
),

date_match as (
    select
        coalesce(ns_transaction_date::date = platform_date::date, false) as is_date_match,
        *

    from joined_platform_profile_id
),

final as ( /* final table */
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id',
                                            'tms_reconciliation_id',
                                            'failed_payout_financial_transaction_id',
                                            'ns_repayment_id',
                                            'ns_transaction_id',
                                            'ns_transaction_line_id',
                                            'ns_payout_fee_id',
                                            'ns_advance_repayment_id',
                                            'ns_journal_entry_id',
                                            'tms_transaction_date']) }} as unique_key,
        transaction_id,
        profile_id,
        contract_id,
        tms_reconciliation_id,
        failed_payout_financial_transaction_id,
        ns_journal_entry_id,
        ns_profile_id,
        ns_transaction_id,
        ns_transaction_line_id,
        ns_external_id,
        ns_list_transaction_id,
        ns_repayment_id,
        ns_payout_fee_id,
        ns_advance_repayment_id,
        ns_account_number,

        -- Strings
        source,
        transaction_currency,
        contract_contractor_type,
        ns_currency,
        ns_created_by_email,
        case
            when source = 'payout_withdrawals' and is_tms_reconciled = false
                then
                    case
                        when is_subledger_transaction = true then 'Case 01.99: Not TMS Reconciled | is_subledger = TRUE'
                        when is_withdrawal_status_not_paid_or_cancelled = true then 'Case 01.02: Not TMS Reconciled | not paid or cancelled'
                        else 'Case 01.00: Not TMS Reconciled'
                    end
            when source = 'payout_withdrawals' and is_withdrawal_with_many_reconciliations = true then 'Case 01: Withdrawal with many reconciliation'
            when ns_journal_entry_id is null
                then
                    case
                        when is_subledger_transaction = true then 'Case 02.99: Missing in NS | is_subledger = TRUE'
                        when
                            source in ('pay_out_manual_deduction_from_contractor', 'pay_out_alviere_migration')
                            then 'Case 02.03: Missing in NS (non-implemented payout)'
                        else 'Case 02.00: Missing in NS'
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
                                    when
                                        is_subledger_transaction = true
                                        then
                                            'Case 07.99: LC Amount Matching & USD Amount Matching | Currency matching '
                                            || '| Same profile | is_subledger = TRUE'
                                    else 'Case 07.00: LC Amount Matching & USD Amount Matching | Currency matching | Same profile'
                                end
                        when
                            is_multi_paired_transaction = true
                            then
                                'Case 08.01: LC Amount Matching & USD Amount Matching | Currency matching | Not matching profile '
                                || '| Already Reconciled with different JE'
                        when
                            has_same_profile_id = false
                            then 'Case 08.02: LC Amount Matching & USD Amount Matching | Currency matching | Not matching profile'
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
            when ns_external_id like 'CARD_ORDERED:%' then 'Case 14: Card ordered transaction'
            when source = 'netsuite_only' and failed_payout_financial_transaction_id is not null then 'Case 15: Failed withdrawal match'
            when source = 'netsuite_only' and is_netsuite_profile_in_contractor_balance = false
                then
                    case
                        when ns_is_ns_automated_creation = false then 'Case 16.00: Netsuite profile_id not in contractor balance (manual upload)'
                        when ns_profile_id = 94040 then 'Case 16.01: Netsuite profile_id not in contractor balance (shield profile)'
                        else 'Case 16.02: Netsuite profile_id not in contractor balance (others)'
                    end
            when source = 'netsuite_only' and is_netsuite_only_with_existing_reconciliation = false then 'Case 17: Un-valid tms reconciliation_id'
            when source = 'netsuite_only' and is_netsuite_only_with_failed_withdrawal = true then 'Case 18: Failed withdrawal without tms return'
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
        is_amount_consistent,
        is_tms_reconciled,
        is_date_match,
        is_withdrawal_with_many_reconciliations,
        is_netsuite_only_with_existing_reconciliation,
        is_netsuite_only_with_failed_withdrawal,

        -- Dates
        ns_transaction_date,
        ns_posting_date,
        ns_reversal_date,
        platform_date,
        tms_transaction_date,

        -- Timestamps
        paid_at

        -- Semi-structured data

    from date_match
)

select *
from final
