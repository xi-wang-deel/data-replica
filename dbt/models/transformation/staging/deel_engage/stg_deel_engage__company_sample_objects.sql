-- stg_deel_engage__company_sample_objects

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'sample_object_id',
    tags = ['daily', 'engage']
  )
}}

with final as (
    select
        -- IDs
        id as sample_object_id,
        objectable_id,
        company_id,
        source_objectable_id,
        -- Strings

        objectable_type,
        source_objectable_type,
        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    -- Semi-structured data

    from {{ source('zavvy_public', 'company_sample_objects') }}
    where
        _fivetran_deleted = false
)

select *
from final
