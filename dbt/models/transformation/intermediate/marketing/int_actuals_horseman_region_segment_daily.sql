-- int_actuals_horseman_region_segment_daily.sql

{{ config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['daily']
) }}

with date_base as (
    select * from {{ ref('int_date') }}
),

accounts as (
    select * from {{ ref('stg_salesforce_deel__accounts') }}
),

salesforce_users as (
    select * from {{ ref('stg_salesforce_deel__users') }}
),

accounts_enhanced as ( -- Pick out country + segment for accounts so dim country doesn't have to be joined in further down
    select
        a.account_id,
        a.organization_id,
        coalesce(su.region, 'no_region_attributed') as region,
        coalesce(su.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(su.segment, 'no_segment_attributed') as segment,
        coalesce(su.sub_segment, 'no_sub_segment_attributed') as sub_segment
    from accounts as a
        left join salesforce_users as su
            on a.account_owner_id = su.user_id
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

opportunity_line_items as (
    select
        isoli.*,
        o.opportunity_type
    from {{ ref('int_salesforce_opportunity_line_items') }} as isoli
        left join opportunities as o
            on isoli.opportunity_id = o.opportunity_id
),

contract_revenue_daily as (
    select * from {{ ref('int_contract_revenue_daily') }}
),

opportunities_aggregated as ( -- Aggregate opp metrics on final output grain of the model, 'general' for product to match the source for targets
    select
        sales_qualified_date as reporting_date,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,
        opportunity_owner_segment as segment,
        opportunity_owner_sub_segment as sub_segment,
        qualifying_source_category,
        qualifying_horseman,
        'general' as primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['sales_qualified_date', 'opportunity_owner_region', 'opportunity_owner_sub_region',
            'opportunity_owner_segment', 'opportunity_owner_sub_segment', 'qualifying_source_category', 'qualifying_horseman',
            'primary_product_code']) }} as unique_key,
        count(distinct case when opportunity_type_gtm = 'new_logo' then opportunity_id end) as opportunities_new_logo_sales_qualified,
        count(distinct case when opportunity_type_gtm = 'cross_sell' then opportunity_id end) as opportunities_cross_sell_sales_qualified,
        sum(case when opportunity_type_gtm = 'new_logo' then expected_mrr end) as expected_mrr_new_logo,
        sum(case when opportunity_type_gtm = 'cross_sell' then expected_mrr end) as expected_mrr_cross_sell,

        -- 2024 targets, to be deleted once pipeline analysis of Dec 2024 has been finalised
        count(distinct case when opportunity_type = 'New Business' then opportunity_id end) as opportunities_new_logo_sales_qualified_2024,
        sum(case when opportunity_type = 'New Business' then expected_mrr end) as expected_mrr_new_logo_2024
    from opportunities
    group by all
),

opportunity_line_items_aggregated as ( -- Aggregate line items on final grain of the model
    select
        sales_qualified_date as reporting_date,
        opportunity_owner_region as region,
        opportunity_owner_sub_region as sub_region,
        opportunity_owner_segment as segment,
        opportunity_owner_sub_segment as sub_segment,
        qualifying_source_category,
        qualifying_horseman,
        primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['sales_qualified_date', 'opportunity_owner_region', 'opportunity_owner_sub_region',
            'opportunity_owner_segment', 'opportunity_owner_sub_segment', 'qualifying_source_category', 'qualifying_horseman',
            'primary_product_code']) }} as unique_key,
        count(distinct case when opportunity_type_gtm = 'new_logo' then opportunity_id end) as opportunities_new_logo_sales_qualified,
        count(distinct case when opportunity_type_gtm = 'cross_sell' then opportunity_id end) as opportunities_cross_sell_sales_qualified,
        sum(case when opportunity_type_gtm = 'new_logo' then expected_mrr end) as expected_mrr_new_logo,
        sum(case when opportunity_type_gtm = 'cross_sell' then expected_mrr end) as expected_mrr_cross_sell,

        -- 2024 targets, to be deleted once pipeline analysis of Dec 2024 has been finalised
        count(distinct case when opportunity_type = 'New Business' then opportunity_id end) as opportunities_new_logo_sales_qualified_2024,
        sum(case when opportunity_type = 'New Business' then expected_mrr end) as expected_mrr_new_logo_2024
    from opportunity_line_items
    group by all
),

revenue_aggregated as ( -- Aggregate revenue metrics on final grain of the model, region/segment info coming from account owner
    select
        crd.reporting_date,
        ae.region,
        ae.sub_region,
        ae.segment,
        ae.sub_segment,
        'no_qualifying_source_category_attributed' as qualifying_source_category,
        'no_qualifying_horseman_attributed' as qualifying_horseman,
        crd.primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['crd.reporting_date', 'ae.region', 'ae.sub_region', 'ae.segment', 'ae.sub_segment',
            'qualifying_source_category', 'qualifying_horseman', 'crd.primary_product_code']) }} as unique_key,
        sum(crd.new_logo_revenue_usd) as revenue_new_logo,
        sum(crd.cross_sell_revenue_usd) as revenue_cross_sell,
        count(distinct case when crd.new_logo_revenue_usd > 0 then crd.organization_id end) as organizations_new_logo,
        count(distinct case when crd.cross_sell_revenue_usd > 0 then crd.organization_id end) as organizations_cross_sell
    from
        contract_revenue_daily as crd
        left join accounts_enhanced as ae
            on crd.organization_id::varchar = ae.organization_id::varchar
    group by all
),

