-- stg_sendgrid_campaigns.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    cp.id as campaign_id,
    cp.sender_id,
    cp.title as campaign_title,
    cp.ip_pool,
    cp.plain_content,
    cp.subject,
    cp.custom_unsubscribe_url,
    cp.status,
    cp.editor,
    cp.unsubscribe_group_id

from {{ source('sendgrid', 'campaign') }} as cp
