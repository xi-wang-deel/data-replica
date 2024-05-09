-- fact_ops_workbench_daily_user_status.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_ops_workbench',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,
        ops_users_id,

        -- Strings
        -- Numerics
        online_duration_seconds,
        online_duration_minutes,
        online_duration_hours,
        offline_duration_seconds,
        offline_duration_minutes,
        offline_duration_hours,
        total_duration_seconds,

        -- Booleans
        -- Dates
        date

        -- Timestamps
        -- Semi-structured data
    from {{ ref('int_ops_workbench_daily_user_status') }}
)

select *
from final
