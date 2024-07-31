-- stg_deel_email__hubspot_email_campaigns.sql

{{
  config(
    materialized = 'view',
    schema = 'dbt_emails',
    tags = ['salesforce']
  )
}}

select distinct
    id as email_campaign_id,
    name as email_campaign_name,
    type as email_campaign_type
from {{ source('hubspot', 'email_campaign') }}
