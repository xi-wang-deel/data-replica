{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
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

keyword_product_category_mapping as (
    select * from {{ ref('search_keywords_business_units_product_code_mapping') }}
),

bing_paid_keyword_data as (
    select
        bdp.traffic_date,
        'paid-search' as utm_medium,
        'bing' as utm_source,
        bdp.campaign_id,
        bkh.keyword,
        sum(bdp.cost) as cost,
        sum(bdp.num_impressions) as num_impressions,
        sum(bdp.num_clicks) as num_clicks
    from bing_daily_performance as bdp
        left join bing_keyword_history as bkh
            on
                bdp.keyword_id = bkh.keyword_id
                and bkh.rank_descending = 1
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
    from google_keyword_data
    {{ dbt_utils.group_by(n=5) }} -- noqa
),

keyword_data_complete as (
    select * from bing_paid_keyword_data
    union all
    select * from google_paid_keyword_data
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['kdc.traffic_date','kdc.utm_source','kdc.campaign_id','kdc.keyword']) }} as pk,
        kdc.traffic_date,
        kdc.utm_medium,
        kdc.utm_source,
        kdc.campaign_id,
        kdc.keyword,
        iff(kpcm.business_unit = 'other', 'no_business_unit_attributed', kpcm.business_unit) as business_unit,
        iff(kpcm.primary_product_code = 'other', 'no_primary_product_code_attributed', kpcm.primary_product_code) as primary_product_code,
        kdc.cost,
        kdc.num_impressions,
        kdc.num_clicks
    from keyword_data_complete as kdc
        left join keyword_product_category_mapping as kpcm
            on kdc.keyword = kpcm.keyword
)

select * from final
