-- fact_payroll_entities_activity.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        payroll_legal_entity_id,
        payroll_organization_id,
        payroll_event_id,

        -- Strings
        payroll_event_type,
        experience_type,
        list_entity_tag_name,

        -- Numerics
        -- Booleans
        is_parallel_payroll,
        is_soft_gp_enabled,
        has_embedded_payroll_enabled,

        -- Dates
        date

        -- Timestamps

    from {{ ref('int_payroll_entity_activity') }}
)

select *
from final
