-- int_netsuite_reconciliation_contractor_withdrawals

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['daily']
  )
}}

with ns as ( /* ns transactions */
    select
        internal_org_id,
        reconciliation_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as journal_entry_id
    from {{ ref('int_netsuite_transaction_lines') }}
    where
        account_number in ('132001', '132000')
    group by all
),

joined_data as ( /* contractor withdrawals joined joined with tms */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        m.tms_reconciliation_id,
        ns.journal_entry_id,
        ns.internal_org_id,

        -- Strings
        b.transaction_currency,
        -- Numerics
        b.amount_local_currency as amount_lc,
        b.amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        abs(round(b.amount_local_currency - ns.ns_amount_lc, 2)) as diff_lc,
        diff_lc * b.amount_usd / b.amount_local_currency as diff_usd,
        -- Booleans
        coalesce(b.profile_id = ns.internal_org_id, false) as has_same_profile_id,
        coalesce(m.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        coalesce(ns.ns_transaction_date::date = m.tms_transaction_date::date, false) as is_date_match,
        -- Dates
        substr(b.paid_at, 0, 10) as paid_date,
        ns.ns_transaction_date,
        m.tms_transaction_date
        -- Timestamps
        -- Semi-structured data

    from {{ ref('int_contractor_balances') }} as b
        left join {{ ref('int_contractor_withdrawals_fintech_margin') }} as m
            on b.transaction_id = m.transaction_id
        left join ns
            on m.tms_reconciliation_id = ns.reconciliation_id
    where
        b.transaction_subtype = 'pay_out withdrawal'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id', 'tms_reconciliation_id', 'journal_entry_id', 'tms_transaction_date']) }} as unique_key,
        transaction_id,
        profile_id,
        tms_reconciliation_id,
        journal_entry_id,
        internal_org_id,

        -- Strings
        transaction_currency,
        case
            when is_tms_reconciled = false then 'Case 01: Not TMS Reconciled'
            when journal_entry_id is null then 'Case 02: Missing in NS'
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
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        is_tms_reconciled,
        is_date_match,
        -- Dates
        paid_date,
        ns_transaction_date,
        tms_transaction_date
        -- Timestamps
        -- Semi-structured data

    from joined_data
)

select *
from final
