-- fact_accounting_integrations_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_integrations',
    tags = ['hourly']
) }}

with activated_integrations as (

    select
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        is_invoice_synced,
        is_auto_sync_enabled,
        integration_created_at,
        integration_connected_at,
        integration_activated_at,
        invoice_synced_at,
        integration_deleted_at
    from {{ ref('int_accounting_integrations_events') }}
    where integration_activated_at is not null

),

-- active integrations per org and month
active_integrations_months as (

    select
        *,
        true as is_active,
        -- coalescing with integration_activated_at as proxy of auto-sync enabled time
        date_trunc('month', coalesce(invoice_synced_at, integration_activated_at)) as integration_activity_month
    from activated_integrations
    qualify
        row_number() over (partition by organization_id, integration_activity_month order by integration_activity_month) = 1

),

-- first active month of integration
first_active_month as (

    select
        organization_id,
        integration_id,
        integration_name,
        integration_category,
        integration_deleted_at,
        min(date_trunc('month', integration_activated_at)) as first_active_month
    from activated_integrations
    group by 1, 2, 3, 4, 5

),

all_months as (

    select distinct date_trunc('month', date) as activity_month
    from {{ ref('dim_date') }}
    where date between '2021-02-01' and current_date()

),

-- date spine to fill in missing months
spined as (

    select
        all_months.activity_month,
        all_months.activity_month = first_active_month.first_active_month as is_first_active_month,
        first_active_month.*
    from first_active_month
        left join all_months
            -- all months after the integration was first active
            on all_months.activity_month >= first_active_month.first_active_month
            -- until the integration was deleted, or still active
            and (
                all_months.activity_month <= date_trunc('month', first_active_month.integration_deleted_at)
                or first_active_month.integration_deleted_at is null
            )

),

final as (

    select
        spined.activity_month,
        spined.organization_id,
        spined.integration_id,
        spined.integration_name,
        spined.integration_category,
        coalesce(active_integrations_months.is_active, false) as is_active,
        spined.is_first_active_month,
        coalesce(active_integrations_months.is_invoice_synced, false) as is_invoice_synced,
        coalesce(active_integrations_months.is_auto_sync_enabled, false) as is_auto_sync_enabled

    from spined
        left join active_integrations_months
            on
                spined.activity_month = active_integrations_months.integration_activity_month
                and spined.organization_id = active_integrations_months.organization_id
                and spined.integration_id = active_integrations_months.integration_id
    order by 1

)

select * from final
