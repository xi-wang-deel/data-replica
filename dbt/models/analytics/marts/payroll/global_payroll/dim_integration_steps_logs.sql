-- dim_integration_steps_logs.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'global_payroll',
    unique_key = 'integration_steps_logs_id',
    tags = ['hourly']
) }}

with gp_integration_steps_logs as (
    select *
    from {{ ref('stg_deel_gp_integration__integration_steps_logs') }}
),

final as (
    select
        -- IDs
        integration_steps_logs_id,
        entity_id,
        contract_oid,

        -- Strings
        integration_name,
        entity_name,
        response,
        integration_step,
        integration_status,
        message,

        -- Numerics

        -- Booleans

        -- Timestamps
        integration_at,
        checked_at

        -- Semi-structured data
    from gp_integration_steps_logs
)

select *
from final
