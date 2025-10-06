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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'process_document_submissions') }}
    where
        "_meta/op" != 'd'
)

select *
from final
