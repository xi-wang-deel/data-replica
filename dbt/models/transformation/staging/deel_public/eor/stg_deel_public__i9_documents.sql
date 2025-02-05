-- stg_deel_public__i9_documents.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'i9_document_id',
    tags = ['hourly']
  ) }}

with final as (
    select
    -- IDs
        id as i9_document_id,
        i9_section2_id,
        document_number,

        -- Strings
        title as document_name,
        issuing_authority,
        document_type_code,
        document_category,

        -- Numerics

        -- Dates
        expiration_date,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    -- Semi-structured data

    from {{ source('deel_public', 'i9_documents') }}
    where _fivetran_deleted = false
)

select *
from final
