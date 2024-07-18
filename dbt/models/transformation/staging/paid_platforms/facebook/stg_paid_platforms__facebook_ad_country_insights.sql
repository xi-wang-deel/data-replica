-- stg_paid_platforms__facebook_ad_country_insights.sql

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'date',
            'ad_id',
            'adset_id',
            'country'
            ]
        ) }} as unique_key,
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
