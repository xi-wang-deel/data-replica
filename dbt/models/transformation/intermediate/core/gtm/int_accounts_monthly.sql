--int_accounts_monthly.sql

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

-- Import GTM int/stg tables
account_products as (
    select * from {{ ref('int_salesforce_account_products') }}
),

accounts as (
    select * from {{ ref('base_salesforce_deel__accounts') }}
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
        coalesce(a.account_company_size_segment, 'no_segment_attributed') as segment
    from accounts as a
        left join salesforce_users as su
            on a.account_owner_id = su.user_id
),

account_mq as ( -- Get Marketing Qualified accounts
    select
        date_trunc('month', ap.marketing_qualified_date) as marketing_qualified_month,
        ae.region,
        ae.sub_region,
        ae.segment,
        ap.business_unit,
        ap.primary_product_code,
        count(*) as accounts_marketing_qualified
    from
        account_products as ap
        left join accounts_enhanced as ae
            on ap.account_id = ae.account_id
    where ap.marketing_qualified_date is not null and ap.account_id is not null
    group by cube (1, 2, 3, 4, 5, 6)
),

account_mq_named_rollups as (
    select
        *,
        coalesce(region, 'all_regions') as region_key,
        coalesce(sub_region, 'all_sub_regions') as sub_region_key,
        coalesce(segment, 'all_segments') as segment_key,
        coalesce(business_unit, 'all_business_units') as business_unit_key,
        coalesce(primary_product_code, 'all_primary_products') as primary_product_code_key,
        {{ dbt_utils.generate_surrogate_key(['region_key', 'sub_region_key', 'segment_key', 'business_unit_key',
        'primary_product_code_key']) }} as no_date_key
    from account_mq
),

account_sr as ( -- Get Sales Ready accounts
    select
        date_trunc('month', ap.sales_ready_date) as sales_ready_month,
        ae.region,
        ae.sub_region,
        ae.segment,
        ap.business_unit,
        ap.primary_product_code,
        count(*) as accounts_sales_ready
    from
        account_products as ap
        inner join accounts_enhanced as ae
            on ap.account_id = ae.account_id
    where ap.sales_ready_date is not null
    group by cube (1, 2, 3, 4, 5, 6)
),

account_sr_named_rollups as (
    select
        *,
        coalesce(region, 'all_regions') as region_key,
        coalesce(sub_region, 'all_sub_regions') as sub_region_key,
        coalesce(segment, 'all_segments') as segment_key,
        coalesce(business_unit, 'all_business_units') as business_unit_key,
        coalesce(primary_product_code, 'all_primary_products') as primary_product_code_key,
        {{ dbt_utils.generate_surrogate_key(['region_key', 'sub_region_key', 'segment_key', 'business_unit_key',
        'primary_product_code_key']) }} as no_date_key
    from account_sr
),

account_sw as ( -- Get Sales Working accounts
    select
        date_trunc('month', ap.sales_working_date) as sales_working_month,
        ae.region,
        ae.sub_region,
        ae.segment,
        ap.business_unit,
        ap.primary_product_code,
        count(*) as accounts_sales_working
    from
        account_products as ap
        inner join accounts_enhanced as ae
            on ap.account_id = ae.account_id
    where ap.sales_working_date is not null
    group by cube (1, 2, 3, 4, 5, 6)
),

account_sw_named_rollups as (
    select
        *,
        coalesce(region, 'all_regions') as region_key,
        coalesce(sub_region, 'all_sub_regions') as sub_region_key,
        coalesce(segment, 'all_segments') as segment_key,
        coalesce(business_unit, 'all_business_units') as business_unit_key,
        coalesce(primary_product_code, 'all_primary_products') as primary_product_code_key,
        {{ dbt_utils.generate_surrogate_key(['region_key', 'sub_region_key', 'segment_key', 'business_unit_key',
        'primary_product_code_key']) }} as no_date_key
    from account_sw
),

account_conversion_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per account - used in date spine
    select
        region_key as region,
        sub_region_key as sub_region,
        segment_key as segment,
        business_unit_key as business_unit,
        primary_product_code_key as primary_product_code,
        no_date_key as no_date_key,
        min(marketing_qualified_month) as start_date,
        max(marketing_qualified_month) as end_date
    from account_mq_named_rollups
    group by all
    union all
    select
        region_key as region,
        sub_region_key as sub_region,
        segment_key as segment,
        business_unit_key as business_unit,
        primary_product_code_key as primary_product_code,
        no_date_key,
        min(sales_ready_month) as start_date,
        max(sales_ready_month) as end_date
    from account_sr_named_rollups
    group by all
    union all
    select
        region_key as region,
        sub_region_key as sub_region,
        segment_key as segment,
        business_unit_key as business_unit,
        primary_product_code_key as primary_product_code,
        no_date_key,
        min(sales_working_month) as start_date,
        max(sales_working_month) as end_date
    from account_sw_named_rollups
    group by all
),

account_conversion_ranges as ( -- get start and end date per account - used in date spine. Note: we have to add an extra union
    -- to include rollup rows in the final query
    select
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        no_date_key,
        min(start_date) as start_date,
        max(end_date) as end_date
    from account_conversion_ranges_unioned
    group by all
),

account_conversion_date_spine as ( -- create spine using start and end dates for each account + product
    select
        d.date,
        acr.region,
        acr.sub_region,
        acr.segment,
        acr.business_unit,
        acr.primary_product_code,
        acr.no_date_key
    from
        date_base as d
        inner join account_conversion_ranges as acr
            on d.date::date between acr.start_date::date and acr.end_date::date
),

final as ( -- Combine MQA and SQO metrics, and add on region + sub_region + segment based on account. Add default values for all dimension
    select
        acds.date as activity_month,
        coalesce(acds.region, 'all_regions') as region,
        coalesce(acds.sub_region, 'all_sub_regions') as sub_region,
        coalesce(acds.segment, 'all_segments') as segment,
        coalesce(acds.business_unit, 'all_business_units') as business_unit,
        coalesce(acds.primary_product_code, 'all_primary_products') as primary_product_code,
        amq.accounts_marketing_qualified,
        asr.accounts_sales_ready,
        asw.accounts_sales_working
    from
        account_conversion_date_spine as acds
        left join account_mq_named_rollups as amq
            on
                acds.no_date_key = amq.no_date_key
                and acds.date = amq.marketing_qualified_month
        left join account_sr_named_rollups as asr
            on
                acds.no_date_key = asr.no_date_key
                and acds.date = asr.sales_ready_month
        left join account_sw_named_rollups as asw
            on
                acds.no_date_key = asw.no_date_key
                and acds.date = asw.sales_working_month
)

select
    {{ dbt_utils.generate_surrogate_key(['activity_month', 'region', 'sub_region',
    'segment', 'business_unit', 'primary_product_code']) }} as unique_key,
    *
from final
