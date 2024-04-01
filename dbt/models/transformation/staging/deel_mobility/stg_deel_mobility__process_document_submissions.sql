-- stg_deel_mobility__process_document_submissions

{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = '',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as process_document_submission_id,
        document_id,
        process_id,
        rejection_reason_id,
        author_id,

        -- Strings
        status,
        note,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'process_document_submissions') }}
    where
        _fivetran_deleted = false
)

select *
from final
