-- braze_organizations_salesforce_gainsight.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

with organizations as (
    select * from {{ ref('dim_organization') }}
),

salesforce_accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

salesforce_opportunities as (
    select *
    from {{ ref('int_salesforce_opportunities') }}
),

salesforce_opportunities_onboarding as (
    select *
    from salesforce_opportunities
    where stage_name = 'Onboarding'
),

salesforce_opportunities_closed_won_gp as (
    select *
    from salesforce_opportunities
    where
        stage_name = 'Closed Won'
        and product_code_list like '%gp%'
        and opportunity_close_date >= dateadd(day, -90, current_date())
),

salesforce_onboarding_orgs as (
    select distinct sa.organization_id
    from
        salesforce_opportunities_onboarding as so
        inner join salesforce_accounts as sa
            on so.account_id = sa.account_id
),

salesforce_users as (
    select *
    from {{ ref('salesforce_users_daily') }}
    where partition_date = max_partition_date
),

gainsight_users as (
    select *
    from {{ ref('stg_gainsight_deel__user') }}
),

gainsight_company as (
    select *
    from {{ ref('stg_gainsight_deel__company') }}
),

gainsight_organizations as (
    select *
    from {{ ref('gainsight_organizations') }}
),

salesforce as (
    select
        salesforce_accounts.organization_id,
        salesforce_accounts.csm_id,
        salesforce_accounts.account_owner_id,
        salesforce_accounts.account_name as salesforce_account_name,
        salesforce_accounts.account_csm_segment,
        salesforce_accounts.account_company_hq_country_name,
        salesforce_accounts.current_accounting_software,
        salesforce_accounts.current_hris,
        salesforce_accounts.current_contractor_eor_provider,
        salesforce_accounts.current_domestic_payroll_provider,
        min(salesforce_opportunities_onboarding.onboarding_journey_types) as onboarding_journey_types,
        (salesforce_opportunities_closed_won_gp.account_id is not null) as is_gp_cw_l90d
    from
        salesforce_accounts
        left join salesforce_opportunities_onboarding
            on
                salesforce_accounts.account_id = salesforce_opportunities_onboarding.account_id
                and salesforce_opportunities_onboarding.onboarding_journey_types in (
                    'IC - Drip Campaign', 'Deel HR - Drip Campaign;IC - Drip Campaign' -- noqa: RF01
                )
        left join salesforce_opportunities_closed_won_gp
            on
                salesforce_accounts.account_id = salesforce_opportunities_closed_won_gp.account_id
    group by
        all
),

csm as (
    select
        salesforce_users.user_id,
        salesforce_users.name as csm_name,
        split_part(salesforce_users.email, '@', 1) as csm_email_alias,
        gainsight_users.calendar_link as csm_calendar_link
    from
        salesforce_users
        left join gainsight_users
            on salesforce_users.user_id = gainsight_users.sf_user_id

),

account_owner as (
    select
        salesforce_users.user_id,
        salesforce_users.name as account_owner_name,
        split_part(salesforce_users.email, '@', 1) as account_owner_email_alias
    from
        salesforce_users

),

gainsight_stages as (
    select
        organization_id,
        gs_onboarding_stage = 'Onboarding' as is_in_onboarding
    from gainsight_company
),

gainsight_invoices as (
    select
        organization_id,
        count_invoices_gp_outstanding,
        count_invoices_gp_pending,
        count_invoices_eor_outstanding,
        count_invoices_ic_pending,
        count_invoices_peo_outstanding,
        count_invoices_usp_outstanding,
        total_amount_usd_invoices_usp_outstanding,
        coalesce(count_days_ic_outstanding >= 5, false) as has_ic_invoice_outstanding_5d_plus,
        coalesce(count_days_gp_outstanding >= 3, false) as has_gp_invoice_outstanding_3d_plus,
        coalesce(count_days_gp_pending >= 2, false) as has_gp_invoice_pending_2d_plus,
        coalesce(count_days_ic_pending >= 2, false) as has_ic_invoice_pending_2d_plus,
        coalesce(count_days_peo_outstanding >= 3, false) as has_peo_invoice_outstanding_3d_plus,
        coalesce(count_days_usp_outstanding >= 3, false) as has_usp_invoice_outstanding_3d_plus
    from gainsight_organizations
),

final as (
    select
        salesforce.*,
        csm.* exclude user_id,
        account_owner.* exclude user_id,
        gainsight_stages.* exclude organization_id,
        gainsight_invoices.* exclude organization_id,
        salesforce_onboarding_orgs.organization_id is not null as has_onboarding_opportunity
    from
        organizations
        left join salesforce
            on organizations.organization_id = salesforce.organization_id
        left join csm
            on salesforce.csm_id = csm.user_id
        left join account_owner
            on salesforce.account_owner_id = account_owner.user_id
        left join gainsight_stages
            on organizations.organization_id = gainsight_stages.organization_id
        left join salesforce_onboarding_orgs
            on organizations.organization_id = salesforce_onboarding_orgs.organization_id
        left join gainsight_invoices
            on organizations.organization_id = gainsight_invoices.organization_id
)

select * from final
