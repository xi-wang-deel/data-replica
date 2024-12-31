-- int_lifecycle_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

-- Get existing biz opps
with attribution as (
    select * from {{ ref('int_tmp_attribution') }}
    where sales_qualified_date is not null
      and opportunity_type_gtm != 'new_logo'
),

metrics as (
    select
        sales_qualified_date::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        utm_source as traffic_source,
        business_unit,
        primary_product_code,
        opportunity_owner_segment as segment,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,
        country_code,
        utm_campaign as campaign_join_key,
        -- ensure per-Opportunity-per-Product sums to 1; used in acquisition_marketing_performance_product_daily.
        sum(sales_qualified * opportunity_multiplier) as opportunities_sales_qualified,
        sum(marketing_direct * sales_qualified * opportunity_multiplier) as opportunities_sales_qualified_marketing_direct,
        sum(marketing_influenced * sales_qualified * opportunity_multiplier) as opportunities_sales_qualified_marketing_influenced,
        sum(closed_won * opportunity_multiplier) as opportunities_closed_won,
        sum(marketing_direct * closed_won * opportunity_multiplier) as opportunities_closed_won_marketing_direct,
        sum(marketing_influenced * closed_won * opportunity_multiplier) as opportunities_closed_won_marketing_influenced,
        sum(pipeline_mrr_generated * sales_qualified * opportunity_multiplier) as pipeline_mrr,
        sum(marketing_direct * sales_qualified * pipeline_mrr_generated * opportunity_multiplier)
            as pipeline_mrr_marketing_direct,
        sum(marketing_influenced * sales_qualified * pipeline_mrr_generated * opportunity_multiplier)
            as pipeline_mrr_marketing_influenced,
        sum(estimated_arr_forecast * sales_qualified * opportunity_multiplier) as estimated_arr_forecast,
        sum(marketing_direct * sales_qualified * estimated_arr_forecast * opportunity_multiplier)
            as estimated_arr_forecast_marketing_direct,
        sum(marketing_influenced * sales_qualified * estimated_arr_forecast * opportunity_multiplier)
            as estimated_arr_forecast_marketing_influenced,
        -- this part is to ensure each Opportunity totals to 1 when product dimension is excluded; used in acquisition_marketing_performance_daily.
        sum(sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified_for_total,
        sum(marketing_direct * sales_qualified * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_direct_for_total,
        sum(marketing_influenced * sales_qualified * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_influenced_for_total,
        sum(closed_won * opportunity_multiplier * product_opportunity_multiplier) as opportunities_closed_won_for_total,
        sum(marketing_direct * closed_won * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_marketing_direct_for_total,
        sum(marketing_influenced * closed_won * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_marketing_influenced_for_total
    from attribution
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code', 'campaign_join_key']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'segment', 'region', 'sub_region', 'country_code', 'campaign_join_key']) }} as unique_key_wo_product,
        *
    from metrics
)

select * from final
