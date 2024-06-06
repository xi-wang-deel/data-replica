--int_account_sales_marketing_monthly.sql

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

line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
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

mqas as ( -- Grab all marketing qualified accounts, by first MQL date
    select
        date_trunc('month', ap.marketing_qualified_date) as marketing_qualified_month,
        ap.account_id,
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
    group by rollup (1, 2, 3, 4, 5, 6, 7)
),

mqas_unique_key as (
    select
        {{ dbt_utils.generate_surrogate_key(['marketing_qualified_month', 'account_id', 'business_unit', 'primary_product_code',
            'region', 'sub_region', 'segment']) }} as unique_key,
        *
    from
        mqas
),

line_item_conversions as ( -- Extract number of SQOs and Estimated MRR by account, by SQO date
    select
        date_trunc('month', o.sales_qualified_date) as sales_qualified_month,
        o.account_id,
        ae.region,
        ae.sub_region,
        ae.segment,
        li.business_unit,
        li.primary_product_code,
        count(
            distinct case when li.product_opportunity_type = 'New Business' then li.opportunity_id
            end
        ) as opportunities_new_business_sales_qualified,
        count(
            distinct case when li.product_opportunity_type = 'Upsell' then li.opportunity_id
            end
        ) as opportunities_upsell_sales_qualified,
        count(
            distinct case when li.product_opportunity_type = 'Cross-Sell' then li.opportunity_id
            end
        ) as opportunities_cross_sell_sales_qualified,
        sum(case when li.product_opportunity_type = 'New Business' then li.expected_mrr end) as mrr_new_business,
        sum(case when li.product_opportunity_type = 'Upsell' then li.expected_mrr end) as mrr_upsell,
        sum(case when li.product_opportunity_type = 'Cross-Sell' then li.expected_mrr end) as mrr_cross_sell
    from
        line_items as li
        inner join opportunities as o
            on li.opportunity_id = o.opportunity_id
        inner join accounts_enhanced as ae
            on o.account_id = ae.account_id
    where o.sales_qualified_date is not null and o.account_id is not null
    group by rollup (1, 2, 3, 4, 5, 6, 7)
),

line_item_conversions_unique_key as (
    select
        {{ dbt_utils.generate_surrogate_key(['sales_qualified_month', 'account_id', 'business_unit', 'primary_product_code',
            'region', 'sub_region', 'segment']) }} as unique_key,
        *
    from line_item_conversions
),

account_conversion_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per account - used in date spine
    select
        account_id,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(marketing_qualified_month) as start_date,
        max(marketing_qualified_month) as end_date
    from mqas_unique_key
    group by all
    union
    select
        account_id,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(sales_qualified_month) as start_date,
        max(sales_qualified_month) as end_date
    from line_item_conversions_unique_key
    group by all
),

account_conversion_ranges as ( -- get start and end date per account - used in date spine
    select
        account_id,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        unique_key,
        min(start_date) as start_date,
        max(end_date) as end_date
    from account_conversion_ranges_unioned
    group by all
),

account_conversion_date_spine as ( -- create spine using start and end dates for each account + product
    select
        d.date,
        acr.account_id,
        acr.region,
        acr.sub_region,
        acr.segment,
        acr.business_unit,
        acr.primary_product_code,
        acr.unique_key
    from
        date_base as d
        inner join account_conversion_ranges as acr
            on d.date::date between acr.start_date::date and acr.end_date::date
),

final as ( -- Combine MQA and SQO metrics, and add on region + sub_region + segment based on account. Add default values for all dimension
    select
        acds.unique_key,
        a.organization_id,
        acds.date as activity_month,
        acds.account_id,
        coalesce(acds.region, 'all_regions') as region,
        coalesce(acds.sub_region, 'all_sub_regions') as sub_region,
        coalesce(acds.segment, 'all_segments') as segment,
        coalesce(acds.business_unit, 'all_business_units') as business_unit,
        coalesce(acds.primary_product_code, 'all_primary_products') as primary_product_code,
        mqauk.accounts_marketing_qualified,
        licuk.opportunities_new_business_sales_qualified,
        licuk.opportunities_upsell_sales_qualified,
        licuk.opportunities_cross_sell_sales_qualified,
        licuk.mrr_new_business,
        licuk.mrr_upsell,
        licuk.mrr_cross_sell
    from
        account_conversion_date_spine as acds
        left join mqas_unique_key as mqauk
            on acds.unique_key = mqauk.unique_key
        left join line_item_conversions_unique_key as licuk
            on acds.unique_key = licuk.unique_key
        left join accounts as a
            on acds.account_id = a.account_id
)

select * from final
