{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with integrations as (
    select *
    from {{ ref('int_accounting_hr_sso_calendar_integrations_unioned') }}
),

final as (
    select
        -- IDs
        surrogate_key as integration_surrogate_key,
        integration_id,
        creator_profile_id,
        organization_id,

        -- Strings
        type,
        status,
        sync_status,
        category,

        -- Numerics
        timediff(minute, created_at, activated_at) as time_to_activation_minute,

        -- Booleans
        iff(
            date_trunc('month', created_at) = date_trunc('month', activated_at),
            true,
            false
        ) as is_activated_same_month,
        is_enabled_notification_plugin,
        is_adjustment_pending_for_approval_enabled,
        is_contract_amendment_ready_to_sign_enabled,
        is_adjustment_contract_ready_to_sign_enabled,

        -- Dates
        -- Timestamps
        created_at,
        deleted_at,
        activated_at
        -- Semi-structured data
    from integrations
)

select *
from final
