-- stg_deel_cdd__cdd_documents

{{
  config(
    materialized = 'view',
    schema = 'deel_cdd',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        id as cdd_document_id,

        -- IDs
        cdd_core_id,
        organization_id,
        cdd_user_id,

        -- Strings
        s3_key,
        document_type,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        updated_at,
        _fivetran_synced,
        created_at,

        -- Semi-structured data
        meta

        -- Other

    from {{ source('deel_cdd', 'cdd_documents') }}
    where
        _fivetran_deleted = false
        and
        deleted_at is null
)

select *
from final
