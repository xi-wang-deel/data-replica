-- stg_deel_ops_workbench__status_packs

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
        id as status_pack_id,

        -- strings
        name as status_pack_name,
        description as status_pack_description,

        -- numerics
        -- booleans
        is_default,

        -- timestamps
        created_at as status_pack_created_at,
        updated_at as status_pack_updated_at,
        _fivetran_synced as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench', 'status_packs') }}
    where
        _fivetran_deleted = false
        and is_active = true

)

select *
from final
