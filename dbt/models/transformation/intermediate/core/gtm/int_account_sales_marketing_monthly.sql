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

countries as (
    select * from {{ ref('int_country') }}
),

line_items as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

mqas as ( -- Grab all marketing qualified accounts, by first MQL date
    select
        date_trunc('month', marketing_qualified_date) as marketing_qualified_month,
        account_id,
        business_unit,
        primary_product_code,
        count(*) as accounts_marketing_qualified
    from
        account_products
    where marketing_qualified_date is not null
    group by rollup (1, 2, 3, 4)
),

mqa_selected_rows as ( -- Filter out rows aggregated by business unit but not product code
    select
        marketing_qualified_month,
        account_id,
        coalesce(business_unit, 'aggregated') as business_unit,
        coalesce(primary_product_code, 'aggregated') as primary_product_code,
        accounts_marketing_qualified
    from mqas
    where (
        (business_unit is not null and primary_product_code is not null)
        or (business_unit is null and primary_product_code is null)
    )
),

line_item_conversions_non_additive as ( -- Extract number of SQOs and Estimated MRR by account, by SQO date
    select
        date_trunc('month', opportunities.sales_qualified_date) as sales_qualified_month,
        opportunities.account_id,
        coalesce(line_items.business_unit, 'aggregate') as business_unit,
        coalesce(line_items.primary_product_code, 'aggregate') as primary_product_code,
        count(
            distinct case when line_items.product_opportunity_type = 'New Business' then line_items.opportunity_id
            end
        ) as opportunities_new_business_sales_qualified,
        count(
            distinct case when line_items.product_opportunity_type = 'Upsell' then line_items.opportunity_id
            end
        ) as opportunities_upsell_sales_qualified,
        count(
            distinct case when line_items.product_opportunity_type = 'Cross-Sell' then line_items.opportunity_id
            end
        ) as opportunities_cross_sell_sales_qualified
    from
        line_items
        inner join opportunities
            on line_items.opportunity_id = opportunities.opportunity_id
    where opportunities.sales_qualified_date is not null
    group by rollup (1, 2, 3, 4)
),

line_item_conversions_selected_rows as ( -- Filter out rows aggregated by business unit but not product code
    select
        sales_qualified_month,
        account_id,
        coalesce(business_unit, 'aggregated') as business_unit,
        coalesce(primary_product_code, 'aggregated') as primary_product_code,
        opportunities_new_business_sales_qualified,
        opportunities_upsell_sales_qualified,
        opportunities_cross_sell_sales_qualified
    from line_item_conversions_non_additive
    where (
        (business_unit is not null and primary_product_code is not null)
        or (business_unit is null and primary_product_code is null)
    )
),

line_item_conversions_additive as ( -- Extract number of SQOs and Estimated MRR by account, by SQO date
    select
        date_trunc('month', opportunities.sales_qualified_date) as sales_qualified_month,
        opportunities.account_id,
        line_items.business_unit,
        line_items.primary_product_code,
        sum(case when line_items.product_opportunity_type = 'New Business' then line_items.expected_mrr end) as mrr_new_business,
        sum(case when line_items.product_opportunity_type = 'Upsell' then line_items.expected_mrr end) as mrr_upsell,
        sum(case when line_items.product_opportunity_type = 'Cross-Sell' then line_items.expected_mrr end) as mrr_cross_sell
    from
        line_items
        inner join opportunities
            on line_items.opportunity_id = opportunities.opportunity_id
    where opportunities.sales_qualified_date is not null
    group by 1, 2, 3, 4
),

account_conversion_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per account - used in date spine
    select
        account_id,
        business_unit,
        primary_product_code,
        min(marketing_qualified_month) as start_date,
        max(marketing_qualified_month) as end_date
    from mqa_selected_rows
    group by 1, 2, 3
    union
    select
        account_id,
        business_unit,
        primary_product_code,
        min(sales_qualified_month) as start_date,
        max(sales_qualified_month) as end_date
    from line_item_conversions_selected_rows
    group by 1, 2, 3
    union
    select
        account_id,
        business_unit,
        primary_product_code,
        min(sales_qualified_month) as start_date,
        max(sales_qualified_month) as end_date
    from line_item_conversions_additive
    group by 1, 2, 3
),

account_conversion_ranges as ( -- get start and end date per account - used in date spine
    select
        account_id,
        business_unit,
        primary_product_code,
        min(start_date) as start_date,
        max(end_date) as end_date
    from account_conversion_ranges_unioned
    group by 1, 2, 3
),

account_conversion_date_spine as ( -- create spine using start and end dates for each account + product
    select
        d.date,
        acr.account_id,
        acr.business_unit,
        acr.primary_product_code
    from
        date_base as d
        inner join account_conversion_ranges as acr
            on d.date::date between acr.start_date::date and acr.end_date::date
),

combined as ( -- Combine MQA and SQO metrics, and add on region + sub_region + segment based on account. Add default values for all dimension
    select
        acds.date as activity_month,
        a.organization_id,
        acds.account_id,
        acds.business_unit,
        acds.primary_product_code,
        coalesce(c.deel_region, 'no_region_attributed') as region,
        coalesce(c.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(a.account_company_size_segment, 'no_segment_attributed') as segment,
        msr.accounts_marketing_qualified,
        licsr.opportunities_new_business_sales_qualified,
        licsr.opportunities_upsell_sales_qualified,
        licsr.opportunities_cross_sell_sales_qualified,
        lica.mrr_new_business,
        lica.mrr_upsell,
        lica.mrr_cross_sell
    from
        account_conversion_date_spine as acds
        left join mqa_selected_rows as msr
            on
                acds.date = msr.marketing_qualified_month
                and acds.account_id = msr.account_id
                and acds.business_unit = msr.business_unit
                and acds.primary_product_code = msr.primary_product_code
        left join line_item_conversions_selected_rows as licsr
            on
                acds.date = licsr.sales_qualified_month
                and acds.account_id = licsr.account_id
                and acds.business_unit = licsr.business_unit
                and acds.primary_product_code = licsr.primary_product_code
        left join line_item_conversions_additive as lica
            on
                acds.date = lica.sales_qualified_month
                and acds.account_id = lica.account_id
                and acds.business_unit = lica.business_unit
                and acds.primary_product_code = lica.primary_product_code
        inner join accounts as a
            on acds.account_id = a.account_id
        left join countries as c
            on a.billing_country_code = c.alpha_2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['activity_month', 'organization_id', 'account_id', 'business_unit',
            'primary_product_code']) }} as unique_key,
        *
    from combined
)

select * from final
