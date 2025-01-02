-- stg_data_science_deel__deel_ai_conversation_chat_support_tag.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        conversation_id,

        -- Strings
        question,

        -- Numbers

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at,

        -- Semi-structured
        tag

    from {{ source('data_science', 'deel_ai_conversation_chat_support_tag') }}
)

select *
from final