revenue_general_aggregated as ( -- Aggregated revenue stats without product info, to match 'general' targets
    select
        crd.reporting_date,
        ae.region,
        ae.sub_region,
        ae.segment,
        ae.sub_segment,
        'no_qualifying_source_category_attributed' as qualifying_source_category,
        'no_qualifying_horseman_attributed' as qualifying_horseman,
        'general' as primary_product_code_general, -- Hacky name to avoid naming conflicts
        {{ dbt_utils.generate_surrogate_key(['crd.reporting_date', 'ae.region', 'ae.sub_region', 'ae.segment', 'ae.sub_segment',
            'qualifying_source_category', 'qualifying_horseman', 'primary_product_code_general']) }} as unique_key,
        sum(crd.new_logo_revenue_usd) as revenue_new_logo,
        sum(crd.cross_sell_revenue_usd) as revenue_cross_sell,
        count(distinct case when crd.new_logo_revenue_usd > 0 then crd.organization_id end) as organizations_new_logo,
        count(distinct case when crd.cross_sell_revenue_usd > 0 then crd.organization_id end) as organizations_cross_sell
    from
        contract_revenue_daily as crd
        left join accounts_enhanced as ae
            on crd.organization_id::varchar = ae.organization_id::varchar
    group by all
),

-- Unionize opp/revenue metrics to get a separate row for 'general'
opportunity_metrics_unioned as (
    select * from opportunities_aggregated
    union all
    select * from opportunity_line_items_aggregated
),

revenue_metrics_unioned as (
    select * from revenue_aggregated
    union all
    select * from revenue_general_aggregated
),

ranges_unioned as (
    select
        region,
        sub_region,
        segment,
        sub_segment,
        qualifying_source_category,
        qualifying_horseman,
        primary_product_code,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from opportunity_metrics_unioned
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        sub_segment,
        qualifying_source_category,
        qualifying_horseman,
        primary_product_code,
        min(reporting_date) as start_date,
        max(reporting_date) as end_date
    from revenue_metrics_unioned
    group by all
),

ranges as (
    select
        region,
        sub_region,
        segment,
        sub_segment,
        qualifying_source_category,
        qualifying_horseman,
        primary_product_code,
        min(start_date) as start_date,
        max(end_date) as end_date
    from ranges_unioned
    group by all
),

date_spine as (
    select
        {{ dbt_utils.generate_surrogate_key(['d.date', 'r.region', 'r.sub_region', 'r.segment', 'r.sub_segment',
            'r.qualifying_source_category', 'r.qualifying_horseman','r.primary_product_code']) }} as unique_key,
        d.date,
        r.region,
        r.sub_region,
        r.segment,
        r.sub_segment,
        r.qualifying_source_category,
        r.qualifying_horseman,
        r.primary_product_code
    from
        date_base as d
        inner join ranges as r
            on d.date between r.start_date and r.end_date
),

final as (
    select
        ds.unique_key,
        ds.date as reporting_date,
        ds.region,
        ds.sub_region,
        ds.segment,
        ds.sub_segment,
        ds.qualifying_source_category,
        ds.qualifying_horseman,
        ds.primary_product_code,
        coalesce(omu.opportunities_new_logo_sales_qualified, 0) as opportunities_new_logo_sales_qualified,
        coalesce(omu.opportunities_cross_sell_sales_qualified, 0) as opportunities_cross_sell_sales_qualified,
        coalesce(omu.expected_mrr_new_logo, 0) as expected_mrr_new_logo,
        coalesce(omu.expected_mrr_cross_sell, 0) as expected_mrr_cross_sell,
        coalesce(rmu.revenue_new_logo, 0) as revenue_new_logo,
        coalesce(rmu.revenue_cross_sell, 0) as revenue_cross_sell,
        coalesce(rmu.organizations_new_logo, 0) as organizations_new_logo,
        coalesce(rmu.organizations_cross_sell, 0) as organizations_cross_sell,
        coalesce(omu.opportunities_new_logo_sales_qualified_2024, 0) as opportunities_new_logo_sales_qualified_2024,
        coalesce(omu.expected_mrr_new_logo_2024, 0) as expected_mrr_new_logo_2024
    from date_spine as ds
        left join opportunity_metrics_unioned as omu
            on ds.unique_key = omu.unique_key
        left join revenue_metrics_unioned as rmu
            on ds.unique_key = rmu.unique_key
)

select * from final
