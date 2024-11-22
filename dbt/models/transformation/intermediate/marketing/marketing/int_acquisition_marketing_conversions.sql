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
    select * from {{ ref('int_new_business_attribution') }}
    where sales_qualified_date is not null
),

-- pre-opportunity attribution
prospect_attribution as (
    select * from {{ ref('int_salesforce_prospects') }}
),

acquisition_marketing_programs as (
    select * from {{ ref('int_marketing_campaigns') }}
),

-- Aggregate opportunity metrics on the model's grain
opportunity_metrics as (
    select
        oa.sales_qualified_date::date as reporting_date,
        coalesce(amp.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(amp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(amp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        coalesce(amp.utm_source, 'no_traffic_source_attributed') as traffic_source,
        oa.business_unit,
        oa.primary_product_code,
        oa.opportunity_owner_segment as segment,
        oa.opportunity_owner_region as region,
        oa.opportunity_owner_sub_region as sub_region,
        coalesce(oa.account_country_iso_code, 'no_country_attributed') as country_code,
        coalesce(oa.utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        coalesce(oa.utm_content, 'no_ad_attributed') as ad_name,
        -- ensure per-Opportunity-per-Product sums to 1; used in acquisition_marketing_performance_product_daily.
        sum(oa.sales_qualified * oa.opportunity_multiplier) as opportunities_sales_qualified,
        sum(oa.marketing_direct * oa.sales_qualified * oa.opportunity_multiplier) as opportunities_sales_qualified_marketing_direct,
        sum(oa.marketing_influenced * oa.sales_qualified * oa.opportunity_multiplier) as opportunities_sales_qualified_marketing_influenced,
        sum(oa.closed_won * oa.opportunity_multiplier) as opportunities_closed_won,
        sum(oa.marketing_direct * oa.closed_won * oa.opportunity_multiplier) as opportunities_closed_won_marketing_direct,
        sum(oa.marketing_influenced * oa.closed_won * oa.opportunity_multiplier) as opportunities_closed_won_marketing_influenced,
        sum(oa.pipeline_mrr_generated * oa.sales_qualified * oa.opportunity_multiplier) as pipeline_mrr,
        sum(oa.marketing_direct * oa.sales_qualified * oa.pipeline_mrr_generated * oa.opportunity_multiplier)
            as pipeline_mrr_marketing_direct,
        sum(oa.marketing_influenced * oa.sales_qualified * oa.pipeline_mrr_generated * oa.opportunity_multiplier)
            as pipeline_mrr_marketing_influenced,
        sum(oa.estimated_arr_forecast * oa.sales_qualified * oa.opportunity_multiplier) as estimated_arr_forecast,
        sum(oa.marketing_direct * oa.sales_qualified * oa.estimated_arr_forecast * oa.opportunity_multiplier)
            as estimated_arr_forecast_marketing_direct,
        sum(oa.marketing_influenced * oa.sales_qualified * oa.estimated_arr_forecast * oa.opportunity_multiplier)
            as estimated_arr_forecast_marketing_influenced,
        -- this part is to ensure each Opportunity totals to 1 when product dimension is excluded; used in acquisition_marketing_performance_daily.
        sum(oa.sales_qualified * oa.opportunity_multiplier * oa.product_opportunity_multiplier) as opportunities_sales_qualified_for_total,
        sum(oa.marketing_direct * oa.sales_qualified * oa.opportunity_multiplier * oa.product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_direct_for_total,
        sum(oa.marketing_influenced * oa.sales_qualified * oa.opportunity_multiplier * oa.product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_influenced_for_total,
        sum(oa.closed_won * oa.opportunity_multiplier * oa.product_opportunity_multiplier) as opportunities_closed_won_for_total,
        sum(oa.marketing_direct * oa.closed_won * oa.opportunity_multiplier * oa.product_opportunity_multiplier)
            as opportunities_closed_won_marketing_direct_for_total,
        sum(oa.marketing_influenced * oa.closed_won * oa.opportunity_multiplier * oa.product_opportunity_multiplier)
            as opportunities_closed_won_marketing_influenced_for_total
    from opportunity_attribution as oa
        left join acquisition_marketing_programs
            as amp on oa.utm_medium = amp.utm_medium
        and oa.utm_source = amp.utm_source
        and oa.utm_campaign = amp.campaign_join_key
    group by all
),

-- Aggregate lead metrics on the model's grain
prospect_metrics as (
    select
        pa.prospect_created_at::date as reporting_date,
        coalesce(amp.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(amp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(amp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        coalesce(amp.utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(amp.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(pa.products_of_interest, 'no_primary_product_attributed') as primary_product_code,
        pa.prospect_owner_segment as segment,
        pa.prospect_owner_region as region,
        pa.prospect_owner_sub_region as sub_region,
        coalesce(pa.prospect_country_code, 'no_country_attributed') as country_code,
        coalesce(pa.utm_campaign, 'no_campaign_attributed') as campaign_join_key,
        coalesce(pa.utm_content, 'no_ad_attributed') as ad_name,
        count(distinct pa.prospect_id) as prospects,
        count(distinct iff(pa.sales_working_at is not null, pa.prospect_id, null)) as prospects_sales_working,
        count(distinct iff(pa.first_demo_occurred_date is not null, pa.prospect_id, null)) as prospects_demo_occurred,
        count(distinct iff(pa.sales_ready_date is not null, pa.prospect_id, null)) as prospects_sales_ready
    from prospect_attribution as pa
        left join acquisition_marketing_programs
            as amp on pa.utm_medium = amp.utm_medium
        and pa.utm_source = amp.utm_source
        and pa.utm_campaign = amp.campaign_join_key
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
