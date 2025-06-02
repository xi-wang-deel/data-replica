-- stg_data_science_deel__deel_ai_conversation_summary

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['daily']
) }}


with final as (
    select
        -- IDs
        conversation_id,
        -- Strings
        issue_summary,
        issue_itemised,

        -- Numbers
        -- Booleans
        -- Timestamps
        saved_at

        -- Semi-structured
    from {{ source('data_science', 'deel_ai_conversation_summary') }}
)

select *
from final
