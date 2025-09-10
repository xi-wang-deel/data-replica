-- int_gong_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with base as (

    select distinct
        ct.conversation_key,
        'gong' as channel,
        do.organization_id::string as organization_id,
        to_timestamp_ntz(dateadd(millisecond, s.value['start']::float, c.call_start_date)) as start_at,
        to_timestamp_ntz(dateadd(millisecond, s.value['end']::float, c.call_start_date)) as end_at,
        t.value:speakerId::varchar as speaker_id,
        c.title as subject,
        s.value['text']::string as sentence,
        concat('https://us-16794.app.gong.io/call?id=', c.conversation_id) as url,
        c.call_spotlight_brief,
        c.call_spotlight_key_points,
        c.call_spotlight_next_steps
    from {{ ref('stg_gong_data_cloud__call_transcripts') }} as ct
        left join {{ ref('stg_gong_data_cloud__calls') }} as c
            on ct.conversation_key = c.conversation_key
        left join {{ ref('stg_gong_data_cloud__conversation_contexts') }} as cc
            on ct.conversation_key = cc.conversation_key
        left join {{ ref('stg_salesforce_deel__opportunities') }} as so
            on
                cc.object_id = so.opportunity_id
                and cc.object_type = 'opportunity'
        left join {{ ref('stg_deel_public__salesforce_accounts') }} as do
            on so.account_id = do.sf_account_id,
        lateral flatten(input => ct.transcript) as t,
        lateral flatten(input => t.value:sentences) as s
    where
        c.call_start_date::date > '2023-01-01'::date
        and cc.object_type in ('opportunity', 'account')
        and lower(do.type) = 'customer'
        and do.organization_id is not null

),

participants as (

    select
        conversation_key,
        listagg(distinct participant_email, ', ') as participants,
        array_agg(distinct participant_email) as participants_array
    from {{ ref('int_gong_conversation_participants') }}
    group by 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['g.conversation_key', 'g.organization_id', "'gong'"]) }} as interaction_key,
        g.conversation_key::string as conversation_key,
        'gong' as channel,
        g.subject,
        g.organization_id::string as organization_id,
        p.participants,
        p.participants_array,
        min(g.start_at) as start_at,
        max(g.end_at) as end_at,
        listagg(g.start_at || '\n' || cp.participant_email || ': "' || g.sentence || '"', '\n\n')
        within group (order by g.start_at) as interaction,
        g.url,
        g.call_spotlight_brief,
        g.call_spotlight_key_points,
        g.call_spotlight_next_steps

    from base as g
        left join {{ ref('int_gong_conversation_participants') }} as cp
            on
                g.conversation_key = cp.conversation_key
                and g.speaker_id = cp.speaker_id
        left join participants as p
            on g.conversation_key = p.conversation_key
    group by all

)

select *
from final
