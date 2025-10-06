--int_retention_region_product_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with org_retention as ( -- import product retention monthly
    select * from {{ ref('int_retention_organization_product_monthly') }}
),

base_org as (
    select * from {{ ref('base_organization') }}
),

orgs_enriched as ( -- add region, subregion and segment to org
    select
        organization_id::text as organization_id,
        account_owner_region as region,
        account_owner_sub_region as sub_region,
        account_owner_segment as segment
    from base_org
),

retention_region as ( -- add region, subregion and segment to the retention table and 
    select
        r.*,
        coalesce(org.region, 'no_region_attributed') as region,
        coalesce(org.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(org.segment, 'no_segment_attributed') as segment
    from org_retention as r
        left join orgs_enriched as org
            on r.organization_id = org.organization_id
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment', 'business_unit', 'primary_product_code']) }}
            as unique_key,
        -- Dates
        reporting_month,
        -- Strings
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code,
        -- Numerics
        sum(saas_revenue_usd_12m) as saas_revenue_usd_12m,
        sum(saas_revenue_usd_0m) as saas_revenue_usd_0m,
        sum(least_saas_revenue_usd_0m_12m) as least_saas_revenue_usd_0m_12m,
        sum(revenue_usd_12m) as revenue_usd_12m,
        sum(revenue_usd_0m) as revenue_usd_0m,
        sum(least_revenue_usd_0m_12m) as least_revenue_usd_0m_12m,
        sum(products_churning_end_of_month) as products_churning_end_of_month,
        sum(products_active_start_of_month) as products_active_start_of_month,
        sum(products_churned_end_of_month_after_active_12m) as products_churned_end_of_month_after_active_12m,
        sum(products_active_12m) as products_active_12m,
        sum(products_churned_in_next_12m) as products_churned_in_next_12m,
        sum(products_won_back_in_next_12m) as products_won_back_in_next_12m,

        sum(products_churning_end_of_month_orgs_above_500_usd) as products_churning_end_of_month_orgs_above_500_usd,
        sum(products_active_start_of_month_orgs_above_500_usd) as products_active_start_of_month_orgs_above_500_usd,
        sum(products_churned_end_of_month_after_active_12m_orgs_above_500_usd) as products_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        sum(products_active_12m_orgs_above_500_usd) as products_active_12m_orgs_above_500_usd,
        sum(products_churned_in_next_12m_orgs_above_500_usd) as products_churned_in_next_12m_orgs_above_500_usd,
        sum(products_won_back_in_next_12m_orgs_above_500_usd) as products_won_back_in_next_12m_orgs_above_500_usd,

        sum(mrr_expanded_yoy) as mrr_expanded_yoy,
        sum(mrr_contracted_yoy) as mrr_contracted_yoy,
        sum(mrr_churned_yoy) as mrr_churned_yoy,
        sum(mrr_new_mom) as mrr_new_mom,
        sum(mrr_expanded_mom) as mrr_expanded_mom,
        sum(mrr_contracted_mom) as mrr_contracted_mom,
        sum(mrr_at_risk_mom) as mrr_at_risk_mom,
        sum(mrr_returned_mom) as mrr_returned_mom,
        sum(mrr_won_back_mom) as mrr_won_back_mom,
        sum(mrr_churned_mom) as mrr_churned_mom
    from retention_region
    group by all
)

select *
from final
