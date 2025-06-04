-- int_acquisition_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['bi_daily']
) }}

-- Import CTEs
with date_base as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

prospect_attribution as (
    select
        *,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(products_of_interest, 'no_primary_product_attributed') as primary_product_code
    from {{ ref('int_salesforce_prospects') }}
    where prospect_lifecycle_status = 'new'
),

opportunity_attribution as (
    select *
    from {{ ref('int_tmp_attribution') }}
    where
        sales_qualified_date is not null
        and opportunity_type_gtm = 'new_logo'
        and (marketing_direct > 0 or marketing_influenced > 0)
),

opportunity_conversions as (
    select
        *,
        marketing_direct * closed_won as opportunities_closed_won_marketing_direct,
        pipeline_mrr_generated * marketing_direct as pipeline_mrr_generated_marketing_direct,
        estimated_arr_forecast * marketing_direct as estimated_arr_forecast_marketing_direct
    from opportunity_attribution
),

-- Aggregate lead metrics on the model's grain
prospects as (
    select
        {{ dbt_utils.generate_surrogate_key(['prospect_created_at::date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region']) }} as unique_key,
        prospect_created_at::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        prospect_owner_segment as segment,
        prospect_owner_region as region,
        prospect_owner_sub_region as sub_region,
        count(prospect_id) as prospects
    from prospect_attribution
    group by all
),

prospects_sales_ready as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_ready_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region']) }} as unique_key,
        sales_ready_date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        prospect_owner_segment as segment,
        prospect_owner_region as region,
        prospect_owner_sub_region as sub_region,
        count(prospect_id) as prospects_sales_ready
    from prospect_attribution
    where sales_ready_date is not null
    group by all
),

prospects_sales_working as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_working_at::date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region']) }} as unique_key,
        sales_working_at::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        prospect_owner_segment as segment,
        prospect_owner_region as region,
        prospect_owner_sub_region as sub_region,
        count(prospect_id) as prospects_sales_working
    from prospect_attribution
    where sales_working_at is not null
    group by all
),

prospects_demo_occurred as (
    select
        {{ dbt_utils.generate_surrogate_key(['first_demo_occurred_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region']) }} as unique_key,
        first_demo_occurred_date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        traffic_source,
        business_unit,
        primary_product_code,
        prospect_owner_segment as segment,
        prospect_owner_region as region,
        prospect_owner_sub_region as sub_region,
        count(prospect_id) as prospects_demo_occurred,
        count(case when mql_reason = 'Website Direct Demo' then prospect_id end) as prospects_demo_occurred_marketing_direct,
        count(case when mql_reason != 'Website Direct Demo' then prospect_id end) as prospects_demo_occurred_marketing_influenced
    from prospect_attribution
    where first_demo_occurred_date is not null
    group by all
),

opportunities_sales_qualified as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_qualified_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'utm_source', 'business_unit', 'primary_product_code', 'opportunity_owner_segment', 'opportunity_owner_region',
            'opportunity_owner_sub_region']) }} as unique_key,
        sales_qualified_date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        utm_source as traffic_source,
        business_unit,
        primary_product_code,
        opportunity_owner_segment as segment,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,

        -- ensure per-Opportunity-per-Product sums to 1; used in acquisition_marketing_performance_product_daily.
        sum(opportunity_multiplier) as opportunities_sales_qualified,
        sum(marketing_direct * opportunity_multiplier) as opportunities_sales_qualified_marketing_direct,
        sum(pipeline_mrr_generated * opportunity_multiplier) as pipeline_mrr,
        sum(pipeline_mrr_generated_marketing_direct * opportunity_multiplier) as pipeline_mrr_marketing_direct,
        sum(estimated_arr_forecast * opportunity_multiplier) as estimated_arr_forecast,
        sum(estimated_arr_forecast_marketing_direct * opportunity_multiplier) as estimated_arr_forecast_marketing_direct,

        -- ensure each Opportunity totals to 1 when product dimension is excluded; used in acquisition_marketing_performance_daily.
        sum(opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified_for_total,
        sum(marketing_direct * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_direct_for_total
    from opportunity_conversions
    group by all
),

opportunities_closed_won as (
    select
        {{ dbt_utils.generate_surrogate_key(['opportunity_won_date::date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'utm_source', 'business_unit', 'primary_product_code', 'opportunity_owner_segment', 'opportunity_owner_region',
            'opportunity_owner_sub_region']) }} as unique_key,
        opportunity_won_date::date as reporting_date,
        funnel_stage,
        marketing_program,
        marketing_team,
        utm_source as traffic_source,
        business_unit,
        primary_product_code,
        opportunity_owner_segment as segment,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,
        sum(opportunity_multiplier) as opportunities_closed_won,
        sum(marketing_direct * opportunity_multiplier) as opportunities_closed_won_marketing_direct,
        sum(opportunity_multiplier * product_opportunity_multiplier) as opportunities_closed_won_for_total,
        sum(marketing_direct * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_marketing_direct_for_total
    from opportunity_conversions
    where opportunity_won_date is not null
    group by all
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
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects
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
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects_sales_ready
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
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects_sales_working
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
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospects_demo_occurred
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
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunities_sales_qualified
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
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunities_closed_won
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
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.business_unit', 'r.primary_product_code', 'r.segment', 'r.region', 'r.sub_region'
            ]) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.segment', 'r.region', 'r.sub_region']) }} as unique_key_wo_product,
        d.date,
        r.funnel_stage,
        r.marketing_program,
        r.marketing_team,
        r.traffic_source,
        r.business_unit,
        r.primary_product_code,
        r.segment,
        r.region,
        r.sub_region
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
        p.prospects,
        psr.prospects_sales_ready,
        psw.prospects_sales_working,
        pdo.prospects_demo_occurred,
        pdo.prospects_demo_occurred_marketing_direct,
        pdo.prospects_demo_occurred_marketing_influenced,
        osq.opportunities_sales_qualified,
        osq.opportunities_sales_qualified_marketing_direct,
        ocw.opportunities_closed_won,
        ocw.opportunities_closed_won_marketing_direct,
        osq.pipeline_mrr,
        osq.pipeline_mrr_marketing_direct,
        osq.estimated_arr_forecast,
        osq.estimated_arr_forecast_marketing_direct,
        osq.opportunities_sales_qualified_for_total,
        osq.opportunities_sales_qualified_marketing_direct_for_total,
        ocw.opportunities_closed_won_for_total,
        ocw.opportunities_closed_won_marketing_direct_for_total
    from
        date_spine as ds
        left join opportunities_sales_qualified as osq
            on ds.unique_key = osq.unique_key
        left join opportunities_closed_won as ocw
            on ds.unique_key = ocw.unique_key
        left join prospects as p
            on ds.unique_key = p.unique_key
        left join prospects_sales_ready as psr
            on ds.unique_key = psr.unique_key
        left join prospects_sales_working as psw
            on ds.unique_key = psw.unique_key
        left join prospects_demo_occurred as pdo
            on ds.unique_key = pdo.unique_key
)

select * from final
