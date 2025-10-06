-- int_fintech_payout_payslip

{{ config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
) }}

with reconciliation_payslips as ( /*TMS payslip*/
    select
        deel_platform_id,
        financial_account_id,
        transaction_amount as tms_amount,
        transaction_amount_usd as tms_amount_usd,
        fee as tms_fee,
        count_tms_transactions,
        count_tms_reconciliations,
        deel_platform_type,
        currency as tms_currency,
        is_tms_reconciled,
        has_outgoing_amount,
        transaction_created_date as tms_transaction_created_date,
        financial_transaction_id_array,
        reconciliation_id_array,
        transaction_amount_array as tms_amount_array

    from {{ ref('int_reconciliation_payslips') }}
),

base_automations as ( /*capture is_dry_run flag*/
    select
        pp.payment_request_id,
        max(pa.is_dry_run) as is_dry_run
    from {{ ref('stg_deel_payments__payment_automations') }} as pa
        inner join {{ ref('base_deel_payments__payment') }} as pp
            on pa.payment_id = pp.payment_id
        left join {{ ref('int_payments_method') }} as m
            on pp.method_uuid = m.payment_method_uuid
    group by all
),

payment_requests as (/* payment request payout packages */
    select
        request_id,
        legal_entity_id,
        payroll_event_id,
        beneficiary_profile_id,
        payout_package_id,
        beneficiary_id,
        provider as debtor_provider,
        beneficiary_name,
        purpose_code,
        product,
        status,
        employment_country,
        currency,
        payout_type,
        payer,
        amount,
        amount_usd,
        payroll_cycle_start,
        payroll_cycle_end
    from {{ ref('int_payment_requests') }}
    where
        payout_type ilike '%salary'
        or payout_type ilike '%offcycle'
),

payslips as ( /*payslips*/
    select
        payslip_id,
        contract_id,
        contract_oid,
        payroll_event_external_id,
        payslip_publishing_status,
        payslip_status,
        payroll_event_type,
        net_pay,

        payslip_published_at,
        cycle_start_date,
        cycle_end_date
    from {{ ref('int_payslip_enriched') }}
    where payslip_deleted_at is null
),

payslips_published as ( /*filter only published payslips*/
    select *
    from payslips
    where payslip_status = 'published'
),

multiple_published_payslip as (
    select
        payroll_event_external_id,
        contract_oid,
        payroll_event_type,
        cycle_start_date,
        cycle_end_date,
        count(*) as count_payslips,
        array_agg(distinct payslip_id) as payslip_id_same_cycle_array
    from payslips_published
    group by all
    having count(*) > 1 --two or more published payslip per cycle
),

deleted_payslips as (
    select payslip_id
    from {{ ref('stg_deel_public__payslips') }}
    where
        payslip_deleted_at is not null
),

base_payout_packages as ( /* join payout packages with payslips*/
    select
        pr.*,
        ba.*,
        p.*,
        mpp.payroll_event_external_id is not null as has_multiple_payslips_same_cycle,
        mpp.payslip_id_same_cycle_array
    from payment_requests as pr
        inner join payslips_published as p
            on
                pr.payroll_event_id = p.payroll_event_external_id
                and pr.beneficiary_id = p.contract_oid
        left join multiple_published_payslip as mpp
            on
                pr.payroll_event_id = mpp.payroll_event_external_id
                and pr.beneficiary_id = mpp.contract_oid
        left join base_automations as ba
            on pr.request_id = ba.payment_request_id
),

joined as (/* join payout packages with tms*/
    select
        coalesce(p.payslip_id, rp.deel_platform_id) as payslip_id,
        p.* exclude (payslip_id),
        rp.*,
        p.amount as payout_package_amount,
        p.amount_usd as payout_package_amount_usd,
        p.net_pay as payslip_net_pay_lc,
        dp.payslip_id is not null as is_deleted_payslip,
        ps.payslip_id is not null as has_tms_valid_payslip_id,
        datediff(days, rp.tms_transaction_created_date, p.payroll_cycle_end) as days_cycle_end_tms_transaction
    from base_payout_packages as p
        full outer join reconciliation_payslips as rp
            on p.payslip_id = rp.deel_platform_id
        left join deleted_payslips as dp
            on rp.deel_platform_id = dp.payslip_id
        left join payslips as ps
            on rp.deel_platform_id = ps.payslip_id
),

