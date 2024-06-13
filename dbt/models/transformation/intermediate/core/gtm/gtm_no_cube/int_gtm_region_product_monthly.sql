-- int_gtm_region_product_monthly.sql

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
accounts_monthly as (
    select * from {{ ref('int_accounts_region_product_monthly') }}
),

opportunities_closed_won as (
    select * from {{ ref('int_opportunities_closed_won_region_product_monthly') }}
),

opportunities_sales_qualified as (
    select * from {{ ref('int_opportunities_sales_qualified_region_product_monthly') }}
),

sales_headcount as (
    select * from {{ ref('int_sales_headcount_region_monthly') }}
),

-- TODO: Add remaining int model imports

source_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per account - used in date spine
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from accounts_monthly
    group by all

    union

    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from opportunities_closed_won
    group by all
    union
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
    from opportunities_sales_qualified
    group by all
    union
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(reporting_month) as start_date,
        max(reporting_month) as end_date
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
        unique_key,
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
        sr.segment,
        sr.unique_key
    from
        date_base as d
        inner join source_ranges as sr
            on d.date::date between sr.start_date::date and sr.end_date::date
),

final as (
    select
        ds.unique_key,
        ds.date as reporting_month,
        ds.region,
        ds.sub_region,
        ds.segment,
        ds.business_unit,
        ds.primary_product_code,
        am.accounts_marketing_qualified,
        am.accounts_sales_ready,
        am.accounts_sales_working,
        osq.opportunities_sales_qualified,
        osq.opportunities_new_business_sales_qualified,
        osq.opportunities_upsell_sales_qualified,
        osq.opportunities_cross_sell_sales_qualified,
        osq.opportunities_marketing_sales_qualified,
        osq.opportunities_ae_sales_qualified,
        osq.opportunities_sdr_sales_qualified,
        osq.opportunities_partner_sales_qualified,
        osq.mrr_sales_qualified,
        osq.mrr_new_business_sales_qualified,
        osq.mrr_upsell_sales_qualified,
        osq.mrr_cross_sell_sales_qualified,
        ocw.opportunities_closed_won,
        ocw.opportunities_new_business_closed_won,
        ocw.opportunities_upsell_closed_won,
        ocw.opportunities_cross_sell_closed_won,
        ocw.opportunities_marketing_closed_won,
        ocw.opportunities_ae_closed_won,
        ocw.opportunities_sdr_closed_won,
        ocw.opportunities_partner_closed_won,
        ocw.mrr_closed_won,
        ocw.mrr_new_business_closed_won,
        ocw.mrr_upsell_closed_won,
        ocw.mrr_cross_sell_closed_won,
        sh.ae_active,
        sh.gwc_active,
        sh.sdr_active,
        sh.ae_ramped,
        sh.gwc_ramped,
        sh.sdr_ramped
    -- TODO: Add remaining metrics from other GTM areas
    from
        date_spine as ds
        -- TODO: Change joins to use unique keys
        left join opportunities_sales_qualified as osq
            on ds.unique_key = osq.unique_key
        left join opportunities_closed_won as ocw
            on ds.unique_key = ocw.unique_key
        left join accounts_monthly as am
            on ds.unique_key = am.unique_key
        left join sales_headcount as sh
            on ds.unique_key = sh.unique_key
-- TODO: Join in remaining other int GTM models
)

select * from final
