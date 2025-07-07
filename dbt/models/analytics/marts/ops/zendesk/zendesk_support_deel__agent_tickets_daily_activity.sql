--zendesk_support_deel__agent_tickets_daily_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk',
    tags = ['zendesk_support']
) }}

/*
Building this as a table because otherwise Looker complains that agent_user_id field contains a string
 */

with int_agent_tickets_daily_activity as (
    select *
    from {{ ref('int_zendesk_support_deel__agent_tickets_daily_activity') }}
    -- filter out actions where no user was linked as this model is designed to report on agent actions
    where agent_user_id != 'no_user_attributed'
),

final as (
    select
        -- IDs
        ticket_id,
        agent_user_id, --
        eod_assigned_agent_id,
        eod_group_id,
        ticket_linked_organization_id,

        -- Primary ID
        ticket_agent_day_key,

        -- Strings
        eod_status,
        eod_assigned_agent_name,
        eod_group_name,
        eod_group_category,
        business_unit,
        primary_product_code,
        custom_product_team,

        -- Dates
        d_date as reporting_date,

        -- Numerics

        -- a.Metric timings
        total_business_seconds_used_to_fulfill_frt_by_agent,
        total_business_seconds_used_to_fulfill_nrt_by_agent,
        total_business_seconds_used_to_fulfill_rt_by_agent,
        total_business_seconds_used_to_fulfill_tpt_by_agent,
        total_business_seconds_used_to_fulfill_trt_by_agent,
        total_business_seconds_used_to_fulfill_speed_of_answer_by_agent,

        -- b. SLA breaches and fulfillments
        -- these are instances where a metric with an SLA is fulfilled by the agent
        first_reply_time_sla_fulfilled_count_by_agent,
        next_reply_time_sla_fulfilled_count_by_agent,
        requester_wait_time_sla_fulfilled_count_by_agent,
        resolution_time_sla_fulfilled_count_by_agent,

        -- these are instances where the agent is assigned at the time that a metric breached
        first_reply_breach_count_by_agent,
        next_reply_breach_count_by_agent,
        first_reply_breach_count_by_agent + next_reply_breach_count_by_agent as reply_time_breach_count_by_agent,
        requester_wait_time_breach_count_by_agent,
        resolution_time_breach_count_by_agent,
        periodic_update_time_breach_count_by_agent,

        -- when the metric is fulfilled by the agent, but they also breached it (so they fulfilled it too late)
        first_reply_time_sla_breached_fulfillment_count_by_agent,
        next_reply_time_sla_breached_fulfillment_count_by_agent,
        requester_wait_time_sla_breached_fulfillment_count_by_agent,
        resolution_time_sla_breached_fulfillment_count_by_agent,

        -- these are all instances where the agent had the OPPORTUNITY to fulfill an SLA.
        -- for full calculation see here https://docs.google.com/document/d/1X3rImG-q_hiyuvmSsWUqLdwm9UBNhhgAHG1a4paeHRA/edit?tab=t.0#heading=h.j92llbl3784q
        first_reply_time_sla_not_breached_fulfillment_count_by_agent + first_reply_breach_count_by_agent as first_reply_time_instances_by_agent,
        next_reply_time_sla_not_breached_fulfillment_count_by_agent + next_reply_breach_count_by_agent as next_reply_time_instances_by_agent,
        requester_wait_time_sla_not_breached_fulfillment_count_by_agent
        + requester_wait_time_breach_count_by_agent as requester_wait_time_instances_by_agent,
        resolution_time_sla_not_breached_fulfillment_count_by_agent + resolution_time_breach_count_by_agent as resolution_time_instances_by_agent,
        periodic_update_time_sla_not_breached_fulfillment_count_by_agent
        + periodic_update_time_breach_count_by_agent as periodic_update_time_instances_by_agent,
        first_reply_time_instances_by_agent + next_reply_time_instances_by_agent as reply_time_instances_by_agent,

        -- these are metrics instances that are fulfilled by the agent (ie they are assigned at the time of fulfillment)
        -- they do not necessarily have an SLA
        first_reply_time_fulfilled_instances_by_agent as first_reply_time_fulfilled_metric_instances_by_agent,
        next_reply_time_fulfilled_instances_by_agent as next_reply_time_fulfilled_metric_instances_by_agent,
        reply_time_fulfilled_instances_by_agent as reply_time_fulfilled_metric_instances_by_agent,
        requester_wait_time_fulfilled_instances_by_agent as requester_wait_time_fulfilled_metric_instances_by_agent,
        resolution_time_fulfilled_instances_by_agent as resolution_time_fulfilled_metric_instances_by_agent,
        speed_of_answer_fulfilled_instances_by_agent as speed_of_answer_fulfilled_metric_instances_by_agent,

        -- c.changes on ticket
        times_solved_by_agent,
        times_assigned_to_agent,
        times_handled_by_agent,
        productivity_actions_by_agent,

        -- d. Comment count
        public_comment_count_by_agent,
        internal_comment_count_by_agent,

        -- e. CSAT and QA
        ticket_csat_score_for_agent,
        ticket_aisat_score_for_agent,
        agent_qa_score,

        -- f. escalations
        escalations_to_zd_by_agent,
        escalations_to_jira_by_agent,
        escalations_to_zd_by_agent + escalations_to_jira_by_agent as escalations_by_agent,
        incorrect_escalations_to_zd_by_agent,
        incorrect_escalations_to_jira_by_agent,
        incorrect_escalations_to_zd_by_agent + incorrect_escalations_to_jira_by_agent as incorrect_escalations_by_agent,

        -- Booleans
        was_first_solved_by_agent,
        was_finally_solved_by_agent,
        was_first_escalated_by_agent,
        (ticket_csat_score_for_agent is not null) as has_csat,
        (ticket_aisat_score_for_agent is not null) as has_aisat,
        has_qa,
        is_qa_passed,
        (ticket_csat_score_for_agent >= 4) as has_positive_csat,
        (ticket_csat_score_for_agent = 3) as has_neutral_csat,
        (ticket_csat_score_for_agent <= 2) as has_negative_csat,
        (ticket_aisat_score_for_agent >= 4) as has_positive_aisat,
        (ticket_aisat_score_for_agent = 3) as has_neutral_aisat,
        (ticket_aisat_score_for_agent <= 2) as has_negative_aisat,
        is_agent_assigned


    from
        int_agent_tickets_daily_activity
)

select *
from final
