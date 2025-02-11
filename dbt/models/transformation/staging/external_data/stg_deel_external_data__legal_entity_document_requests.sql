-- stg_deel_external_data__legal_entity_document_requests

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'user_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as document_request_id,
        legal_entity_document_requirement_id,
        organization_id,
        legal_entity_document_submission_id,
        legal_entity_id,

        -- Strings
        matched_country,
        time_to_be_submitted,
        status,

        --Booleans
        requires_submission as is_submission_required,

        -- Timestamps
        reviewed_at,
        submitted_at,
        created_at,
        updated_at

    from {{ source('deel_external_data', 'legal_entity_document_requests') }}
    where _fivetran_deleted = false
)

select *
from final
