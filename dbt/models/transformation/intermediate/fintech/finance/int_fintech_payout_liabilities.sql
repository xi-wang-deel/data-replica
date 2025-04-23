-- int_fintech_payout_liabilities

{{ config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with load_forex as (
    select *
    from {{ ref('int_forex') }}
),

base_tms as (
    select
        *
    from {{ ref('int_reconciliation_liabilities') }}
),

base_liabilities as (
    select
        -- liability_report_items
        lri.deel_liability_report_item_id,
        lri.deel_liability_report_id,
        lri.third_party_id,
        lri.payroll_event_id,
        lri.payroll_package_id,
        lri.third_party_name as liability_report_third_party_name,
        lri.amount as liability_report_amount_lc,
        lri.liability_report_created_at,

        -- payout_packages
        fpp.country as payout_package_country,
        fpp.payout_type as payout_package_payout_type,
        fpp.status as payout_package_status,
        fpp.informational_status as payout_package_informational_status,
        fpp.currency as payout_package_currency,
        fpp.amount as payout_package_amount_lc,
        fpp.payout_package_id,
        div0(fpp.amount, fx_pp.fx_rate)::number(38, 2) as payout_package_amount_usd,
        fpp.created_at as payout_package_created_at,

        -- fact_payout_requests
        fpr.invoice_id as payout_request_invoice_id,
        fpr.payout_request_id,
        fpr.amount as payout_request_amount_lc,
        fpr.last_request_created_at as payout_request_last_request_created_at,
        fpr.last_request_approved_at as payout_request_last_request_approved_at,
        fpr.last_request_payment_done_at as payout_request_last_request_payment_done_at


    from {{ ref('stg_deel_employment__payout_packages') }} as fpp
        left join {{ ref('int_deel_liability_report_items') }} as lri on lri.payroll_event_id = fpp.payroll_event_id
        left join {{ ref('int_payout_requests_enriched') }} as fpr
            on
                fpp.payout_package_id = fpr.payout_package_id
                and fpr.contract_oid is null
                and fpr.payout_request_deleted_at is null
                and fpr.status = 'PAID'
        left join load_forex as fx_pp
            on
                fx_pp.from_currency = 'USD'
                and fpp.currency = fx_pp.to_currency
                and fpp.created_at::date = fx_pp.conversion_date
    where
        fpp.payout_type in ('GP_LIABILITIES', 'EOR_LIABILITIES', 'EOR_BENEFITS', 'CORPORATE_LIABILITIES')
        and fpp.deleted_at is null
        and fpr.payroll_event_id is not null
),

joined as (
    select
        iff(l.payout_package_id is not null, true, false) as is_liability_paid,
        coalesce(t.is_reconciled, false) as is_tms_reconciled,
        count(*) over (partition by l.deel_liability_report_item_id, t.tms_reconciliation_id) as count_duplicated_liaibility_report_item,
        iff(count_duplicated_liaibility_report_item > 1, true, false) as is_duplicated_liability_report_item,
        iff(t.tms_reconciliation_id is not null and l.deel_liability_report_item_id is null, true, false) as is_reconciliation_without_liability,
        l.*,
        t.* exclude (deel_liability_report_item_id)

    from base_liabilities as l
        full outer join base_tms as t on l.deel_liability_report_item_id = t.deel_liability_report_item_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['payout_request_id', 'deel_liability_report_item_id', 'financial_transaction_id']) }}
            as unique_key,
        deel_liability_report_item_id,
        deel_liability_report_id,
        third_party_id,
        payroll_event_id,
        payroll_package_id,
        payout_request_invoice_id,
        payout_request_id,
        payout_package_id,
        financial_transaction_id,
        tms_reconciliation_id,
        deel_platform_oid,
        deel_platform_type,

        -- Strings
        liability_report_third_party_name,
        payout_package_country,
        payout_package_payout_type,
        payout_package_status,
        payout_package_informational_status,
        payout_package_currency,

        -- Numerics
        count_duplicated_liaibility_report_item,
        payout_package_amount_lc,
        payout_package_amount_usd,
        payout_request_amount_lc,
        liability_report_amount_lc,
        transaction_amount_lc,
        transaction_amount_usd,

        -- Booleans
        is_liability_paid,
        is_tms_reconciled,
        is_duplicated_liability_report_item,
        is_reconciliation_without_liability,

        -- Dates

        -- Timestamps
        payout_package_created_at,
        liability_report_created_at,
        payout_request_last_request_created_at,
        payout_request_last_request_approved_at,
        payout_request_last_request_payment_done_at,
        transaction_created_at

    from joined
)

select *
from final
