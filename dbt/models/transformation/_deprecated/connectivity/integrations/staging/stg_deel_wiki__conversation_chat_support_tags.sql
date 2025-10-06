-- stg_deel_wiki__conversation_chat_support_tags.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_wiki',
    tags = ['hourly'],
    enabled = false
  )
}}

with parsed_json as (

    select
        conversation_id,
        trim(question) as question,

        try_parse_json(tag) as tag_json,
        lower(tag_json['reason_for_chat'][0]::string) as reason_for_chat,
        tag_json['ask_for_documents'][0]::boolean as has_asked_for_documents,
        tag_json['ask_for_knowledge'][0]::boolean as has_asked_for_knowledge,
        tag_json['flag_problem'][0]::boolean as has_flagged_problem,
        tag_json['perform_action'][0]::boolean as has_wanted_perform_action,
        saved_at as tag_created_at

    from {{ ref('stg_data_science_deel__deel_ai_conversation_chat_support_tag') }}
    qualify row_number() over (partition by conversation_id order by saved_at desc) = 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['conversation_id', 'tag_created_at']) }} as unique_key,
        conversation_id,

        question,
        reason_for_chat,

        has_asked_for_documents,
        has_asked_for_knowledge,
        has_flagged_problem,
        has_wanted_perform_action,
        coalesce(
            has_asked_for_documents is not null,        --if these booleans are false, is_chat_support_tagged will still be true
            has_asked_for_knowledge is not null,
            has_flagged_problem is not null,
            has_wanted_perform_action is not null,
            reason_for_chat is not null
        ) as is_chat_support_tagged,

        tag_created_at,
        tag_json

    from parsed_json

)

select *
from final
