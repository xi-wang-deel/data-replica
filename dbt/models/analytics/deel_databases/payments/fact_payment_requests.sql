{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "hourly", "transform"]
) }}

select
    request_id,
    external_id,
    legal_entity_id,
    payroll_id,
    beneficiary_id,
    beneficiary_profile_id,
    psp_request_payload,
    psp_response_payload,
    payment_request_payload,
    manual_psp,
    debtor_details,
    legal_entity_name,
    beneficiary_details,
    beneficiary_name,
    beneficiary_type,
    purpose_code,
    product,
    currency,
    amount,
    status,
    employment_country,
    initiated_via,
    payroll_is_offcycle,
    payment_reference,
    max_arrival_time,
    payroll_cycle_start,
    payroll_cycle_end,
    initiated_at as request_initiated_at,
    created_at as request_created_at,
    updated_at as request_updated_at,
    deleted_at as request_deleted_at
from
    {{ active_snapshot('payment_request_snapshot') }}
