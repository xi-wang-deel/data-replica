-- int_salesforce_email_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with tasks as (

    select
        a.activity_id::string as interaction_key,
        'WIP' as conversation_key,
        'salesforce' as channel,
        b.subject,
        d.organization_id::string as organization_id,
        d.account_user_email,
        to_timestamp_ntz(b.created_at) as start_at,
        to_timestamp_ntz(b.created_at) as end_at,
        a.description::string as interaction,
        'https://deel.lightning.force.com/lightning/r/Task/' || a.activity_id::string || '/view' as url,
        b.activity_owner_role
    from {{ ref('stg_salesforce_deel__tasks') }} as a
        inner join {{ ref('int_salesforce_activities') }} as b
            on a.activity_id = b.activity_id
        inner join {{ ref('int_account_users') }} as d
            on b.account_user_id = d.account_user_id
    where
        a.activity_type = 'Email'
        and d.organization_id is not null

),

participants_query as (

    -- Parse email thread for all email addresses, and then aggregate them into a list

    select
        tasks.interaction_key,
        listagg(distinct regexp_substr(f.value::string, '[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}'), ', ') as participants
    from tasks,
        lateral flatten(
            input => regexp_substr_all(tasks.interaction, '<[^<>]*[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}[^<>]*>')
        ) as f
    where
        f.value is not null
        and f.value::string not ilike '%mailto:%'
    group by 1

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['t.interaction_key', "'salesforce'"]) }} as interaction_key,
        t.conversation_key,
        t.channel,
        t.subject,
        t.organization_id,
        concat('Contact/Lead: ', t.account_user_email, '\n', 'All Participants: ', pq.participants)
            as participants,
        t.start_at,
        t.end_at,
        t.interaction,
        t.url,
        t.activity_owner_role
    from tasks as t
        left join participants_query as pq
            on t.interaction_key = pq.interaction_key

)

select *
from final
