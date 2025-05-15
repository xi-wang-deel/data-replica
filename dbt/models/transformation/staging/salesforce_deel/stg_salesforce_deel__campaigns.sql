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
        lower(name) as campaign_name,
        type as campaign_type,
        -- if the campaign name contains 'con' in the 3rd part of the name, it is created by workflow and causes duplicates
        type in ('Marketing Content', 'Content Download') and split_part(campaign_name, '_', 3) != 'con' as is_download_campaign,
        type in ('Demo Signup / Trial', 'Demo Request') as is_demo_signup_campaign,
        type in ('Tradeshow', 'Hosted Event', 'Webinar', 'Webinar - Deel Hosted', 'Deel Hosted Event: In-Person') as is_event,
        created_date as campaign_created_at,
        start_date,
        lower(utm_campaign_c) as utm_campaign,
        actual_cost as cost
    from {{ source('salesforce', 'campaign') }}
    where not is_deleted and not _fivetran_deleted
)

select * from final
