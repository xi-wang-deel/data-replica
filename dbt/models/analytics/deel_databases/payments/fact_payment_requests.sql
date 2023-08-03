{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

with base_payment_request_timestamps as (
    select
        request_id,

        request_canceled_at,
        request_failed_at,
        request_approved_at,
        request_completed_at
    from {{ ref('base_deel_payments_admin__payment_requests') }}
),

conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('int_forex') }}
),

payout_packages as (
    select
        payout_package_id,
        created_at,
        package_name,
        is_ocp
    from {{ ref('int_payout_packages') }}
)

select
    -- IDs
    prs.request_id,
    prs.external_id,
    prs.legal_entity_id,
    prs.payroll_id,
    prs.beneficiary_id,
    prs.beneficiary_profile_id,
    prs.payout_package_id,

    -- Strings
    prs.manual_psp,
    prs.legal_entity_name,
    prs.beneficiary_name,
    prs.beneficiary_type,
    prs.purpose_code,
    prs.product,
    prs.status,
    prs.employment_country,
    prs.initiated_via,
    prs.beneficiary_bank_name,
    prs.beneficiary_account_number,
    prs.debtor_provider,
    prs.payment_reference,
    prs.currency,
    pp.package_name,

    -- Numerics
    prs.amount,
    prs.amount / c.fx_rate as amount_usd,

    -- Booleans
    prs.payroll_is_offcycle,
    pp.is_ocp,

    -- Dates
    prs.payroll_cycle_start,
    prs.payroll_cycle_end,

    -- Timestamps
    prs.max_arrival_time,
    prs.request_initiated_at,
    prs.request_created_at,
    prs.request_updated_at,
    prs.request_deleted_at,
    bprt.request_canceled_at,
    bprt.request_failed_at,
    bprt.request_approved_at,
    bprt.request_completed_at,

    -- JSON
    prs.psp_request_payload,
    prs.psp_response_payload,
    prs.payment_request_payload,
    prs.beneficiary_details,
    prs.debtor_details
from {{ ref('stg_deel_payments_admin__payment_requests') }} as prs
left join base_payment_request_timestamps as bprt
    on prs.request_id = bprt.request_id
left join conversion as c
    on prs.currency = c.to_currency
    and prs.request_created_at::date = c.conversion_date
left join payout_packages as pp
    on pp.payout_package_id = prs.payout_package_id
