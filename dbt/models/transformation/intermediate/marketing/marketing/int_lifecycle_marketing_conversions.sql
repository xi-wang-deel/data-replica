-- int_lifecycle_marketing_conversions

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['bi_daily']
) }}


with date_base as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

prospect_attribution as (
    select
        *,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(products_of_interest, 'no_primary_product_attributed') as primary_product_code,
        'no_opportunity_type_gtm_attributed' as opportunity_type_gtm
    from {{ ref('int_salesforce_prospects') }}
    where prospect_lifecycle_status = 'existing'
),

-- Get existing biz opps
opportunity_attribution as (
    select * from {{ ref('int_tmp_attribution') }}
    where
        sales_qualified_date is not null
        and opportunity_type_gtm != 'new_logo'
        and (marketing_direct > 0 or marketing_influenced > 0)
),

-- Aggregate lead metrics on the model's grain
prospects as (
    select
        {{ dbt_utils.generate_surrogate_key(['prospect_created_at::date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region', 'prospect_country_code', 'utm_campaign', 'opportunity_type_gtm']) }} as unique_key,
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
        prospect_country_code as country_code,
        utm_campaign as campaign_join_key,
        opportunity_type_gtm,
        count(prospect_id) as prospects
    from prospect_attribution
    group by all
),

prospects_sales_ready as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_ready_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region', 'prospect_country_code', 'utm_campaign', 'opportunity_type_gtm']) }} as unique_key,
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
        prospect_country_code as country_code,
        utm_campaign as campaign_join_key,
        opportunity_type_gtm,
        count(distinct prospect_id) as prospects_sales_ready
    from prospect_attribution
    where sales_ready_date is not null
    group by all
),

prospects_sales_working as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_working_at::date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region', 'prospect_country_code', 'utm_campaign', 'opportunity_type_gtm']) }} as unique_key,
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
        prospect_country_code as country_code,
        utm_campaign as campaign_join_key,
        opportunity_type_gtm,
        count(distinct prospect_id) as prospects_sales_working
    from prospect_attribution
    where sales_working_at is not null
    group by all
),

prospects_demo_occurred as (
    select
        {{ dbt_utils.generate_surrogate_key(['first_demo_occurred_date', 'funnel_stage', 'marketing_program', 'marketing_team',
            'traffic_source', 'business_unit', 'primary_product_code', 'prospect_owner_segment', 'prospect_owner_region',
            'prospect_owner_sub_region', 'prospect_country_code', 'utm_campaign', 'opportunity_type_gtm']) }} as unique_key,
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
        prospect_country_code as country_code,
        utm_campaign as campaign_join_key,
        opportunity_type_gtm,
        count(distinct prospect_id) as prospects_demo_occurred
    from prospect_attribution
    where first_demo_occurred_date is not null
    group by all
),

sales_qualified_base as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['sales_qualified_date::date', 'funnel_stage', 'marketing_program', 'marketing_team', 'utm_source', 'business_unit',
            'primary_product_code', 'opportunity_owner_segment', 'opportunity_owner_region', 'opportunity_owner_sub_region',
            'country_code', 'utm_campaign', 'opportunity_type_gtm']
        ) }} as unique_key,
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
        opportunity_type_gtm,
        -- ensure per-Opportunity-per-Product sums to 1; used in lifecycle_marketing_performance_product_daily.
        sum(opportunity_multiplier) as opportunities_sales_qualified,
        sum(marketing_direct * opportunity_multiplier) as opportunities_sales_qualified_marketing_direct,
        sum(pipeline_mrr_generated * opportunity_multiplier) as pipeline_mrr,
        sum(marketing_direct * pipeline_mrr_generated * opportunity_multiplier) as pipeline_mrr_marketing_direct,
        sum(estimated_arr_forecast * opportunity_multiplier) as estimated_arr_forecast,
        sum(marketing_direct * estimated_arr_forecast * opportunity_multiplier) as estimated_arr_forecast_marketing_direct,

        -- this part is to ensure each Opportunity totals to 1 when product dimension is excluded; used in lifecycle_marketing_performance_daily.
        sum(opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_for_total,
        sum(marketing_direct * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_sales_qualified_marketing_direct_for_total
    from opportunity_attribution
    group by all
),

closed_won_base as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['opportunity_won_date::date', 'funnel_stage', 'marketing_program', 'marketing_team', 'utm_source', 'business_unit',
            'primary_product_code', 'opportunity_owner_segment', 'opportunity_owner_region', 'opportunity_owner_sub_region',
            'country_code', 'utm_campaign', 'opportunity_type_gtm']
        ) }} as unique_key,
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
        country_code,
        utm_campaign as campaign_join_key,
        opportunity_type_gtm,
        -- ensure per-Opportunity-per-Product sums to 1; used in lifecycle_marketing_performance_product_daily.
        sum(opportunity_multiplier) as opportunities_closed_won,
        sum(marketing_direct * opportunity_multiplier) as opportunities_closed_won_marketing_direct,

        -- this part is to ensure each Opportunity totals to 1 when product dimension is excluded; used in lifecycle_marketing_performance_daily.
        sum(opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_for_total,
        sum(marketing_direct * opportunity_multiplier * product_opportunity_multiplier)
            as opportunities_closed_won_marketing_direct_for_total
    from opportunity_attribution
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
        country_code,
        campaign_join_key,
        opportunity_type_gtm,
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
        country_code,
        campaign_join_key,
        opportunity_type_gtm,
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
        country_code,
        campaign_join_key,
        opportunity_type_gtm,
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
        country_code,
        campaign_join_key,
        opportunity_type_gtm,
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
        country_code,
        campaign_join_key,
        opportunity_type_gtm,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from sales_qualified_base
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
        opportunity_type_gtm,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from closed_won_base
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
        opportunity_type_gtm,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.business_unit', 'r.primary_product_code', 'r.segment', 'r.region', 'r.sub_region',
            'r.country_code', 'r.campaign_join_key', 'r.opportunity_type_gtm'
            ]) }} as unique_key,
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.funnel_stage', 'r.marketing_program', 'r.marketing_team',
            'r.traffic_source', 'r.segment', 'r.region', 'r.sub_region', 'r.country_code', 'r.campaign_join_key', 'r.opportunity_type_gtm']) }} as unique_key_wo_product,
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
        r.opportunity_type_gtm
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
        ds.opportunity_type_gtm,
        p.prospects,
        psr.prospects_sales_ready,
        psw.prospects_sales_working,
        pdo.prospects_demo_occurred,
        sq.opportunities_sales_qualified,
        sq.opportunities_sales_qualified_marketing_direct,
        cw.opportunities_closed_won,
        cw.opportunities_closed_won_marketing_direct,
        sq.pipeline_mrr,
        sq.pipeline_mrr_marketing_direct,
        sq.estimated_arr_forecast,
        sq.estimated_arr_forecast_marketing_direct,
        sq.opportunities_sales_qualified_for_total,
        sq.opportunities_sales_qualified_marketing_direct_for_total,
        cw.opportunities_closed_won_for_total,
        cw.opportunities_closed_won_marketing_direct_for_total
    from
        date_spine as ds
        left join sales_qualified_base as sq
            on ds.unique_key = sq.unique_key
        left join closed_won_base as cw
            on ds.unique_key = cw.unique_key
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
