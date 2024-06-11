--int_opportunities_sales_qualified_monthly.sql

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

line_items_sq as ( -- Extract sales qualified opportunity metrics, by SQO date
    select
        date_trunc('month', o.sales_qualified_date) as sales_qualified_month,
        ae.region,
        ae.sub_region,
        ae.segment,
        li.business_unit,
        li.primary_product_code,
        count(distinct li.opportunity_id) as opportunities_sales_qualified,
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

        count(
            distinct case when o.qualifying_horseman = 'Marketing' then li.opportunity_id
            end
        ) as opportunities_marketing_sales_qualified,
        count(
            distinct case when o.qualifying_horseman = 'AE' then li.opportunity_id
            end
        ) as opportunities_ae_sales_qualified,
        count(
            distinct case when o.qualifying_horseman = 'SDR' then li.opportunity_id
            end
        ) as opportunities_sdr_sales_qualified,
        count(
            distinct case when o.qualifying_horseman = 'Partner' then li.opportunity_id
            end
        ) as opportunities_partner_sales_qualified,

        sum(li.expected_mrr) as mrr_sales_qualified,
        sum(case when li.product_opportunity_type = 'New Business' then li.expected_mrr end) as mrr_new_business_sales_qualified,
        sum(case when li.product_opportunity_type = 'Upsell' then li.expected_mrr end) as mrr_upsell_sales_qualified,
        sum(case when li.product_opportunity_type = 'Cross-Sell' then li.expected_mrr end) as mrr_cross_sell_sales_qualified,
        sum(case when o.qualifying_horseman = 'Marketing' then li.expected_mrr end) as mrr_marketing_sales_qualified,
        sum(case when o.qualifying_horseman = 'AE' then li.expected_mrr end) as mrr_ae_sales_qualified,
        sum(case when o.qualifying_horseman = 'SDR' then li.expected_mrr end) as mrr_sdr_sales_qualified,
        sum(case when o.qualifying_horseman = 'Partner' then li.expected_mrr end) as mrr_partner_sales_qualified
    from
        line_items as li
        inner join opportunities as o
            on li.opportunity_id = o.opportunity_id
        inner join accounts_enhanced as ae
            on o.account_id = ae.account_id
    where o.sales_qualified_date is not null and o.account_id is not null
    group by cube (1, 2, 3, 4, 5, 6)
),

line_items_sq_named_rollups as (
    select
        *,
        coalesce(region, 'all_regions') as region_key,
        coalesce(sub_region, 'all_sub_regions') as sub_region_key,
        coalesce(segment, 'all_segments') as segment_key,
        coalesce(business_unit, 'all_business_units') as business_unit_key,
        coalesce(primary_product_code, 'all_primary_products') as primary_product_code_key,
        {{ dbt_utils.generate_surrogate_key(['region_key', 'sub_region_key', 'segment_key', 'business_unit_key',
        'primary_product_code_key']) }} as no_date_key
    from line_items_sq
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
        min(sales_qualified_month) as start_date,
        max(sales_qualified_month) as end_date
    from line_items_sq_named_rollups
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
        acds.date as sales_qualified_month,
        coalesce(acds.region, 'all_regions') as region,
        coalesce(acds.sub_region, 'all_sub_regions') as sub_region,
        coalesce(acds.segment, 'all_segments') as segment,
        coalesce(acds.business_unit, 'all_business_units') as business_unit,
        coalesce(acds.primary_product_code, 'all_primary_products') as primary_product_code,
        lisq.opportunities_sales_qualified,
        lisq.opportunities_new_business_sales_qualified,
        lisq.opportunities_upsell_sales_qualified,
        lisq.opportunities_cross_sell_sales_qualified,
        lisq.opportunities_marketing_sales_qualified,
        lisq.opportunities_ae_sales_qualified,
        lisq.opportunities_sdr_sales_qualified,
        lisq.opportunities_partner_sales_qualified,
        lisq.mrr_sales_qualified,
        lisq.mrr_new_business_sales_qualified,
        lisq.mrr_upsell_sales_qualified,
        lisq.mrr_cross_sell_sales_qualified
    from
        account_conversion_date_spine as acds
        left join line_items_sq_named_rollups as lisq
            on
                acds.no_date_key = lisq.no_date_key
                and acds.date = lisq.sales_qualified_month
)

select
    {{ dbt_utils.generate_surrogate_key(['sales_qualified_month', 'region', 'sub_region',
    'segment', 'business_unit', 'primary_product_code']) }} as unique_key,
    *
from final
