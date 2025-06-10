-- fact_region_segment_product_monthly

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
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment',
            'business_unit', 'primary_product_code']) }} as unique_key,
        reporting_month,
        region,
        sub_region,
        segment,
        business_unit,
        primary_product_code
    from {{ ref('int_region_spine_monthly') }}
),

-- Import CTEs
region_gtm_monthly as (
    select *
    from {{ ref('int_gtm_region_product_monthly') }}
),

core_metrics_monthly as ( -- Creates monthly rollups for core metrics
    select
        reporting_month,
        coalesce(region, 'no_region_attributed') as region,
        coalesce(sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(segment, 'no_segment_attributed') as segment,
        coalesce(business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        sum(contracts_active_monthly) as contracts_active_monthly,
        sum(contracts_new) as contracts_new,
        sum(contracts_ended) as contracts_ended,
        sum(contracts_generating_revenue) as contracts_generating_revenue,
        sum(revenue_usd) as revenue_usd,
        sum(saas_revenue_usd) as saas_revenue_usd,
        sum(saas_revenue_deel_governed_usd) as saas_revenue_deel_governed_usd,
        sum(new_logo_revenue_usd) as new_logo_revenue_usd,
        sum(cross_sell_revenue_usd) as cross_sell_revenue_usd,
        sum(existing_business_revenue_usd) as existing_business_revenue_usd,
        sum(existing_business_revenue_usd_mom) as existing_business_revenue_usd_mom,
        sum(new_logo_saas_revenue_usd) as new_logo_saas_revenue_usd,
        sum(cross_sell_saas_revenue_usd) as cross_sell_saas_revenue_usd,
        sum(existing_business_saas_revenue_usd) as existing_business_saas_revenue_usd,
        sum(existing_business_saas_revenue_usd_mom) as existing_business_saas_revenue_usd_mom,
        count(distinct case when is_organization_active_monthly = true then organization_id end) as active_organizations,
        count(distinct case when is_organization_generating_revenue_monthly = true then organization_id end) as rev_contributing_organizations,
        count(distinct case when is_organization_payable_monthly = true then organization_id end) as payable_organizations,
        count(distinct case when is_organization_new = true then organization_id end) as new_organizations,
        count(distinct case when is_organization_cross_sell = true then organization_id end) as cross_sell_organizations,

        -- order form metrics
        sum(committed_revenue_usd) as committed_revenue_usd,
        sum(committed_recurring_revenue_usd) as committed_recurring_revenue_usd,
        sum(net_realized_recurring_commitment_usd) as net_realized_recurring_commitment_usd,
        sum(gross_realized_recurring_commitment_usd) as gross_realized_recurring_commitment_usd,
        sum(new_commit_tcv) as new_commit_tcv,
        sum(new_commit_acv) as new_commit_acv,
        sum(new_commit_annual_run_rate_usd) as new_commit_annual_run_rate_usd,
        sum(renewal_tcv) as renewal_tcv,
        sum(renewal_acv) as renewal_acv,
        sum(renewal_annual_run_rate_usd) as renewal_annual_run_rate_usd
    from {{ ref('fact_organization_product_monthly') }}
    group by all
),

core_metrics_monthly_clean as ( -- this CTE coalesces the rollup dims and generates a unique key for core metrics
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'region', 'sub_region', 'segment', 'business_unit',
            'primary_product_code']) }} as unique_key,
        *
    from core_metrics_monthly
),

