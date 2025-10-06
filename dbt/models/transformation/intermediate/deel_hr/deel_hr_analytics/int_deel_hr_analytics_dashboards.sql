-- int_deel_hr_analytics_dashboards

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with amplitude_events as (
    select
        ae.event_uuid,
        ae.profile_id,
        ae.event_at,
        right(ae.page_path, 36) as dashboard_id
    from {{ ref('int_amplitude_events') }} as ae
    where
        ae.event_at > '2025-08-20'
        and ae.event_at >= current_date - interval '1 year'
        and not ae.is_deel_internal
        and ae.event_type = 'Page View'
        and ae.page_path like '/analytics/reports/dashboards/%'
),

final as (
    select
        ct.*,
        count(ae.event_uuid) as total_views,
        count(distinct ae.profile_id) as total_unique_viewers
    from {{ ref('stg_deel_reports_stream__dashboards') }} as ct
        left join amplitude_events as ae
            on ct.dashboard_id = ae.dashboard_id
    group by all
)

select * from final
