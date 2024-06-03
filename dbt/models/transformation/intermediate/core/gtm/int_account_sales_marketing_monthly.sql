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
    select
        *,
        case
            when business_unit = 'Payroll' then 'payroll'
            when business_unit = 'Mobility' then 'mobility'
            when business_unit = 'Incubation' then 'incubation'
            when business_unit = 'HRIS/People Software' then 'hris_people_software'
            when business_unit = 'Financial Services' then 'financial_services'
            when business_unit = 'EOR' then 'eor'
            when business_unit = 'Contractor' then 'contractor'
            else 'no_business_unit_attributed'
        end as business_unit_custom,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_custom
    from {{ ref('int_salesforce_account_products') }}
),

accounts as (
    select * from {{ ref('base_salesforce_deel__accounts') }}
),

countries as (
    select * from {{ ref('int_country') }}
),

line_items as (
    select
        *,
        case
            when business_unit = 'Payroll' then 'payroll'
            when business_unit = 'Mobility' then 'mobility'
            when business_unit = 'Incubation' then 'incubation'
            when business_unit = 'HRIS/People Software' then 'hris_people_software'
            when business_unit = 'Financial Services' then 'financial_services'
            when business_unit = 'EOR' then 'eor'
            when business_unit = 'Contractor' then 'contractor'
            else 'no_business_unit_attributed'
        end as business_unit_custom,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code_custom
    from {{ ref('int_salesforce_opportunity_line_items') }}
),

opportunities as (
    select * from {{ ref('int_salesforce_opportunities') }}
),

mqas as ( -- Grab all marketing qualified accounts, by first MQL date
    select
        date_trunc('month', marketing_qualified_date) as marketing_qualified_month,
        account_id,
        primary_product_code_custom as primary_product_code,
        business_unit_custom as business_unit,
        1 as accounts_marketing_qualified
    from
        account_products
    where marketing_qualified_date is not null
),

line_item_conversions as ( -- Extract number of SQOs and Estimated MRR by account, by SQO date
    select
        date_trunc('month', opportunities.sales_qualified_date) as sales_qualified_month,
        opportunities.account_id,
        line_items.primary_product_code_custom as primary_product_code,
        line_items.business_unit_custom as business_unit,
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
        ) as opportunities_cross_sell_sales_qualified,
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

account_conversion_ranges_unioned as ( -- union all sources with min and max date -- get start and end date per org - used in date spine
    select
        account_id,
        business_unit,
        primary_product_code,
        min(marketing_qualified_month) as start_date,
        max(marketing_qualified_month) as end_date
    from mqas
    group by 1, 2, 3
    union
    select
        account_id,
        business_unit,
        primary_product_code,
        min(sales_qualified_month) as start_date,
        max(sales_qualified_month) as end_date
    from line_item_conversions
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
        coalesce(acds.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(acds.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(c.deel_region, 'no_region_attributed') as region,
        coalesce(c.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(a.account_company_size_segment, 'no_segment_attributed') as segment,
        mqas.accounts_marketing_qualified,
        lic.opportunities_new_business_sales_qualified,
        lic.opportunities_upsell_sales_qualified,
        lic.opportunities_cross_sell_sales_qualified,
        lic.mrr_new_business,
        lic.mrr_upsell,
        lic.mrr_cross_sell
    from
        account_conversion_date_spine as acds
        left join mqas
            on
                acds.date = mqas.marketing_qualified_month
                and acds.account_id = mqas.account_id
                and acds.business_unit = mqas.business_unit
                and acds.primary_product_code = mqas.primary_product_code
        left join line_item_conversions as lic
            on
                acds.date = lic.sales_qualified_month
                and acds.account_id = lic.account_id
                and acds.business_unit = lic.business_unit
                and acds.primary_product_code = lic.primary_product_code
        inner join accounts as a
            on acds.account_id = a.account_id
        left join countries as c
            on a.billing_country_code = c.alpha_2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['activity_month', 'organization_id', 'account_id', 'primary_product_code']) }} as unique_key,
        *
    from combined
)

select * from final
