-- dim_payment_automations.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly', 'fintech']
) }}

with final as (
    select
        -- IDs
        payment_automation_id,
        payment_id,
        -- Strings
        status,
        automation_result_message,
        automation_result_name,
        automation_result_reason,
        automation_result_error_code,
        -- Numerics

        -- Booleans
        is_initial_automation,
        is_dry_run,
        -- Dates
        initiation_date,
        -- Timestamps
        created_at,
        updated_at,
        -- Semi-structured data
        result
    from {{ ref('stg_deel_payments__payment_automations') }}
)

select *
from final
