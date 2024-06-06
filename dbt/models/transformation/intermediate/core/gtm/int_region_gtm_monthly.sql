--int_region_gtm_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with date_base as ( -- import month values for date spine
    select distinct date_trunc(month, date) as date
    from {{ ref('dim_date') }}
    where date <= current_date()
),

-- Import CTEs
sales_marketing as (
    select * from {{ ref('int_account_sales_marketing_monthly') }}
),

sales_headcount as (
    select * from {{ ref('int_sales_headcount_monthly') }}
),

-- TODO: Add remaining int model imports

sales_marketing_aggregated as ( -- sum on correct grain; sales_marketing is on account level
    select
        activity_month,
        business_unit,
        primary_product_code,
        region,
        sub_region,
        segment,
        sum(accounts_marketing_qualified) as accounts_marketing_qualified,
        sum(opportunities_new_business_sales_qualified) as opportunities_new_business_sales_qualified,
        sum(opportunities_upsell_sales_qualified) as opportunities_upsell_sales_qualified,
        sum(opportunities_cross_sell_sales_qualified) as opportunities_cross_sell_sales_qualified,
        sum(mrr_new_business) as mrr_new_business,
        sum(mrr_upsell) as mrr_upsell,
        sum(mrr_cross_sell) as mrr_cross_sell
    from sales_marketing
    group by all
),

source_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per account - used in date spine
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(activity_month) as start_date,
        max(activity_month) as end_date
    from sales_marketing_aggregated
    group by all
    union
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(headcount_month) as start_date,
        max(headcount_month) as end_date
    from sales_headcount
    group by all
    -- TODO: Repeat structure with other int GTM models
),

source_ranges as ( -- get start and end date per grain combo - used in date spine
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        min(start_date) as start_date,
        max(end_date) as end_date
    from source_ranges_unioned
    group by all
),

date_spine as ( -- create spine using start and end dates for each account + product
    select
        d.date,
        sr.business_unit,
        sr.primary_product_code,
        sr.region,
        sr.sub_region,
        sr.segment
    from
        date_base as d
        inner join source_ranges as sr
            on d.date::date between sr.start_date::date and sr.end_date::date
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['ds.date', 'ds.business_unit', 'ds.primary_product_code', 'ds.region',
            'ds.sub_region', 'ds.segment']) }} as unique_key,
        ds.date as activity_month,
        ds.business_unit,
        ds.primary_product_code,
        ds.region,
        ds.sub_region,
        ds.segment,
        sma.accounts_marketing_qualified,
        sma.opportunities_new_business_sales_qualified,
        sma.opportunities_upsell_sales_qualified,
        sma.opportunities_cross_sell_sales_qualified,
        sma.mrr_new_business,
        sma.mrr_upsell,
        sma.mrr_cross_sell,
        sh.ae_active,
        sh.gwc_active,
        sh.sdr_active,
        sh.ae_ramped,
        sh.gwc_ramped,
        sh.sdr_ramped
    -- TODO: Add remaining metrics from other GTM areas
    from
        date_spine as ds
        left join sales_marketing_aggregated as sma
            on
                ds.date = sma.activity_month
                and ds.region = sma.region
                and ds.sub_region = sma.sub_region
                and ds.segment = sma.segment
                and ds.business_unit = sma.business_unit
                and ds.primary_product_code = sma.primary_product_code
        left join sales_headcount as sh
            on
                ds.date = sh.headcount_month
                and ds.region = sh.region
                and ds.sub_region = sh.sub_region
                and ds.segment = sh.segment
                and ds.business_unit = sh.business_unit
                and ds.primary_product_code = sh.primary_product_code
-- TODO: Join in remaining other int GTM models
)

select * from final
