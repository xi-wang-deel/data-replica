-- int_zendesk_support_deel__ticket_metrics.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['zendesk_support']
) }}

{% set relevant_ticket_metrics =
    (
    'first_reply_time',
    'next_reply_time',
    'requester_wait_time',
    'resolution_time',
    'agent_work_time',
    'periodic_update_time',
    'speed_of_answer'
    )
%}

{% set single_instance_ticket_metrics =
    (
    'first_reply_time',
    'requester_wait_time',
    'resolution_time',
    'agent_work_time',
    'speed_of_answer'
    )
%}

{% set multiple_instance_ticket_metrics =
    (
    'next_reply_time',
    'periodic_update_time'
    )
%}

with slas as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
    where metric_granularity = 'ticket'
),

ticket_slas as (
    select
        ticket_id,

        -- count SLA applies
        -- counts the number of times an SLA for each metric is applied to the ticket
        {% for metric in relevant_ticket_metrics %}
            count(case when metric = '{{ metric }}' then ticket_id end) as {{ metric }}_sla_instances,
        {% endfor %}

        -- count SLA breaches
        -- counts the number of times an SLA for each metric is breached on the ticket
        {% for metric in relevant_ticket_metrics %}
            count(case when metric = '{{ metric }}' and is_sla_breached then ticket_id end) as {{ metric }}_sla_breaches,
        {% endfor %}
        -- and for current SLA breache times
        {% for metric in relevant_ticket_metrics %}
            count(case when metric = '{{ metric }}' and is_current_sla_breached then ticket_id end) as current_{{ metric }}_sla_breaches,
        {% endfor %}

        -- SLA breach times
        -- takes the first breached timestamp for each metric
        {% for metric in relevant_ticket_metrics %}
            min(case when metric = '{{ metric }}' and is_sla_breached then sla_breached_at end) as {{ metric }}_breached_at,
        {% endfor %}
        -- and for current SLA breach times
        {% for metric in relevant_ticket_metrics %}
            min(case when metric = '{{ metric }}' and is_current_sla_breached then current_sla_breached_at end) as current_{{ metric }}_breached_at,
        {% endfor %}

        -- is SLA still unfulfilled
        -- takes the most recent is_metric_fulfilled value for each breached metric
        {% for metric in relevant_ticket_metrics %}
            max_by(
                not is_metric_fulfilled,
                case when metric = '{{ metric }}' and is_sla_breached then sla_breached_at end
            ) as is_{{ metric }}_last_breach_still_unfulfilled,
        {% endfor %}
        -- and for current SLA breach times
        {% for metric in relevant_ticket_metrics %}
            max_by(
                not is_metric_fulfilled,
                case when metric = '{{ metric }}' and is_current_sla_breached then current_sla_breached_at end
            ) as is_current_{{ metric }}_last_breach_still_unfulfilled,
        {% endfor %}

        -- SLA names
        -- takes the most recent sla_name value for each metric
        {% for metric in relevant_ticket_metrics %}
            max_by(sla_name, case when metric = '{{ metric }}' then metric_activated_at end) as {{ metric }}_sla_name,
        {% endfor %}

        -- SLA targets
        -- takes the most recent sla target for each metric
        {% for metric in relevant_ticket_metrics %}
            max_by(sla_target_in_minutes, case when metric = '{{ metric }}' then metric_activated_at end) as {{ metric }}_sla_target_in_minutes,
        {% endfor %}
        -- annd for current SLA targets
        {% for metric in relevant_ticket_metrics %}
            max_by(current_sla_target_in_minutes, case when metric = '{{ metric }}' then metric_activated_at end)
                as current_{{ metric }}_sla_target_in_minutes,
        {% endfor %}

        -- SLA target measured in
        -- takes the most recent 'business' or 'calendar' boolean for each metric
        {% for metric in relevant_ticket_metrics %} --noqa
            max_by(is_target_in_business_hours, case when metric = '{{ metric }}' then metric_activated_at end) --noqa
                as is_{{ metric }}_sla_target_in_business_hours, --noqa
        {% endfor %} --noqa

    from slas
    where has_sla_target = true
    group by 1
),

