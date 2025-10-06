-- stg_deel_public__legal_entity_document_submissions.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_document_submissions_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_document_submissions_id,
        oid as legal_entity_document_submissions_oid,
        legal_entity_document_requirement_id,
        legal_entity_id,
        organization_id,
        reviewed_by_user_id,
        submitted_by_profile_id,
        parent_legal_entity_document_submission_id,

        -- Strings
        submission_reason,
        rejection_reason,
        status,
        source,
        ai_review_result,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        archived_at::timestamp_tz as archived_at,
        reviewed_at::timestamp_tz as reviewed_at
        -- Semi-structured data
    from {{ source('deel_public_stream', 'legal_entity_document_submissions') }}
    where
        "_meta/op" != 'd'
)

select *
from final
