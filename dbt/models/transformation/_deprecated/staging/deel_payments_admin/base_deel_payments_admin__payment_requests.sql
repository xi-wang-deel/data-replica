-- base_deel_payments_admin__payment_requests.sql

{{
    config(
        materialized = 'view',
        schema = 'deel_payments_admin',
        tags = ['hourly', 'transform'],
        enabled = false
    )
}}

with payment_milestones as (
    select
        beneficiary_id,
        payroll_cycle_start,
        payroll_cycle_end,
        max(iff(status = 'CANCELLED', updated_at, null)) as canceled_at,
        max(iff(status = 'FAILED', updated_at, null)) as failed_at,
        max(iff(status = 'PENDING', updated_at, null)) as approved_at,
        max(iff(status = 'COMPLETED', updated_at, null)) as completed_at
    from {{ ref('deel_payments_admin__payment_requests_snapshot') }}
    group by 1, 2, 3
),

final as (
    select
        -- IDs
        aprs.request_id,
        aprs.payment_request_id,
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
        aprs.payer,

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
        pm.canceled_at as request_canceled_at,
        pm.failed_at as request_failed_at,
        pm.approved_at as request_approved_at,
        pm.completed_at as request_completed_at,

        -- JSON
        aprs.psp_request_payload,
        aprs.psp_response_payload,
        aprs.payment_request_payload,
        aprs.beneficiary_details,
        aprs.debtor_details

    from {{ ref('stg_deel_payments_admin__payment_requests') }} as aprs
        left join payment_milestones as pm
            on
                aprs.beneficiary_id = pm.beneficiary_id
                and aprs.payroll_cycle_start = pm.payroll_cycle_start
                and aprs.payroll_cycle_end = pm.payroll_cycle_end
)

select *
from final
