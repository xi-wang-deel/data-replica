-- stg_hubspot_email_campaigns.sql

{{ config(
    materialized = 'table',
    schema = 'dbt_emails',
    tags = ['daily', 'emails']
) }}

select
    cp.id as campaign_id,
    cp.app_id,
    cp.app_name,
    cp.content_id,
    cp.name as campaign_name,
    cp.num_included,
    cp.num_queued,
    cp.sub_type,
    cp.subject,
    cp.type

from {{ source('hubspot', 'email_campaign') }} as cp
