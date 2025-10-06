-- fact_payroll_calendar_change_differences.sql

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        payroll_calendar_change_id,
        payroll_calendar_change_request_id,
        payroll_calendar_id,
        reviewed_by_user_id,

        -- Strings
        change_status,
        changed_field,
        reason,

        -- Numerics
        version,

        -- Booleans
        is_latest_version,

        -- Timestamps
        new_value,
        old_value,
        reviewed_at,
        created_at,
        updated_at

    from {{ ref ('int_payroll_calendar_changes') }}
)

select *
from final
