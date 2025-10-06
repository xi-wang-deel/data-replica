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

        _record_merged_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data
    from {{ source('deel_public_stream', 'legal_entity_document_submission_files') }}
    where
        "_meta/op" != 'd'
)

select *
from final