ticket_metrics as (
    select
        ticket_id,

        -- metric timers
        -- for metrics where there is only one instance per ticket, get the business and calendar minutes for each metric
        {% for metric in single_instance_ticket_metrics %}
            max(case when metric = '{{ metric }}' then business_minutes_used_to_fulfill_sla end) as {{ metric }}_business_minutes,
            max(case when metric = '{{ metric }}' then calendar_minutes_used_to_fulfill_sla end) as {{ metric }}_calendar_minutes,
            max(case when metric = '{{ metric }}' then business_seconds_used_to_fulfill_sla end) as {{ metric }}_business_seconds,
            max(case when metric = '{{ metric }}' then calendar_seconds_used_to_fulfill_sla end) as {{ metric }}_calendar_seconds,
        {% endfor %}
        -- for metrics where there are mulitple instances per ticket, get the AVERAGE across the ticket business and calendar minutes
        {% for metric in multiple_instance_ticket_metrics %}
            avg(case when metric = '{{ metric }}' then business_minutes_used_to_fulfill_sla end)::numeric as avg_{{ metric }}_business_minutes,
            avg(case when metric = '{{ metric }}' then calendar_minutes_used_to_fulfill_sla end)::numeric as avg_{{ metric }}_calendar_minutes,
            avg(case when metric = '{{ metric }}' then business_seconds_used_to_fulfill_sla end)::numeric as avg_{{ metric }}_business_seconds,
            avg(case when metric = '{{ metric }}' then calendar_seconds_used_to_fulfill_sla end)::numeric as avg_{{ metric }}_calendar_seconds,
        {% endfor %}
        -- gets the boolean for whether each metric has an SLA on the ticket
        {% for metric in relevant_ticket_metrics %} --noqa
                max(case when metric = '{{ metric }}' then has_sla_target end) as has_{{ metric }}_sla_target, --noqa
        {% endfor %} --noqa
        -- gets the number of times the metric was applied per ticket, for most this should just be one
        {% for metric in relevant_ticket_metrics %}
            count(case when metric = '{{ metric }}' then ticket_id end) as {{ metric }}_metric_instances, --noqa
        {% endfor %} --noqa

        -- merge first reply time and next reply time
        sum(case when metric in ('first_reply_time', 'next_reply_time') then business_seconds_used_to_fulfill_sla end)::numeric
            as total_reply_time_business_seconds,
        sum(case when metric in ('first_reply_time', 'next_reply_time') then calendar_seconds_used_to_fulfill_sla end)::numeric
            as total_reply_time_calendar_seconds,
        count(case when metric in ('first_reply_time', 'next_reply_time') then ticket_id end) as reply_time_metric_instances


    from
        slas
    group by 1
),

