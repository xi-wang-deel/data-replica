-- stg_deel_public__legal_entity_document_unsolicited_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_document_unsolicited_submissions_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_document_unsolicited_submissions_id,
        legal_entity_document_requirement_id,
        legal_entity_id,

        -- Timestamps
        created_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_public', 'legal_entity_document_unsolicited_submissions') }}
    where
        _fivetran_deleted = false
)

select *
from final
