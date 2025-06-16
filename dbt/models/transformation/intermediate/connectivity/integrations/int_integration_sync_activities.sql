-- int_integration_sync_activities.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily']
  )
}}

-- activated integrations
with integrations as (
    select
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_built_by,
        integration_managed_by,
        build_method,
        integration_activated_at,
        date_trunc('month', integration_activated_at)::date as activated_month,
        date_trunc('month', integration_deleted_at)::date as deleted_month
    from {{ ref('int_integrations_base') }}
    where
        is_activated = true
        and integration_built_by = 'deel'
        and integration_category in ('hris', 'accounting', 'ats')

),

-- sync per month
syncs as (

    select
        integration_id,
        organization_id,
        integration_name,
        true as was_active,

        -- ats integrations require looking back last 3 months of activity
        case
            when integration_category = 'ats' and max(sync_created_at) >= current_date() - interval '3 month' then true
            when integration_category != 'ats' then null
            else false
        end as has_activity_ats_l3m,

        date_trunc('month', sync_created_at)::date as activity_month,
        min(sync_created_at)::date as first_sync_date
    from {{ ref('int_integration_syncs_unioned') }}
    where
        is_synced = true
        and integration_category in ('hris', 'accounting', 'ats')
        and (
            is_invoice = true           -- needed for accounting
            or sync_item = 'candidate'  -- needed for ats
            or integration_category = 'hris'
        )
    group by integration_id, organization_id, integration_name, integration_category, activity_month

),

-- all months
calendar as (

    select distinct date_trunc('month', date) as activity_month
    from {{ ref('int_date') }}
    where date between '2021-02-12' and current_date

),

-- create one record per month between integration's first and last month
spined as (

    select
        calendar.activity_month,
        integrations.organization_id,
        integrations.integration_id,
        integrations.integration_name,
        integrations.integration_category,
        integrations.integration_built_by,
        integrations.integration_managed_by,
        integrations.build_method,
        iff(calendar.activity_month = integrations.activated_month, true, null) as is_activated,  -- activated_month considered to be active
        integrations.integration_activated_at,
        integrations.activated_month,
        integrations.deleted_month
    from integrations
        inner join calendar
            on
                calendar.activity_month >= integrations.activated_month  -- months after activated month
                and calendar.activity_month <= coalesce(integrations.deleted_month, date_trunc('month', current_date)) -- until the integration deleted month, or still exists

),

-- active months of each integration
active_months as (

    select
        {{ dbt_utils.generate_surrogate_key(['spined.activity_month', 'spined.integration_id']) }} as pk,
        spined.integration_id,
        spined.organization_id,
        spined.integration_name,
        spined.integration_category,
        spined.integration_built_by,
        spined.integration_managed_by,
        spined.build_method,
        coalesce(spined.is_activated, syncs.was_active, false) as is_active_filled,

        -- rolling 3-month activity is applied to ATS integrations
        -- for other integration categories, monthly actitivity is applied
        case
            when spined.integration_category = 'ats'
                then
                    max(is_active_filled) over (
                        partition by spined.integration_id
                        order by spined.activity_month
                        rows between 2 preceding and current row
                    )
            else is_active_filled
        end as is_active,
        iff(spined.is_activated = true, spined.integration_activated_at::date, syncs.first_sync_date) as monthly_first_sync_date,
        spined.activity_month,
        spined.deleted_month
    from spined
        left join syncs
            on
                spined.activity_month = syncs.activity_month
                and spined.integration_id = syncs.integration_id

),

final as (

    select
        pk,
        integration_id,
        organization_id,
        integration_name,
        integration_category,
        integration_built_by,
        integration_managed_by,
        build_method,
        is_active,
        true as is_sync_based_integration,
        monthly_first_sync_date,
        activity_month,
        deleted_month
    from active_months
)

select * from final
