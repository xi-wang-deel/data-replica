-- stg_deel_public__supporting_legal_documents.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as supporting_legal_document_id,
        signature_id,
        document_template_id,
        related_document_id,
        client_legal_entity_id,
        contractor_legal_entity_id,
        old_id,
        template_instance_id,

        -- Strings
        type,
        attachment,
        file_path,

        -- Booleans
        is_migrated,

        -- Dates
        effective_date,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-Structured Data
        domains

    from {{ source('deel_public', 'supporting_legal_documents') }}
    where _fivetran_deleted = false
)

select *
from final
