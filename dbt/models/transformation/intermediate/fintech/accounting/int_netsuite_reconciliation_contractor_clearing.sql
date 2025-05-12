-- int_netsuite_reconciliation_contractor_clearing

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
        account_number = '131006' -- Account ID for IC Clearing
        and reversal_date is null
),

load_fintech_child_invoices as (
    select
        invoice_id,
        organization_id,
        contractor_tx_id,
        type,
        contract_aggregation,
        amount_usd,
        amount as amount_lc,
        shield_child_invoice_id,
        issued_at,
        paid_at

    from {{ ref('int_fintech_child_invoices') }}
),

load_child_invoices as (
    select
        invoice_id,
        team_id,
        sender_legal_entity_id,
        organization_id,
        contract_type_main,
        status,
        amount_usd,
        amount as amount_lc,
        type,
        issued_at,
        paid_at

    from {{ ref('int_child_invoices') }}
),

load_organization as (
    select
        organization_id,
        name

    from {{ ref('base_organization') }}
),

load_legal_entity as (
    select
        legal_entity_id,
        organization_id

    from {{ ref('int_legal_entity') }}
),

ns_adjusted_invoice as (
    select
        unique_key as ns_unique_key,
        replace(link_to_inv, 'https://admin.deel.network/invoices/single/', '') as ns_link_to_inv_invoice_id,
        coalesce(transaction_line_invoice_id, invoice_id, ns_link_to_inv_invoice_id) as ns_invoice_id,
        transaction_id as ns_transaction_id,
        usd_amount as ns_amount_usd,
        lc_amount as ns_amount_lc,
        transaction_date as ns_transaction_date,
        posting_date as ns_posting_date,
        external_id as ns_external_id,
        external_id_prefix as ns_external_id_prefix,
        external_id_suffix as ns_external_id_suffix,
        journal_entry_id as ns_journal_entry_id,
        memo as ns_memo,
        created_by_email as ns_created_by_email,
        is_ns_automated_creation as ns_is_ns_automated_creation

    from load_ns
),

ns_invoice_issued as (
    select *
    from ns_adjusted_invoice
    where ns_amount_usd > 0
),

ns_ic_payin as (
    select *
    from ns_adjusted_invoice
    where ns_amount_usd < 0
),

platform_ic_invoice_issued as (
    select
        fc.invoice_id as platform_invoice_id,
        'ic_invoice_issued' as source,
        fc.amount_usd as platform_amount_usd,
        fc.amount_lc as platform_amount_lc,
        iff(fc.shield_child_invoice_id is not null, fc.issued_at, fc.paid_at::timestamp) as platform_at

    from load_fintech_child_invoices as fc
        left join load_child_invoices as c on fc.invoice_id = c.invoice_id
        left join load_organization as o on fc.organization_id = o.organization_id
    where
        fc.type = 'PAYMENT'
        and (fc.contract_aggregation = 'ic')
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
),

platform_partner_invoice_issued as (
    select
        fc.invoice_id as platform_invoice_id,
        'partner_invoice_issued' as source,
        fc.amount_usd as platform_amount_usd,
        fc.amount_lc as platform_amount_lc,
        iff(fc.shield_child_invoice_id is not null, fc.issued_at, fc.paid_at::timestamp) as platform_at

    from load_fintech_child_invoices as fc
        left join load_child_invoices as c on fc.invoice_id = c.invoice_id
        left join load_organization as o on fc.organization_id = o.organization_id
        left join load_legal_entity as l on c.sender_legal_entity_id = l.legal_entity_id
    where
        fc.type = 'PAYMENT'
        and fc.contract_aggregation = 'eor'
        and l.organization_id in (37295, 25271, 50552, 3677, 37294, 25267, 37307, 30387)
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
),

platform_failed_and_return_invoice_issued as (
    select
        c.invoice_id as platform_invoice_id,
        'refunded_failed_invoice_issued' as source,
        c.amount_usd as platform_amount_usd,
        c.amount_lc as platform_amount_lc,
        c.issued_at as platform_at

    from load_child_invoices as c
        left join load_organization as o on c.organization_id = o.organization_id
        left join load_legal_entity as l on c.sender_legal_entity_id = l.legal_entity_id
    where
        c.type = 'PAYMENT'
        and c.contract_type_main = 'ic'
        and c.status in ('refunded', 'failed')
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
        and platform_invoice_id not in (select distinct platform_invoice_id from platform_ic_invoice_issued)
),

