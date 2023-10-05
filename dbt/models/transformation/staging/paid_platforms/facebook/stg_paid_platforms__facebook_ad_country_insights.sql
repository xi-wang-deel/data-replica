-- stg_paid_platforms__facebook_ad_country_insights

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
    )
}}

with final as (
    select
        date as traffic_date,
        ad_id,
        ad_name,
        adset_id as campaign_id,
        adset_name as campaign_name,
        country as iso_country_code_2,
        inline_link_clicks as num_clicks,
        impressions as num_impressions,
        spend as cost
    from {{ source('facebook_ads','ad_country_insights') }}
)

select * from final
