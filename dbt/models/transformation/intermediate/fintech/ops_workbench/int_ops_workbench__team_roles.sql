-- int_ops_workbench__team_roles.sql

{{ config(
    materialized = 'table',
    unique_key = 'task_id',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        tu.team_user_id,
        tu.user_id,
        tu.team_id,
        tu.role_id,

        -- Strings
        r.ops_role_name,
        t.team_name,

        -- Numerics
        t.ongoing_task_capacity,
        -- Booleans

        -- Dates

        -- Timestamps
        tu.created_at,
        tu.updated_at
        -- Semi-structured data


    from {{ ref('stg_deel_ops_workbench__ops_team_users') }} as tu
        inner join {{ ref('stg_deel_ops_workbench__ops_roles') }} as r
            on tu.role_id = r.ops_role_id
        inner join {{ ref('stg_deel_ops_workbench__ops_teams') }} as t
            on tu.team_id = t.ops_team_id
)

select *
from final
