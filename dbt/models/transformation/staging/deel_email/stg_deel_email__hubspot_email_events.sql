-- stg_deel_email__hubspot_email_events.sql

{{
  config(
    materialized = 'view',
    schema = 'dbt_emails',
    tags = ['salesforce']
  )
}}

select
    id as email_event_id,
    recipient as recipient_email_address,
    email_campaign_id,
    sent_by_id as email_chain_id,
    portal_id,
    app_id,
    case
        when type = 'SENT' then 'Sent'
        when type = 'DELIVERED' then 'Delivered'
        when type = 'OPEN' then 'Opened'
        when type = 'CLICK' then 'Clicked'
        when type = 'BOUNCE' then 'Bounced'
        when type = 'STATUSCHANGE' then 'Opted Out'
        when type = 'SPAMREPORT' then 'Marked Spam'
    end as email_event,
    created as created_at
from {{ source('hubspot', 'email_event') }}
where type in (
    'SENT',
    'DELIVERED',
    'OPEN',
    'CLICK',
    'BOUNCE',
    'STATUSCHANGE',
    'SPAMREPORT'
    )
