{{
  config(
    materialized = 'view',
    schema = 'dbt_emails',
    tags = ['salesforce']
  )
}}

select
    sg_event_id as email_event_id,
    email as recipient_email_address,
    campaign_id as email_campaign_id,
    sg_message_id as email_chain_id,
    case
        when event = 'processed' then 'Sent'
        when event = 'delivered' then 'Delivered'
        when event = 'open' then 'Opened'
        when event = 'click' then 'Clicked'
        when event = 'bounce' then 'Bounced'
        when event = 'unsubscribe' then 'Opted Out'
        when event = 'spamreport' then 'Marked Spam'
    end as email_event,
    timestamp as created_at
from {{ source('sendgrid', 'event') }}
where event in (
    'processed',
    'delivered',
    'open',
    'click',
    'bounce',
    'unsubscribe',
    'spamreport'
    )
