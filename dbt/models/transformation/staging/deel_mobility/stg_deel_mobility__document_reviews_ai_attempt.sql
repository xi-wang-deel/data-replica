{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'document_review_ai_attempt_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as document_review_ai_attempt_id,
        document_review_ai_id,
        s3_files_id,

        -- Strings


        -- Numerics

        -- Booleans
        is_approved_by_ai,
        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(data) as data

    from {{ source('deel_mobility_stream', 'document_reviews_ai_attempt') }}
    where
        "_meta/op" != 'd'
)

select *
from final
