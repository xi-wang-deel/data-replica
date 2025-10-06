-- fact_entity_employee_sync.sql

{{ config(
    materialized = 'view',
    unique_key = 'legal_entity_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        legal_entity_id,

        -- Strings
        employee_sync_type,
        employee_sync_type_default_value,
        employee_sync_mode,
        employee_sync_mode_default_value,
        country_code,
        vendor,

        -- Numerics

        -- Booleans
        -- Dates
        -- Timestamps
        employee_sync_type_created_at,
        employee_sync_mode_created_at
    from {{ ref('int_entity_employee_sync') }}
)

select *
from final
