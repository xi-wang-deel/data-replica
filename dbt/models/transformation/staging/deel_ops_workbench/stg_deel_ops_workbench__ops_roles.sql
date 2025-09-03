-- stg_deel_ops_workbench__ops_roles.sql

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
        id as ops_role_id,
        -- Strings
        name as ops_role_name,
        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at
    -- Semi-structured data
    from
        {{ source('deel_ops_workbench_stream', 'ops_roles') }}
    where "_meta/op" != 'd'
)

select *
from final
