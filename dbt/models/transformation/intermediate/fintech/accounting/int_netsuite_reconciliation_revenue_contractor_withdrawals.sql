-- int_netsuite_reconciliation_revenue_contractor_withdrawals

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with base_ns as ( /* ns transactions */
    select
        case
            when reconciliation_id like '%[^0-9]%' then null --exclude reconciliation_id that contain text, should be only numeric
            else reconciliation_id
        end as reconciliation_id,
        account_number as ns_account_number,
        account_description,
        account_name,
        account_type,
        journal_entry_id,
        lc_amount as ns_amount_lc,
        usd_amount as ns_amount_usd,
        transaction_date as ns_transaction_date

    from {{ ref('int_netsuite_transaction_lines') }}
    where
        try_cast(account_number as number) in (400018, 400009, 400017, 400011) --exclude strings from account number
        and reversal_date is null
    group by all
),

withdrawal_revenue as ( /* withdrawal revenue in local currency, not in the contractor_withdrawals_fintech_margin data model */
    select
        transaction_id,
        sum(revenue_in_local_currency) as revenue_local_currency
    from {{ ref('fact_revenues_base') }}
    where
        revenue_category = 'Fintech withdrawal'
    group by all
),

contractor_withdrawals_fintech_margin as ( /*withdrawal revenue*/
    select
        fm.*,
        wr.revenue_local_currency
    from {{ ref('int_contractor_withdrawals_fintech_margin') }} as fm
        left join withdrawal_revenue as wr
            on fm.transaction_id = wr.transaction_id
),

base_ns_agg as ( /*aggregate ns data in the reconciliation granularity */
    select
        reconciliation_id,
        sum(ns_amount_lc) as ns_amount_lc,
        sum(ns_amount_usd) as ns_amount_usd,
        array_to_string(array_agg(journal_entry_id), ',') as journal_entry_id,
        max(ns_transaction_date) as ns_transaction_date,

        /* per revenue stream */
        sum(iff(ns_account_number = 400018, ns_amount_lc, 0)) as ns_payout_variable_lc,
        sum(iff(ns_account_number = 400018, ns_amount_usd, 0)) as ns_payout_variable_usd,
        sum(iff(ns_account_number = 400009, ns_amount_lc, 0)) as ns_payout_fx_spread_lc,
        sum(iff(ns_account_number = 400009, ns_amount_usd, 0)) as ns_payout_fx_spread_usd,
        sum(iff(ns_account_number = 400017, ns_amount_lc, 0)) as ns_payout_fixed_lc,
        sum(iff(ns_account_number = 400017, ns_amount_usd, 0)) as ns_payout_fixed_usd,
        sum(iff(ns_account_number = 400011, ns_amount_lc, 0)) as ns_payout_cross_border_lc,
        sum(iff(ns_account_number = 400011, ns_amount_usd, 0)) as ns_payout_cross_border_usd
    from base_ns
    group by all
),

