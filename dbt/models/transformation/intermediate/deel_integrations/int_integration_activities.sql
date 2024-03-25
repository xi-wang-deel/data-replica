-- int_integration_activities.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_integrations',
    tags = ['hourly']
  )
}}

-- activated integrations
with integrations as (

    select
        organization_id,
        integration_id,
        integration_name,
        integration_category,
        integration_built_by,
        integration_managed_by,
        build_method,
        date_trunc('month', integration_activated_at)::date as activated_month,
        date_trunc('month', integration_deleted_at)::date as deleted_month
    from {{ ref('int_integrations_base') }}
    where
        is_activated = true
        -- these categories of Deel-built integrations require syncs as activity and are handled in int_integration_sync_activities.sql
        and not (integration_built_by = 'deel' and integration_category in ('hris', 'accounting', 'ats'))
        -- keeping partner-built integrations as there can be > 1 active integration of the same type,
        -- selecting last Deel-built integration activated per integration_name in a month, as only one integration of the same type can be active at a time
    qualify
        integration_built_by = 'partner'
        or (
            integration_built_by = 'deel'
            and row_number() over (partition by organization_id, integration_name, activated_month order by integration_activated_at desc) = 1
        )

),

-- all months
calendar as (

    select distinct date_trunc('month', date) as date_month
    from {{ ref('dim_date') }}
    where date between '2021-02-12' and current_date

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['calendar.date_month', 'integrations.integration_id']) }} as pk,
        integrations.integration_id,
        integrations.organization_id,
        integrations.integration_name,
        integrations.integration_category,
        integrations.integration_built_by,
        integrations.integration_managed_by,
        integrations.build_method,
        true as is_active,
        calendar.date_month as activity_month,
        integrations.activated_month as first_active_month,
        max(date_trunc('month', calendar.date_month)) over (partition by integrations.integration_id) as last_active_month,
        integrations.deleted_month
    from calendar
        inner join integrations
            on
                calendar.date_month >= integrations.activated_month  -- all months after activated month
                and calendar.date_month <= coalesce(integrations.deleted_month, date_trunc('month', current_date))  -- before deleted month

)

select * from final
