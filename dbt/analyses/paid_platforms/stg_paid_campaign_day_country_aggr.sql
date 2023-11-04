{{ config({
    "schema": "dbt_attribution",
    "tags": ["attribution_model"]
  }) }}

with unioned as (
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_facebook_campaign_day_country_aggr') }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_bing_campaign_day_country_aggr') }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_google_campaign_day_country_aggr') }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_linkedin_campaign_day_country_aggr') }}
    union
    select
        day,
        null as country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_twitter_campaign_day_aggr') }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_bench_campaign_day_country_aggr') }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_blind_campaign_day_country_aggr') }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_blind_campaign_day_country_aggr') }}
    union
    select
        day,
        null as country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        sum(clicks) as clicks,
        sum(impressions) as impressions,
        sum(amount_usd) as amount_usd
    from {{ ref('stg_quora_ad_day_aggr') }}
    {{ dbt_utils.group_by(n=6) }}
    union
    select
        day,
        country,
        campaign_id::string as campaign_id,
        null as campaign_name,
        channel_group,
        channel,
        clicks,
        impressions,
        amount_usd
    from {{ ref('stg_capterra_day_country_aggr') }}
    union
    select
        day,
        null as country,
        campaign_id::string as campaign_id,
        campaign_name,
        channel_group,
        channel,
        sum(clicks) as clicks,
        sum(impressions) as impressions,
        sum(amount_usd) as amount_usd
    from {{ ref('stg_tiktok_ad_day_aggr') }}
    {{ dbt_utils.group_by(n=6) }}
)

select
    day,
    case
        when country = 'Bolivia, Plurinational State of'
            then 'Bolivia'
        when country = 'Korea, Republic of'
            then 'Korea'
        when country = 'Bonaire, Curaçao, Saba, Sint Eustatius, Sint Maarten' or country = 'Bonaire, Sint Eustatius and Saba'
            then 'Bonaire, Sint Eustatius, and Saba'
        when country = 'Brunei Darussalam'
            then 'Brunei'
        when country = 'Congo (DRC)' or country = 'Congo, The Democratic Republic of the'
            then 'DR Congo'
        when country = 'Congo'
            then 'Congo Republic'
        when country = 'Hong Kong SAR'
            then 'Hong Kong'
        when country = 'Macao SAR'
            then 'Macao'
        when country = 'Moldova, Republic of'
            then 'Moldova'
        when country = 'Palestine, State of'
            then 'Palestine'
        when country = 'Russian Federation'
            then 'Russia'
        when country = 'Sao Tome and Principe'
            then 'São Tomé and Príncipe'
        when country = 'Saint Kitts and Nevis' or country = 'St. Kitts and Nevis'
            then 'St Kitts and Nevis'
        when country = 'Taiwan, Province of China'
            then 'Taiwan'
        when country = 'Tanzania, United Republic of'
            then 'Tanzania'
        when country = 'Venezuela, Bolivarian Republic of'
            then 'Venezuela'
        when country = 'Viet Nam'
            then 'Vietnam'
        when country = 'Bonaire, Curaçao, Saba, Sint Eustatius, Sint Maarten' or country = 'Sint Maarten (Dutch part)'
            then 'Sint Maarten'
        when country = 'The Bahamas'
            then 'Bahamas'
        else country
    end as country,
    campaign_id,
    campaign_name,
    channel_group,
    channel,
    clicks,
    impressions,
    amount_usd
from unioned

