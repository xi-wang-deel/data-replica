-- stg_deel_ops_workbench__ops_teams.sql

    {{
      config(
        materialized = 'view',
        schema = 'deel_ops_workbench',
        tags = ['hourly']
      )
    }}

with final as (
    select
        -- IDs
        id as ops_team_id,
        -- Strings
        name as team_name,
        -- Numerics
        ongoing_task_capacity,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
    -- Semi-structured data
    from
        {{ source('deel_ops_workbench', 'ops_teams') }}
    where _fivetran_deleted = false
)

select *
from final
