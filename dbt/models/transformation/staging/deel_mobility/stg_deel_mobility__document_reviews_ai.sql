{{
  config(
    materialized = 'view',
    schema = 'deel_mobility',
    unique_key = 'document_review_ai_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as document_review_ai_id,
        document_id,
        updated_by as updated_by_public_profile_id,

        -- Strings
        status,
        rejection_reason,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility_stream', 'document_reviews_ai') }}
    where
        "_meta/op" != 'd'
)

select *
from final
