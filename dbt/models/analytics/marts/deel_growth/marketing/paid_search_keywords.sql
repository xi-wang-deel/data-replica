{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with bing_paid_keyword_data as (
    select
        bing_daily_keyword_performance.traffic_date,
        'paid-search' as utm_medium,
        'bing' as utm_source,
        bing_daily_keyword_performance.campaign_id,
        bing_keyword_history.keyword,
        sum(bing_daily_keyword_performance.cost) as cost,
        sum(bing_daily_keyword_performance.num_impressions) as num_impressions,
        sum(bing_daily_keyword_performance.num_clicks) as num_clicks
    from {{ ref('stg_paid_platforms__bing_keyword_performance_daily_report') }} as bing_daily_keyword_performance
        left join {{ ref('stg_paid_platforms__bing_keyword_history') }} as bing_keyword_history
            on
                bing_keyword_history.keyword_id = bing_keyword_history.keyword_id
                and bing_keyword_history.rank_descending = 1
    {{ dbt_utils.group_by(n=5) }}
),

google_paid_keyword_data as (
    select
        traffic_date,
        'paid-search' as utm_medium,
        'google' as utm_source,
        campaign_id,
        keyword,
        sum(cost) as cost,
        sum(num_impressions) as num_impressions,
        sum(num_clicks) as num_clicks
    from {{ ref('stg_paid_platforms__google_keyword_view') }}
    {{ dbt_utils.group_by(n=5) }}
),

keyword_data_complete as (
    select * from bing_paid_keyword_data
    union all
    select * from google_paid_keyword_data
),

keyword_product_category_mapping as (
    select *
    from {{ ref('search_keywords_business_units_product_code_mapping') }}
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key([
              'keyword_data_complete.traffic_date'
            , 'keyword_data_complete.utm_source'
            , 'keyword_data_complete.campaign_id'
            , 'keyword_data_complete.keyword']) }} as pk,
        keyword_data_complete.traffic_date,
        keyword_data_complete.utm_medium,
        keyword_data_complete.utm_source,
        keyword_data_complete.campaign_id,
        keyword_data_complete.keyword,
        keyword_product_category_mapping.primary_product_code,
        keyword_product_category_mapping.business_unit,
        keyword_data_complete.cost,
        keyword_data_complete.num_impressions,
        keyword_data_complete.num_clicks
    from keyword_data_complete
        left join keyword_product_category_mapping
            on keyword_data_complete.keyword = keyword_product_category_mapping.keyword
)

select * from final
