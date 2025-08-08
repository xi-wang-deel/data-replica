-- int_paid_search_keywords.sql

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['daily'],
    enabled = False
) }}

with bing_daily_performance as (
    select * from {{ ref('stg_paid_platforms__bing_keyword_performance_daily_report') }}
),

bing_keyword_history as (
    select
        id as keyword_id,
        name as keyword,
        modified_time,
        rank() over (partition by keyword_id order by modified_time desc) as rank_descending
    from {{ ref('stg_paid_platforms__bing_keyword_history') }}
),

google_keyword_data as (
    select * from {{ ref('stg_paid_platforms__google_keyword_view') }}
),

bing_paid_keyword_data as (
    select
        bdp.traffic_date,
        'paid-search' as utm_medium,
        'bing' as utm_source,
        bdp.campaign_id,
        lower(bkh.keyword) as keyword,
        sum(bdp.cost) as cost,
        sum(bdp.num_impressions) as num_impressions,
        sum(bdp.num_clicks) as num_clicks
    from bing_daily_performance as bdp
        left join bing_keyword_history as bkh
            on
                bdp.keyword_id = bkh.keyword_id
                and bkh.rank_descending = 1
    group by all
),

google_paid_keyword_data as (
    select
        traffic_date,
        'paid-search' as utm_medium,
        'google' as utm_source,
        campaign_id,
        lower(keyword) as keyword,
        sum(cost) as cost,
        sum(num_impressions) as num_impressions,
        sum(num_clicks) as num_clicks
    from google_keyword_data
    group by all
),

keyword_data_complete as (
    select * from bing_paid_keyword_data
    union all
    select * from google_paid_keyword_data
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date','utm_source','campaign_id','keyword']) }} as date_campaign_keyword,
        *
    from keyword_data_complete
)

select * from final
