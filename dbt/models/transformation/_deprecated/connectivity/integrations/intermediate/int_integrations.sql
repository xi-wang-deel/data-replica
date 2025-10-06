-- int_integrations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'surrogate_key',
    schema = 'product',
    tags = ['hourly'],
    enabled = false
  )
}}

-- DEPRECATED: DO NOT USE!
with integrations as (
    select *
    from {{ ref('int_accounting_hr_sso_calendar_integrations_unioned') }}
),

decorated_integrations as (
    select
        *,
        date_trunc(day, created_at)::date as created_day,
        date_trunc(day, deleted_at)::date as deleted_day,
        date_trunc(day, activated_at)::date as activated_day,
        date_trunc(week, created_at)::date as created_week,
        date_trunc(week, deleted_at)::date as deleted_week,
        date_trunc(week, activated_at)::date as activated_week,
        coalesce(activated_day is not null and activated_day != deleted_day, true) as is_integration_activated_and_not_deleted_same_day,
        coalesce(created_day != deleted_day and created_day != activated_day, true)
            as is_integration_installed_and_not_deleted_and_not_activated_same_day,
        coalesce(created_day != deleted_day and created_day = activated_day and activated_at is not null, true)
            as is_integration_installed_and_activated_and_not_deleted_same_day,
        coalesce(activated_week is not null and activated_week != deleted_week, true) as is_integration_activated_and_not_deleted_same_week,
        coalesce(created_week != deleted_week and created_week != activated_week, true)
            as is_integration_installed_and_not_deleted_and_not_activated_same_week,
        coalesce(created_week != deleted_week and created_week = activated_week and activated_at is not null, true)
            as is_integration_installed_and_activated_and_not_deleted_same_week
    from integrations
),

decorated_first_integrations as (
    select
        *,
        count_if(deleted_at is null) over (partition by organization_id) as count_org_not_deleted_integrations,
        -- if integration is deleted then we just assign arbitrary row number
        row_number()
            over (partition by organization_id order by case when deleted_at is null then created_at end asc)
            as integration_created_order_row_num,
        integration_created_order_row_num = 1 and count_org_not_deleted_integrations > 0 as is_orgs_most_recent_first_integration
    from decorated_integrations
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

        -- Booleans
        is_time_off_plugin_enabled,
        is_enabled_notification_plugin,
        is_adjustment_pending_for_approval_enabled,
        is_contract_amendment_ready_to_sign_enabled,
        is_adjustment_contract_ready_to_sign_enabled,
        is_integration_installed_and_not_deleted_and_not_activated_same_day,
        is_integration_activated_and_not_deleted_same_day,
        is_integration_installed_and_activated_and_not_deleted_same_day,
        is_integration_installed_and_not_deleted_and_not_activated_same_week,
        is_integration_activated_and_not_deleted_same_week,
        is_integration_installed_and_activated_and_not_deleted_same_week,
        is_orgs_most_recent_first_integration,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        activated_at
        -- Semi-structured data

    from decorated_first_integrations
)

select *
from final
