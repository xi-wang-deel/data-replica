-- zendesk_support_deel__project_beehive_metrics.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

---temporary table to be able to show CX current trends for merged L1+L2 vs L1 in the future (l2 will be deprecated)

with beehive_l1_l2_tickets as (
    select
        t.ticket_id,
        t.custom_ticket_escalated_from,
        t.created_at,
        t.via_channel_category,
        g.group_category,
        t.is_cx_escalated,
        t.has_tag_country_l2_escalated,
        t.has_tag_l1_escalated_to_l2_support,
        t.tags_escalated_from_support as has_tag_escalated_from_support,
        t.tags_frt_is_breached as has_tag_frt_is_breached,
        thf.number_of_cx_distinct_assignees,
        thf.number_of_cx_distinct_groups,
        thf.solved as last_solved_at,
        (tsd.pending_status_duration_hours + tsd.partial_inbetween_solved_status_duration_hours) as pending_status_duration_hours,
        thf.first_response as first_response_at

    from
        {{ ref('int_zendesk_support_deel__tickets') }} as t
        left join {{ ref('stg_zendesk_support_deel__groups') }} as g
            on t.group_id = g.group_id
        left join {{ ref('zendesk_support_deel__tickets_history_fact') }} as thf
            on t.ticket_id = thf.ticket_id
        left join {{ ref('int_zendesk_support_deel__tickets_status_duration') }} as tsd
            on t.ticket_id = tsd.ticket_id
    where
        g.group_category in ('L1 Support', 'L2 Support')
        --and t.is_cx_escalated = 0
        and t.created_at >= '2023-09-01'
        --and t.status in ('solved', 'closed')
        --and t.inbound_or_outbound = 'inbound'
        --and t.custom_root_cause_support != 'other__random/spam__random/spam'  -- filtering out the spam
        --and t.all_tags_aggregated not like '%alicia^_auto^_closed%' escape '^'
        --and (t.all_tags_aggregated) not like '%ex^_email^_auto^_closed%' escape '^'
        --and (t.all_tags_aggregated) not like '%email^_auto^_closed%' escape '^'
        --and (t.all_tags_aggregated) not like '%closed^_thread^_auto^_closed%' escape '^'
        --and (t.all_tags_aggregated) not like '%non-monitored^_notification%' escape '^'
        --and (t.all_tags_aggregated) not like '%gabriella^_auto^_closed%' escape '^'
),

l1_root_tickets as (

    select
        b1.ticket_id as l1_root_ticket,
        b1.created_at,
        b1.via_channel_category,
        b1.group_category,
        b1.number_of_cx_distinct_assignees,
        b1.number_of_cx_distinct_groups,
        b1.has_tag_frt_is_breached,
        b1.last_solved_at,
        b1.pending_status_duration_hours,
        b1.first_response_at,
        b2.ticket_id as l2_country_ticket,
        b2.created_at as l2_created_at,
        b2.via_channel_category as l2_via_channel_category,
        b2.group_category as l2_group_category,
        b2.number_of_cx_distinct_assignees as l2_number_of_cx_distinct_assignees,
        b2.number_of_cx_distinct_groups as l2_number_of_cx_distinct_groups,
        iff(b2.has_tag_frt_is_breached = true, true, false) as l2_has_tag_frt_is_breached,
        b2.last_solved_at as l2_last_solved_at,
        b2.pending_status_duration_hours as l2_pending_status_duration_hours,
        b2.first_response_at as l2_first_response_at

    from
        beehive_l1_l2_tickets as b1
        left join beehive_l1_l2_tickets as b2
            on b1.ticket_id = b2.custom_ticket_escalated_from
    where
        b1.group_category = 'L1 Support'
        and b1.via_channel_category in ('email', 'native_messaging')
    order by b1.created_at desc
),

final as (
    select
        l1_root_ticket,
        created_at,
        via_channel_category,
        first_response_at,
        last_solved_at,
        pending_status_duration_hours,
        timestampdiff(seconds, created_at, first_response_at) as seconds_to_first_response,
        case
            when via_channel_category = 'native_messaging' and (seconds_to_first_response / 60) > 2 then true
            when via_channel_category = 'email' and (seconds_to_first_response / 60) > 480 then true
        end as is_l1_frt_breached,
        number_of_cx_distinct_assignees,
        number_of_cx_distinct_groups,
        l2_country_ticket,
        l2_last_solved_at,
        l2_pending_status_duration_hours,
        l2_has_tag_frt_is_breached,
        l2_number_of_cx_distinct_assignees,
        l2_number_of_cx_distinct_groups,
        iff(
            l2_country_ticket is null, number_of_cx_distinct_assignees,
            number_of_cx_distinct_assignees + l2_number_of_cx_distinct_assignees)
            as total_number_of_cx_distinct_assignees,
        iff(
            l2_country_ticket is null, number_of_cx_distinct_groups,
            number_of_cx_distinct_groups + l2_number_of_cx_distinct_groups)
            as total_number_of_cx_distinct_groups,
        iff(
            l2_country_ticket is null or coalesce(l2_last_solved_at, l2_first_response_at) < last_solved_at,
            datediff(hour, created_at, last_solved_at),
            datediff(hour, created_at, coalesce(l2_last_solved_at, l2_first_response_at)))
            as hours_to_solve_trt,
        iff(
            l2_country_ticket is null or coalesce(l2_last_solved_at, l2_first_response_at) < last_solved_at,
            datediff(minute, created_at, last_solved_at),
            datediff(minute, created_at, coalesce(l2_last_solved_at, l2_first_response_at)))
            as minutes_to_solve_trt,
        case
            when
                round(iff(
                    l2_country_ticket is null or coalesce(l2_last_solved_at, l2_first_response_at) < last_solved_at,
                    datediff(hour, created_at, last_solved_at) - coalesce(pending_status_duration_hours, 0),
                    datediff(hour, created_at, coalesce(l2_last_solved_at, l2_first_response_at))
                    - coalesce(pending_status_duration_hours, 0)
                    - coalesce(l2_pending_status_duration_hours, 0)
                ), 0) > 0
                then round(iff(
                    l2_country_ticket is null or coalesce(l2_last_solved_at, l2_first_response_at) < last_solved_at,
                    datediff(hour, created_at, last_solved_at) - coalesce(pending_status_duration_hours, 0),
                    datediff(hour, created_at, coalesce(l2_last_solved_at, l2_first_response_at))
                    - coalesce(pending_status_duration_hours, 0)
                    - coalesce(l2_pending_status_duration_hours, 0)
                ), 0)
            else 0
        end as hours_to_solve_excluding_pending_tpt,
        iff(is_l1_frt_breached = true or l2_has_tag_frt_is_breached = true, true, false) as is_frt_breached

    from
        l1_root_tickets
    qualify row_number() over (partition by l1_root_ticket order by l2_last_solved_at desc) = 1
)

select *
from
    final
