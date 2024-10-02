--int_targets_region_segment_product_monthly

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('int_date') }}
    where date <= current_date()
),

sqo_targets as (
    select *
    from {{ ref('stg_google_sheets_deel__horseman_subregion_sqo_targets') }}
    where product != 'GENERAL'
),

revenue_targets as (
    select * from {{ ref('stg_google_sheets_deel__region_segment_product_revenue_targets') }}
),

new_logo_targets as (
    select * from {{ ref('stg_google_sheets_deel__region_segment_new_logo_targets') }}
),

business_units as (
    select * from {{ ref('business_units') }}
),

sqo_default_values as (
    select
        st.target_month as reporting_month,
        st.region,
        st.subregion as sub_region,
        st.segment,
        coalesce(bu.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bu.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(st.sqo_target) as opportunities_new_business_sales_qualified_target,
        sum(st.mrr_target) as expected_mrr_new_business_sales_qualified_target
    from
        sqo_targets as st
        left join business_units as bu
            on lower(st.product) = bu.primary_product_code
    group by all
),

revenue_default_values as (
    select
        rt.target_month as reporting_month,
        rt.region,
        rt.sub_region,
        rt.segment,
        coalesce(bu.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bu.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(rt.saas_revenue_target) as saas_revenue_target
    from
        revenue_targets as rt
        left join business_units as bu
            on lower(rt.product) = bu.primary_product_code
    group by all
),

ae_closed_won_mrr_targets as (
    select
        target_month as reporting_month,
        region,
        sub_region,
        segment,
        'no_business_unit_attributed' as business_unit,
        'no_primary_product_attributed' as primary_product_code,
        sum(case when metric = 'NEW BUSINESS CLOSED WON' then target end) as opportunities_new_business_closed_won_target,
        sum(case when metric = 'RAMPED AE' then target end) as ae_ramped_target
    from new_logo_targets
    group by all
),

target_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per combination - used in date spine
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from sqo_default_values
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from revenue_default_values
    group by all
    union all
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from ae_closed_won_mrr_targets
    group by all
),

target_ranges as ( -- get start and end date per combination - used in date spine. Note: we have to add an extra union
    -- to include rollup rows in the final query
    select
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
        {{ dbt_utils.generate_surrogate_key(['tds.date', 'tds.region', 'tds.sub_region', 'tds.segment', 'tds.business_unit',
            'tds.primary_product_code']) }} as unique_key,
        tds.date as reporting_month,
        tds.region,
        tds.sub_region,
        tds.segment,
        tds.business_unit,
        tds.primary_product_code,
        sdv.opportunities_new_business_sales_qualified_target,
        sdv.expected_mrr_new_business_sales_qualified_target,
        rdv.saas_revenue_target,
        act.opportunities_new_business_closed_won_target,
        act.ae_ramped_target
    from
        target_date_spine as tds
        left join sqo_default_values as sdv
            on
                tds.region = sdv.region
                and tds.sub_region = sdv.sub_region
                and tds.segment = sdv.segment
                and tds.business_unit = sdv.business_unit
                and tds.primary_product_code = sdv.primary_product_code
                and tds.date = sdv.reporting_month
        left join revenue_default_values as rdv
            on
                tds.region = rdv.region
                and tds.sub_region = rdv.sub_region
                and tds.segment = rdv.segment
                and tds.business_unit = rdv.business_unit
                and tds.primary_product_code = rdv.primary_product_code
                and tds.date = rdv.reporting_month
        left join ae_closed_won_mrr_targets as act
            on
                tds.region = act.region
                and tds.sub_region = act.sub_region
                and tds.segment = act.segment
                and tds.business_unit = act.business_unit
                and tds.primary_product_code = act.primary_product_code
                and tds.date = act.reporting_month
)

select * from final
