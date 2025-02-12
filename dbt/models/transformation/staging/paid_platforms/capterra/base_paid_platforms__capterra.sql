-- base_paid_platforms__capterra

{{ config(
    materialized = 'view',
    schema = 'paid_platforms_deel',
    tags = ['salesforce']
  )
}}

with source as (
    select * from {{ ref('stg_paid_platforms__capterra') }}
),

campaigns as (
    select * from {{ ref('capterra_category_to_campaign_mapping') }}
),

-- mapping of category to campaign & ad name as defined by Marketing team
countries as (
    select * from {{ ref('stg_seeds_countries') }}
),

final as (
    select
        unique_key,
        source.traffic_date,
        upper(countries.alpha_2) as iso_country_code_2,
        lower(campaigns.campaign_name) as campaign_name,
        lower(campaigns.ad_name) as ad_name,
        source.num_clicks,
        source.num_impressions,
        source.cost
    from
        source
        left join campaigns
            on source.category = campaigns.category
        left join countries
            on source.country_name = countries.name
)

select * from final
