{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

select
    client_method_id,
    profile_id,
    is_default,
    payment_method,
    payload,
    payload['name']::varchar as bank_details_name,
    payload['email']::varchar as bank_details_email,
    payload['currency']::varchar as bank_details_currency,
    payload['legalType']::varchar as bank_details_legal_type,
    payload['accoutNumber']::varchar as bank_details_account_number,
    created_at,
    updated_at
from 
    {{ active_snapshot('client_methods_snapshot') }}