joined_match_case as (/*create match cases and booleans for joined data */
    select
        request_id,
        legal_entity_id,
        payroll_event_id,
        beneficiary_profile_id,
        payout_package_id,
        payslip_id,
        contract_id,
        contract_oid,
        deel_platform_id,
        financial_account_id,
        payroll_event_external_id,

        debtor_provider,
        payslip_publishing_status,
        beneficiary_name,
        purpose_code,
        product,
        status,
        employment_country,
        currency,
        payout_type,
        payer,
        payslip_status,
        tms_currency,

        div0(payout_package_amount_usd, payout_package_amount) as fx_rate,
        payout_package_amount,
        payout_package_amount_usd,
        payslip_net_pay_lc,
        payslip_net_pay_lc * fx_rate as payslip_net_pay_usd,
        tms_amount,
        tms_amount_usd,
        tms_fee,
        tms_fee * div0(tms_amount_usd, tms_amount) as tms_fee_usd,
        coalesce(payslip_net_pay_lc, 0) - coalesce(tms_amount, 0) + coalesce(tms_fee, 0) as unpaid_amount_lc,
        unpaid_amount_lc * fx_rate as unpaid_amount_usd,
        coalesce(payout_package_amount, 0) - coalesce(tms_amount, 0) + coalesce(tms_fee, 0) as package_unpaid_amount_lc,
        package_unpaid_amount_lc * fx_rate as package_unpaid_amount_usd,
        abs(unpaid_amount_lc) < 1 or abs(unpaid_amount_usd) < 1 as is_payslip_amount_consistent,
        abs(package_unpaid_amount_lc) < 1 or abs(package_unpaid_amount_usd) < 1 as is_package_amount_consistent,
        case
            when tms_amount_usd is null then null
            when is_payslip_amount_consistent = true and abs(days_cycle_end_tms_transaction) > 21 then '01.04 Match without issues | wrong date'
            when is_payslip_amount_consistent = true then '01.01 Match without issues'
            when is_package_amount_consistent = true then '01.02 Match without issues | payout_package_amount'
            when abs(unpaid_amount_lc) < 3 or abs(package_unpaid_amount_lc) < 1 then '01.03 Match without issues | small diff'
            when abs(unpaid_amount_usd) > 100000 then '02.04 Match with issues | +big diff (100.000)'
            when abs(unpaid_amount_usd) > 10000 then '02.03 Match with issues | +big diff (10.000)'
            when abs(unpaid_amount_usd) > 1 and count_tms_reconciliations = 1 then '02.01 Match with issues | one reconciliation'
            when abs(unpaid_amount_usd) > 1 and count_tms_reconciliations > 1 then '02.02 Match with issues | many reconciliations'
            else '99. amount check'
        end as platform_tms_join_match_case_diff,
        count_tms_transactions,
        count_tms_reconciliations,
        days_cycle_end_tms_transaction,

        -- Booleans
        is_tms_reconciled and payslip_id is not null as has_platform_tms_join,
        is_dry_run,
        coalesce(is_tms_reconciled, false) as is_tms_reconciled,
        iff(payout_package_amount = 0.01, true, false) as is_payroll_test,
        count(*) over (partition by payslip_id) > 1 as is_duplicate_payslip,
        sum(iff(is_payroll_test, 1, 0)) over (partition by payslip_id) > 0 as is_payslip_with_payroll_test,
        debtor_provider = 'external' as is_external_debtor_provider,
        has_tms_valid_payslip_id,
        is_deleted_payslip,
        has_multiple_payslips_same_cycle,

        payslip_published_at,
        tms_transaction_created_date,
        payroll_cycle_start,
        payroll_cycle_end,

        tms_amount_array,
        financial_transaction_id_array,
        reconciliation_id_array,
        payslip_id_same_cycle_array
    from joined
),

wrong_allocation as ( /*try to find cases where it's platform only, but likely with reconciliation errors by comparing the unpaid_at*/
    select
        b2.payslip_id, --payslip only
        array_agg(b1.payslip_id) as possible_payslip_id_array,
        array_agg(to_variant(b1.reconciliation_id_array)) as possible_reconciliation_id_array
    from joined_match_case as b1
        inner join joined_match_case as b2
            on
                b1.contract_oid = b2.contract_oid
                and abs(round(b1.unpaid_amount_lc, 0) + round(b2.unpaid_amount_lc, 0)) < 3 -- check if amounts have a match
                and abs(datediff(month, b1.payroll_cycle_start, b2.payroll_cycle_start)) <= 2 -- if the dates are close
                and b1.is_tms_reconciled = true --b1 should be reconciled
                and coalesce(b2.is_tms_reconciled, false) = false --b2 should be null or not reconciled
                and abs(b1.unpaid_amount_lc) > 100 --b1 should have extra unpaid amount
    group by all
),

