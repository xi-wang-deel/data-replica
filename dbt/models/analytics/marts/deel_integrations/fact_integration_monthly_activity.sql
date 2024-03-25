-- fact_integration_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['bi_daily']
) }}

with active_orgs as (

    select distinct
        organization_id,
        date as activity_month
    from {{ ref('fact_organization_monthly') }}
    where contracts_active is not null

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
        integration_activity.first_active_month,
        integration_activity.last_active_month,
        integration_activity.deleted_month

    from integration_activity
        inner join active_orgs
            on
                integration_activity.organization_id = active_orgs.organization_id
                and integration_activity.activity_month = active_orgs.activity_month

)

select * from final
