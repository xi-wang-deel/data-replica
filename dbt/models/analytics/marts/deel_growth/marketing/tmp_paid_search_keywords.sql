-- tmp_paid_search_keywords

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with paid_search_keywords_platform_stats as (
    select * from {{ ref('int_tmp_paid_search_keywords') }}
),

paid_search_conversions as (
    select * from {{ ref('int_tmp_paid_search_keywords_conversions') }}
),

keyword_product_category_mapping as (
    select * from {{ ref('search_keywords_business_units_product_code_mapping') }}
),

paid_search_platform_stats_and_conversions as (
    select
        coalesce(ps.unique_key, c.unique_key) as unique_key,
        coalesce(ps.traffic_date, c.reporting_date) as traffic_date,
        coalesce(ps.marketing_program, c.marketing_program) as marketing_program,
        coalesce(ps.traffic_source, c.traffic_source) as traffic_source,
        coalesce(c.utm_campaign, ps.campaign_join_key) as utm_campaign,
        coalesce(c.utm_term, ps.keyword) as keyword,
        coalesce(ps.num_clicks, 0) as num_clicks,
        coalesce(ps.num_impressions, 0) as num_impressions,
        coalesce(ps.cost, 0) as cost,
        coalesce(c.prospects, 0) as prospects,
        coalesce(c.prospects_sales_working, 0) as prospects_sales_working,
        coalesce(c.prospects_demo_occurred, 0) as prospects_demo_occurred,
        coalesce(c.prospects_sales_ready, 0) as prospects_sales_ready,
        coalesce(c.opportunities_sales_qualified_marketing_direct, 0) as opportunities_sales_qualified_marketing_direct,
        coalesce(c.opportunities_sales_qualified_marketing_influenced, 0) as opportunities_sales_qualified_marketing_influenced,
        coalesce(c.opportunities_closed_won_marketing_direct, 0) as opportunities_closed_won_marketing_direct,
        coalesce(c.opportunities_closed_won_marketing_influenced, 0) as opportunities_closed_won_marketing_influenced,
        coalesce(c.estimated_arr_forecast_marketing_direct, 0) as estimated_arr_forecast_marketing_direct,
        coalesce(c.estimated_arr_forecast_marketing_influenced, 0) as estimated_arr_forecast_marketing_influenced
    from
        paid_search_keywords_platform_stats as ps
        full outer join paid_search_conversions as c
            on ps.unique_key = c.unique_key
),

paid_search_keywords_platform_stats_enriched as (
    select
        ps.*,
        iff(kpcm.business_unit = 'other', 'no_business_unit_attributed', kpcm.business_unit) as business_unit,
        iff(kpcm.primary_product_code = 'other', 'no_primary_product_attributed', kpcm.primary_product_code) as primary_product_code
    from
        paid_search_platform_stats_and_conversions as ps
        left join keyword_product_category_mapping as kpcm
            on ps.keyword = kpcm.keyword
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'marketing_program', 'traffic_source','utm_campaign','keyword'
        , 'business_unit', 'primary_product_code']) }} as unique_key,
        traffic_date,
        marketing_program,
        traffic_source,
        utm_campaign,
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
        opportunities_sales_qualified_marketing_direct,
        opportunities_sales_qualified_marketing_influenced,
        opportunities_closed_won_marketing_direct,
        opportunities_closed_won_marketing_influenced,
        estimated_arr_forecast_marketing_direct,
        estimated_arr_forecast_marketing_influenced
    from paid_search_keywords_platform_stats_enriched
)

select * from final