base_cw as ( /*aggregate the revenue per reconciliation */
    select
        c.tms_reconciliation_id,
        c.tms_transaction_date,
        array_to_string(array_agg(c.withdrawal_id), ',') as withdrawal_id,
        max(c.withdrawal_created_at) as withdrawal_created_at,
        sum(c.payout_exchange_fixed_revenue) as payout_exchange_fixed_revenue,
        sum(c.payout_exchange_fixed_revenue_usd) as payout_exchange_fixed_revenue_usd,
        sum(c.payout_exchange_variable_revenue) as payout_exchange_variable_revenue,
        sum(c.payout_exchange_variable_revenue_usd) as payout_exchange_variable_revenue_usd,
        sum(c.provider_cross_border_revenue) as provider_cross_border_revenue,
        sum(c.provider_fixed_revenue) as provider_fixed_revenue,
        sum(c.provider_fixed_revenue_usd) as provider_fixed_revenue_usd,
        sum(c.provider_variable_revenue) as provider_variable_revenue,
        sum(c.provider_variable_revenue_usd) as provider_variable_revenue_usd,
        sum(c.fx_payout_spread_revenue) as fx_payout_spread_revenue,
        sum(c.fx_payout_spread_revenue_usd) as fx_payout_spread_revenue_usd,
        sum(c.revenue_local_currency) as fintech_revenue_lc,
        sum(c.fintech_revenue_usd) as fintech_revenue_usd,
        sum(c.fintech_revenue_reconciliation_usd) as fintech_revenue_reconciliation_usd,

        /*match ns general ledger (accounts)*/
        coalesce(sum(c.payout_exchange_variable_revenue), 0) + coalesce(sum(c.provider_variable_revenue), 0) as payout_variable_lc,
        coalesce(sum(c.payout_exchange_variable_revenue_usd), 0) + coalesce(sum(c.provider_variable_revenue_usd), 0) as payout_variable_usd,
        coalesce(sum(c.provider_fixed_revenue), 0) + coalesce(sum(c.payout_exchange_fixed_revenue), 0) as payout_fixed_lc,
        coalesce(sum(c.provider_fixed_revenue_usd), 0) + coalesce(sum(c.payout_exchange_fixed_revenue_usd), 0) as payout_fixed_usd,
        coalesce(sum(c.fx_payout_spread_revenue), 0) as payout_fx_spread_lc,
        coalesce(sum(c.fx_payout_spread_revenue_usd), 0) as payout_fx_spread_usd,
        coalesce(sum(c.provider_cross_border_revenue), 0) as payout_cross_border_lc,
        coalesce(sum(c.provider_cross_border_revenue_usd), 0) as payout_cross_border_usd
    from contractor_withdrawals_fintech_margin as c
    where
        c.fintech_revenue_usd > 0
        and c.is_deel_card = false
    group by all
),

joined_data as (
    select
        -- IDs
        c.tms_reconciliation_id,
        n.reconciliation_id as ns_reconciliation_id,
        r.deel_platform_id,
        c.withdrawal_id,
        n.journal_entry_id,

        -- Strings
        r.deel_platform_type,
        case
            when n.reconciliation_id is not null and c.tms_reconciliation_id is not null then 'ns and withdrawal'
            when n.reconciliation_id is null and c.tms_reconciliation_id is not null then 'only withdrawal'
            when n.reconciliation_id is not null and c.tms_reconciliation_id is null then 'only ns'
        end as type,
        -- Numerics
        c.fintech_revenue_reconciliation_usd,
        c.fintech_revenue_lc,
        c.fintech_revenue_usd,
        abs(n.ns_amount_lc) as ns_amount_lc,
        abs(n.ns_amount_usd) as ns_amount_usd,
        coalesce(div0(n.ns_amount_usd, n.ns_amount_lc), div0(c.fintech_revenue_usd, c.fintech_revenue_lc)) as fx_ratio,
        round(coalesce(abs(c.fintech_revenue_lc), 0) - coalesce(abs(n.ns_amount_lc), 0), 2) as diff_lc,
        diff_lc * fx_ratio as diff_usd,

        c.payout_variable_lc,
        c.payout_variable_usd,
        c.payout_fixed_lc,
        c.payout_fixed_usd,
        c.payout_fx_spread_lc,
        c.payout_fx_spread_usd,
        c.payout_cross_border_lc,
        c.payout_cross_border_usd,
        coalesce(c.payout_variable_lc, 0) + coalesce(c.payout_fixed_lc, 0) + coalesce(c.payout_fx_spread_lc, 0) + coalesce(c.payout_cross_border_lc, 0) as fintech_payout_revenue_lc,
        coalesce(c.payout_variable_usd, 0) + coalesce(c.payout_fixed_usd, 0) + coalesce(c.payout_fx_spread_usd, 0) + coalesce(c.payout_cross_border_usd, 0) as fintech_payout_revenue_usd,
        n.ns_payout_variable_lc,
        n.ns_payout_variable_usd,
        n.ns_payout_fixed_lc,
        n.ns_payout_fixed_usd,
        n.ns_payout_fx_spread_lc,
        n.ns_payout_fx_spread_usd,
        n.ns_payout_cross_border_lc,
        n.ns_payout_cross_border_usd,
        (coalesce(n.ns_payout_variable_lc, 0) - coalesce(c.payout_variable_lc, 0)) * fx_ratio as diff_payout_variable_usd,
        (coalesce(n.ns_payout_fixed_lc, 0) - coalesce(c.payout_fixed_lc, 0)) * fx_ratio as diff_payout_fixed_usd,
        (coalesce(n.ns_payout_fx_spread_lc, 0) - coalesce(c.payout_fx_spread_lc, 0)) * fx_ratio as diff_payout_fx_spread_usd,
        (coalesce(n.ns_payout_cross_border_lc, 0) - coalesce(c.payout_cross_border_lc, 0)) * fx_ratio as diff_payout_cross_border_usd,

        -- Booleans
        coalesce(c.tms_transaction_date::date = n.ns_transaction_date::date, false) as is_date_match,
        coalesce(abs(diff_payout_variable_usd) < 1, false) as is_variable_amount_consistent,
        coalesce(abs(diff_payout_fixed_usd) < 1, false) as is_fixed_amount_consistent,
        coalesce(abs(diff_payout_fx_spread_usd) < 1, false) as is_fx_spread_amount_consistent,
        coalesce(abs(diff_payout_cross_border_usd) < 1, false) as is_cross_border_amount_consistent,
        is_variable_amount_consistent and is_fixed_amount_consistent and is_fx_spread_amount_consistent and is_cross_border_amount_consistent
            as is_all_gl_amount_consistent,
        coalesce(abs(diff_usd) < 1, false) as is_amount_consistent,
        is_amount_consistent = is_all_gl_amount_consistent as is_match_amount_consistent,
        -- Dates
        -- Timestamps
        c.tms_transaction_date as tms_transaction_created_at,
        c.withdrawal_created_at,
        n.ns_transaction_date
        -- Semi-structured data

    from base_cw as c
        left join base_ns_agg as n
            on c.tms_reconciliation_id = n.reconciliation_id
        left join {{ ref('int_treasury_reconciliations') }} as r
            on r.reconciliation_id = coalesce(c.tms_reconciliation_id, n.reconciliation_id)
),

