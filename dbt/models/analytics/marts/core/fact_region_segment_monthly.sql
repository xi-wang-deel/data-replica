-- fact_region_segment_monthly.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    unique_key = 'unique_key',
    tags = ['daily', 'core']
  )
}}

with date_spine as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment']) }} as unique_key,
        reporting_month,
        region,
        sub_region,
        segment
    from {{ ref('int_region_spine_monthly') }}
),

agg_org_product_monthly as ( -- roll-up metrics from organization_products_monthly
    select
        reporting_month,
        coalesce(region, 'no_region_attributed') as region,
        coalesce(sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(segment, 'no_segment_attributed') as segment,
        count(distinct case when is_organization_active_monthly = true then organization_id end) as active_organizations,
        count(distinct case when is_organization_generating_revenue_monthly = true then organization_id end) as rev_contributing_organizations,
        count(distinct case when is_organization_payable_monthly = true then organization_id end) as payable_organizations,
        count(distinct case when is_organization_new = true then organization_id end) as new_organizations,
        count(distinct case when is_organization_cross_sell = true then organization_id end) as cross_sell_organizations
    from {{ ref('fact_organization_product_monthly') }}
    group by all
),

agg_org_product_monthly_clean as ( -- regenerate unique key
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment']) }} as unique_key,
        *
    from agg_org_product_monthly
),

agg_org_monthly as ( -- roll-up metrics from organization_monthly
    select
        reporting_month,
        coalesce(region, 'no_region_attributed') as region,
        coalesce(sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(segment, 'no_segment_attributed') as segment,
        sum(new_commit_acv) as new_commit_acv,
        sum(renewal_acv) as renewal_acv
    from {{ ref('fact_organization_monthly') }}
    group by all
),

agg_org_monthly_clean as ( -- regenerate unique key
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment']) }} as unique_key,
        *
    from agg_org_monthly
),

final as (
    select
        ds.unique_key,
        ds.reporting_month,
        ds.region,
        ds.sub_region,
        ds.segment,
        gtm.accounts_marketing_qualified,
        gtm.accounts_sales_ready,
        gtm.accounts_sales_working,

        -- Organizations
        op.active_organizations,
        op.rev_contributing_organizations,
        op.payable_organizations,
        op.new_organizations,
        op.cross_sell_organizations,

        -- Won Order Forms
        o.new_commit_acv,
        o.renewal_acv,

        -- Opportunities Sales Qualified
        gtm.opportunities_sales_qualified,
        gtm.opportunities_new_logo_sales_qualified,
        gtm.opportunities_expansion_sales_qualified,
        gtm.opportunities_cross_sell_sales_qualified,
        gtm.opportunities_marketing_sales_qualified,
        gtm.opportunities_ae_sales_qualified,
        gtm.opportunities_sdr_sales_qualified,
        gtm.opportunities_partner_sales_qualified,
        gtm.opportunities_new_logo_marketing_sales_qualified,
        gtm.opportunities_expansion_marketing_sales_qualified + gtm.opportunities_cross_sell_marketing_sales_qualified
            as opportunities_existing_business_marketing_sales_qualified,
        gtm.opportunities_new_logo_ae_sales_qualified,
        gtm.opportunities_expansion_ae_sales_qualified + gtm.opportunities_cross_sell_ae_sales_qualified
            as opportunities_existing_business_ae_sales_qualified,
        gtm.opportunities_new_logo_sdr_sales_qualified,
        gtm.opportunities_expansion_sdr_sales_qualified + gtm.opportunities_cross_sell_sdr_sales_qualified
            as opportunities_existing_business_sdr_sales_qualified,
        gtm.opportunities_new_logo_partner_sales_qualified,
        gtm.opportunities_expansion_partner_sales_qualified + gtm.opportunities_cross_sell_partner_sales_qualified
            as opportunities_existing_business_partner_sales_qualified,

        -- Opportunities Decided
        gtm.opportunities_decided,
        gtm.opportunities_new_logo_decided,
        gtm.opportunities_expansion_decided,
        gtm.opportunities_cross_sell_decided,

        -- Opportunities Decided Won
        gtm.opportunities_won,
        gtm.opportunities_new_logo_won,
        gtm.opportunities_expansion_won,
        gtm.opportunities_cross_sell_won,
        gtm.opportunities_marketing_won,
        gtm.opportunities_ae_won,
        gtm.opportunities_sdr_won,
        gtm.opportunities_partner_won,
        gtm.opportunities_new_logo_marketing_won,
        gtm.opportunities_expansion_marketing_won + gtm.opportunities_cross_sell_marketing_won
            as opportunities_existing_business_marketing_won,
        gtm.opportunities_new_logo_ae_won,
        gtm.opportunities_expansion_ae_won + gtm.opportunities_cross_sell_ae_won
            as opportunities_existing_business_ae_won,
        gtm.opportunities_new_logo_sdr_won,
        gtm.opportunities_expansion_sdr_won + gtm.opportunities_cross_sell_sdr_won
            as opportunities_existing_business_sdr_won,
        gtm.opportunities_new_logo_partner_won,
        gtm.opportunities_expansion_partner_won + gtm.opportunities_cross_sell_partner_won
            as opportunities_existing_business_partner_won,

        -- Retention
        gtm.saas_revenue_usd_12m,
        gtm.saas_revenue_usd_0m,
        gtm.least_saas_revenue_usd_0m_12m,
        gtm.revenue_usd_12m,
        gtm.revenue_usd_0m,
        gtm.least_revenue_usd_0m_12m,
        gtm.orgs_churning_end_of_month,
        gtm.orgs_active_start_of_month,
        gtm.orgs_churned_end_of_month_after_active_12m,
        gtm.orgs_active_12m,
        gtm.orgs_churned_in_next_12m,
        gtm.orgs_won_back_in_next_12m,
        gtm.orgs_churning_end_of_month_orgs_above_500_usd,
        gtm.orgs_active_start_of_month_orgs_above_500_usd,
        gtm.orgs_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        gtm.orgs_active_12m_orgs_above_500_usd,
        gtm.orgs_churned_in_next_12m_orgs_above_500_usd,
        gtm.orgs_won_back_in_next_12m_orgs_above_500_usd,
        gtm.mrr_expanded_yoy,
        gtm.mrr_cross_sell_yoy,
        gtm.mrr_contracted_yoy,
        gtm.mrr_churned_yoy,
        gtm.mrr_new_mom,
        gtm.mrr_expanded_mom,
        gtm.mrr_contracted_mom,
        gtm.mrr_at_risk_mom,
        gtm.mrr_returned_mom,
        gtm.mrr_won_back_mom,
        gtm.mrr_churned_mom,

        -- Targets
        gtm.opportunities_new_logo_sales_qualified_target,
        gtm.opportunities_cross_sell_sales_qualified_target,
        gtm.organizations_new_logo_target,
        gtm.organizations_cross_sell_target,

        -- Sessions
        gtm.website_sessions,
        gtm.user_sessions,
        gtm.mobile_app_sessions,
        gtm.demo_booked_sessions,
        gtm.call_booked_sessions,
        gtm.resource_download_sessions

    from
        date_spine as ds
        left join {{ ref('int_gtm_region_monthly') }} as gtm
            on ds.unique_key = gtm.unique_key
        left join agg_org_product_monthly_clean as op
            on ds.unique_key = op.unique_key
        left join agg_org_monthly_clean as o
            on ds.unique_key = o.unique_key
)

select *
from final
