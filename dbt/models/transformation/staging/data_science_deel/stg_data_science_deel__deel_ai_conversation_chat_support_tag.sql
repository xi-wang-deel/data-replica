-- stg_data_science_deel__deel_ai_conversation_chat_support_tag.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['hourly']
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
        tag,
        try_parse_json(tag) as tag_json,

        tag_json['reason_for_chat'] as reason_for_chat_raw,
        tag_json['reason_for_chat'][0] as reason_for_chat_raw_first_element,

        tag_json['ask_for_documents'] as ask_for_documents,
        tag_json['ask_for_documents'][0] as ask_for_documents_first_element,

        tag_json['ask_for_knowledge'] as ask_for_knowledge,
        tag_json['ask_for_knowledge'][0] as ask_for_knowledge_first_element,

        tag_json['flag_problem'] as flag_problem,
        tag_json['flag_problem'][0] as flag_problem_first_element,

        tag_json['perform_action'] as perform_action,
        tag_json['perform_action'][0] as perform_action_first_element,

        tag_json['is_product_interest'] as is_product_interest

    from {{ source('data_science', 'deel_ai_conversation_chat_support_tag') }}
    qualify row_number() over (partition by conversation_id order by saved_at desc) = 1
)

select *
from final
