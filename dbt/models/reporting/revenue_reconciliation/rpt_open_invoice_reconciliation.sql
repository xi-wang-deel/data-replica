-- rpt_open_invoice_reconciliation.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'revenue_reconciliation',
    tags = ['daily']
) }}


with ns_transactions_lines as (
    select
        transaction_date::date as ns_transaction_date,
        split(link_to_inv, 'single/')[1]::varchar as ns_platform_invoice_id,
        link_to_inv as ns_platform_link,
        journal_entry_id as ns_journal_entry,
        concat('https://7247378.app.netsuite.com/app/accounting/transactions/journal.nl?id=', transaction_id, '&whence=') as ns_je_link,
        split(external_id, ':')[0]::varchar as ns_journal_type,
        lc_amount,
        usd_amount

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number = '131001' -- Account receivable to track
        and reversal_date is null
),

ns_aggregated as (
    select
        ns_platform_invoice_id,
        ns_je_link,
        ns_platform_link,
        ns_journal_entry,
        ns_transaction_date,
        ns_journal_type,
        sum(lc_amount) as ns_invoice_amount_lc,
        sum(usd_amount) as ns_invoice_amount_usd
    from ns_transactions_lines
    group by all
),

parent_invoice as ( -- Deduplicate invoices with double tms payments, not used in this exercise.
    select distinct
        transaction_created_at,
        fintech_invoice_payment_status,
        deel_organization_type,
        invoice_id

    from {{ ref('fintech__margin_payin') }}
),

platform_invoice as (
    select
        i.invoice_id,
        i.parent_invoice_id,
        i.adjusted_parent_invoice_id,
        i.contract_id,
        i.organization_id as internal_org_id,
        i.status as invoice_status,
        pi.fintech_invoice_payment_status as parent_invoice_status,
        i.type,
        pi.deel_organization_type,
        'https://admin.deel.network/invoices/single/' || i.invoice_id as admin_dash_link,
        i.amount as amount_lc,
        i.amount_usd,
        i.paid_at,
        i.issued_at,
        pi.transaction_created_at::timestamp as transaction_created_at,
        date_trunc('day', i.paid_at)::date as platform_invoice_paid_date,
        date_trunc('day', i.issued_at)::date as platform_invoice_issued_date,
        date_trunc('day', pi.transaction_created_at::timestamp)::date as platform_parent_invoice_transaction_created_date

    from {{ ref('fintech_child_invoices') }} as i
        left join parent_invoice as pi
            on i.parent_invoice_id = pi.invoice_id
    where
        i.status in ('pending', 'paid')
        and i.type not in ('GP_FUNDING_STATEMENT')
),

platform_aggregated as (
    select
        internal_org_id,
        invoice_id,
        parent_invoice_id,
        adjusted_parent_invoice_id,
        contract_id,
        admin_dash_link,
        deel_organization_type,
        invoice_status,
        parent_invoice_status,
        issued_at,
        paid_at,
        transaction_created_at,
        platform_invoice_issued_date,
        platform_invoice_paid_date,
        platform_parent_invoice_transaction_created_date,
        sum(amount_lc) as platform_invoice_amount_lc,
        sum(amount_usd) as platform_invoice_amount_usd

    from platform_invoice
    group by all
),