final as (
    select

        -- IDs
        metric.ticket_id,

        -- Strings
        sla.first_reply_time_sla_name,
        sla.next_reply_time_sla_name,
        sla.resolution_time_sla_name,
        sla.requester_wait_time_sla_name,
        sla.agent_work_time_sla_name,
        sla.periodic_update_time_sla_name,

        -- Numerics
        coalesce(metric.first_reply_time_metric_instances, 0) as first_reply_time_metric_instances,
        coalesce(metric.next_reply_time_metric_instances, 0) as next_reply_time_metric_instances,
        coalesce(metric.resolution_time_metric_instances, 0) as resolution_time_metric_instances,
        coalesce(metric.requester_wait_time_metric_instances, 0) as requester_wait_time_metric_instances,
        coalesce(metric.agent_work_time_metric_instances, 0) as agent_work_time_metric_instances,
        coalesce(metric.periodic_update_time_metric_instances, 0) as periodic_update_time_metric_instances,
        coalesce(metric.reply_time_metric_instances, 0) as reply_time_metric_instances,

        coalesce(sla.first_reply_time_sla_instances, 0) as first_reply_time_sla_instances,
        coalesce(sla.next_reply_time_sla_instances, 0) as next_reply_time_sla_instances,
        coalesce(sla.resolution_time_sla_instances, 0) as resolution_time_sla_instances,
        coalesce(sla.requester_wait_time_sla_instances, 0) as requester_wait_time_sla_instances,
        coalesce(sla.agent_work_time_sla_instances, 0) as agent_work_time_sla_instances,
        coalesce(sla.periodic_update_time_sla_instances, 0) as periodic_update_time_sla_instances,

        coalesce(sla.first_reply_time_sla_breaches, 0) as first_reply_time_sla_breaches,
        coalesce(sla.next_reply_time_sla_breaches, 0) as next_reply_time_sla_breaches,
        coalesce(sla.resolution_time_sla_breaches, 0) as resolution_time_sla_breaches,
        coalesce(sla.requester_wait_time_sla_breaches, 0) as requester_wait_time_sla_breaches,
        coalesce(sla.agent_work_time_sla_breaches, 0) as agent_work_time_sla_breaches,
        coalesce(sla.periodic_update_time_sla_breaches, 0) as periodic_update_time_sla_breaches,
        coalesce(sla.current_first_reply_time_sla_breaches, 0) as current_first_reply_time_sla_breaches,
        coalesce(sla.current_next_reply_time_sla_breaches, 0) as current_next_reply_time_sla_breaches,
        coalesce(sla.current_resolution_time_sla_breaches, 0) as current_resolution_time_sla_breaches,
        coalesce(sla.current_requester_wait_time_sla_breaches, 0) as current_requester_wait_time_sla_breaches,
        coalesce(sla.current_agent_work_time_sla_breaches, 0) as current_agent_work_time_sla_breaches,
        coalesce(sla.current_periodic_update_time_sla_breaches, 0) as current_periodic_update_time_sla_breaches,

        metric.first_reply_time_business_seconds,
        metric.first_reply_time_calendar_seconds,
        metric.avg_next_reply_time_business_seconds,
        metric.avg_next_reply_time_calendar_seconds,
        metric.requester_wait_time_business_seconds,
        metric.requester_wait_time_calendar_seconds,
        metric.resolution_time_business_seconds,
        metric.resolution_time_calendar_seconds,
        metric.agent_work_time_business_seconds,
        metric.agent_work_time_calendar_seconds,
        metric.avg_periodic_update_time_business_seconds,
        metric.avg_periodic_update_time_calendar_seconds,
        metric.total_reply_time_business_seconds,
        metric.total_reply_time_calendar_seconds,
        metric.speed_of_answer_business_seconds,
        metric.speed_of_answer_calendar_seconds,

        sla.first_reply_time_sla_target_in_minutes,
        sla.next_reply_time_sla_target_in_minutes,
        sla.resolution_time_sla_target_in_minutes,
        sla.requester_wait_time_sla_target_in_minutes,
        sla.agent_work_time_sla_target_in_minutes,
        sla.periodic_update_time_sla_target_in_minutes,
        sla.current_first_reply_time_sla_target_in_minutes,
        sla.current_next_reply_time_sla_target_in_minutes,
        sla.current_resolution_time_sla_target_in_minutes,
        sla.current_requester_wait_time_sla_target_in_minutes,
        sla.current_agent_work_time_sla_target_in_minutes,
        sla.current_periodic_update_time_sla_target_in_minutes,

        -- Booleans
        sla.ticket_id is not null as is_sla_policy_applied_to_ticket,

        metric.has_first_reply_time_sla_target,
        metric.has_next_reply_time_sla_target,
        metric.has_resolution_time_sla_target,
        metric.has_requester_wait_time_sla_target,
        metric.has_agent_work_time_sla_target,
        metric.has_periodic_update_time_sla_target,

        sla.is_first_reply_time_last_breach_still_unfulfilled,
        sla.is_next_reply_time_last_breach_still_unfulfilled,
        sla.is_resolution_time_last_breach_still_unfulfilled,
        sla.is_requester_wait_time_last_breach_still_unfulfilled,
        sla.is_agent_work_time_last_breach_still_unfulfilled,
        sla.is_periodic_update_time_last_breach_still_unfulfilled,
        sla.is_current_first_reply_time_last_breach_still_unfulfilled,
        sla.is_current_next_reply_time_last_breach_still_unfulfilled,
        sla.is_current_resolution_time_last_breach_still_unfulfilled,
        sla.is_current_requester_wait_time_last_breach_still_unfulfilled,
        sla.is_current_agent_work_time_last_breach_still_unfulfilled,
        sla.is_current_periodic_update_time_last_breach_still_unfulfilled,

        sla.is_first_reply_time_sla_target_in_business_hours,
        sla.is_next_reply_time_sla_target_in_business_hours,
        sla.is_resolution_time_sla_target_in_business_hours,
        sla.is_requester_wait_time_sla_target_in_business_hours,
        sla.is_agent_work_time_sla_target_in_business_hours,
        sla.is_periodic_update_time_sla_target_in_business_hours,

        -- Timestamps
        sla.first_reply_time_breached_at,
        sla.next_reply_time_breached_at,
        sla.resolution_time_breached_at,
        sla.requester_wait_time_breached_at,
        sla.agent_work_time_breached_at,
        sla.periodic_update_time_breached_at,
        sla.current_first_reply_time_breached_at,
        sla.current_next_reply_time_breached_at,
        sla.current_resolution_time_breached_at,
        sla.current_requester_wait_time_breached_at,
        sla.current_agent_work_time_breached_at,
        sla.current_periodic_update_time_breached_at

    from
        ticket_metrics as metric

        left join ticket_slas as sla
            on metric.ticket_id = sla.ticket_id

    where metric.ticket_id is not null

)

select *
from final
