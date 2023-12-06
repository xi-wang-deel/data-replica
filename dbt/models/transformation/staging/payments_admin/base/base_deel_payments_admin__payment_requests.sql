-- base_deel_payments_admin__payment_requests.sql

{{
    config(
        materialized = "view",
        schema = "payments_admin",
        tags = ["hourly", "transform"]
    )
}}

with canceled_payments as (
    select
        beneficiary_id,
        payroll_cycle_start,
        payroll_cycle_end,
        max(updated_at) as canceled_at
    from {{ ref('payment_request_snapshot') }}
    where true
        and status = 'CANCELED'
    group by 1,2,3
),

failed_payments as (
    select
        beneficiary_id,
        payroll_cycle_start,
        payroll_cycle_end,
        max(updated_at) as failed_at
    from {{ ref('payment_request_snapshot') }}
    where true
        and status = 'FAILED'
    group by 1,2,3
),

approved_payments as (
    select
        beneficiary_id,
        payroll_cycle_start,
        payroll_cycle_end,
        max(updated_at) as approved_at
    from {{ ref('payment_request_snapshot') }}
    where true
        and status = 'PENDING'
    group by 1,2,3
),

completed_payments as (
    select
        beneficiary_id,
        payroll_cycle_start,
        payroll_cycle_end,
        max(updated_at) as completed_at
    from {{ ref('payment_request_snapshot') }}
    where true
        and status = 'COMPLETED'
    group by 1,2,3
),

final as (
    select
        -- IDs
        aprs.request_id,
        aprs.external_id,
        aprs.legal_entity_id,
        aprs.payroll_id,
        aprs.beneficiary_id,
        aprs.beneficiary_profile_id,
        aprs.payout_package_id,

        -- Strings
        aprs.manual_psp,
        aprs.purpose_code,
        aprs.product,
        aprs.status,
        aprs.employment_country,
        aprs.initiated_via,
        aprs.legal_entity_name,
        aprs.beneficiary_name,
        aprs.beneficiary_type,
        aprs.beneficiary_bank_name,
        aprs.beneficiary_account_number,
        aprs.debtor_provider,
        aprs.payment_reference,
        aprs.currency,
        aprs.payout_type,

        -- Numerics
        aprs.amount,

        -- Booleans
        aprs.payroll_is_offcycle,

        -- Dates
        aprs.payroll_cycle_start,
        aprs.payroll_cycle_end,

        -- Timestamps
        aprs.max_arrival_time,
        aprs.request_initiated_at,
        aprs.request_created_at,
        aprs.request_updated_at,
        aprs.request_deleted_at,
        cap.canceled_at as request_canceled_at,
        fp.failed_at as request_failed_at,
        ap.approved_at as request_approved_at,
        cop.completed_at as request_completed_at,

        -- JSON
        aprs.psp_request_payload,
        aprs.psp_response_payload,
        aprs.payment_request_payload,
        aprs.beneficiary_details,
        aprs.debtor_details

    from {{ ref('stg_deel_payments_admin__payment_requests') }} as aprs
    left join canceled_payments as cap
        on aprs.beneficiary_id = cap.beneficiary_id
        and aprs.payroll_cycle_start = cap.payroll_cycle_start
        and aprs.payroll_cycle_end = cap.payroll_cycle_end
    left join failed_payments as fp
        on aprs.beneficiary_id = fp.beneficiary_id
        and aprs.payroll_cycle_start = fp.payroll_cycle_start
        and aprs.payroll_cycle_end = fp.payroll_cycle_end
    left join approved_payments as ap
        on aprs.beneficiary_id = ap.beneficiary_id
        and aprs.payroll_cycle_start = ap.payroll_cycle_start
        and aprs.payroll_cycle_end = ap.payroll_cycle_end
    left join completed_payments as cop
        on aprs.beneficiary_id = cop.beneficiary_id
        and aprs.payroll_cycle_start = cop.payroll_cycle_start
        and aprs.payroll_cycle_end = cop.payroll_cycle_end
)

select *
from final
