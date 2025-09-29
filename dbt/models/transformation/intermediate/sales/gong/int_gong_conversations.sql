-- int_gong_conversations.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['hourly']
) }}

with gong_meetings as (
    select *
    from {{ ref('stg_gong_data_cloud__meetings') }}
    where
        start_datetime::date >= '2023-01-01'
        and is_canceled = false
    -- Remove duplicates (there may exist multiple meeting records per call)
    qualify
        row_number() over (
            partition by call_conversation_key
            order by modified_datetime desc
        ) = 1
),

gong_calls as (
    select *
    from {{ ref('stg_gong_data_cloud__calls') }}
    where
        call_start_date >= '2023-01-01'
        and lower(status) = 'completed'
        -- We filter on a specific workspace id to make sure we exclude 
        -- all recruitment calls and only pick up the sales calls
        and workspace_id = 6675085528863208102
),

calls_only as (
    -- A call exists in calls but is not referenced by any meeting.
    select
        c.conversation_key,
        c.conversation_id,
        c.owner_id,
        c.title as conversation_title,
        c.call_start_date as conversation_start_date,
        c.updated_at,
        c.call_spotlight_brief,
        c.call_spotlight_next_steps,
        true as is_call,
        false as is_meeting
    from gong_calls as c
        left join gong_meetings as m
            on c.conversation_key = m.call_conversation_key
    where m.call_conversation_key is null
),

meetings_only as (
    -- A meeting that has no call link.
    select
        conversation_key,
        call_id as conversation_id,
        organizer_user_id as owner_id,
        title as conversation_title,
        start_datetime::date as conversation_start_date,
        updated_at,
        null as call_spotlight_brief,
        null as call_spotlight_next_steps,
        false as is_call,
        true as is_meeting
    from gong_meetings
    where call_conversation_key is null
),

calls_and_meetings as (
    select
        c.conversation_key,
        c.conversation_id,
        coalesce(c.owner_id, m.organizer_user_id) as owner_id,
        coalesce(c.title, m.title) as conversation_title,
        coalesce(c.call_start_date, m.start_datetime::date) as conversation_start_date,
        coalesce(c.updated_at, m.updated_at) as updated_at,
        c.call_spotlight_brief,
        c.call_spotlight_next_steps,
        true as is_call,
        true as is_meeting
    from gong_calls as c
    -- the status field in calls is the SoT for meetings
        inner join gong_meetings as m
            on c.conversation_key = m.call_conversation_key
),

gong_conversations as (
    -- union all three buckets
    select * from calls_only
    union all
    select * from meetings_only
    union all
    select * from calls_and_meetings
),

call_recordings as (
    select
        conversation_key,
        call_language,
        datediff(minute, start_datetime, end_datetime) as call_duration_minutes
    from {{ ref ('stg_gong_data_cloud__call_recordings') }}
),

conversation_participants as (
    select
        conversation_key,
        user_id,
        participant_email,
        salesforce_user_id,
        participant_name,
        participant_type
    from {{ ref('int_gong_conversation_participants') }}
    where
        participant_type in (
            'attendee', -- for calls
            'invitee', -- for non-hosted calls
            'organizer', 'required', 'optional' -- for meetings only
        )
    -- The same participant can join both as attendee & invitee so we just take the name once
    qualify row_number() over (
        partition by conversation_key, participant_email
        order by
            case
                when participant_type = 'attendee' then 1 -- Highest priority
                when participant_type = 'invitee' then 2
                else 3 -- Other roles
            end
    ) = 1
),

conversation_participants_enrichment as (
    select
        cp.*,
        ia.management_level_enriched,
        ip.poc_level
    from conversation_participants as cp
        left join {{ ref('int_account_user_enriched') }} as ia
            on cp.participant_email = ia.account_user_email
        left join {{ ref('int_profile') }} as ip
            on cp.participant_email = ip.email
),

distinct_conversation_participants as (
    select distinct
        conversation_key,
        participant_email,
        participant_name,
        participant_type,
        salesforce_user_id,
        management_level_enriched,
        poc_level,
        coalesce(participant_email like '%deel.com', false) as is_deeler,
        case
            when participant_name is not null then participant_email || '|' || participant_name
            else participant_email
        end as unique_participant_id
    from
        conversation_participants_enrichment
),

