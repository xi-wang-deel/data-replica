-- int_netsuite_reconciliation_contractor_payins

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['daily']
  )
}}

with load_netsuite as ( /* ns transactions */
    select *
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('132001', '132000')
        and reversal_date is null
),

netsuite_by_reconciliation as ( /* ns group by reconcilation and transaction */
    select
        internal_org_id as ns_internal_org_id,
        reconciliation_id as ns_reconciliation_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id,
        array_to_string(array_agg(transaction_id), ',') as ns_list_transaction_id

    from load_netsuite
    where reconciliation_id is not null
    group by all
),

netsuite_by_invoice as ( /* ns group by invoice_id */
    select
        invoice_id as ns_invoice_id,
        internal_org_id as ns_internal_org_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id

    from load_netsuite
    group by all
),

netsuite_by_advance as ( /* ns group by transaction id */
    select
        iff(external_id like 'ADVANCE:%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_transaction_id,
        internal_org_id as ns_internal_org_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id

    from load_netsuite
    where external_id like 'ADVANCE:%'
    group by all
),

load_contractor_balances as (
    select
        cb.transaction_id,
        cb.profile_id,
        cb.transaction_currency,
        cb.amount_usd,
        cb.amount_local_currency,
        cb.transaction_subtype,
        cb.paid_at,
        date_trunc('day', cb.paid_at) as paid_date,
        ci.invoice_id,
        ci.paid_at as invoice_paid_at,
        date_trunc('day', ci.paid_at) as invoice_paid_date

    from {{ ref('int_contractor_balances') }} as cb
        left join {{ ref('int_fintech_child_invoices') }} as ci
            on cb.transaction_id = ci.contractor_tx_id
),

payin_invoice as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.invoice_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,

        -- Strings
        'payin_invoice' as source,
        b.transaction_currency,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        abs(round(b.amount_local_currency - coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * b.amount_usd / b.amount_local_currency as diff_usd,

        -- Booleans
        coalesce(b.profile_id = ns.ns_internal_org_id, false) as has_same_profile_id,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.paid_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.invoice_paid_date,
        b.paid_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

    -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_invoice as ns
            on b.invoice_id = ns.ns_invoice_id
    where
        b.transaction_subtype = 'pay_in invoice'
),

payin_deel_advance as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.invoice_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,

        -- Strings
        'payin_deel_advance' as source,
        b.transaction_currency,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        abs(round(b.amount_local_currency - coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * b.amount_usd / b.amount_local_currency as diff_usd,

        -- Booleans
        coalesce(b.profile_id = ns.ns_internal_org_id, false) as has_same_profile_id,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.paid_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.invoice_paid_date,
        b.paid_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_advance as ns
            on b.transaction_id = ns.ns_transaction_id
    where b.transaction_subtype = 'pay_in deel advance'
),

payin_deel_advance as (
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.invoice_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,

        -- Strings
        'payin_deel_advance' as source,
        b.transaction_currency,

        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        abs(round(b.amount_local_currency - coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * b.amount_usd / b.amount_local_currency as diff_usd,

        -- Booleans
        coalesce(b.profile_id = ns.ns_internal_org_id, false) as has_same_profile_id,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.paid_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.invoice_paid_date,
        b.paid_date,

        -- Timestamps
        b.invoice_paid_at,
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_advance as ns
            on b.transaction_id = ns.ns_transaction_id
    where b.transaction_subtype = 'pay_in deel advance'
),

unioned as ( /* union of all logic */
    select *
    from payin_invoice
    union all
    select *
    from payin_deel_advance
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id',
                                            'invoice_id',
                                            'ns_journal_entry_id',
                                            'ns_transaction_date',
                                            'paid_date']) }} as unique_key,
        transaction_id,
        profile_id,
        invoice_id,
        ns_journal_entry_id,
        ns_internal_org_id,

        -- Strings
        source,
        transaction_currency,
        case
            when ns_journal_entry_id is null then 'Case 02: Missing in NS'
            when abs(diff_usd) < 1 and has_same_profile_id = true then 'Case 03: USD amount Match | Same profile'
            when abs(diff_usd) < 1 and has_same_profile_id = false then 'Case 04: USD amount Match | Not matching profile'
            when abs(diff_usd) <= 15 then 'Case 04: Small diff (< 15)'
            when abs(diff_usd) > 15 then 'Case 05: Big diff (15 +)'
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
        has_same_profile_id,
        is_amount_consistent,
        is_date_match,

        -- Dates
        ns_transaction_date,
        invoice_paid_date,
        paid_date,

        -- Timestamps
        invoice_paid_at,
        paid_at

        -- Semi-structured data

    from unioned
)

select *
from final
