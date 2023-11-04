-- stg_deel_public__legal_entity_document_submission_files.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_document_submission_files_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_document_submission_files_id,
        legal_entity_document_submission_id,
        file_id,
        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps

        _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_public', 'legal_entity_document_submission_files') }}
    where
        _fivetran_deleted = false
)

select *
from final
