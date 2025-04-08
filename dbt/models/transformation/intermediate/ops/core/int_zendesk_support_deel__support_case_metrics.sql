-- int_zendesk_support_deel__support_case_metrics.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

{% set relevant_support_case_metrics =
    (
    'support_case_next_reply_time',
    'agent_work_time',
    'time_to_close',
    'requester_wait_time'
    )
%}

with metrics as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
),

support_case_metrics as (
    select
        root_ticket_id,
        {% for metric in relevant_support_case_metrics %}
            sum(case when metric = '{{ metric }}' then business_minutes_used_to_fulfill_sla end) as {{ metric }}_business_minutes,
            sum(case when metric = '{{ metric }}' then calendar_minutes_used_to_fulfill_sla end) as {{ metric }}_calendar_minutes,
            sum(case when metric = '{{ metric }}' then business_seconds_used_to_fulfill_sla end) as {{ metric }}_business_seconds,
            sum(case when metric = '{{ metric }}' then calendar_seconds_used_to_fulfill_sla end) as {{ metric }}_calendar_seconds,
        {% endfor %}

        {% for metric in relevant_support_case_metrics %}
            count(distinct case when metric = '{{ metric }}' then ticket_id end) as {{ metric }}_tickets_involved,
        {% endfor %}

        count(case when metric = 'support_case_next_reply_time' then ticket_id end) as support_case_next_reply_time_metric_instances,

        -- take the first 'first_reply_time' on the tickets linked to the root ticket
        min_by(business_minutes_used_to_fulfill_sla, case when metric = 'first_reply_time' then metric_activated_at end)
            as first_reply_time_business_minutes,
        min_by(calendar_minutes_used_to_fulfill_sla, case when metric = 'first_reply_time' then metric_activated_at end)
            as first_reply_time_calendar_minutes,
        min_by(business_seconds_used_to_fulfill_sla, case when metric = 'first_reply_time' then metric_activated_at end)
            as first_reply_time_business_seconds,
        min_by(calendar_seconds_used_to_fulfill_sla, case when metric = 'first_reply_time' then metric_activated_at end)
            as first_reply_time_calendar_seconds

    from metrics

    group by 1
),

final as (
    select
        -- IDs
        root_ticket_id,

        -- Numerics
        support_case_next_reply_time_business_minutes as total_next_reply_time_business_minutes,
        support_case_next_reply_time_calendar_minutes as total_next_reply_time_calendar_minutes,
        support_case_next_reply_time_business_seconds as total_next_reply_time_business_seconds,
        support_case_next_reply_time_calendar_seconds as total_next_reply_time_calendar_seconds,

        case
            when requester_wait_time_tickets_involved = 1
                then requester_wait_time_business_minutes
            else agent_work_time_business_minutes
        end as processing_time_business_minutes,
        case
            when requester_wait_time_tickets_involved = 1
                then requester_wait_time_calendar_minutes
            else agent_work_time_calendar_minutes
        end as processing_time_calendar_minutes,
        case
            when requester_wait_time_tickets_involved = 1
                then requester_wait_time_business_seconds
            else agent_work_time_business_seconds
        end as processing_time_business_seconds,
        case
            when requester_wait_time_tickets_involved = 1
                then requester_wait_time_calendar_seconds
            else agent_work_time_calendar_seconds
        end as processing_time_calendar_seconds,

        time_to_close_business_minutes as time_to_close_business_minutes,
        time_to_close_calendar_minutes as time_to_close_calendar_minutes,
        time_to_close_business_seconds as time_to_close_business_seconds,
        time_to_close_calendar_seconds as time_to_close_calendar_seconds,

        first_reply_time_business_minutes as first_reply_time_business_minutes,
        first_reply_time_calendar_minutes as first_reply_time_calendar_minutes,
        first_reply_time_business_seconds as first_reply_time_business_seconds,
        first_reply_time_calendar_seconds as first_reply_time_calendar_seconds,

        support_case_next_reply_time_metric_instances as next_reply_time_instances,

        support_case_next_reply_time_tickets_involved as next_reply_time_tickets_involved,
        agent_work_time_tickets_involved as processing_time_tickets_involved

    from
        support_case_metrics

)

select *
from final
