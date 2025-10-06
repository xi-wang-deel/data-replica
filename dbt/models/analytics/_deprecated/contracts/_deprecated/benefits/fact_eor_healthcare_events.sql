{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"],
    enabled = False
) }}

select
    unique_key,
    event_type,
    eor_contract_id,
    contract_id,
    event_timestamp,
    premium_paid,
    premium_paid_usd,
    employee_selected_health_plan_id,
    revenue_premium_share_usd
from {{ ref('base_eor_healthcare_events') }}
