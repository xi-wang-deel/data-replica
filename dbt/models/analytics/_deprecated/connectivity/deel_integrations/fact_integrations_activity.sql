{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with integrations_activity as (
    select *
    from {{ ref('int_integrations_activity') }}
),

active_org as (
    select distinct
        date,
        organization_id
    from {{ ref('fact_organization_activity') }}
    where total_contracts_active > 0
),

final as (
    select
        -- IDs
        integrations_activity.integration_surrogate_key,
        integrations_activity.integration_id,
        integrations_activity.creator_profile_id,
        integrations_activity.organization_id,
        -- Strings
        integrations_activity.type,
        integrations_activity.status,
        integrations_activity.sync_status,
        integrations_activity.category,
        -- Numerics
        -- Booleans
        integrations_activity.is_time_off_plugin_enabled,
        iff(active_org.organization_id is null, false, true) as is_org_active_eom,
        integrations_activity.is_enabled_notification_plugin,
        integrations_activity.is_adjustment_pending_for_approval_enabled,
        integrations_activity.is_contract_amendment_ready_to_sign_enabled,
        integrations_activity.is_adjustment_contract_ready_to_sign_enabled,
        -- Dates
        integrations_activity.date,
        integrations_activity.is_month_last_day_or_now,
        -- Timestamps
        integrations_activity.created_at,
        integrations_activity.activated_at,
        integrations_activity.deleted_at
        -- Semi-structured data
    from integrations_activity
        left join active_org
            on
                date_trunc('month', integrations_activity.date) = active_org.date
                and integrations_activity.organization_id = active_org.organization_id
)

select *
from final