platform_ic_payin as (
    select
        fc.invoice_id as platform_invoice_id,
        'ic_pay_in' as source,
        -cb.amount_usd as platform_amount_usd,
        -cb.amount_local_currency as platform_amount_lc,
        cb.paid_at::timestamp as platform_at

    from {{ ref('int_contractor_balances') }} as cb
        left join load_fintech_child_invoices as fc on cb.transaction_id = fc.contractor_tx_id
        left join load_child_invoices as c on fc.invoice_id = c.invoice_id
        left join load_organization as o on fc.organization_id = o.organization_id
    where
        cb.transaction_subtype = 'pay_in invoice'
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
),

platform_partner_payin as (
    select
        fc.invoice_id as platform_invoice_id,
        'partner_pay_in' as source,
        -fc.amount_usd as platform_amount_usd,
        -fc.amount_lc as platform_amount_lc,
        fc.paid_at::timestamp as platform_at

    from load_fintech_child_invoices as fc
        left join load_child_invoices as c on fc.invoice_id = c.invoice_id
        left join load_legal_entity as l on c.sender_legal_entity_id = l.legal_entity_id
        left join load_organization as o on fc.organization_id = o.organization_id
    where
        l.organization_id in (37295, 25271, 50552, 3677, 37294, 25267, 37307, 30387)
        and fc.type = 'PAYMENT'
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
),

platform_failed_and_return_payin as (
    select
        c.invoice_id as platform_invoice_id,
        'refunded_failed_payin' as source,
        -c.amount_usd as platform_amount_usd,
        -c.amount_lc as platform_amount_lc,
        c.paid_at as platform_at

    from load_child_invoices as c
        left join load_organization as o on c.organization_id = o.organization_id
    where
        c.type = 'PAYMENT'
        and c.contract_type_main = 'ic'
        and c.status in ('refunded', 'failed')
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
        and platform_invoice_id not in (select distinct platform_invoice_id from platform_ic_payin)
),

invoice_issued_unioned as (
    select * from platform_ic_invoice_issued
    union all
    select * from platform_partner_invoice_issued
    union all
    select * from platform_failed_and_return_invoice_issued
),

payin_unioned as (
    select * from platform_ic_payin
    union all
    select * from platform_partner_payin
    union all
    select * from platform_failed_and_return_payin
),

platform_joined_ic_payin as (
    select
        coalesce(p.source, 'netsuite_only_ic_payin') as source,
        p.* exclude (source),
        ns.*
    from payin_unioned as p
        full outer join ns_ic_payin as ns on p.platform_invoice_id = ns.ns_invoice_id
),

platform_joined_invoice_issued as (
    select
        coalesce(p.source, 'netsuite_only_invoice_issued') as source,
        p.* exclude (source),
        ns.*
    from invoice_issued_unioned as p
        full outer join ns_invoice_issued as ns on p.platform_invoice_id = ns.ns_invoice_id
),

unioned as (
    select * from platform_joined_invoice_issued
    union all
    select * from platform_joined_ic_payin
),

unioned_enriched as (
    select
        round(platform_amount_usd - coalesce(ns_amount_usd, 0), 2) as diff_usd,
        abs(diff_usd) as abs_diff_usd,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        case
            when ns_transaction_id is null then 'Case 01: Platform only'
            when platform_invoice_id is null
                then
                    case
                        when ns_is_ns_automated_creation = false then 'Case 02: ns only | Manual entry'
                        else 'Case 02: ns only'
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
        {{ dbt_utils.generate_surrogate_key(['platform_invoice_id', 'ns_invoice_id', 'source', 'ns_journal_entry_id', 'ns_unique_key']) }}
            as unique_key,

        -- IDs
        platform_invoice_id,
        ns_journal_entry_id,

        -- Strings
        match_case_description,
        source,
        ns_invoice_id,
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

select * from final
