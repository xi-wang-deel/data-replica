-- int_deel_ai_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with final as (

    select
        {{ dbt_utils.generate_surrogate_key(['a.conversation_id', "'ai'"]) }} as interaction_key,
        a.conversation_id::string as conversation_key,
        'ai' as channel,
        null as subject,
        a.organization_id::string as organization_id,
        coalesce('Email: ' || b.email, 'Profile ID: ' || a.profile_id) as participants,
        min(a.message_created_at) as start_at,
        max(a.message_created_at) as end_at,
        listagg(
            a.message_created_at
            || '\n'
            || coalesce(b.email, 'unknown_email')
            || '\n'
            || 'Question: '
            || a.question
            || '\n'
            || 'Answer: '
            || a.answer,
            '\n\n'
        )
        within group (order by a.message_created_at) as interaction,
        'https://wiki.deel.network/a/ai-conversations/' || a.conversation_id::string as url,
        a.customer_sentiment_reasoning,
        a.agent_communication_reasoning,
        a.resolution_reasoning
    from {{ ref('int_deel_ai_conversation_messages') }} as a
        left join {{ ref('int_profile') }} as b
            on a.profile_id = b.profile_id
    where a.organization_id is not null
    group by all

)

select *
from final
