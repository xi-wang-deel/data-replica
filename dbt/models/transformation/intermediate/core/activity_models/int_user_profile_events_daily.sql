-- int_user_profile_events_daily.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

/*
 List of events that we want to track
 */
{% set events_list =
    (
     'invoices.payment_approved',
     'invoices.processed',
     'invoices.refunded',
     'withdrawal_notification.updated',
     'withdrawals.cancelled',
     'withdrawals.paid'
    )
%}

with
profile_events as ( -- importing specific profile event types that were carried out by "AdminAgent"
    select *
    from {{ ref('stg_deel_public__profile_events') }}
    where
        type in {{ events_list }}
        and actor_type = 'AdminAgent'
),

date_base as ( -- import date values for date spine
    select date
    from {{ ref('int_date') }}
    where date <= current_date()
),

active_user_ranges as ( -- get the start and end date per user to be used in date spine
    select
        actor_id as user_id,
        min(created_at)::date as start_date,
        max(created_at)::date as end_date
    from profile_events

    group by all
),

user_activity_date_spine as ( -- create spine using start and end dates for each user
    select
        d.date,
        u.user_id,
        {{ dbt_utils.generate_surrogate_key(['d.date', 'u.user_id']) }} as unique_key
    from
        date_base as d
        inner join active_user_ranges as u
            on d.date between u.start_date and u.end_date
),

daily_profile_events as ( -- CTE to aggregate the number of each type of event occurring each day and by which user
    select
        actor_id,
        date_trunc('day', created_at)::date as profile_event_date,
        {{ dbt_utils.generate_surrogate_key(['profile_event_date', 'actor_id']) }} as unique_key,
        {% for event in events_list %}
            count(case when type = '{{ event }}' then profile_event_id end) as {{ event|replace(".", "_") }}_profile_events, --noqa
        {% endfor %}
    from profile_events
    group by all
),

final as ( -- join all aggregations to the spine to represent all days for each user between their active dates
    select
        spine.date,
        spine.user_id,
        spine.unique_key,
        coalesce(events.invoices_payment_approved_profile_events, 0) as invoices_payment_approved_profile_events,
        coalesce(events.invoices_processed_profile_events, 0) as invoices_processed_profile_events,
        coalesce(events.invoices_refunded_profile_events, 0) as invoices_refunded_profile_events,
        coalesce(events.withdrawal_notification_updated_profile_events, 0) as withdrawal_notification_updated_profile_events,
        coalesce(events.withdrawals_cancelled_profile_events, 0) as withdrawals_cancelled_profile_events,
        coalesce(events.withdrawals_paid_profile_events, 0) as withdrawals_paid_profile_events
    from
        user_activity_date_spine as spine
        left join daily_profile_events as events
            on spine.unique_key = events.unique_key
)

select *
from final
