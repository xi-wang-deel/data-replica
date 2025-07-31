-- int_support_case_time_slices.sql

{{
  config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
  )
}}

with int_events_history as (
    select *
    from {{ ref('int_zendesk_support_deel__events_history') }}
),

int_support_cases as (
    select *
    from {{ ref('int_zendesk_support_deel__support_cases') }}
    where
        distinct_components_involved = 1 -- for now, we are filtering only for simple cases and will expand to more difficult cases soon
),

events_history_filtered as ( -- filtering for events on support cases with only one ticket, and removing events that happened after the ticket was solved
    select e.*
    from int_events_history as e
        inner join int_support_cases as s
            on
                e.root_ticket_id = s.root_ticket_id
                and e.event_started_at < coalesce(s.solved_at, '9099-12-31')
),

time_points as (
    select distinct
        root_ticket_id,
        event_started_at as timestamp
    from events_history_filtered
    union distinct
    select distinct
        root_ticket_id,
        event_duration_ended_at as timestamp
    from events_history_filtered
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
        s.solved_at as support_case_closed_at
    from time_intervals as t
        left join int_support_cases as s
            on t.root_ticket_id = s.root_ticket_id
)

select *
from final