conversation_participants_agg as (
    select
        conversation_key,
        listagg(participant_email, ' | ') within group (order by salesforce_user_id) as participant_email_list,
        listagg(salesforce_user_id, ' | ') within group (order by salesforce_user_id) as salesforce_user_id_list,
        listagg(
            case
                when (not is_deeler or participant_email is null)
                    then
                        coalesce(participant_email, '')
                        || ' (Management level: ' || coalesce(management_level_enriched, 'Unknown')
                        || ' / Poc level: ' || coalesce(poc_level::string, 'Unknown') || ')'
            end, ' | '
        ) within group (order by salesforce_user_id) as external_participants_enriched,
        listagg(
            case
                when is_deeler
                    then
                        coalesce(participant_email, '')
                        || ' (Participant Type: ' || participant_type || ')'
                        || ' (SF ID: ' || salesforce_user_id || ')'
            end, ' | '
        ) within group (order by salesforce_user_id) as internal_participants,
        count(distinct unique_participant_id) as number_of_attendees,
        count(distinct case when is_deeler then participant_email end) as number_of_deel_attendees
    from distinct_conversation_participants
    group by 1
),

distinct_accounts as (
    select distinct
        account_name,
        account_id,
        organization_id,
        account_website
    from {{ ref('stg_salesforce_deel__accounts') }}
),

conversation_contexts as (
    select
        cc.conversation_key,
        listagg(
            coalesce(cc.salesforce_account_name, org_by_id.account_name), ' | '
        ) within group (order by cc.object_id) as salesforce_account_name_list,
        listagg(cc.object_id, ' | ') within group (order by cc.object_id) as salesforce_account_id_list,
        listagg(coalesce(
            org_by_id.organization_id,
            org_by_name.organization_id,
            org_by_website.organization_id
        ), ' | ') within group (order by cc.object_id) as organization_id_list
    from {{ ref('stg_gong_data_cloud__conversation_contexts') }} as cc
        -- join by id first
        left join distinct_accounts as org_by_id
            on cc.object_id = org_by_id.account_id
        -- fallback joins by name
        left join distinct_accounts as org_by_name
            on cc.salesforce_account_name = org_by_name.account_name
        -- fallback joins by website
        left join distinct_accounts as org_by_website
            on org_by_name.account_website = org_by_website.account_website
    where
        cc.object_type = 'account'
    group by 1
),

conversation_scorecard as (
    select
        conversation_key,
        true as has_scorecard,
        avg(answer_score) as avg_scorecard_score
    from {{ ref('int_gong_scorecard') }}
    group by 1, 2
),

final as (
    select
        -- IDs
        gc.conversation_key as unique_key,
        gc.owner_id,
        cp.salesforce_user_id as owner_salesforce_user_id,
        cpa.salesforce_user_id_list,
        cc.salesforce_account_id_list,
        cc.organization_id_list,
        gc.conversation_key,
        gc.conversation_id,

        -- Strings
        gc.conversation_title,
        cc.salesforce_account_name_list,
        cr.call_language,
        cr.call_duration_minutes,
        cpa.participant_email_list,
        cpa.external_participants_enriched,
        cpa.internal_participants,

        -- Numerics
        cpa.number_of_attendees,
        cpa.number_of_deel_attendees,
        cs.avg_scorecard_score,

        -- Booleans
        iff(cpa.number_of_attendees = cpa.number_of_deel_attendees, true, false) as only_deel_attendees,
        gc.is_meeting,
        gc.is_call,
        cs.has_scorecard,
        gc.call_spotlight_brief,
        gc.call_spotlight_next_steps,

        -- Dates
        gc.conversation_start_date,
        gc.updated_at
    from gong_conversations as gc
        left join call_recordings as cr
            on gc.conversation_key = cr.conversation_key
        left join conversation_participants_agg as cpa
            on gc.conversation_key = cpa.conversation_key
        left join conversation_participants as cp
            on
                gc.conversation_key = cp.conversation_key
                and gc.owner_id = cp.user_id
                and cp.salesforce_user_id is not null
        left join conversation_contexts as cc
            on gc.conversation_key = cc.conversation_key
        left join conversation_scorecard as cs
            on gc.conversation_key = cs.conversation_key
)

select * from final
