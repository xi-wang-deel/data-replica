-- stg_salesforce_deel__campaigns.sql

{{ config(
    materialized = 'view',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_id,
        name as campaign_name,
        type as campaign_type,
        lower(name) like '%download%' or lower(name) like '%guide%' as is_download_campaign,
        type = 'Demo Signup / Trial' as is_demo_signup_campaign,
        type in ('Tradeshow', 'Hosted Event', 'Webinar') as is_event,
        created_date as campaign_created_at,
        start_date,
        utm_campaign_c as utm_campaign,
        actual_cost as cost
    from {{ source('salesforce', 'campaign') }}
    where not is_deleted and not _fivetran_deleted
)

select * from final
