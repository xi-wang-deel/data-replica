-- fact_ops_workbench__team_roles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_ops_workbench',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        team_user_id,
        user_id,
        team_id,
        role_id,

        -- Strings
        ops_role_name,
        team_name,

        -- Numerics
        ongoing_task_capacity,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data
    from {{ ref('int_ops_workbench__team_roles') }}
)

select *
from final
