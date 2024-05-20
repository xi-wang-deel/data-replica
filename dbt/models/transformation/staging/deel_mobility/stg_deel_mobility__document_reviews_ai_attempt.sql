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
        created_at,
        updated_at,
        _fivetran_synced,

        -- Semi-structured data
        data

    from {{ source('deel_mobility', 'document_reviews_ai_attempt') }}
    where
        _fivetran_deleted = false
)

select *
from final
