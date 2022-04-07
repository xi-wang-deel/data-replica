{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "fintech",
    tags = ["hourly", "fintech"]
) }}

select 
    card_rfi_id,
    card_user_id,
    external_id,
    external_service,
    type,
    description,
    remarks,
    is_mandatory,
    is_provided,
    created_at,
    updated_at
from {{ active_snapshot('card_rfis_snapshot') }}
