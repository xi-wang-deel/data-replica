-- int_salesforce_email_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with tasks as (

    select
        a.activity_id::string as interaction_key,
        coalesce(em.thread_identifier, em.client_thread_identifier) as conversation_key,
        'salesforce' as channel,
        b.subject,
        coalesce(d.organization_id::integer, g.organization_id::integer)::string as organization_id,
        d.account_user_email,
        em.from_address,
        em.to_address,
        em.cc_address,
        em.bcc_address,
        to_timestamp_ntz(b.created_at) as start_at,
        to_timestamp_ntz(b.created_at) as end_at,
        a.description::string as interaction,
        interaction || ' ' || coalesce(em.from_address, '') || ' ' || coalesce(em.to_address, '') || ' '
        || coalesce(em.cc_address, '') || ' ' || coalesce(em.bcc_address, '')
        || ' ' || coalesce(c.email, '') || ' ' || coalesce(d.account_user_email, '') as string_for_email_extraction,
        'https://deel.lightning.force.com/lightning/r/Task/' || a.activity_id::string || '/view' as url,
        b.activity_owner_role,
        c.email as activity_owner_email,
        d.deel_client_profile_id,
        regexp_replace(em.message_identifier, '^<|>$', '') as message_identifier,
        em.source_system = 'EverReady' or em.text_body ilike '%Created By EverReady%' as is_everready
    from {{ ref('stg_salesforce_deel__tasks') }} as a
        inner join {{ ref('int_salesforce_activities') }} as b
            on a.activity_id = b.activity_id
        left join {{ ref('stg_salesforce_deel__users') }} as c
            on b.activity_owner_id = c.user_id
        inner join {{ ref('int_account_users') }} as d
            on b.account_user_id = d.account_user_id
        left join {{ ref('stg_salesforce_deel__email_message') }} as em
            on a.activity_id = em.activity_id
        left join {{ ref('int_gainsight_activity_timeline') }} as g
            on em.message_identifier = g.external_id
    where
        (a.activity_type = 'Email' or a.activity_sub_category = 'Email')
        and d.organization_id is not null

),

unique_emails as (

    select
        t.*,
        split(regexp_substr(f.value::string, '[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}'), ' ')[0]::string as email_address_extract
    from tasks as t,
        lateral flatten(
            input => array_distinct(
                regexp_substr_all(t.string_for_email_extraction, '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}([^A-Za-z0-9._%+-]|$)')
            )
        ) as f
    where
        f.value is not null
        and f.value::string not ilike '%mailto:%'

),

participants_query as (

    -- Parse email thread for all email addresses, and then aggregate them into a list

    select
        interaction_key,
        listagg(distinct email_address_extract, ', ') as participants,
        array_agg(distinct email_address_extract) as participants_array
    from unique_emails
    group by 1

),

pre_final as (

    select
        {{ dbt_utils.generate_surrogate_key(['t.interaction_key', "'salesforce'"]) }} as interaction_key,
        case
            when t.conversation_key is null then 'TBD'
            else {{ dbt_utils.generate_surrogate_key(['t.conversation_key', 't.organization_id', "'salesforce'"]) }}
        end as conversation_key,
        t.channel,
        t.subject,
        t.organization_id,
        t.message_identifier,
        array_distinct(array_flatten([[t.account_user_email], pq.participants_array])) as participants_array,
        coalesce(
            t.from_address,
            case
                when t.subject ilike '[Outreach] [Email] [Out]%' or t.subject ilike 'Email: >>%' then t.activity_owner_email
                when t.subject ilike '[Outreach] [Email] [In]%' or t.subject ilike 'Email: <<%' then t.account_user_email
            end,
            case
                when
                    split(regexp_substr(replace(replace(lower(t.interaction), '\n', ' '), '\r', ' '), 'from:(.*?)(to:)', 1, 1, 'e', 1), 'to:')[
                        0
                    ]::string ilike '%deel.co%'
                    then coalesce(
                        regexp_substr(lower(t.interaction), 'from:.*<([^>]+)>', 1, 1, 'e', 1),
                        trim(
                            split(
                                regexp_substr(replace(replace(lower(t.interaction), '\n', ' '), '\r', ' '), 'from:(.*?)(to:)', 1, 1, 'e', 1), 'to:'
                            )[
                                0
                            ]::string
                        )
                    )
                else t.account_user_email
            end
        ) as sender_email, -- TO-DO: Improve accuracy
        concat(
            'From: ', coalesce(sender_email, ''), '\n',
            'To: ', coalesce(t.to_address, 'TBD; See Email Transcript'), '\n',
            'Cc: ', coalesce(t.cc_address, 'TBD; See Email Transcript'), '\n',
            'Bcc: ', coalesce(t.bcc_address, 'TBD; See Email Transcript'), '\n',
            'Contact/Lead: ', coalesce(t.account_user_email, ''), '\n',
            'All Participants: ', coalesce(pq.participants, '')
        ) as participants,
        t.start_at,
        t.end_at,
        t.interaction,
        t.url,
        t.activity_owner_role
    from tasks as t
        left join participants_query as pq
            on t.interaction_key = pq.interaction_key

),

final as (

    select
        pf.interaction_key,
        pf.conversation_key,
        pf.channel,
        pf.subject,
        pf.organization_id,
        pf.message_identifier,
        pf.participants,
        pf.participants_array,
        pf.sender_email,
        max_by(a.deel_client_profile_id, a.account_user_created_at)::string as sender_profile_id,
        pf.start_at,
        pf.end_at,
        pf.interaction,
        pf.url,
        pf.activity_owner_role,
        summaries.issue_summary as ai_issues_summary,
        conv_tags.ai_root_cause_category,
        conv_tags.ai_root_cause_subcategory,
        conv_tags.ai_root_cause_summary,
        conv_tags.ai_root_cause_top_issues,
        conv_tags.ai_root_cause_subcategory_probability as ai_confidence_score
    from pre_final as pf
        left join {{ ref('int_account_users') }} as a
            on pf.sender_email = a.account_user_email
        left join {{ ref('stg_data_science_deel__salesforce_interaction_summary') }} as summaries
            on pf.interaction_key::string = summaries.interaction_key::string
        left join {{ ref('stg_data_science_deel__deel_ai_tagging_contextual_root_cause_salesforce') }} as conv_tags
            on pf.interaction_key::string = conv_tags.interaction_key::string
    group by all

)

select *
from final
