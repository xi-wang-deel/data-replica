-- fact_accounting_integrations_daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with active_integrations as (

    select
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        is_auto_sync_enabled,
        iff(first_invoice_synced_at <= integration_created_at + interval '1 week', true, false) as is_synced_within_first_week_since_created,
        integration_created_at,
        integration_connected_at,
        integration_activated_at,
        first_invoice_synced_at,
        integration_deleted_at

    from {{ ref('int_accounting_integrations_events') }}
    where integration_activated_at is not null
    qualify
        row_number() over (partition by integration_id order by integration_created_at) = 1

),

all_days as (

    select date as activity_date
    from {{ ref('dim_date') }}
    where date between '2021-02-12' and current_date()

),

-- date spine to fill in missing days
spined as (

    select
        all_days.activity_date,
        active_integrations.*
    from active_integrations
        left join all_days
        -- all days after the integration was first active
            on all_days.activity_date >= active_integrations.integration_activated_at::date
            -- until the integration was deleted, or still active
            and (
                all_days.activity_date <= active_integrations.integration_deleted_at::date
                or active_integrations.integration_deleted_at is null
            )

)

select * from spined
