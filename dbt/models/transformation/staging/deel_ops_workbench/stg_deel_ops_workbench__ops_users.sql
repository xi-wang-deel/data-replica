-- stg_deel_ops_workbench__ops_users.sql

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
        id as ops_users_id,
        user_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'ops_users') }}
    where _fivetran_deleted = false
)

select *
from final
