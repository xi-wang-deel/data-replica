--int_retention_region_monthly.sql

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['daily']
) }}

with org_retention as ( -- import org retention monthly
    select * from {{ ref('int_retention_organization_monthly') }}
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
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment']) }} as unique_key,
        -- Dates
        reporting_month,
        -- Strings
        region,
        sub_region,
        segment,
        -- Numerics
        sum(saas_revenue_usd_12m) as saas_revenue_usd_12m,
        sum(saas_revenue_usd_0m) as saas_revenue_usd_0m,
        sum(least_saas_revenue_usd_0m_12m) as least_saas_revenue_usd_0m_12m,
        sum(revenue_usd_12m) as revenue_usd_12m,
        sum(revenue_usd_0m) as revenue_usd_0m,
        sum(least_revenue_usd_0m_12m) as least_revenue_usd_0m_12m,
        count_if(is_churning_end_of_month) as orgs_churning_end_of_month,
        count_if(is_active_start_of_month) as orgs_active_start_of_month,
        count_if(is_churned_end_of_month_after_active_12m) as orgs_churned_end_of_month_after_active_12m,
        count_if(was_active_12m) as orgs_active_12m,
        count_if(is_churned_in_next_12m) as orgs_churned_in_next_12m,
        count_if(is_won_back_in_next_12m) as orgs_won_back_in_next_12m,

        count_if(is_churning_end_of_month_org_above_500_usd) as orgs_churning_end_of_month_orgs_above_500_usd,
        count_if(is_active_start_of_month_org_above_500_usd) as orgs_active_start_of_month_orgs_above_500_usd,
        count_if(is_churned_end_of_month_after_active_12m_org_above_500_usd) as orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        count_if(was_active_12m_org_above_500_usd) as orgs_active_12m_orgs_above_500_usd,
        count_if(is_churned_in_next_12m_org_above_500_usd) as orgs_churned_in_next_12m_orgs_above_500_usd,
        count_if(is_won_back_in_next_12m_org_above_500_usd) as orgs_won_back_in_next_12m_orgs_above_500_usd
    from retention_region
    group by all
)

select *
from final
