{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate
    from {{ ref('fact_forex') }}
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

    -- Numerics
    prs.amount,
    prs.amount / c.fx_rate as amount_usd,

    -- Booleans
    prs.payroll_is_offcycle,

    -- Dates
    prs.payroll_cycle_start,
    prs.payroll_cycle_end,

    -- Timestamps
    prs.max_arrival_time,
    prs.request_initiated_at,
    prs.request_created_at,
    prs.request_updated_at,
    prs.request_deleted_at,

    -- JSON
    prs.psp_request_payload,
    prs.psp_response_payload,
    prs.payment_request_payload,
    prs.beneficiary_details,
    prs.debtor_details
from {{ ref('stg_payments_admin__payment_requests') }} as prs
left join conversion as c
    on prs.currency = c.to_currency
    and prs.request_created_at::date = c.conversion_date

