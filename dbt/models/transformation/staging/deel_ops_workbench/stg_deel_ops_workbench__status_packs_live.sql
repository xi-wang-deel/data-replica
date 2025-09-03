-- stg_deel_ops_workbench__status_packs_live.sql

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
        id as status_pack_id,

        -- strings
        name as status_pack_name,
        description as status_pack_description,

        -- numerics
        -- booleans
        is_default,

        -- timestamps
        created_at::timestamp_tz as status_pack_created_at,
        updated_at::timestamp_tz as status_pack_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'status_packs_live') }}
    where
        "_meta/op" != 'd'
        and is_active = true

)

select *
from final
