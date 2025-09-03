-- stg_deel_ops_workbench__ops_users_live.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['workbench_live']
  )
}}

with final as (
    select
        -- IDs
        id as ops_user_id,
        user_id,

        -- Strings
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'ops_users_live') }}
    where "_meta/op" != 'd'
)

select *
from final
