-- fact_payment_requests.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    -- IDs
    request_id,
    external_id,
    organization_id,
    legal_entity_id,
    payroll_id,
    payroll_event_id,
    beneficiary_id,
    beneficiary_profile_id,
    payout_package_id,
    method_uuid,
    method_chain_id,
    treasury_id,
    assignee_per_country_user_id,

    -- Strings
    manual_psp,
    legal_entity_name,
    beneficiary_name,
    beneficiary_type,
    purpose_code,
    product,
    status,
    employment_country,
    initiated_via,
    beneficiary_bank_name,
    beneficiary_account_number,
    debtor_provider,
    payment_reference,
    currency,
    payout_type,
    payer,
    package_name,
    automation_status,
    automation_result_message,
    automation_result_name,
    automation_result_reason,
    automation_result::text as automation_result,

    -- Numerics
    amount,
    amount_usd,
    number_of_retries,

    -- Booleans
    payroll_is_offcycle,
    is_ocp,
    is_payment_retried,
    is_payment_executed_via_api,
    is_package_executed_via_api,
    is_debit_confirmed,
    is_automation_triggered,
    is_earned_wage_access,

    -- Dates
    payroll_cycle_start,
    payroll_cycle_end,
    payout_package_due_date,

    -- Timestamps
    max_arrival_time,
    request_initiated_at,
    request_created_at,
    request_updated_at,
    request_deleted_at,
    request_canceled_at,
    request_failed_at,
    request_approved_at,
    request_completed_at,
    request_first_retried_at,
    request_last_retried_at,
    execution_date,
    debit_confirmed_at,

    -- JSON
    psp_request_payload,
    psp_response_payload,
    payment_request_payload,
    beneficiary_details,
    debtor_details
from {{ ref('int_payment_requests') }}
