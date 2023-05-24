{{
  config(
    materialized = 'view',
    schema = 'dbt_emails',
    tags = ['salesforce']
  )
}}

select distinct
    id as email_campaign_id,
    title as email_campaign_name,
    status as email_campaign_status
from {{ source('sendgrid', 'campaign') }}
where not _fivetran_deleted
