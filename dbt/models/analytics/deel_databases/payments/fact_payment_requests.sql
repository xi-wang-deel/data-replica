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
    psp_request_payload,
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
    created_at as request_created_at,
    updated_at as request_updated_at,
    deleted_at as request_deleted_at
from
    {{ active_snapshot('payment_request_snapshot') }}
