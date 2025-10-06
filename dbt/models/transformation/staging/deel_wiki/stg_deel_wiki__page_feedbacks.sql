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
        flow_published_at::timestamp_tz as _fivetran_synced, -- To be removed: This key was kept for downstream backward compatibility
        flow_published_at::timestamp_tz as _record_synced_at


        -- Semi-structured data

    from {{ source('wikijs_deel_stream', 'page_feedbacks') }}
    where "_meta/op" != 'd'
)

select *
from final
