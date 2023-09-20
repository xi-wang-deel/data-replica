-- stg_paid_platforms__facebook_adset_country_insights

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
    )
}}

with final as (
    select
        date as traffic_date,
        country as iso_country_code_2,
        adset_id as campaign_id,
        adset_name as campaign_name,
        inline_link_clicks as num_clicks,
        impressions as num_impressions,
        spend as cost
    from {{ source('facebook_ads','adset_country_insights') }}
)

select * from final
