{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

with integrations as (
    select *
    from {{ ref('int_accounting_hr_sso_integrations_unioned') }}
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

active_org as (
    select *
    from {{ ref('fact_organization_activity') }}
    where total_contracts_active > 0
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
        integrations.category,
        -- Numerics
        -- Booleans
        integrations.is_time_off_plugin_enabled,
        iff(active_org.organization_id is null, false, true) as is_org_active_eom,
        -- Dates
        calendar.date,
        calendar.is_month_last_day_or_now,
        -- Timestamps
        integrations.created_at,
        integrations.deleted_at
        -- Semi-structured data
    from calendar
    left join integrations
        on calendar.date >= date_trunc('day', integrations.created_at)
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
    left join active_org
        on date_trunc('month', calendar.date) = active_org.date
            and integrations.organization_id = active_org.organization_id
)

select *
from final
