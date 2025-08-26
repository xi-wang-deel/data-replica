-- int_support_case_time_slices.sql

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
  )
}}

with int_support_case_events as (
    select *
    from {{ ref('int_support_case_events') }}
    where
        event_started_at < coalesce(support_case_closed_at, '9099-12-31') -- remove events that start after the support case was closed
        and is_support_case_event
),

support_case_closed as (
    select distinct
        root_ticket_id,
        support_case_closed_at
    from int_support_case_events
),

time_points as (
    select distinct
        root_ticket_id,
        event_started_at as timestamp
    from int_support_case_events
    union distinct
    select distinct
        root_ticket_id,
        event_ended_at as timestamp
    from int_support_case_events
),

time_intervals as (
    select
        root_ticket_id,
        timestamp as start_at,
        lead(timestamp) over (partition by root_ticket_id order by timestamp) as end_at
    from time_points
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['t.root_ticket_id', 't.start_at']) }} as time_slice_unique_key,
        t.root_ticket_id,
        t.start_at,
        t.end_at,
        s.support_case_closed_at
    from time_intervals as t
        left join support_case_closed as s
            on t.root_ticket_id = s.root_ticket_id
)

select *
from final
