-- int_netsuite_reconciliation_contractor_withdrawals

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
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id

    from load_netsuite
    group by all
),

netsuite_by_repayment as ( /* ns group by repayment and transaction */
    select
        iff(external_id like 'CLIENT_BALANCE_REFUND%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_repayment_id,
        internal_org_id as ns_internal_org_id,
        transaction_id as ns_transaction_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id

    from load_netsuite
    group by all
),

netsuite_by_payout_fee as ( /* ns group by early payout fee id and transaction */
    select
        iff(external_id like 'EARLY_PAYOUT_FEE%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_payout_fee_id,
        internal_org_id as ns_internal_org_id,
        transaction_id as ns_transaction_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id

    from load_netsuite
    group by all
),

netsuite_by_advance_repayment as ( /* ns group by early payout fee id and transaction */
    select
        iff(external_id like 'ADVANCE_REPAYMENT%', regexp_substr(external_id, '[0-9]+')::int, null) as ns_advance_repayment_id,
        internal_org_id as ns_internal_org_id,
        transaction_date as ns_transaction_date,
        sum(lc_amount) as ns_amount_lc,
        round(sum(usd_amount), 2) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as ns_journal_entry_id

    from load_netsuite
    group by all
),

load_contractor_balances as (  /* contractor balances joined with withdrawals and transaction */
    select
        b.*,
        m.tms_reconciliation_id,
        m.tms_transaction_date,
        ft.item_id

    from {{ ref('int_contractor_balances') }} as b
        left join {{ ref('int_contractor_withdrawals_fintech_margin') }} as m
            on b.transaction_id = m.transaction_id
        left join {{ ref('int_transactions') }} as ft on b.transaction_id = ft.transaction_id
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
        coalesce(da.amount_usd, 0) + coalesce(dafe.amount_usd, 0) as deel_advance_payout_and_fee_amount_usd,
        coalesce(da.amount_local_currency, 0) + coalesce(dafe.amount_local_currency, 0) as deel_advance_payout_and_fee_amount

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
        b.tms_reconciliation_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,

        -- Strings
        'payout_withdrawals' as source,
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
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.tms_transaction_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.tms_transaction_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_reconciliation as ns
            on b.tms_reconciliation_id = ns.ns_reconciliation_id
    where
        b.transaction_subtype = 'pay_out withdrawal'
),

payout_client_refund as ( /* source: payout_client_refund - refunds joined with netsuite by internal_org_id repayment */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.tms_reconciliation_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,
        ns.ns_repayment_id,
        null as ns_payout_fee_id,
        null as ns_advance_repayment_id,

        -- Strings
        'payout_client_refund' as source,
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
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.tms_transaction_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.tms_transaction_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_repayment as ns
            on b.profile_id = ns.ns_internal_org_id and ns.ns_repayment_id = (try_to_number(b.item_id) + 1)
    where b.contract_id = -218
),

early_payout_revenue as ( /* source: early_payout_revenues -  */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.tms_reconciliation_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,
        null as ns_repayment_id,
        ns.ns_payout_fee_id,
        null as ns_advance_repayment_id,

        -- Strings
        'early_payout_revenue' as source,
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
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.tms_transaction_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.tms_transaction_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from load_contractor_balances as b
        left join netsuite_by_payout_fee as ns
            on b.profile_id = ns.ns_internal_org_id and b.transaction_id = ns.ns_payout_fee_id
    where b.contract_id = -204
),

deel_advance_payout_and_fee as ( /* source: deel_advance_payout_and_fee -  */
    select
        -- IDs
        b.transaction_id,
        b.profile_id,
        b.tms_reconciliation_id,
        ns.ns_journal_entry_id,
        ns.ns_internal_org_id,
        null as ns_repayment_id,
        null as ns_payout_fee_id,
        ns.ns_advance_repayment_id,

        -- Strings
        'deel_advance_payout_and_fee' as source,
        b.transaction_currency,

        -- Numerics
        b.deel_advance_payout_and_fee_amount as amount_lc,
        b.deel_advance_payout_and_fee_amount_usd as amount_usd,
        ns.ns_amount_lc,
        ns.ns_amount_usd,
        abs(round(b.deel_advance_payout_and_fee_amount - coalesce(ns.ns_amount_lc, 0), 2)) as diff_lc,
        diff_lc * b.deel_advance_payout_and_fee_amount_usd / b.amount_local_currency as diff_usd,

        -- Booleans
        coalesce(b.profile_id = ns.ns_internal_org_id, false) as has_same_profile_id,
        coalesce(b.tms_reconciliation_id is not null, false) as is_tms_reconciled,
        coalesce(abs(diff_usd) <= 15, false) as is_amount_consistent,
        coalesce(ns.ns_transaction_date::date = b.tms_transaction_date::date, false) as is_date_match,

        -- Dates
        ns.ns_transaction_date,
        b.tms_transaction_date,

        -- Timestamps
        b.paid_at

        -- Semi-structured data

    from contractor_balances_deel_advance as b
        left join netsuite_by_advance_repayment as ns
            on b.profile_id = ns.ns_internal_org_id and b.transaction_id = ns.ns_advance_repayment_id
),

unioned as ( /* union of all logic */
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
),

final as ( /* final table */
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['transaction_id',
                                            'tms_reconciliation_id',
                                            'ns_repayment_id',
                                            'ns_payout_fee_id',
                                            'ns_advance_repayment_id',
                                            'ns_journal_entry_id',
                                            'tms_transaction_date']) }} as unique_key,
        transaction_id,
        profile_id,
        tms_reconciliation_id,
        ns_journal_entry_id,
        ns_internal_org_id,
        ns_repayment_id,
        ns_payout_fee_id,
        ns_advance_repayment_id,

        -- Strings
        source,
        transaction_currency,
        case
            when source = 'payout_withdrawals' and is_tms_reconciled = false then 'Case 01: Not TMS Reconciled'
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
        is_tms_reconciled,
        is_date_match,

        -- Dates
        ns_transaction_date,
        tms_transaction_date,

        -- Timestamps
        paid_at

        -- Semi-structured data

    from unioned
)

select *
from final
