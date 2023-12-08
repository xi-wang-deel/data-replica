-- fact_payment_requests.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    -- IDs
    prs.request_id,
    prs.external_id,
    prs.legal_entity_id,
    prs.payroll_id,
    prs.beneficiary_id,
    prs.beneficiary_profile_id,
    prs.payout_package_id,
    prs.method_uuid,
    prs.method_chain_id,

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
    prs.payout_type,
    prs.package_name,
    prs.automation_status,
    prs.automation_result_message,
    prs.automation_result_name,
    prs.automation_result_reason,
    prs.automation_result::text as automation_result,

    -- Numerics
    prs.amount,
    prs.amount_usd,
    prs.number_of_retries,

    -- Booleans
    prs.payroll_is_offcycle,
    prs.is_ocp,
    prs.is_payment_retried,
    prs.is_payment_executed_via_api,
    prs.is_package_executed_via_api,

    -- Dates
    prs.payroll_cycle_start,
    prs.payroll_cycle_end,

    -- Timestamps
    prs.max_arrival_time,
    prs.request_initiated_at,
    prs.request_created_at,
    prs.request_updated_at,
    prs.request_deleted_at,
    prs.request_canceled_at,
    prs.request_failed_at,
    prs.request_approved_at,
    prs.request_completed_at,
    prs.request_first_retried_at,
    prs.request_last_retried_at,
    prs.execution_date,

    -- JSON
    prs.psp_request_payload,
    prs.psp_response_payload,
    prs.payment_request_payload,
    prs.beneficiary_details,
    prs.debtor_details
from {{ ref('int_payment_requests') }} as prs
