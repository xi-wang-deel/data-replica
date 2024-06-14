-- fact_region_monthly

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    snowflake_warehouse = 'TRANSFORMING_S',
    schema = 'core',
    unique_key = 'unique_key'
  )
}}

with int_region_spine_monthly as ( -- import values for date spine, and create unique key
    select
        unique_key,
        date,
        business_unit,
        primary_product_code,
        region,
        sub_region,
        segment
    from {{ ref('int_region_spine_monthly') }}
),

-- Import CTEs
region_gtm_monthly as (
    select *
    from {{ ref('int_region_gtm_monthly') }}
),

core_metrics_monthly as ( -- Creates monthly rollups for core metrics
    select
        date,
        coalesce(region, 'no_region_attributed') as region,
        coalesce(sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(segment, 'no_segment_attributed') as segment,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(contracts_active_monthly) as contracts_active_monthly,
        sum(contracts_new_monthly) as contracts_new_monthly,
        sum(contracts_revenue_contributing) as contracts_revenue_contributing,
        sum(saas_revenue_usd) as saas_revenue_usd,
        count(distinct case when is_organization_active_monthly = true then organization_id end) as active_organizations,
        count(distinct case when is_organization_revenue_contributing = true then organization_id end) as rev_contributing_organizations
    from {{ ref('fact_organization_monthly') }}
    group by cube (1, 2, 3, 4, 5, 6)
),

core_metrics_monthly_clean as ( -- this CTE coalesces the rollup dims and generates a unique key for core metrics
    select
        date,
        coalesce(region, 'all_regions') as region_c,
        coalesce(sub_region, 'all_sub_regions') as sub_region_c,
        coalesce(segment, 'all_segments') as segment_c,
        coalesce(business_unit, 'all_business_units') as business_unit_c,
        coalesce(primary_product_code, 'all_primary_products') as primary_product_code_c,
        contracts_active_monthly,
        contracts_new_monthly,
        contracts_revenue_contributing,
        saas_revenue_usd,
        active_organizations,
        rev_contributing_organizations,
        {{ dbt_utils.generate_surrogate_key(['date', 'region_c', 'sub_region_c', 'segment_c', 'business_unit_c',
            'primary_product_code_c']) }} as unique_key
    from core_metrics_monthly
),

final as (
    select
        spine.unique_key,
        spine.date,
        spine.region,
        spine.sub_region,
        spine.segment,
        spine.business_unit,
        spine.primary_product_code,
        gtm.accounts_marketing_qualified,
        gtm.accounts_sales_ready,
        gtm.accounts_sales_working,
        gtm.opportunities_sales_qualified,
        gtm.opportunities_new_business_sales_qualified,
        gtm.opportunities_upsell_sales_qualified,
        gtm.opportunities_cross_sell_sales_qualified,
        gtm.opportunities_marketing_sales_qualified,
        gtm.opportunities_ae_sales_qualified,
        gtm.opportunities_sdr_sales_qualified,
        gtm.opportunities_partner_sales_qualified,
        gtm.mrr_sales_qualified,
        gtm.mrr_new_business_sales_qualified,
        gtm.mrr_upsell_sales_qualified,
        gtm.mrr_cross_sell_sales_qualified,
        gtm.opportunities_closed_won,
        gtm.opportunities_new_business_closed_won,
        gtm.opportunities_upsell_closed_won,
        gtm.opportunities_cross_sell_closed_won,
        gtm.opportunities_marketing_closed_won,
        gtm.opportunities_ae_closed_won,
        gtm.opportunities_sdr_closed_won,
        gtm.opportunities_partner_closed_won,
        gtm.mrr_closed_won,
        gtm.mrr_new_business_closed_won,
        gtm.mrr_upsell_closed_won,
        gtm.mrr_cross_sell_closed_won,
        gtm.ae_active,
        gtm.gwc_active,
        gtm.sdr_active,
        gtm.ae_ramped,
        gtm.gwc_ramped,
        gtm.sdr_ramped,
        cmm.contracts_active_monthly,
        cmm.contracts_new_monthly,
        cmm.contracts_revenue_contributing,
        cmm.saas_revenue_usd,
        cmm.active_organizations,
        cmm.rev_contributing_organizations
    from int_region_spine_monthly as spine
        left join region_gtm_monthly as gtm
            on spine.unique_key = gtm.unique_key
        left join core_metrics_monthly_clean as cmm
            on spine.unique_key = cmm.unique_key
)

select *
from final
