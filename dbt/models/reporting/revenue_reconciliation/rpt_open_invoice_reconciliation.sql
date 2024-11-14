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
        split(external_id, ':')[0]::varchar as journal_type,
        lc_amount,
        usd_amount

    from {{ ref('rpt_netsuite_transaction_lines') }}
    where
        account_number = '131001' -- Account receivable to track
        and reversal_date is null
        and external_id is not null
        and journal_type in (
            'INVOICE_ISSUED_ICP',
            'INVOICE_ISSUED_SHIELD_MSA',
            'INVOICE_ISSUED_VENDOR',
            'INVOICE_ISSUED_CLIENT_SHIELD',
            'Invoice created',
            'DEEL_EOR_INVOICE_ISSUED',
            'AFFILIATE_EOR_INVOICE_ISSUED',
            'RELATED_PARTY_EOR_INVOICE_ISSUED',
            'EOR_SUBSIDIARY_INTERCOMPANY'
        ) -- All journal types that are not client payments.

),

ns_aggregated as (
    select
        ns_platform_invoice_id,
        ns_je_link,
        ns_platform_link,
        ns_journal_entry,
        ns_transaction_date,
        sum(lc_amount) as ns_invoice_amount_lc,
        sum(usd_amount) as ns_invoice_amount_usd
    from ns_transactions_lines
    group by all
),

payment_invoices as (
    select *
    from {{ ref('dim_invoice_child_invoices') }}
    union all
    select *
    from {{ ref('dim_invoice_payment_statements') }}
),

platform_invoice as (
    select
        i.invoice_id,
        i.parent_invoice_id,
        i.amount as amount_lc,
        i.amount_usd,
        i.type,
        i.status as invoice_status,
        datediff(day, i.issued_at, i.due_date) as payment_terms,
        le.legal_entity_name,
        ler.legal_entity_name as billing_entity,
        i.organization_id as internal_org_id,
        i.contract_id,
        org.name as organization_name,
        le.country_code,
        i.admin_dash_link,
        i.currency as invoice_currency,
        c.country as customer_country,
        i.paid_at,
        i.issued_at,
        date_trunc('day', i.paid_at)::date as platform_invoice_paid_date,
        date_trunc('day', i.issued_at)::date as platform_invoice_issued_date

    from payment_invoices as i
        inner join {{ ref('dim_contracts') }} as c
            on i.contract_id = c.contract_id
        left join {{ ref('dim_legal_entity') }} as le
            on i.recipient_legal_entity_id = le.legal_entity_id
        left join {{ ref('dim_legal_entity') }} as ler
            on i.sender_legal_entity_id = ler.legal_entity_id
        left join {{ ref('dim_organization') }} as org
            on i.organization_id = org.organization_id
    where
        i.type = 'PAYMENT'
        and i.status in ('pending', 'paid', 'processing')
        and i.invoice_id not in (2128869) -- Filtering out wrong invoice of value 6000000000 in LC.
),

platform_aggregated as (
    select
        internal_org_id,
        invoice_id,
        contract_id,
        admin_dash_link,
        issued_at,
        paid_at,
        platform_invoice_issued_date,
        platform_invoice_paid_date,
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
        n.ns_journal_entry,
        n.ns_je_link,
        p.admin_dash_link,

        -- Dates
        p.platform_invoice_issued_date,
        p.platform_invoice_paid_date,
        n.ns_transaction_date,

        -- Timestamps
        p.paid_at as platform_invoice_paid_at,
        p.issued_at as platform_invoice_issued_at,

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

case_description as (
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

final as (
    select
        -- IDs
        platform_invoice_id,
        ns_invoice_id,
        contract_id,

        -- Strings
        ns_journal_entry,
        ns_je_link,
        admin_dash_link,
        match_case_description,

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
        ns_transaction_date,

        -- Timestamps
        platform_invoice_paid_at,
        platform_invoice_issued_at

    from case_description
)

select * from final
