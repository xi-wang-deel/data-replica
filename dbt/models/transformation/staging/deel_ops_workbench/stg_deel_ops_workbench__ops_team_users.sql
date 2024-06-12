-- stg_deel_ops_workbench__ops_team_users.sql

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
        id as team_user_id,
        user_id,
        team_id,
        role_id,
        -- Strings
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at,
        updated_at
    -- Semi-structured data
    from
        {{ source('deel_ops_workbench', 'ops_team_users') }}
    where _fivetran_deleted = false
)

select *
from final
