-- fact_integration_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['bi_daily']
) }}

with active_orgs_monthly as (

    select distinct
        organization_id,
        date as activity_month
    from {{ ref('int_organization_contracts_monthly') }}
    where contracts_active > 0

),

integration_activity as (

    select *
    from {{ ref('int_integration_activities') }}
    union all
    select *
    from {{ ref('int_integration_sync_activities') }}

),

final as (

    select
        integration_activity.pk,
        integration_activity.integration_id,
        integration_activity.organization_id,
        integration_activity.integration_name,
        integration_activity.integration_category,
        integration_activity.integration_built_by,
        integration_activity.integration_managed_by,
        integration_activity.build_method,
        integration_activity.is_active,
        integration_activity.activity_month,
        min(case when integration_activity.is_active then integration_activity.activity_month end)
            over (partition by integration_activity.integration_id)
            as first_active_month,
        max(case when integration_activity.is_active then integration_activity.activity_month end)
            over (partition by integration_activity.integration_id)
            as last_active_month,
        integration_activity.deleted_month

    from integration_activity
        inner join active_orgs_monthly
            on  -- only active orgs of each month are included
                integration_activity.organization_id = active_orgs_monthly.organization_id
                and integration_activity.activity_month = active_orgs_monthly.activity_month
    -- keeping only rows after first_active_month
    qualify integration_activity.activity_month >= first_active_month

)

select * from final
