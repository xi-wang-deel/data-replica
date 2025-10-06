-- stg_deel_public__wav_review_requests.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'wav_review_request_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as wav_review_request_id,
        contract_id,
        uploader_id,
        reviewer_id,

        -- Strings
        key,
        content_type,
        original_filename,
        comment,
        uploader_type,
        review_result,

        -- Numerics

        -- Booleans

        -- Timestamps
        reviewed_at::timestamp_tz as reviewed_at,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'wav_review_requests') }}
)

select *
from final
