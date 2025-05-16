--int_targets_region_segment_product_monthly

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
    where primary_product_code != 'general'
),

revenue_targets as (
    select * from {{ ref('stg_google_sheets_deel__region_segment_product_revenue_targets') }}
),

new_logo_targets as (
    select * from {{ ref('stg_google_sheets_deel__region_segment_new_logo_targets') }}
),

logo_targets_2025 as (
    select *
    from {{ ref('stg_google_sheets_deel__subregion_revenue_targets_2025') }}
    where primary_product_code != 'general'
),

headcount_targets_2025 as (
    select
        *,
        'no_business_unit_attributed' as business_unit_adjusted,
        'no_primary_product_attributed' as primary_product_code_adjusted
    from {{ ref('stg_google_sheets_deel__subregion_revenue_targets_2025') }}
    where primary_product_code = 'general'
),

business_units as (
    select * from {{ ref('stg_seeds_business_units') }}
),

sqo_aggregated as (
    select
        {{ dbt_utils.generate_surrogate_key(['date_trunc(month, st.reporting_date)', 'st.region', 'st.sub_region', 'st.segment',
            'bu.business_unit', 'bu.primary_product_code']) }} as unique_key,
        date_trunc(month, st.reporting_date) as reporting_month,
        st.region,
        st.sub_region,
        st.segment,
        bu.business_unit,
        bu.primary_product_code,
        sum(st.opportunities_new_logo_sales_qualified_target) as opportunities_new_logo_sales_qualified_target,
        sum(st.expected_mrr_new_logo_target) as expected_mrr_new_logo_target,
        sum(st.opportunities_cross_sell_sales_qualified_target) as opportunities_cross_sell_sales_qualified_target,
        sum(st.expected_mrr_cross_sell_target) as expected_mrr_cross_sell_target
    from
        sqo_targets as st
        left join business_units as bu
            on st.primary_product_code = bu.primary_product_code
    group by all
),

revenue_aggregated as (
    select
        {{ dbt_utils.generate_surrogate_key(['rt.target_month', 'rt.region', 'rt.sub_region', 'rt.segment', 'bu.business_unit',
            'bu.primary_product_code']) }} as unique_key,
        rt.target_month as reporting_month,
        rt.region,
        rt.sub_region,
        rt.segment,
        bu.business_unit,
        bu.primary_product_code,
        sum(rt.saas_revenue_target) as saas_revenue_target
    from
        revenue_targets as rt
        left join business_units as bu
            on lower(rt.product) = bu.primary_product_code
    group by all
),

logos_aggregated as (
    select
        {{ dbt_utils.generate_surrogate_key(['lt.target_month', 'lt.region', 'lt.sub_region', 'lt.segment', 'bu.business_unit',
            'lt.primary_product_code']) }} as unique_key,
        lt.target_month as reporting_month,
        lt.region,
        lt.sub_region,
        lt.segment,
        bu.business_unit,
        lt.primary_product_code,
        sum(lt.revenue_new_logo_target) as revenue_new_logo_target,
        sum(lt.organizations_new_logo_target) as organizations_new_logo_target,
        sum(lt.revenue_cross_sell_target) as revenue_cross_sell_target,
        sum(lt.organizations_cross_sell_target) as organizations_cross_sell_target,
        sum(lt.revenue_existing_business_target) as revenue_existing_business_target
    from
        logo_targets_2025 as lt
        left join business_units as bu
            on lt.primary_product_code = bu.primary_product_code
    group by all
),

headcount_aggregated as (
    select
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment', 'business_unit_adjusted',
            'primary_product_code_adjusted']) }} as unique_key,
        target_month as reporting_month,
        region,
        sub_region,
        segment,
        business_unit_adjusted as business_unit,
        primary_product_code_adjusted as primary_product_code,
        sum(outbound_sdr_ramped_target) as outbound_sdr_ramped_target,
        sum(gwc_ramped_target) as gwc_ramped_target,
        sum(ae_ramped_target) as ae_ramped_target
    from headcount_targets_2025
    group by all
),

ae_closed_won_mrr_targets as (
    select
        target_month as reporting_month,
        region,
        sub_region,
        segment,
        null as business_unit,
        null as primary_product_code,
        {{ dbt_utils.generate_surrogate_key(['target_month', 'region', 'sub_region', 'segment', 'business_unit',
            'primary_product_code']) }} as unique_key,
        sum(case when metric = 'NEW BUSINESS CLOSED WON' then target end) as opportunities_new_business_closed_won_target,
        sum(case when metric = 'RAMPED AE' then target end) as ae_ramped_target
    from new_logo_targets
    group by all
),

target_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per combination - used in date spine
    select
        unique_key,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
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
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from revenue_aggregated
    group by all
    union all
    select
        unique_key,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from logos_aggregated
    group by all
    union all
    select
        unique_key,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from ae_closed_won_mrr_targets
    group by all
    union all
    select
        unique_key,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from headcount_aggregated
    group by all
),

target_ranges as ( -- get start and end date per combination - used in date spine. Note: we have to add an extra union
    -- to include rollup rows in the final query
    select
        unique_key,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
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
        tr.segment,
        tr.business_unit,
        tr.primary_product_code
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
        tds.business_unit,
        tds.primary_product_code,

        -- Opportunity Targets
        sa.opportunities_new_logo_sales_qualified_target,
        sa.expected_mrr_new_logo_target,
        sa.opportunities_cross_sell_sales_qualified_target,
        sa.expected_mrr_cross_sell_target,

        -- Logo/Revenue Targets
        la.revenue_new_logo_target,
        la.organizations_new_logo_target,
        la.revenue_cross_sell_target,
        la.organizations_cross_sell_target,
        la.revenue_existing_business_target,

        -- Headcount Targets
        ha.outbound_sdr_ramped_target,
        ha.gwc_ramped_target,
        coalesce(ha.ae_ramped_target, act.ae_ramped_target) as ae_ramped_target,

        -- Legacy 2024 Targets
        ra.saas_revenue_target,
        act.opportunities_new_business_closed_won_target

    from
        target_date_spine as tds
        left join sqo_aggregated as sa
            on tds.unique_key = sa.unique_key
        left join revenue_aggregated as ra
            on tds.unique_key = ra.unique_key
        left join ae_closed_won_mrr_targets as act
            on tds.unique_key = act.unique_key
        left join logos_aggregated as la
            on tds.unique_key = la.unique_key
        left join headcount_aggregated as ha
            on tds.unique_key = ha.unique_key
)

select * from final
