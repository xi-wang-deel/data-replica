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
        reporting_month as activity_month
    from {{ ref('int_organization_contracts_monthly') }}
    where
        contracts_active_monthly > 0
        and (organization_id is not null and organization_id != 'no_organization_attributed')

),

integrations_unioned as (

    select *
    from {{ ref('int_integration_activities') }}
    union all
    select *
    from {{ ref('int_integration_sync_activities') }}

),

integration_activity as (

    select
        * exclude pk,
        min(case when is_active = true then activity_month end)
            over (partition by integration_id) as first_active_month,
        max(case when is_active = true then activity_month end)
            over (partition by integration_id) as last_active_month
    from integrations_unioned
    /* keeping only rows after first_active_month */
    qualify activity_month >= first_active_month

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['active_orgs_monthly.activity_month', 'active_orgs_monthly.organization_id', 
            'integration_activity.integration_id']) }} as pk,
        integration_activity.integration_id,
        active_orgs_monthly.organization_id,
        integration_activity.integration_name,
        integration_activity.integration_category,
        integration_activity.integration_built_by,
        integration_activity.integration_managed_by,
        integration_activity.build_method,
        integration_activity.is_active,
        active_orgs_monthly.activity_month,
        integration_activity.first_active_month,
        integration_activity.last_active_month,
        integration_activity.deleted_month

    from active_orgs_monthly
        left join integration_activity
            on  /* left joining to get all orgs with active contract as the denominator of adoption metric,
                   will be changed when required upstream models are created */
                active_orgs_monthly.organization_id = integration_activity.organization_id
                and active_orgs_monthly.activity_month = integration_activity.activity_month

)

select * from final
