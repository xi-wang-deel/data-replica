-- int_tmp_paid_search_keywords

{{ config(
    schema = 'marketing',
    materialized = 'view',
    tags = ['salesforce']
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
        'paid_search' as utm_medium,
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
        'paid_search' as utm_medium,
        'google' as utm_source,
        campaign_id,
        lower(keyword) as keyword,
        sum(cost) as cost,
        sum(num_impressions) as num_impressions,
        sum(num_clicks) as num_clicks
    from google_keyword_data
    group by all
),

marketing_campaigns as (
    select
        *,
        /* The logic to determine if a campaign is a searchbrand campaign is unreliable due to ID-like utm_campaign from touchpoints.
           Creating marketing_program_adjusted just to enable join with touchpoints data, with corrections to be applied later.
        */
        iff(marketing_program = 'paid_brand_search', 'paid_search', marketing_program) as marketing_program_adjusted
    from {{ ref('int_tmp_marketing_campaigns') }}
),

keyword_data_unioned as (
    select * from bing_paid_keyword_data
    union all
    select * from google_paid_keyword_data
),

keyword_data_enriched as (
    select
        kd.traffic_date,
        mc.marketing_program as marketing_program,
        kd.utm_source as traffic_source,
        kd.campaign_id as campaign_id,
        cast(mc.campaign_join_key as varchar) as campaign_join_key,
        cast(kd.keyword as varchar) as keyword,
        sum(kd.cost) as cost,
        sum(kd.num_impressions) as num_impressions,
        sum(kd.num_clicks) as num_clicks
    from keyword_data_unioned as kd
        left join
            marketing_campaigns as mc
            on
                kd.utm_source = mc.utm_source
                and cast(kd.campaign_id as varchar) = cast(mc.campaign_join_key as varchar)
                and kd.utm_medium = mc.marketing_program_adjusted
    group by all
),

final as (
    select
        cast({{ dbt_utils.generate_surrogate_key(['traffic_date', 'marketing_program', 'traffic_source'
        ,'campaign_join_key','keyword']) }} as varchar) as unique_key,
        *
    from keyword_data_enriched
)

select * from final
