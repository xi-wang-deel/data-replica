-- stg_paid_platforms__bing_campaign_history.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        id as campaign_id,
        name as campaign_name,
        modified_time as updated_at
    from {{ source('bing_ads', 'campaign_history') }}
)

select * from final
