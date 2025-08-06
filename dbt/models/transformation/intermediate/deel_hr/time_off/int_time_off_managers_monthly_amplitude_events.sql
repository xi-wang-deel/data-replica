-- int_time_off_managers_monthly_amplitude_events.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with managers as (
    select
        hris_profile_id,
        organization_id,
        has_active_direct_reports
    from {{ ref('int_hris_profiles') }}
    where is_hris_profile_active
)
,

amplitude as (
    select
        e.event_uuid,
        e.session_id,
        coalesce(b.organization_id, c.organization_id) as organization_id,
        e.page_path,
        e.profile_uuid,
        e.account_type,
        e.event_at::date as event_date,
        e.event_type,
        c.contract_id,
        c.contract_type_main,
        c.hris_profile_id
    from {{ ref('int_amplitude_events') }} as e
        left join {{ ref('base_organization') }} as b
            on e.organization_uuid = b.organization_uuid
        left join {{ ref('int_profile') }} as dim on e.profile_uuid = dim.profile_uuid
        left join {{ ref('int_contracts') }} as c on dim.profile_id = c.worker_profile_id
    where
        e.event_at >= '2025-05-01'
        and not e.is_deel_internal
        and (
            (
                e.cta_name = 'Your team\'s time off'
                and e.event_type = 'Time Off - Switch Time off dashboard tab'
                and e.page_path like '/profile/%/time-off/%'
            )
            or (
                e.page_path = '/calendar'
                and e.event_type = 'Page View'
            )
        )

),

time_off_adoption as (
    select
        organization_id,
        reporting_date,
        is_observed
    from {{ ref('int_pdh_daily') }}
    where
        reporting_date >= '2025-05-01'
        and feature_name = 'deel_hr_time_off'
)
,
monthly_hris_profile_level_adoption as (
    select
        date_trunc(month, t.reporting_date) as reporting_month,
        managers.hris_profile_id,
        managers.organization_id,
        managers.has_active_direct_reports,
        count(iff(a.event_type = 'Time Off - Switch Time off dashboard tab', a.event_uuid, null)) as count_time_off_dashboard_views,
        count(distinct iff(a.event_type = 'Time Off - Switch Time off dashboard tab', a.session_id, null))
            as count_sessions_with_time_off_dashboard_views,
        count(iff(a.event_type = 'Page View', a.event_uuid, null)) as count_calendar_views,
        count(distinct iff(a.event_type = 'Page View', a.session_id, null)) as count_sessions_with_calendar_views,
        max(t.is_observed) as is_time_off_adopted
    from managers
        left join time_off_adoption as t
            on
                managers.organization_id = t.organization_id
        left join amplitude as a
            on
                managers.hris_profile_id = a.hris_profile_id
                and t.reporting_date = a.event_date
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['reporting_month', 'hris_profile_id']) }} as unique_key,
        reporting_month,
        hris_profile_id,
        organization_id,
        count_time_off_dashboard_views,
        count_sessions_with_time_off_dashboard_views,
        count_calendar_views,
        count_sessions_with_calendar_views
    from monthly_hris_profile_level_adoption
    where
        is_time_off_adopted
        and has_active_direct_reports

)

select *
from final
