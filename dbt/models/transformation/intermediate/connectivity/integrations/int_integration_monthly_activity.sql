-- int_integration_monthly_activity.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

with active_orgs_monthly as (

    select distinct
        organization_id,
        reporting_month as activity_month
    from {{ ref('int_organization_contracts_monthly') }}
    where
        contracts_active_monthly > 0
        and (organization_id is not null and organization_id != 'no_organization_attributed')

),

integration_activity as (

    select * exclude pk
    from {{ ref('int_integration_activities_stitched') }}

),

accounting_churned_activity as (

    select
        integration_id,
        activity_month,
        is_accounting_integration_churned,
        is_accounting_integration_reactivated,
        accounting_integration_churned_month
    from {{ ref('int_accounting_integration_churn_activities') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'active_orgs_monthly.activity_month',
            'active_orgs_monthly.organization_id', 
            'integration_activity.integration_id'
        ]) }} as unique_key,
        active_orgs_monthly.activity_month,
        integration_activity.integration_id,
        active_orgs_monthly.organization_id,
        integration_activity.integration_name,
        integration_activity.integration_category,
        integration_activity.integration_built_by,
        integration_activity.integration_managed_by,
        integration_activity.build_method,
        integration_activity.is_active,
        integration_activity.is_sync_based_integration,
        integration_activity.is_hris_gp_synced,
        integration_activity.is_hris_non_gp_synced,
        accounting_churned_activity.is_accounting_integration_churned,
        accounting_churned_activity.is_accounting_integration_reactivated,
        integration_activity.first_active_month,
        integration_activity.last_active_month,
        integration_activity.monthly_first_sync_date,
        integration_activity.deleted_month,
        accounting_churned_activity.accounting_integration_churned_month

    from active_orgs_monthly
        left join integration_activity
            on
                active_orgs_monthly.organization_id = integration_activity.organization_id
                and active_orgs_monthly.activity_month = integration_activity.activity_month
        left join accounting_churned_activity
            on
                integration_activity.integration_id = accounting_churned_activity.integration_id
                and integration_activity.activity_month = accounting_churned_activity.activity_month
)

select *
from final
