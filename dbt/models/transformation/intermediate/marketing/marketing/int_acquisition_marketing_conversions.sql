-- int_acquisition_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

-- Import CTEs
with date_base as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

opportunity_attribution as (
    select * from {{ ref('int_tmp_attribution') }}
    where sales_qualified_date is not null and opportunity_type_gtm = 'new_logo'
),

-- pre-opportunity attribution
prospect_attribution as (
    select * from {{ ref('int_salesforce_prospects') }}
),

-- Aggregate opportunity metrics on the model's grain
opportunity_metrics as (
    select
        sales_qualified_date::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        business_unit,
        primary_product_code,
        opportunity_owner_segment as segment,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,
        coalesce(account_country_iso_code, 'no_country_attributed') as country_code,
        coalesce(utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        coalesce(utm_content, 'no_ad_attributed') as ad_name,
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
    from opportunity_attribution
    group by all
),

-- Aggregate lead metrics on the model's grain
prospect_metrics as (
    select
        prospect_created_at::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        business_unit,
        coalesce(products_of_interest, 'no_primary_product_attributed') as primary_product_code,
        prospect_owner_segment as segment,
        prospect_owner_region as region,
        prospect_owner_sub_region as sub_region,
        coalesce(prospect_country_code, 'no_country_attributed') as country_code,
        coalesce(utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        coalesce(utm_content, 'no_ad_attributed') as ad_name,
        count(distinct prospect_id) as prospects,
        count(distinct iff(sales_working_at is not null, prospect_id, null)) as prospects_sales_working,
        count(distinct iff(first_demo_occurred_date is not null, prospect_id, null)) as prospects_demo_occurred,
        count(distinct iff(sales_ready_date is not null, prospect_id, null)) as prospects_sales_ready
    from prospect_attribution
    group by all
),

opportunity_metrics_with_unique_key as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code',
            'campaign_join_key', 'ad_name']) }} as unique_key
    from opportunity_metrics
),

prospect_metrics_with_unique_key as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region', 'country_code',
            'campaign_join_key', 'ad_name']) }} as unique_key
    from prospect_metrics
),

-- Unify date ranges for each source
ranges_unioned as (
    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunity_metrics_with_unique_key
    group by all
    union all
    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospect_metrics_with_unique_key
    group by all
),

-- Extract start/end date for each combination
ranges as (
    select
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        segment,
        region,
        sub_region,
        country_code,
        campaign_join_key,
        ad_name,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.business_unit', 'r.primary_product_code', 'r.segment', 'r.region', 'r.sub_region',
            'r.country_code', 'r.campaign_join_key', 'r.ad_name']) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.segment', 'r.region', 'r.sub_region', 'r.country_code', 'r.campaign_join_key',
            'r.ad_name']) }} as unique_key_wo_product,
        d.date,
        r.funnel_stage,
        r.marketing_program,
        r.marketing_team,
        r.traffic_source,
        r.business_unit,
        r.primary_product_code,
        r.segment,
        r.region,
        r.sub_region,
        r.country_code,
        r.campaign_join_key,
        r.ad_name
    from
        date_base as d
        inner join ranges as r
            on d.date::date between r.start_date::date and r.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.unique_key_wo_product,
        ds.date as reporting_date,
        ds.funnel_stage,
        ds.marketing_program,
        ds.marketing_team,
        ds.traffic_source,
        ds.business_unit,
        ds.primary_product_code,
        ds.segment,
        ds.region,
        ds.sub_region,
        ds.country_code,
        ds.campaign_join_key,
        ds.ad_name,
        pm.prospects,
        pm.prospects_sales_working,
        pm.prospects_demo_occurred,
        pm.prospects_sales_ready,
        om.opportunities_sales_qualified,
        om.opportunities_sales_qualified_marketing_direct,
        om.opportunities_sales_qualified_marketing_influenced,
        om.opportunities_closed_won,
        om.opportunities_closed_won_marketing_direct,
        om.opportunities_closed_won_marketing_influenced,
        om.pipeline_mrr,
        om.pipeline_mrr_marketing_direct,
        om.pipeline_mrr_marketing_influenced,
        om.estimated_arr_forecast,
        om.estimated_arr_forecast_marketing_direct,
        om.estimated_arr_forecast_marketing_influenced,
        om.opportunities_sales_qualified_for_total,
        om.opportunities_sales_qualified_marketing_direct_for_total,
        om.opportunities_sales_qualified_marketing_influenced_for_total,
        om.opportunities_closed_won_for_total,
        om.opportunities_closed_won_marketing_direct_for_total,
        om.opportunities_closed_won_marketing_influenced_for_total
    from
        date_spine as ds
        left join opportunity_metrics_with_unique_key as om
            on ds.unique_key = om.unique_key
        left join prospect_metrics_with_unique_key as pm
            on ds.unique_key = pm.unique_key
    group by all
)

select * from final
