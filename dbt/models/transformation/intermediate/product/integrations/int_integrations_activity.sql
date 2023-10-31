{{
  config(
    materialized = 'table',
    unique_key = 'surrogate_key',
    schema = 'product',
    tags = ['hourly']
  )
}}

with integrations as (
    select *
    from {{ ref('int_accounting_hr_sso_calendar_integrations_unioned') }}
),

calendar as (
    select
        *,
        case
            when date = last_day(date)
                then true
            when date = current_date()
                then true
            else false
        end as is_month_last_day_or_now
    from {{ ref('dim_date') }}
    where
        date between '2021-06-07' and current_date()
),

final as (
    select
        -- IDs
        integrations.surrogate_key as integration_surrogate_key,
        integrations.integration_id,
        integrations.creator_profile_id,
        integrations.organization_id,
        -- Strings
        integrations.type,
        integrations.status,
        integrations.sync_status,
        integrations.category,
        -- Numerics
        -- Booleans
        integrations.is_time_off_plugin_enabled,
        integrations.is_enabled_notification_plugin,
        integrations.is_adjustment_pending_for_approval_enabled,
        integrations.is_contract_amendment_ready_to_sign_enabled,
        integrations.is_adjustment_contract_ready_to_sign_enabled,
        -- Dates
        calendar.date,
        calendar.is_month_last_day_or_now,
        -- Timestamps
        integrations.created_at,
        integrations.activated_at,
        integrations.deleted_at
        -- Semi-structured data
    from calendar
        left join integrations
            on
                calendar.date >= date_trunc('day', integrations.created_at)
                and (
                    (--currently inactive
                        integrations.deleted_at is not null
                        and calendar.date < date_trunc('day', integrations.deleted_at)
                    )
                    or
                    (--currently active
                        integrations.deleted_at is null
                    )
                )
)

select *
from final
