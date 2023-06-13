-- stg_paid_platforms__funnel_data_linkedin.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select
        date as traffic_date,
        campaign_id__linkedin as campaign_id,
        campaign__linkedin as campaign_name,
        clicks as num_clicks,
        impressions as num_impressions,
        cost
    from {{ source('funnel__nig9bo63rtl_nmjzfyy', 'funnel_data_linkedin') }}
    where data_source_id = '8f820d1d-2592-4dbe-aa19-720d752514b9'
)

select * from final
