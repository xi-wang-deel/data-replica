-- stg_deel_engage__company_sample_objects

{{
  config(
    materialized = 'view',
    schema = 'engage',
    unique_key = 'sample_object_id',
    tags = ['daily', 'engage'],
    enabled = false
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
        {{ convert_pascal_to_snake_case('objectable_type') }} as objectable_type,
        {{ convert_pascal_to_snake_case('source_objectable_type') }} as source_objectable_type,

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
