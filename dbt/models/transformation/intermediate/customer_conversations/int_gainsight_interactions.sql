-- int_gainsight_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with tasks as (

    select
        {{ dbt_utils.generate_surrogate_key(['a.activity_id::string', "'gainsight'"]) }} as interaction_key,
        'WIP' as conversation_key,
        'gainsight' as channel,
        a.subject,
        a.organization_id::string as organization_id,
        a.owner_email,
        to_timestamp_ntz(a.activity_at) as start_at, -- TO-DO: Check if this should be activity_at or created_at
        to_timestamp_ntz(a.activity_at) as end_at,
        a.notes_plain_text::string as interaction,
        'https://deel.eu.gainsightcloud.com/v1/ui/timeline#activities/' || a.activity_id::string as url,
        a.type_name,
        a.source
    from {{ ref('int_gainsight_activity_timeline') }} as a
        left join {{ ref('int_salesforce_email_interactions') }} as sf -- To remove emails that are already included in Salesforce model
            on a.external_id = sf.message_identifier
    where
        a.type_name in ('Email', 'Call', 'Meeting', 'Slack/WhatsApp')
        and sf.message_identifier is null
        and a.gong_conversation_key is null -- Remove Gong Conversations
    -- TO-DO: Decide whether to include the following type_name's: 'Client Business Review', 'Success Plan & Meeting', 'Client Visit'
    qualify row_number() over (partition by a.activity_id order by start_at) = 1
),

unique_emails as (

    select
        t.interaction_key,
        regexp_substr(f.value::string, '[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}') as email_address
    from tasks as t,
        lateral flatten(
            input => array_distinct(regexp_substr_all(t.interaction, '<[^<>]*[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}[^<>]*>'))
        ) as f
    where
        f.value is not null

    union all

    select distinct
        a.activity_id as interaction_key,
        a.email_address
    from {{ ref('stg_gainsight_deel__activity_attendee') }} as a
        inner join tasks as t
            on a.activity_id = t.interaction_key

),

participants_query as (

    -- Parse email thread for all email addresses, and then aggregate them into a list

    select
        interaction_key,
        listagg(distinct email_address, ', ') as participants,
        array_agg(distinct email_address) as participants_array
    from unique_emails
    group by 1

),

final as (

    select
        t.interaction_key,
        t.conversation_key,
        t.channel,
        t.subject,
        t.organization_id,
        array_to_string(array_distinct(array_flatten([[t.owner_email], pq.participants_array])), ', ') as participants,
        array_distinct(array_flatten([[t.owner_email], pq.participants_array])) as participants_array,
        t.owner_email as sender_email, -- Not actually the sender email but rather the Deel owner email. TO-DO: Fix
        'WIP' as sender_profile_id,
        t.start_at,
        t.end_at,
        t.interaction,
        t.url,
        t.type_name,
        t.source,
        summaries.issue_summary as ai_issues_summary
    from tasks as t
        left join participants_query as pq
            on t.interaction_key = pq.interaction_key
        left join {{ ref('stg_data_science_deel__gainsight_interaction_summary') }} as summaries
            on t.interaction_key = summaries.interaction_key

)

select *
from final
