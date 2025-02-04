--int_targets_region_segment_monthly

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
),

sqo_targets as (
    select *
    from {{ ref('int_targets_horseman_region_segment_daily') }}
    where primary_product_code = 'general'
),

logo_targets as (
    select *
    from {{ ref('stg_google_sheets_deel__subregion_revenue_targets_2025') }}
    where primary_product_code = 'general'
),

sqo_aggregated as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, reporting_date)', 'region', 'sub_region', 'segment']) }} as unique_key,
        date_trunc(month, reporting_date) as reporting_month,
        region,
        sub_region,
        segment,
        sum(opportunities_new_logo_sales_qualified_target) as opportunities_new_logo_sales_qualified_target,
        sum(expected_mrr_new_logo_target) as expected_mrr_new_logo_target,
        sum(opportunities_cross_sell_sales_qualified_target) as opportunities_cross_sell_sales_qualified_target,
        sum(expected_mrr_cross_sell_target) as expected_mrr_cross_sell_target
    from sqo_targets
    group by all
),

logos_aggregated as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment']) }} as unique_key,
        target_month as reporting_month,
        region,
        sub_region,
        segment,
        sum(revenue_new_logo_target) as revenue_new_logo_target,
        sum(revenue_cross_sell_target) as revenue_cross_sell_target,
        sum(revenue_existing_business_target) as revenue_existing_business_target,
        sum(organizations_new_logo_target) as organizations_new_logo_target,
        sum(organizations_cross_sell_target) as organizations_cross_sell_target
    from logo_targets
    group by all
),

target_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per combination - used in date spine
    select
        unique_key,
        region,
        sub_region,
        segment,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from sqo_aggregated
    group by all
    union all
    select
        unique_key,
        region,
        sub_region,
        segment,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from logos_aggregated
    group by all
),

target_ranges as ( -- get start and end date per combination - used in date spine. Note: we have to add an extra union
    -- to include rollup rows in the final query
    select
        unique_key,
        region,
        sub_region,
        segment,
        min(start_date) as start_date,
        max(end_date) as end_date
    from target_ranges_unioned
    group by all
),

target_date_spine as ( -- create spine using start and end dates for each combination
    select
        d.date,
        tr.unique_key,
        tr.region,
        tr.sub_region,
        tr.segment
    from
        date_base as d
        inner join target_ranges as tr
            on d.date::date between tr.start_date::date and tr.end_date::date
),

final as (
    select
        tds.unique_key,
        tds.date as reporting_month,
        tds.region,
        tds.sub_region,
        tds.segment,

        -- Opportunity Targets
        sa.opportunities_new_logo_sales_qualified_target,
        sa.opportunities_cross_sell_sales_qualified_target,

        -- Logo/Revenue Targets
        la.organizations_new_logo_target,
        la.organizations_cross_sell_target
    from
        target_date_spine as tds
        left join sqo_aggregated as sa
            on tds.unique_key = sa.unique_key
        left join logos_aggregated as la
            on tds.unique_key = la.unique_key
)

select * from final
