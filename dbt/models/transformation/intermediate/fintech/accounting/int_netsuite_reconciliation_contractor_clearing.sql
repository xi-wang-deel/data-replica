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
        ci.invoice_id,
        ci.organization_id,
        ci.contractor_tx_id,
        ci.type,
        ci.contract_aggregation,
        ci.amount_usd,
        ci.amount as amount_lc,
        ci.shield_child_invoice_id,
        ci.issued_at,
        ci.shield_issued_at,
        ci.paid_at,
        coalesce(cis.paid_at, cis.shield_paid_at) as shield_paid_at

    from {{ ref('int_fintech_child_invoices') }} as ci
        left join {{ ref('int_fintech_child_invoices_shield') }} as cis
            on ci.invoice_id = cis.invoice_id
    where
        ci.paid_at is not null
        or coalesce(cis.paid_at, cis.shield_paid_at) is not null --For this accounting we're only looking for the amount 'in transit' between issued and paid
),

load_parent_invoices as (
    select *
    from {{ ref('int_fintech_parent_invoices') }}
    where
        unique_invoice_filter = true
),

load_child_invoices as (
    select
        invoice_id,
        parent_invoice_id,
        team_id,
        profile_id,
        contractor_tx_id,
        sender_legal_entity_id,
        organization_id,
        contract_type_main,
        contract_type,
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

load_contractor_balances as (
    select
        transaction_id,
        transaction_subtype,
        contract_contractor_type,
        amount_usd,
        amount_local_currency,
        paid_at

    from {{ ref('int_contractor_balances') }}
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
        transaction_line_memo as ns_memo,
        created_by_email as ns_created_by_email,
        is_ns_automated_creation as ns_is_ns_automated_creation,
        external_id_prefix in (
            'INVOICE_ISSUED_CLIENT_CONTRACTOR',
            'INVOICE_ISSUED_AUTOMATION',
            'CLIENT_PAYMENT',
            'INVOICE_ISSUED_SHIELD_MSA',
            'CONTRACTOR_WITHDRAWAL_IC_PARENT',
            'LETS_DEEL_3_WITHDRAWAL_IC_PARENT',
            'CLIENT_BALANCE_APPLIED_ON_INVOICE',
            'PAYMENT_STATEMENT_ALLOCATION',
            'INVOICE_ISSUED_CLIENT_SHIELD',
            'CONTRACTOR_WITHDRAWAL_IC_CHILD'
        ) as is_ns_prefix_issued,
        external_id_prefix in (
            'INVOICE_PAID_TO_CONTRACTOR',
            'SUBSIDIARY_CONTRACTOR_WITHDRAWAL',
            'CLIENT_BALANCE_REFUND',
            'CLIENT_PAYMENT_FAILED',
            'CONTRACTOR_WITHDRAWAL_IC_CHILD_REVERSAL'
        ) as is_ns_prefix_paid,
        external_id_prefix is null as is_ns_prefix_null,
        not(is_ns_prefix_issued or is_ns_prefix_paid or is_ns_prefix_null) as is_ns_prefix_invalid

    from load_ns
),

ns_invoice_issued as (/*all JE with issued, null or not standardized prefix and NS amount > 0 */
    select
        ns_invoice_id,
        min(ns_transaction_date) as ns_transaction_date,
        min(ns_posting_date) as ns_posting_date,
        array_agg(distinct ns_posting_date) as ns_posting_date_array,
        array_agg(distinct ns_link_to_inv_invoice_id)[0]::string as ns_link_to_inv_invoice_id,
        array_agg(distinct ns_external_id)[0]::string as ns_external_id,
        array_to_string(array_agg(distinct ns_external_id_prefix), ',') as ns_unique_key,
        array_to_string(array_agg(distinct ns_external_id_prefix), ',') as ns_external_id_prefix,
        array_to_string(array_agg(distinct ns_external_id_suffix), ',') as ns_external_id_suffix,
        array_agg(distinct ns_journal_entry_id) as ns_journal_entry_id_array,
        array_to_string(ns_journal_entry_id_array, ',') as ns_journal_entry_id,
        array_to_string(array_agg(distinct ns_created_by_email), ',') as ns_created_by_email,
        max(ns_is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_to_string(array_agg(distinct ns_transaction_id), ',') as ns_transaction_id,
        sum(ns_amount_usd) as ns_amount_usd,
        sum(ns_amount_lc) as ns_amount_lc

    from ns_adjusted_invoice
    where
        is_ns_prefix_issued or is_ns_prefix_null or is_ns_prefix_invalid
    group by all
    having
        sum(ns_amount_lc) > 0
),

netsuite_transaction_issued as (
    select f.value::string as ns_journal_entry_id
    from ns_invoice_issued as u,
        lateral flatten(input => u.ns_journal_entry_id_array) as f
),

ns_ic_payin as ( /* JE with NS amount < 0 and are not in the ns_invoice_issued cte*/
    select
        ns.ns_invoice_id,
        min(ns_transaction_date) as ns_transaction_date,
        min(ns_posting_date) as ns_posting_date,
        array_agg(distinct ns_posting_date) as ns_posting_date_array,
        array_agg(distinct ns_link_to_inv_invoice_id)[0]::string as ns_link_to_inv_invoice_id,
        array_agg(distinct ns_external_id)[0]::string as ns_external_id,
        array_to_string(array_agg(distinct ns_external_id_prefix), ',') as ns_unique_key,
        array_to_string(array_agg(distinct ns_external_id_prefix), ',') as ns_external_id_prefix,
        array_to_string(array_agg(distinct ns_external_id_suffix), ',') as ns_external_id_suffix,
        array_agg(distinct ns_journal_entry_id) as ns_journal_entry_id_array,
        array_to_string(ns_journal_entry_id_array, ',') as ns_journal_entry_id,
        array_to_string(array_agg(distinct ns_created_by_email), ',') as ns_created_by_email,
        max(ns_is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_to_string(array_agg(distinct ns_transaction_id), ',') as ns_transaction_id,
        sum(ns_amount_usd) as ns_amount_usd,
        sum(ns_amount_lc) as ns_amount_lc

    from ns_adjusted_invoice as ns
    where
        not exists ( /* not use twice the same JE in issued */
            select 1
            from netsuite_transaction_issued as i
            where
                ns.ns_journal_entry_id = i.ns_journal_entry_id
        )
    group by all
    having
        sum(ns.ns_amount_lc) <= 0
),

platform_ic_invoice_issued as (
    select
        fc.invoice_id as platform_invoice_id,
        case
            when fc.shield_child_invoice_id is not null then 'cor_invoice_issued'
            else 'ic_invoice_issued'
        end as source,
        fc.amount_usd as platform_amount_usd,
        fc.amount_lc as platform_amount_lc,
        iff(fc.shield_child_invoice_id is not null, fc.issued_at, fc.paid_at::timestamp) as platform_at

    from load_fintech_child_invoices as fc
        left join load_child_invoices as c on fc.invoice_id = c.invoice_id
        left join load_organization as o on fc.organization_id = o.organization_id
    where
        fc.type = 'PAYMENT'
        and fc.contract_aggregation in ('ic', 'cor')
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
        left join load_contractor_balances as b on fc.contractor_tx_id = b.transaction_id
        left join load_organization as o on fc.organization_id = o.organization_id
    where
        fc.type = 'PAYMENT'
        and b.contract_contractor_type = 'partner'
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
),

platform_ic_payin as (
    select
        fc.invoice_id as platform_invoice_id,
        'ic_pay_in' as source,
        -cb.amount_usd as platform_amount_usd,
        -cb.amount_local_currency as platform_amount_lc,
        cb.paid_at::timestamp as platform_at

    from load_contractor_balances as cb
        left join load_fintech_child_invoices as fc on cb.transaction_id = fc.contractor_tx_id
        left join load_child_invoices as c on fc.invoice_id = c.invoice_id
        left join load_organization as o on fc.organization_id = o.organization_id
    where
        cb.transaction_subtype = 'pay_in invoice'
        and fc.invoice_id is not null
        and iff(
            (o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676)) -- All teams of Deel except acquired
            or (c.team_id in (3022, 126549, 126558) and platform_at > '2024-08-01') -- Teams from Hofy, part of Deel after acquired
            or (c.team_id in (121208, 294676) and platform_at > '2024-12-01'), -- Teams from Atlantic Money, part of Deel after acquired
            true, false
        ) = false
),

invoice_issued_unioned as (
    select * from platform_ic_invoice_issued
    union all
    select * from platform_partner_invoice_issued
),

platform_joined_invoice_issued as (
    select
        coalesce(p.source, 'netsuite_only_invoice_issued') as source,
        p.* exclude (source),
        ns.*
    from invoice_issued_unioned as p
        full outer join ns_invoice_issued as ns on p.platform_invoice_id = ns.ns_invoice_id
),

platform_joined_ic_payin as (
    select
        coalesce(p.source, 'netsuite_only_ic_payin') as source,
        p.* exclude (source),
        ns.*
    from platform_ic_payin as p
        full outer join ns_ic_payin as ns on p.platform_invoice_id = ns.ns_invoice_id
),

platform_joined_union as (
    select * from platform_joined_invoice_issued
    union all
    select * from platform_joined_ic_payin
),

platform_joined_union_used_je as ( /* list JE that were already used to filter what's NS only*/
    select f.value::string as ns_journal_entry_id
    from platform_joined_union as u,
        lateral flatten(input => u.ns_journal_entry_id_array) as f
),

ns_only as (
    select
        'netsuite_only' as source,
        null as platform_invoice_id,
        null as platform_amount_usd,
        null as platform_amount_lc,
        null as platform_at,
        ns_invoice_id,
        min(ns_transaction_date) as ns_transaction_date,
        min(ns_posting_date) as ns_posting_date,
        array_agg(distinct ns_posting_date) as ns_posting_date_array,
        array_agg(distinct ns_link_to_inv_invoice_id)[0]::string as ns_link_to_inv_invoice_id,
        array_agg(distinct ns_external_id)[0]::string as ns_external_id,
        array_to_string(array_agg(distinct ns_external_id_prefix), ',') as ns_unique_key,
        array_to_string(array_agg(distinct ns_external_id_prefix), ',') as ns_external_id_prefix,
        array_to_string(array_agg(distinct ns_external_id_suffix), ',') as ns_external_id_suffix,
        array_agg(distinct ns_journal_entry_id) as ns_journal_entry_id_array,
        array_to_string(ns_journal_entry_id_array, ',') as ns_journal_entry_id,
        array_to_string(array_agg(distinct ns_created_by_email), ',') as ns_created_by_email,
        max(ns_is_ns_automated_creation) as ns_is_ns_automated_creation,
        array_to_string(array_agg(distinct ns_transaction_id), ',') as ns_transaction_id,
        sum(ns_amount_usd) as ns_amount_usd,
        sum(ns_amount_lc) as ns_amount_lc

    from ns_adjusted_invoice as ns
    where
        not exists ( /* check which are NS only*/
            select 1
            from platform_joined_union_used_je as i
            where
                i.ns_journal_entry_id = ns.ns_journal_entry_id
        )
    group by all
),

unioned as (
    select * from platform_joined_union
    union all
    select * from ns_only
),

unioned_enriched as (
    select
        u.*,
        iff(coalesce(u.ns_amount_lc, u.platform_amount_lc) > 0, 'issued', 'paid') as transaction_type,
        iff(u.platform_invoice_id is null, c.status, null) as ns_invoice_status,
        c.contract_type_main,
        c.type as invoice_type,
        coalesce(pi.is_paired_tms_transaction, false) as is_paired_tms_transaction,
        c.contractor_tx_id is null as null_contractor_tx_id,
        o.name = 'Deel HQ' and c.team_id not in (3022, 126549, 126558, 121208, 294676) as is_deel_internal, -- All teams of Deel except acquired
        c.team_id in (3022, 126549, 126558) and coalesce(u.platform_at, u.ns_transaction_date) > '2024-08-01' as is_hofy,-- Teams from Hofy, part of Deel after acquired
        c.team_id in (121208, 294676) and coalesce(u.platform_at, u.ns_transaction_date) > '2024-12-01' as is_atlantic_money, -- Teams from Atlantic Money, part of Deel after acquired
        array_size(u.ns_journal_entry_id_array) > 1 as has_many_je
    from unioned as u
        left join load_child_invoices as c
            on coalesce(u.platform_invoice_id, u.ns_invoice_id) = c.invoice_id
        left join load_parent_invoices as pi
            on c.parent_invoice_id = pi.invoice_id
        left join load_organization as o
            on u.ns_invoice_id = o.organization_id
),

unioned_enriched_mach_case as (
    select
        round(platform_amount_usd - coalesce(ns_amount_usd, 0), 2) as diff_usd,
        abs(diff_usd) as abs_diff_usd,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        case
            when ns_transaction_id is null and is_paired_tms_transaction = false then '03.01: Platform only | is_paired_tms_transaction = false'
            when ns_transaction_id is null then '03.00: Platform only'
            when platform_invoice_id is null
                then
                    case
                        when ns_invoice_id is null then '04.07 ns only: missing invoice_id'
                        when ns_invoice_status in ('refunded', 'failed') then '04.02 ns only: refunded or failed'
                        when ns_is_ns_automated_creation = false then '04.01 ns only: manual entry'
                        when is_deel_internal = true then '04.03 ns only: is deel internal invoice'
                        when is_atlantic_money or is_hofy then '04.04 ns only: hofy or atlantic money'
                        when contract_type_main = 'eor' then '04.05 ns only: eor'
                        when invoice_type != 'PAYMENT' then concat('04.06 ns only: invoice.type = ', invoice_type)
                        when null_contractor_tx_id then '04.07 ns only: missing invoice contractor_tx_id'
                        else '04.00 ns only: '
                    end
            when is_amount_consistent = false
                then
                    case
                        when
                            abs(abs(platform_amount_usd) - abs(diff_usd)) < 5 and abs(platform_amount_usd) > 20 and has_many_je
                            then '02.01 match with issues: many JE, probably duplicated'
                        when has_many_je then '02.02 match with issues: many JE'
                        else '02.00 match with issues: amount not matching'
                    end
            when is_amount_consistent = true then '01. match without issues'
        end as match_case_description,
        *

    from unioned_enriched
),

final as (
    select
        -- PK
        {{ dbt_utils.generate_surrogate_key(['platform_invoice_id', 'ns_invoice_id', 'source', 'ns_journal_entry_id']) }}
            as unique_key,

        -- IDs
        platform_invoice_id,
        ns_journal_entry_id,

        -- Strings
        match_case_description,
        source,
        transaction_type,
        ns_invoice_id,
        ns_transaction_id,
        ns_link_to_inv_invoice_id,
        ns_external_id,
        ns_external_id_prefix,
        ns_external_id_suffix,
        null as ns_memo,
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
        platform_at,

        -- Semi-structured data
        ns_journal_entry_id_array,
        ns_posting_date_array

    from unioned_enriched_mach_case
)

select * from final
