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
    legal_entity_id,
    payroll_event_id,
    beneficiary_id,
    beneficiary_profile_id,
    payout_package_id,
    method_uuid,
    method_chain_id,
    invoice_id,
    treasury_id,
    assignee_per_country_user_id,
    method_client_ref,
    assignee_id,
    -- Strings
    payout_package_name,
    manual_psp,
    legal_entity_name,
    beneficiary_name,
    purpose_code,
    product,
    status,
    employment_country,
    beneficiary_bank_name,
    beneficiary_account_number,
    payment_reference,
    currency,
    payout_type,
    payer,
    provider as debtor_provider,
    package_name,
    first_automation_status,
    last_automation_status,
    first_automation_result_message,
    last_automation_result_message,
    first_automation_result_name,
    last_automation_result_name,
    first_automation_result_reason,
    last_automation_result_reason,
    first_automation_result_error_code,
    last_automation_result_error_code,
    first_automation_result,
    last_automation_result,
    cc_status,

    -- Numerics
    amount,
    amount_usd,
    number_of_retries,

    -- Booleans
    payroll_is_offcycle,
    is_ocp,
    is_payment_retried,
    is_payment_executed_via_api,
    is_debit_confirmed,
    is_automation_triggered,
    is_earned_wage_access,
    is_payment_request_blocked,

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
    request_completed_at,
    request_first_retried_at,
    request_last_retried_at,
    first_execution_date,
    last_execution_date,
    debit_confirmed_at,

    -- JSON
    psp_response_payload,
    beneficiary_details,
    debtor_details,
    checks_passed,
    checks_failed,
    last_credit_control_criteria_check
from {{ ref('int_payment_requests') }}
