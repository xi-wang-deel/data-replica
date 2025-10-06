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
        conv_tags.ai_root_cause_category || coalesce(' - ' || conv_tags.ai_root_cause_subcategory, '') as subject,
        a.organization_id::string as organization_id,
        coalesce('Email: ' || coalesce(b.email, ''), 'Profile ID: ' || coalesce(a.profile_id, '')) as participants,
        [b.email] as participants_array,
        b.email as sender_email,
        a.profile_id::string as sender_profile_id,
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
        a.resolution_reasoning,
        summaries.issue_summary as ai_conversation_summary,
        conv_tags.ai_root_cause_category,
        conv_tags.ai_root_cause_subcategory,
        conv_tags.ai_root_cause_summary,
        conv_tags.ai_root_cause_top_issues,
        conv_tags.ai_root_cause_subcategory_probability as ai_confidence_score,
        aisat.final_sat_score as aisat_score
    from {{ ref('int_deel_ai_conversation_messages') }} as a
        left join {{ ref('int_profile') }} as b
            on a.profile_id = b.profile_id
        left join {{ ref('stg_data_science_deel__deel_ai_conversation_summary') }} as summaries
            on a.conversation_id = summaries.conversation_id
        left join {{ ref('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_ai') }} as conv_tags
            on a.conversation_id = conv_tags.conversation_id
        left join {{ ref('stg_data_science_deel__ai_sat_score_deel_ai') }} as aisat
            on a.conversation_id = aisat.deel_ai_conversation_id
    where
        a.organization_id is not null

        -- Remove interactions by Deel employees
        and a.organization_id != 3536
        and coalesce(b.is_deel_employee, false) = false
        and coalesce(b.email, '') not ilike '%deel.co%'

    group by all

)

select *
from final