union_data as ( /* union data from withdrawal with reconciliations that are ns only*/
    select
        tms_reconciliation_id,
        ns_reconciliation_id,
        withdrawal_id,
        journal_entry_id,
        deel_platform_type,
        fintech_revenue_lc,
        fintech_revenue_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,

        payout_variable_lc,
        payout_variable_usd,
        payout_fixed_lc,
        payout_fixed_usd,
        payout_fx_spread_lc,
        payout_fx_spread_usd,
        payout_cross_border_lc,
        payout_cross_border_usd,
        fintech_payout_revenue_lc,
        fintech_payout_revenue_usd,

        ns_payout_variable_lc,
        ns_payout_variable_usd,
        ns_payout_fixed_lc,
        ns_payout_fixed_usd,
        ns_payout_fx_spread_lc,
        ns_payout_fx_spread_usd,
        ns_payout_cross_border_lc,
        ns_payout_cross_border_usd,

        diff_payout_variable_usd,
        diff_payout_fixed_usd,
        diff_payout_fx_spread_usd,
        diff_payout_cross_border_usd,

        fintech_revenue_reconciliation_usd,
        is_amount_consistent,
        is_variable_amount_consistent,
        is_fixed_amount_consistent,
        is_fx_spread_amount_consistent,
        is_cross_border_amount_consistent,
        is_all_gl_amount_consistent,
        is_match_amount_consistent,
        is_date_match,

        tms_transaction_created_at,
        withdrawal_created_at,
        ns_transaction_date
    from joined_data

    union all

    /*ns only transactions*/
    select
        null as tms_reconciliation_id,
        reconciliation_id as ns_reconciliation_id,
        null as withdrawal_id,
        journal_entry_id,
        null as deel_platform_type,
        null as fintech_revenue_lc,
        null as fintech_revenue_usd,
        ns_amount_lc,
        ns_amount_usd,
        ns_amount_lc as diff_lc,
        ns_amount_usd as diff_usd,

        null as payout_variable_lc,
        null as payout_variable_usd,
        null as payout_fixed_lc,
        null as payout_fixed_usd,
        null as payout_fx_spread_lc,
        null as payout_fx_spread_usd,
        null as payout_cross_border_lc,
        null as payout_cross_border_usd,
        null as fintech_payout_revenue_lc,
        null as fintech_payout_revenue_usd,
        ns_payout_variable_lc,
        ns_payout_variable_usd,
        ns_payout_fixed_lc,
        ns_payout_fixed_usd,
        ns_payout_fx_spread_lc,
        ns_payout_fx_spread_usd,
        ns_payout_cross_border_lc,
        ns_payout_cross_border_usd,
        ns_payout_variable_usd as diff_payout_variable_usd,
        ns_payout_fixed_usd as diff_payout_fixed_usd,
        ns_payout_fx_spread_usd as diff_payout_fx_spread_usd,
        ns_payout_cross_border_usd as diff_payout_cross_border_usd,

        null as fintech_revenue_reconciliation_usd,
        false as is_amount_consistent,
        false as is_variable_amount_consistent,
        false as is_fixed_amount_consistent,
        false as is_fx_spread_amount_consistent,
        false as is_cross_border_amount_consistent,
        false as is_all_gl_amount_consistent,
        false as is_match_amount_consistent,
        false as is_date_match,
        null as tms_transaction_created_at,
        null as withdrawal_created_at,
        ns_transaction_date
    from base_ns_agg as b
    where
        not exists (
            select 1
            from base_cw as t
            where t.tms_reconciliation_id = b.reconciliation_id
        )
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['tms_reconciliation_id', 'withdrawal_id', 'journal_entry_id', 'tms_transaction_created_at']) }}
            as unique_key,
        coalesce(tms_reconciliation_id, ns_reconciliation_id) as reconciliation_id,
        withdrawal_id,
        journal_entry_id,

        -- Strings
        deel_platform_type,
        case
            when journal_entry_id is not null and withdrawal_id is not null then 'ns and withdrawal'
            when journal_entry_id is null and withdrawal_id is not null then 'only withdrawal'
            when journal_entry_id is not null and withdrawal_id is null then 'only ns'
        end as source,
        case
            when tms_reconciliation_id is null and withdrawal_id is not null then 'Case 01: Not TMS Reconciled'
            when journal_entry_id is null then 'Case 02: Missing in NS'
            when withdrawal_id is null then 'Case 03: NS Only'
            when abs(diff_usd) < 1 then 'Case 04: USD amount Match'
            when abs(diff_usd) <= 15 then 'Case 05: Small diff (< 15)'
            when abs(diff_usd) > 15 then 'Case 06: Big diff (15 +)'
            else 'Case 99: other'
        end as match_case_description,

        -- Numerics
        fintech_revenue_reconciliation_usd,
        fintech_revenue_lc,
        fintech_revenue_usd,
        ns_amount_lc,
        ns_amount_usd,
        diff_lc,
        diff_usd,

        payout_variable_lc,
        payout_variable_usd,
        payout_fixed_lc,
        payout_fixed_usd,
        payout_fx_spread_lc,
        payout_fx_spread_usd,
        payout_cross_border_lc,
        payout_cross_border_usd,
        fintech_payout_revenue_lc,
        fintech_payout_revenue_usd,
        ns_payout_variable_lc,
        ns_payout_variable_usd,
        ns_payout_fixed_lc,
        ns_payout_fixed_usd,
        ns_payout_fx_spread_lc,
        ns_payout_fx_spread_usd,
        ns_payout_cross_border_lc,
        ns_payout_cross_border_usd,
        diff_payout_variable_usd,
        diff_payout_fixed_usd,
        diff_payout_fx_spread_usd,
        diff_payout_cross_border_usd,
        -- Booleans
        is_date_match,
        is_variable_amount_consistent,
        is_fixed_amount_consistent,
        is_fx_spread_amount_consistent,
        is_cross_border_amount_consistent,
        is_all_gl_amount_consistent,
        is_match_amount_consistent,
        is_amount_consistent,
        -- Dates
        ns_transaction_date,
        -- Timestamps
        tms_transaction_created_at,
        withdrawal_created_at


    from union_data
)

select *
from final