final as (
    select
        spine.unique_key,
        spine.reporting_month,
        coalesce(spine.region, 'no_region_attributed') as region,
        coalesce(spine.sub_region, 'no_sub_region_attributed') as sub_region,
        coalesce(spine.segment, 'no_segment_attributed') as segment,
        coalesce(spine.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(spine.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        gtm.accounts_marketing_qualified,
        gtm.accounts_sales_ready,
        gtm.accounts_sales_working,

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

        -- Expected MRR Sales Qualified
        gtm.expected_mrr_sales_qualified,
        gtm.expected_mrr_new_logo_sales_qualified,
        gtm.expected_mrr_expansion_sales_qualified,
        gtm.expected_mrr_cross_sell_sales_qualified,
        gtm.expected_mrr_marketing_sales_qualified,
        gtm.expected_mrr_ae_sales_qualified,
        gtm.expected_mrr_sdr_sales_qualified,
        gtm.expected_mrr_partner_sales_qualified,
        gtm.expected_mrr_new_logo_marketing_sales_qualified,
        gtm.expected_mrr_expansion_marketing_sales_qualified + gtm.expected_mrr_cross_sell_marketing_sales_qualified
            as expected_mrr_existing_business_marketing_sales_qualified,
        gtm.expected_mrr_new_logo_ae_sales_qualified,
        gtm.expected_mrr_expansion_ae_sales_qualified + gtm.expected_mrr_cross_sell_ae_sales_qualified
            as expected_mrr_existing_business_ae_sales_qualified,
        gtm.expected_mrr_new_logo_sdr_sales_qualified,
        gtm.expected_mrr_expansion_sdr_sales_qualified + gtm.expected_mrr_cross_sell_sdr_sales_qualified
            as expected_mrr_existing_business_sdr_sales_qualified,
        gtm.expected_mrr_new_logo_partner_sales_qualified,
        gtm.expected_mrr_expansion_partner_sales_qualified + gtm.expected_mrr_cross_sell_partner_sales_qualified
            as expected_mrr_existing_business_partner_sales_qualified,

        -- Opportunities Closed
        gtm.opportunities_decided,
        gtm.opportunities_new_logo_decided,
        gtm.opportunities_expansion_decided,
        gtm.opportunities_cross_sell_decided,

        -- Opportunities Closed Won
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

        -- Expected MRR Closed Won
        gtm.expected_mrr_won,
        gtm.expected_mrr_new_logo_won,
        gtm.expected_mrr_expansion_won,
        gtm.expected_mrr_cross_sell_won,
        gtm.expected_mrr_marketing_won,
        gtm.expected_mrr_ae_won,
        gtm.expected_mrr_sdr_won,
        gtm.expected_mrr_partner_won,
        gtm.expected_mrr_new_logo_marketing_won,
        gtm.expected_mrr_expansion_marketing_won + gtm.expected_mrr_cross_sell_marketing_won
            as expected_mrr_existing_business_marketing_won,
        gtm.expected_mrr_new_logo_ae_won,
        gtm.expected_mrr_expansion_ae_won + gtm.expected_mrr_cross_sell_ae_won
            as expected_mrr_existing_business_ae_won,
        gtm.expected_mrr_new_logo_sdr_won,
        gtm.expected_mrr_expansion_sdr_won + gtm.expected_mrr_cross_sell_sdr_won
            as expected_mrr_existing_business_sdr_won,
        gtm.expected_mrr_new_logo_partner_won,
        gtm.expected_mrr_expansion_partner_won + gtm.expected_mrr_cross_sell_partner_won
            as expected_mrr_existing_business_partner_won,

        gtm.paid_marketing_cost,
        gtm.paid_marketing_acquisition_cost,
        gtm.paid_marketing_awareness_cost,
        gtm.paid_marketing_consideration_cost,

        -- Headcount
        gtm.ae_active,
        gtm.gwc_active,
        gtm.sdr_active,
        gtm.ae_ramped,
        gtm.gwc_ramped,
        gtm.sdr_ramped,

        -- Contracts
        cmm.contracts_active_monthly,
        cmm.contracts_new,
        cmm.contracts_ended,
        cmm.contracts_generating_revenue,

        -- Revenue
        cmm.revenue_usd,
        cmm.saas_revenue_usd,
        cmm.saas_revenue_deel_governed_usd,
        cmm.new_logo_revenue_usd,
        cmm.cross_sell_revenue_usd,
        cmm.existing_business_revenue_usd,
        cmm.existing_business_revenue_usd_mom,
        cmm.new_logo_saas_revenue_usd,
        cmm.cross_sell_saas_revenue_usd,
        cmm.existing_business_saas_revenue_usd,
        cmm.existing_business_saas_revenue_usd_mom,

        -- Organizations
        cmm.active_organizations,
        cmm.rev_contributing_organizations,
        cmm.payable_organizations,
        cmm.new_organizations,
        cmm.cross_sell_organizations,

        -- Order Form Realization
        cmm.committed_revenue_usd,
        cmm.committed_recurring_revenue_usd,
        cmm.net_realized_recurring_commitment_usd,
        cmm.gross_realized_recurring_commitment_usd,

        -- Won Order Forms
        cmm.new_commit_tcv,
        cmm.new_commit_acv,
        cmm.new_commit_annual_run_rate_usd,
        cmm.renewal_tcv,
        cmm.renewal_acv,
        cmm.renewal_annual_run_rate_usd,

        -- Retention
        gtm.saas_revenue_usd_12m,
        gtm.saas_revenue_usd_0m,
        gtm.least_saas_revenue_usd_0m_12m,
        gtm.revenue_usd_12m,
        gtm.revenue_usd_0m,
        gtm.least_revenue_usd_0m_12m,
        gtm.products_churning_end_of_month,
        gtm.products_active_start_of_month,
        gtm.products_churned_end_of_month_after_active_12m,
        gtm.products_active_12m,
        gtm.products_churned_in_next_12m,
        gtm.products_won_back_in_next_12m,
        gtm.products_churning_end_of_month_orgs_above_500_usd,
        gtm.products_active_start_of_month_orgs_above_500_usd,
        gtm.products_churned_end_of_month_after_active_12m_orgs_above_500_usd,
        gtm.products_active_12m_orgs_above_500_usd,
        gtm.products_churned_in_next_12m_orgs_above_500_usd,
        gtm.products_won_back_in_next_12m_orgs_above_500_usd,
        gtm.mrr_expanded_yoy,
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
        gtm.expected_mrr_new_logo_target,
        gtm.opportunities_cross_sell_sales_qualified_target,
        gtm.expected_mrr_cross_sell_target,
        gtm.revenue_new_logo_target,
        gtm.organizations_new_logo_target,
        gtm.revenue_cross_sell_target,
        gtm.organizations_cross_sell_target,
        gtm.revenue_existing_business_target,
        gtm.saas_revenue_target,
        gtm.ae_ramped_target,
        gtm.outbound_sdr_ramped_target,
        gtm.gwc_ramped_target,

        -- Sessions
        gtm.website_sessions,
        gtm.user_sessions,
        gtm.mobile_app_sessions,
        gtm.demo_booked_sessions,
        gtm.call_booked_sessions,
        gtm.resource_download_sessions
    from date_spine as spine
        left join region_gtm_monthly as gtm
            on spine.unique_key = gtm.unique_key
        left join core_metrics_monthly_clean as cmm
            on spine.unique_key = cmm.unique_key
)

select *
from final
