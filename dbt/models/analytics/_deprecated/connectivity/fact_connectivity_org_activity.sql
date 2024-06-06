-- fact_connectivity_org_activity.sql

{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with api_org_activity as (
    select *
    from {{ ref('fact_external_api_org_activity') }}
),

ntg_org_activity as (
    select *
    from {{ ref('fact_integrations_org_activity') }}
),

final as (
    select
        -- IDs
        coalesce(
            api_org_activity.organization_id,
            ntg_org_activity.organization_id
        ) as organization_id,

        -- Strings
        api_org_activity.resource_list as api_resource_list,
        ntg_org_activity.ats_integrations,
        ntg_org_activity.bookkeeping_integrations,
        ntg_org_activity.communications_integrations,
        ntg_org_activity.expense_integrations,
        ntg_org_activity.hris_integrations,
        ntg_org_activity.sso_integrations,
        ntg_org_activity.calendar_integrations,
        ntg_org_activity.equity_integrations,
        ntg_org_activity.category_first_integration,
        ntg_org_activity.category_first_active_integration,
        ntg_org_activity.type_first_integration,
        ntg_org_activity.type_first_active_integration,

        -- Numerics
        -- Booleans
        coalesce(api_org_activity.is_org_using_api, false) as is_org_using_api,
        coalesce(ntg_org_activity.has_integration, false) as has_integration,
        coalesce(ntg_org_activity.has_active_integration, false) as has_active_integration,
        true as is_org_connected,
        coalesce(ntg_org_activity.has_new_1st_integration, false) as has_new_1st_integration,
        coalesce(ntg_org_activity.has_new_1st_active_integration, false) as has_new_1st_active_integration,

        --Integration type specific booleans
        coalesce(ntg_org_activity.has_active_ats_integration, false) as has_active_ats_integration,
        coalesce(ntg_org_activity.has_active_bookkeeping_integration, false) as has_active_bookkeeping_integration,
        coalesce(ntg_org_activity.has_active_communications_integration, false) as has_active_communications_integration,
        coalesce(ntg_org_activity.has_active_expense_integration, false) as has_active_expense_integration,
        coalesce(ntg_org_activity.has_active_hris_integration, false) as has_active_hris_integration,
        coalesce(ntg_org_activity.has_active_sso_integration, false) as has_active_sso_integration,
        coalesce(ntg_org_activity.has_active_calendar_integration, false) as has_active_calendar_integration,
        coalesce(ntg_org_activity.has_active_equity_integration, false) as has_active_equity_integration,

        -- Dates
        coalesce(
            api_org_activity.activity_month,
            ntg_org_activity.activity_month
        ) as activity_month

        -- Timestamps
        -- Semi-structured data
    from api_org_activity
        full outer join ntg_org_activity
            on
                api_org_activity.organization_id = ntg_org_activity.organization_id
                and api_org_activity.activity_month = ntg_org_activity.activity_month
)

select *
from final
