-- outbound_customer_conversation_interactions.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'customer_conversations',
    tags = ['daily'],
  )
}}

with

conversations as (

    select
        interaction_key,
        conversation_key,
        case
            when channel in ('zendesk', 'zendesk_chat') then 'zendesk'
            when channel = 'ai' then 'deel_ai'
            else channel
        end as channel,
        subject,
        organization_id,
        organization_name,
        participants,
        participants_array,
        sender_email,
        sender_profile_id,
        start_at,
        end_at,
        interaction,
        url,
        case
            when channel = 'gong' then gong_call_spotlight_brief
            else ai_conversation_summary
        end as ai_conversation_summary,
        ai_root_cause_category,
        ai_root_cause_subcategory,
        ai_root_cause_summary,
        ai_root_cause_top_issues,
        ai_confidence_score,
        aisat_score,
        sentiment_score_frustration,
        sentiment_score_gratitude,
        sentiment_score_urgency,
        sentiment_score_confusion,
        sentiment_score_satisfaction
    from {{ ref('fact_customer_conversation_interactions') }}
    where
        channel not in ('hubspot', 'braze', 'admin')
        and start_at >= '2025-01-01'

),

participants as (

    select p.*
    from {{ ref('fact_customer_conversation_interaction_participants') }} as p
        inner join conversations as c
            on p.interaction_key = c.interaction_key

),

audience as (

    select
        interaction_key,
        array_agg(distinct iff(is_deel = true, 'deel', profile_category)) as audience_profile_categories,
        array_contains('deel'::variant, audience_profile_categories) as has_deel_profile_category,
        array_contains('client'::variant, audience_profile_categories) as has_client_profile_category,
        array_contains('worker'::variant, audience_profile_categories) as has_worker_profile_category
    from participants
    where is_sender = false
    group by 1

),

deel_participants as (

    select
        interaction_key,
        count(distinct participant_email) as total_deel_participants,
        array_agg(distinct object_construct('email', participant_email, 'profileId', last_profile_id, 'category', 'Deel')) as deel_participants
    from participants
    where is_deel = true
    group by 1

),

external_participants as (

    select
        interaction_key,
        count(distinct participant_email) as total_external_participants,
        array_agg(distinct object_construct('email', participant_email, 'profileId', last_profile_id, 'category', profile_category))
            as external_participants
    from participants
    where is_deel = false
    group by 1

),

final as (

    select
        c.*,
        object_construct(
            'email', iff(c.channel = 'gong', 'Deel@deel.com', c.sender_email),
            'profileId', c.sender_profile_id,
            'category', iff(senders.is_deel = true, 'Deel', initcap(senders.profile_category))
        ) as initiator,
        case
            when c.channel = 'deel_ai' then 'Deel'
            -- If sender is from Deel and at least 1 worker or client is in the audience, do not include Deel in the audience
            when c.channel = 'gong' or senders.is_deel = true -- Handle Gong cases as sender is always null
                then
                    case
                        when audience.has_worker_profile_category and audience.has_client_profile_category then 'Client and Worker'
                        when audience.has_worker_profile_category then 'Worker'
                        -- If no profile categories of the audience are known, default to Client
                        when audience.has_client_profile_category or array_size(coalesce(audience.audience_profile_categories, [])) = 0 then 'Client'
                        when c.channel != 'gong' and audience.has_deel_profile_category then 'Deel'
                    end
            -- If the sender is a client, do not include client in the audience
            when senders.is_deel = false
                then
                    case
                        when
                            senders.profile_category = 'client' and audience.has_deel_profile_category and audience.has_worker_profile_category
                            then 'Deel and Worker'
                        else 'Deel'
                    end
            -- If the sender is a worker OR unknown, but definitely not from Deel, then audience = Deel.
            -- This is because we do not factor-in worker -> client interactions
            else 'TBD'
        end as audience_category,
        audience.audience_profile_categories,
        case
            when c.channel = 'deel_ai' then [object_construct('email', 'Deel.AI@deel.support', 'profileId', null, 'category', null)]
            else dp.deel_participants
        end as deel_participants,
        case
            when c.channel = 'deel_ai' then 1
            else dp.total_deel_participants
        end as total_deel_participants,
        ep.external_participants,
        ep.total_external_participants,
        (c.aisat_score - 1) / 4 as aisat_score_normalized, -- Normalized as AISAT score ranges from 1 to 5
        case
            when aisat_score_normalized < 0.5 then 'negative'
            when aisat_score_normalized >= 0.5 then 'positive'
        end as sentiment_category
    from conversations as c
        left join participants as senders
            on
                c.interaction_key = senders.interaction_key
                and senders.is_sender = true
        left join audience
            on c.interaction_key = audience.interaction_key
        left join deel_participants as dp
            on c.interaction_key = dp.interaction_key
        left join external_participants as ep
            on c.interaction_key = ep.interaction_key

)

select *
from final
