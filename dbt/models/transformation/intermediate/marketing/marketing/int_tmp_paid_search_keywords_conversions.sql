-- int_tmp_paid_search_keywords_conversions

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
    where
        sales_qualified_date is not null
        and opportunity_type_gtm = 'new_logo'
        and marketing_program in ('paid_brand_search', 'paid_search')
),

-- pre-opportunity attribution
prospect_attribution as (
    select * from {{ ref('int_salesforce_prospects') }}
    where marketing_program in ('paid_brand_search', 'paid_search')
),

-- Aggregate opportunity metrics on the model's grain
opportunity_metrics as (
    select
        sales_qualified_date::date as reporting_date,
        marketing_program,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(utm_campaign, 'no_campaign_attributed') as utm_campaign,
        coalesce(utm_term, 'no_utm_term_attributed') as utm_term,
        -- ensure per-Opportunity-per-Product sums to 1; used in acquisition_marketing_performance_product_daily.
        sum(marketing_direct * sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified_marketing_direct,
        sum(marketing_influenced * sales_qualified * opportunity_multiplier * product_opportunity_multiplier) as opportunities_sales_qualified_marketing_influenced,
        sum(marketing_direct * closed_won * opportunity_multiplier * product_opportunity_multiplier) as opportunities_closed_won_marketing_direct,
        sum(marketing_influenced * closed_won * opportunity_multiplier * product_opportunity_multiplier) as opportunities_closed_won_marketing_influenced,
        sum(marketing_direct * sales_qualified * estimated_arr_forecast * opportunity_multiplier * product_opportunity_multiplier) as estimated_arr_forecast_marketing_direct,
        sum(marketing_influenced * sales_qualified * estimated_arr_forecast *  opportunity_multiplier * product_opportunity_multiplier) as estimated_arr_forecast_marketing_influenced
    from opportunity_attribution
    group by all
),

-- Aggregate lead metrics on the model's grain
prospect_metrics as (
    select
        prospect_created_at::date as reporting_date,
        marketing_program,
        coalesce(utm_source, 'no_traffic_source_attributed') as traffic_source,
        coalesce(utm_term, 'no_utm_term_attributed') as utm_term,
        coalesce(utm_campaign, 'no_campaign_attributed') as utm_campaign,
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
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'marketing_program', 'traffic_source','utm_campaign','utm_term']) }} as unique_key
    from opportunity_metrics
),

prospect_metrics_with_unique_key as (
    select
        *,
        {{ dbt_utils.generate_surrogate_key(['reporting_date', 'marketing_program', 'traffic_source','utm_campaign','utm_term']) }} as unique_key
    from prospect_metrics
),

-- Unify date ranges for each source
ranges_unioned as (
    select
        marketing_program,
        traffic_source,
        utm_campaign,
        utm_term,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunity_metrics_with_unique_key
    group by all
    union all
    select
        marketing_program,
        traffic_source,
        utm_campaign,
        utm_term,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from prospect_metrics_with_unique_key
    group by all
),

-- Extract start/end date for each combination
ranges as (
    select
        marketing_program,
        traffic_source,
        utm_campaign,
        utm_term,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.marketing_program', 'r.traffic_source', 'r.utm_campaign', 'r.utm_term']) }} as unique_key,
        d.date,
        r.marketing_program,
        r.traffic_source,
        r.utm_campaign,
        r.utm_term
    from
        date_base as d
        inner join ranges as r
            on d.date::date between r.start_date::date and r.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.date as reporting_date,
        ds.marketing_program,
        ds.traffic_source,
        cast(ds.utm_campaign as varchar) as utm_campaign,
        cast(ds.utm_term as varchar) as utm_term,
        pm.prospects,
        pm.prospects_sales_working,
        pm.prospects_demo_occurred,
        pm.prospects_sales_ready,
        om.opportunities_sales_qualified_marketing_direct,
        om.opportunities_sales_qualified_marketing_influenced,
        om.opportunities_closed_won_marketing_direct,
        om.opportunities_closed_won_marketing_influenced,
        om.estimated_arr_forecast_marketing_direct,
        om.estimated_arr_forecast_marketing_influenced
    from
        date_spine as ds
        left join opportunity_metrics_with_unique_key as om
            on ds.unique_key = om.unique_key
        left join prospect_metrics_with_unique_key as pm
            on ds.unique_key = pm.unique_key
    group by all
)

select * from final
