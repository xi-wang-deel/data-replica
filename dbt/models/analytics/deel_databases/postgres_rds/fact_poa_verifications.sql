{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["transform"]
)}}

select
    poa_verification_id,
    profile_id,
    status,
    rejection_reason,
    personal_info,
    billing_address,
    created_at,
    updated_at
from 
    {{ active_snapshot('proof_of_address_verifications_snapshot') }}