platform_to_ns as (
    select
        -- IDs
        p.invoice_id as platform_invoice_id,
        n.ns_platform_invoice_id as ns_invoice_id,
        p.contract_id,
        p.parent_invoice_id,
        p.adjusted_parent_invoice_id,

        -- Numerics
        round(p.platform_invoice_amount_lc, 2) as platform_invoice_amount_lc,
        round(p.platform_invoice_amount_usd, 2) as platform_invoice_amount_usd,
        round(n.ns_invoice_amount_lc, 2) as ns_invoice_amount_lc,
        round(n.ns_invoice_amount_usd, 2) as ns_invoice_amount_usd,
        abs(platform_invoice_amount_lc) as platform_invoice_abs_amount_lc,
        abs(platform_invoice_amount_usd) as platform_invoice_abs_amount_usd,
        abs(ns_invoice_amount_lc) as ns_invoice_abs_amount_lc,
        abs(ns_invoice_amount_usd) as ns_invoice_abs_amount_usd,
        round(coalesce(platform_invoice_amount_lc, 0) - coalesce(ns_invoice_amount_lc, 0), 2) as platform_netsuite_diff_lc,
        round(coalesce(platform_invoice_amount_usd, 0) - coalesce(ns_invoice_amount_usd, 0), 2) as platform_netsuite_diff_usd,
        round(coalesce(abs(platform_invoice_abs_amount_lc), 0) - coalesce(ns_invoice_abs_amount_lc, 0), 2) as platform_netsuite_abs_diff_lc,
        round(coalesce(platform_invoice_abs_amount_usd, 0) - coalesce(ns_invoice_abs_amount_usd, 0), 2) as platform_netsuite_abs_diff_usd,

        -- Strings
        'platform_to_ns' as reconciliation_direction,
        n.ns_journal_type,
        n.ns_journal_entry,
        n.ns_je_link,
        p.admin_dash_link,
        p.deel_organization_type,
        p.invoice_status,
        p.parent_invoice_status,

        -- Dates
        p.platform_invoice_issued_date,
        p.platform_invoice_paid_date,
        p.platform_parent_invoice_transaction_created_date,
        n.ns_transaction_date,

        -- Timestamps
        p.paid_at as platform_invoice_paid_at,
        p.issued_at as platform_invoice_issued_at,
        p.transaction_created_at as platform_parent_invoice_transaction_created_at,

        -- Booleans
        iff(p.issued_at < '2024-01-01' and p.paid_at >= '2024-01-01', true, false) as is_invoice_open_eoy_2023,
        coalesce(p.platform_invoice_paid_date = n.ns_transaction_date, false) as is_invoice_paid_date_match,
        coalesce(p.platform_invoice_issued_date = n.ns_transaction_date, false) as is_invoice_issued_date_match,
        iff(ns_invoice_id is null, true, false) as is_ns_invoice_missing,
        abs(platform_netsuite_abs_diff_lc) <= 1 as is_lc_amount_approximate_match,
        abs(platform_netsuite_abs_diff_usd) <= 5 as is_usd_amount_approximate_match

    from platform_aggregated as p
        left join ns_aggregated as n
            on p.invoice_id = try_to_numeric(n.ns_platform_invoice_id)
),

platform_to_ns_case_description as (
    select
        *,
        case
            when is_ns_invoice_missing = true then 'Case 07: platform only'
            when is_invoice_issued_date_match = true and is_usd_amount_approximate_match = true then 'Case 01: date match, USD amount match'
            when
                is_invoice_issued_date_match = true and is_lc_amount_approximate_match = true
                then 'Case 02: date match, LC amount match, USD amount mismatch'
            when is_invoice_issued_date_match = true then 'Case 03: date match, USD & LC amount mismatch'
            when is_invoice_issued_date_match = false and is_usd_amount_approximate_match = true then 'Case 04: date mismatch, USD amount match'
            when
                is_invoice_issued_date_match = false and is_lc_amount_approximate_match = true
                then 'Case 05: date mismatch, LC amount match, USD amount mismatch'
            when
                is_invoice_issued_date_match = false and is_usd_amount_approximate_match = false and is_lc_amount_approximate_match = false
                then 'Case 06: date mismatch, USD & LC amount mismatch'
            else 'Case 99: other'
        end as match_case_description

    from platform_to_ns
),

