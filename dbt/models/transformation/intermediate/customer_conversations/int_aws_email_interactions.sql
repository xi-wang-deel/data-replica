-- int_aws_email_interactions.sql

{{ config(
    materialized = 'table',
    schema = 'customer_conversations',
    tags = ['daily']
) }}

with final as (

-- TO-DO: Check if we can use API to get email subject/content
    select
        {{ dbt_utils.generate_surrogate_key(['e.email_id', "'admin'"]) }} as interaction_key,
        e.email_id::string as conversation_key,
        'admin' as channel,
        e.email_subject as subject,
        e.last_organization_id::string as organization_id,
        e.email_address as participants,
        [e.email_address] as participants_array,
        to_timestamp_ntz(e.email_sent_at) as start_at,
        to_timestamp_ntz(e.email_sent_at) as end_at,
        concat(
            'Email using template "',
            aws.email_template_name
        ) as interaction
    from {{ ref('int_emails') }} as e
        inner join {{ ref('stg_aws_emails') }} as aws
            on e.email_id::string = aws.email_id::string
    where
        e.last_organization_id is not null

)

select *
from final
