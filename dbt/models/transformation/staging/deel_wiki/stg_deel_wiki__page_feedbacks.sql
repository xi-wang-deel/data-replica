-- stg_deel_wiki__page_feedbacks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    unique_key = 'page_feedback_id',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as page_feedback_id,
        page_id,
        user_id,

        -- Strings
        feedback as page_feedback,
        resolution as feedback_resolution,
        status as feedback_status,

        -- Numerics
        rate as page_feedback_rating,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at as page_feedback_created_at,
        _fivetran_synced


        -- Semi-structured data

    from {{ source('wiki_deel', 'page_feedbacks') }}
    where _fivetran_deleted = false
)

select *
from final