ns_to_platform as (
    select
        -- IDs
        p.invoice_id as platform_invoice_id,
        n.ns_platform_invoice_id as ns_invoice_id,
        p.contract_id,
        p.parent_invoice_id,
        p.adjusted_parent_invoice_id,

        -- Numerics
        round(p.platform_invoice_amount_lc, 2) as platform_invoice_amount_lc,
        round(p.platform_invoice_amount_usd, 2) as platform_invoice_amount_usd,
        round(n.ns_invoice_amount_lc, 2) as ns_invoice_amount_lc,
        round(n.ns_invoice_amount_usd, 2) as ns_invoice_amount_usd,
        abs(platform_invoice_amount_lc) as platform_invoice_abs_amount_lc,
        abs(platform_invoice_amount_usd) as platform_invoice_abs_amount_usd,
        abs(ns_invoice_amount_lc) as ns_invoice_abs_amount_lc,
        abs(ns_invoice_amount_usd) as ns_invoice_abs_amount_usd,
        round(coalesce(platform_invoice_amount_lc, 0) - coalesce(ns_invoice_amount_lc, 0), 2) as platform_netsuite_diff_lc,
        round(coalesce(platform_invoice_amount_usd, 0) - coalesce(ns_invoice_amount_usd, 0), 2) as platform_netsuite_diff_usd,
        round(coalesce(abs(platform_invoice_abs_amount_lc), 0) - coalesce(ns_invoice_abs_amount_lc, 0), 2) as platform_netsuite_abs_diff_lc,
        round(coalesce(platform_invoice_abs_amount_usd, 0) - coalesce(ns_invoice_abs_amount_usd, 0), 2) as platform_netsuite_abs_diff_usd,

        -- Strings
        'ns_to_platform' as reconciliation_direction,
        n.ns_journal_type,
        n.ns_journal_entry,
        n.ns_je_link,
        p.admin_dash_link,
        p.deel_organization_type,
        p.invoice_status,
        p.parent_invoice_status,

        -- Dates
        p.platform_invoice_issued_date,
        p.platform_invoice_paid_date,
        p.platform_parent_invoice_transaction_created_date,
        n.ns_transaction_date,

        -- Timestamps
        p.paid_at as platform_invoice_paid_at,
        p.issued_at as platform_invoice_issued_at,
        p.transaction_created_at as platform_parent_invoice_transaction_created_at,

        -- Booleans
        iff(p.issued_at < '2024-01-01' and p.paid_at >= '2024-01-01', true, false) as is_invoice_open_eoy_2023,
        coalesce(p.platform_invoice_paid_date = n.ns_transaction_date, false) as is_invoice_paid_date_match,
        coalesce(p.platform_invoice_issued_date = n.ns_transaction_date, false) as is_invoice_issued_date_match,
        iff(ns_invoice_id is null, true, false) as is_ns_invoice_missing,
        abs(platform_netsuite_abs_diff_lc) <= 1 as is_lc_amount_approximate_match,
        abs(platform_netsuite_abs_diff_usd) <= 5 as is_usd_amount_approximate_match,
        'case 08: ns only' as match_case_description


    from ns_aggregated as n
        left join platform_aggregated as p
            on p.invoice_id = try_to_numeric(n.ns_platform_invoice_id)
    where p.invoice_id is null
),

unioned as (
    select *
    from ns_to_platform
    union all
    select *
    from platform_to_ns_case_description
),

final as (
    select
        -- IDs
        platform_invoice_id,
        ns_invoice_id,
        contract_id,
        parent_invoice_id,
        adjusted_parent_invoice_id,

        -- Strings
        reconciliation_direction,
        ns_journal_type,
        ns_journal_entry,
        ns_je_link,
        admin_dash_link,
        match_case_description,
        deel_organization_type,
        invoice_status,
        parent_invoice_status,

        -- Numerics
        platform_invoice_amount_lc,
        platform_invoice_amount_usd,
        ns_invoice_amount_lc,
        ns_invoice_amount_usd,
        platform_invoice_abs_amount_lc,
        platform_invoice_abs_amount_usd,
        ns_invoice_abs_amount_lc,
        ns_invoice_abs_amount_usd,
        platform_netsuite_diff_lc,
        platform_netsuite_diff_usd,
        platform_netsuite_abs_diff_lc,
        platform_netsuite_abs_diff_usd,

        -- Booleans
        is_invoice_open_eoy_2023,
        is_invoice_paid_date_match,
        is_invoice_issued_date_match,
        is_ns_invoice_missing,
        is_lc_amount_approximate_match,
        is_usd_amount_approximate_match,

        -- Dates
        platform_invoice_issued_date,
        platform_invoice_paid_date,
        platform_parent_invoice_transaction_created_date,
        ns_transaction_date,

        -- Timestamps
        platform_invoice_paid_at,
        platform_invoice_issued_at,
        platform_parent_invoice_transaction_created_at

    from unioned
)

select * from final