joined_match_case_with_allocatioon as (
    select
        j.*,
        w.possible_payslip_id_array,
        w.possible_reconciliation_id_array
    from joined_match_case as j
        left join wrong_allocation as w
            on j.payslip_id = w.payslip_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payslip_id', 'request_id', 'financial_transaction_id_array']) }}
            as unique_key,
        request_id,
        legal_entity_id,
        payroll_event_id,
        beneficiary_profile_id,
        payout_package_id,
        payslip_id,
        contract_id,
        contract_oid,
        deel_platform_id,
        financial_account_id,
        payroll_event_external_id,

        -- Strings
        debtor_provider,
        payslip_publishing_status,
        beneficiary_name,
        purpose_code,
        product,
        status,
        employment_country,
        currency,
        payout_type,
        payer,
        payslip_status,
        tms_currency,
        case
            when
                payout_package_id is not null and is_tms_reconciled and is_external_debtor_provider = true
                then '02.05 Match with issues | external debtor provider'
            when
                payout_package_id is not null and deel_platform_id is null and is_external_debtor_provider = true
                then '03.02 Payslip only | external debtor provider'
            when
                payout_package_id is not null and deel_platform_id is null and debtor_provider is null
                then '03.05 Payslip only | provider is null, likely paid externally'
            when
                payout_package_id is not null and deel_platform_id is null and possible_reconciliation_id_array is not null
                then '03.03 Payslip only | has possible pair'
            when
                payout_package_id is not null and deel_platform_id is null and has_multiple_payslips_same_cycle = true
                then '03.04 Payslip only | has 2+ payslips per cycle'

            when payout_package_id is not null and deel_platform_id is null then '03.01 Payslip only'
            when payout_package_id is null and is_tms_reconciled = true and deel_platform_id is null then '04.01 TMS Only | null deel_platform_id'
            when
                payout_package_id is null and is_tms_reconciled and is_deleted_payslip = true
                then '04.02.1 TMS Only | payslip_id is deleted'
            when
                payout_package_id is null and is_tms_reconciled and has_tms_valid_payslip_id = true
                then '04.02.2 TMS Only | payslip_id not published'
            when payout_package_id is null and is_tms_reconciled and has_tms_valid_payslip_id = false then '04.02.3 TMS Only | payslip does not exist'
            when is_tms_reconciled = false or is_tms_reconciled is null then '04.03. TMS Only | Not reconciled'
            when has_platform_tms_join then platform_tms_join_match_case_diff
        end as match_case_description,

        -- Numerics
        payout_package_amount,
        payout_package_amount_usd,
        payslip_net_pay_lc,
        payslip_net_pay_usd,
        tms_amount,
        tms_amount_usd,
        tms_fee,
        tms_fee_usd,
        unpaid_amount_lc,
        unpaid_amount_usd,
        package_unpaid_amount_lc,
        package_unpaid_amount_usd,
        count_tms_transactions,
        count_tms_reconciliations,
        days_cycle_end_tms_transaction,

        -- Booleans
        iff(left(match_case_description, 2) = '01', true, false) as is_amount_consistent,
        has_platform_tms_join,
        is_dry_run,
        is_tms_reconciled,
        is_payroll_test,
        is_duplicate_payslip,
        is_payslip_with_payroll_test,
        is_external_debtor_provider,
        has_tms_valid_payslip_id,
        has_multiple_payslips_same_cycle,
        is_payslip_amount_consistent,
        is_package_amount_consistent,

        -- Dates
        -- Timestamps
        payslip_published_at,
        tms_transaction_created_date,
        payroll_cycle_start,
        payroll_cycle_end,

        -- Semi-structured data
        tms_amount_array,
        financial_transaction_id_array,
        reconciliation_id_array,
        possible_payslip_id_array,
        possible_reconciliation_id_array,
        payslip_id_same_cycle_array
    from joined_match_case_with_allocatioon
)

select *
from final
