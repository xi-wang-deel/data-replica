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
        b.activity_owner_role,
        d.deel_client_profile_id
    from {{ ref('stg_salesforce_deel__tasks') }} as a
        inner join {{ ref('int_salesforce_activities') }} as b
            on a.activity_id = b.activity_id
        inner join {{ ref('int_account_users') }} as d
            on b.account_user_id = d.account_user_id
    where
        a.activity_type = 'Email'
        and d.organization_id is not null

),

unique_emails as (

    select
        t.*,
        regexp_substr(f.value::string, '[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}') as email_address_extract
    from tasks as t,
        lateral flatten(
            input => array_distinct(regexp_substr_all(t.interaction, '<[^<>]*[a-za-z0-9._%+-]+@[a-za-z0-9.-]+\.[a-za-z]{2,}[^<>]*>'))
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
        md5(
            cast(
                coalesce(cast(t.interaction_key as text), '_dbt_utils_surrogate_key_null_')
                || '-'
                || coalesce(cast('salesforce' as text), '_dbt_utils_surrogate_key_null_') as text
            )
        ) as interaction_key,
        t.conversation_key,
        t.channel,
        t.subject,
        t.organization_id,
        concat('Contact/Lead: ', t.account_user_email, '\n', 'All Participants: ', pq.participants)
            as participants,
        array_distinct(array_flatten([[t.account_user_email], pq.participants_array])) as participants_array,
        case
            when
                split(regexp_substr(replace(replace(lower(t.interaction), '\n', ' '), '\r', ' '), 'from:(.*?)(to:)', 1, 1, 'e', 1), 'to:')[
                    0
                ]::string ilike '%deel.co%'
                then coalesce(
                    regexp_substr(lower(t.interaction), 'from:.*<([^>]+)>', 1, 1, 'e', 1),
                    trim(
                        split(regexp_substr(replace(replace(lower(t.interaction), '\n', ' '), '\r', ' '), 'from:(.*?)(to:)', 1, 1, 'e', 1), 'to:')[
                            0
                        ]::string
                    )
                )
            else t.account_user_email
        end as sender_email, -- TO-DO: Improve accuracy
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
        pf.participants,
        pf.participants_array,
        pf.sender_email,
        max_by(a.deel_client_profile_id, a.account_user_created_at)::string as sender_profile_id,
        pf.start_at,
        pf.end_at,
        pf.interaction,
        pf.url,
        pf.activity_owner_role
    from pre_final as pf
        left join {{ ref('int_account_users') }} as a
            on pf.sender_email = a.account_user_email
    group by all

)

select *
from final
