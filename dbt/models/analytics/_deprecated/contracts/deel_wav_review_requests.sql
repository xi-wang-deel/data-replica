-- deel_wav_review_requests.sql
{{
  config(
    materialized = 'table',
    unique_key = 'wav_review_request_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'shield',
    tags = ['hourly'],
    enabled = false
  )
}}


with final as (
    select

        -- IDs
        wav_review_request_id,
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
        reviewed_at,
        created_at,
        updated_at

        -- Semi-structured data

from {{ ref('stg_deel_public__wav_review_requests') }}

)

select *
from final
