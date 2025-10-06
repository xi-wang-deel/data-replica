-- stg_deel_public__legal_entity_document_submission_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'legal_entity_document_submission_checks_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as legal_entity_document_submission_checks_id,
        legal_entity_document_submission_id,
        -- Strings

        description,
        check_type,
        -- Numerics

        -- Booleans

        checked as is_checked,
        -- Dates

        -- Timestamps

        created_at::timestamp_tz as created_at,
        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_public_stream', 'legal_entity_document_submission_checks') }}
    where
        "_meta/op" != 'd'
)

select *
from final
