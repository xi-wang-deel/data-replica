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
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_mobility', 'document_reviews_ai') }}
    where
        _fivetran_deleted = false
)

select *
from final
