-- tmp_paid_search_keywords

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["bi_daily"]
) }}

with paid_search_keywords_platform_stats as (
    select * from {{ ref('int_tmp_paid_search_keywords') }}
),

paid_search_conversions as (
    select * from {{ ref('int_tmp_paid_search_keywords_conversions') }}
),

keyword_product_category_mapping as (
    select * from {{ ref('stg_google_sheets_deel__search_keywords_product_code_mapping') }}
),

paid_search_platform_stats_and_conversions as (
    select
        coalesce(ps.unique_key, c.unique_key) as unique_key,
        coalesce(ps.traffic_date, c.reporting_date) as traffic_date,
        coalesce(ps.marketing_program, c.marketing_program) as marketing_program,
        coalesce(ps.traffic_source, c.traffic_source) as traffic_source,
        coalesce(c.utm_campaign, ps.campaign_join_key) as utm_campaign,
        coalesce(c.utm_content, ps.ad_group_id) as utm_content,
        coalesce(c.utm_term, ps.keyword) as keyword,
        coalesce(ps.num_clicks, 0) as num_clicks,
        coalesce(ps.num_impressions, 0) as num_impressions,
        coalesce(ps.cost, 0) as cost,
        coalesce(c.prospects, 0) as prospects,
        coalesce(c.prospects_sales_working, 0) as prospects_sales_working,
        coalesce(c.prospects_demo_occurred, 0) as prospects_demo_occurred,
        coalesce(c.prospects_sales_ready, 0) as prospects_sales_ready,
        coalesce(c.opportunities_sales_qualified, 0) as opportunities_sales_qualified,
        coalesce(c.opportunities_won, 0) as opportunities_won,
        coalesce(c.estimated_arr_forecast, 0) as estimated_arr_forecast
    from
        paid_search_keywords_platform_stats as ps
        full outer join paid_search_conversions as c
            on ps.unique_key = c.unique_key
),

paid_search_keywords_platform_stats_enriched as (
    select
        ps.*,
        coalesce(nullif(kpcm.business_unit, 'other'), 'no_business_unit_attributed') as business_unit,
        coalesce(nullif(kpcm.primary_product_code, 'other'), 'no_primary_product_attributed') as primary_product_code
    from
        paid_search_platform_stats_and_conversions as ps
        left join keyword_product_category_mapping as kpcm
            on ps.keyword = kpcm.keyword
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'marketing_program', 'traffic_source','utm_campaign','utm_content','keyword'
        , 'business_unit', 'primary_product_code']) }} as unique_key,
        traffic_date,
        marketing_program,
        traffic_source,
        utm_campaign,
        utm_content,
        keyword,
        business_unit,
        primary_product_code,
        num_clicks,
        num_impressions,
        cost,
        prospects,
        prospects_sales_working,
        prospects_demo_occurred,
        prospects_sales_ready,
        opportunities_sales_qualified,
        opportunities_won,
        estimated_arr_forecast
    from paid_search_keywords_platform_stats_enriched
)

select * from final
