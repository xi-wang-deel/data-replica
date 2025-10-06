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

int_users as (
    select *
    from {{ ref('int_zendesk_support_deel__users') }}
),

final as (
    select
        -- Primary ID
        a.ticket_agent_day_key,

        -- IDs
        a.ticket_id,
        a.agent_user_id, --
        a.eod_assigned_agent_id,
        a.eod_group_id,
        a.ticket_linked_organization_id,

        -- Strings
        u.email as agent_work_email,
        a.eod_status,
        a.eod_assigned_agent_name,
        a.eod_group_name,
        a.eod_group_category,
        a.eod_group_subcategory,
        a.business_unit,
        a.primary_product_code,
        a.custom_product_team,

        -- Dates
        a.d_date as reporting_date,
        u.agent_cohort as agent_cohort,
        u.agent_cohort_starting_flag as agent_cohort_starting_flag,

        -- Numerics

        -- a.Metric timings
        a.total_business_seconds_used_to_fulfill_frt_by_agent,
        a.total_business_seconds_used_to_fulfill_nrt_by_agent,
        a.total_business_seconds_used_to_fulfill_rt_by_agent,
        a.total_business_seconds_used_to_fulfill_tpt_by_agent,
        a.total_business_seconds_used_to_fulfill_trt_by_agent,
        a.total_business_seconds_used_to_fulfill_speed_of_answer_by_agent,

        -- b. SLA breaches and fulfillments
        -- these are instances where a metric with an SLA is fulfilled by the agent
        a.first_reply_time_sla_fulfilled_count_by_agent,
        a.next_reply_time_sla_fulfilled_count_by_agent,
        a.requester_wait_time_sla_fulfilled_count_by_agent,
        a.resolution_time_sla_fulfilled_count_by_agent,

        -- these are instances where the agent is assigned at the time that a metric breached
        a.first_reply_breach_count_by_agent,
        a.next_reply_breach_count_by_agent,
        a.first_reply_breach_count_by_agent + a.next_reply_breach_count_by_agent as reply_time_breach_count_by_agent,
        a.requester_wait_time_breach_count_by_agent,
        a.resolution_time_breach_count_by_agent,
        a.periodic_update_time_breach_count_by_agent,

        -- when the metric is fulfilled by the agent, but they also breached it (so they fulfilled it too late)
        a.first_reply_time_sla_breached_fulfillment_count_by_agent,
        a.next_reply_time_sla_breached_fulfillment_count_by_agent,
        a.requester_wait_time_sla_breached_fulfillment_count_by_agent,
        a.resolution_time_sla_breached_fulfillment_count_by_agent,

        -- these are all instances where the agent had the OPPORTUNITY to fulfill an SLA.
        -- for full calculation see here https://docs.google.com/document/d/1X3rImG-q_hiyuvmSsWUqLdwm9UBNhhgAHG1a4paeHRA/edit?tab=t.0#heading=h.j92llbl3784q
        a.first_reply_time_sla_not_breached_fulfillment_count_by_agent + a.first_reply_breach_count_by_agent as first_reply_time_instances_by_agent,
        a.next_reply_time_sla_not_breached_fulfillment_count_by_agent + a.next_reply_breach_count_by_agent as next_reply_time_instances_by_agent,
        a.requester_wait_time_sla_not_breached_fulfillment_count_by_agent
        + a.requester_wait_time_breach_count_by_agent as requester_wait_time_instances_by_agent,
        a.resolution_time_sla_not_breached_fulfillment_count_by_agent + a.resolution_time_breach_count_by_agent as resolution_time_instances_by_agent,
        a.periodic_update_time_sla_not_breached_fulfillment_count_by_agent
        + a.periodic_update_time_breach_count_by_agent as periodic_update_time_instances_by_agent,
        first_reply_time_instances_by_agent + next_reply_time_instances_by_agent as reply_time_instances_by_agent,

        -- these are metrics instances that are fulfilled by the agent (ie they are assigned at the time of fulfillment)
        -- they do not necessarily have an SLA
        a.first_reply_time_fulfilled_instances_by_agent as first_reply_time_fulfilled_metric_instances_by_agent,
        a.next_reply_time_fulfilled_instances_by_agent as next_reply_time_fulfilled_metric_instances_by_agent,
        a.reply_time_fulfilled_instances_by_agent as reply_time_fulfilled_metric_instances_by_agent,
        a.requester_wait_time_fulfilled_instances_by_agent as requester_wait_time_fulfilled_metric_instances_by_agent,
        a.resolution_time_fulfilled_instances_by_agent as resolution_time_fulfilled_metric_instances_by_agent,
        a.speed_of_answer_fulfilled_instances_by_agent as speed_of_answer_fulfilled_metric_instances_by_agent,

        -- c.changes on ticket
        a.times_solved_by_agent,
        a.times_assigned_to_agent,
        a.times_handled_by_agent,
        a.productivity_actions_by_agent,

        -- d. Comment count
        a.public_comment_count_by_agent,
        a.internal_comment_count_by_agent,

        -- e. CSAT and QA
        a.ticket_csat_score_for_agent,
        a.ticket_aisat_score_for_agent,
        a.agent_qa_score,

        -- f. escalations
        a.escalations_to_zd_by_agent,
        a.escalations_to_jira_by_agent,
        a.escalations_to_zd_by_agent + a.escalations_to_jira_by_agent as escalations_by_agent,
        a.incorrect_escalations_to_zd_by_agent,
        a.incorrect_escalations_to_jira_by_agent,
        a.incorrect_escalations_to_zd_by_agent + a.incorrect_escalations_to_jira_by_agent as incorrect_escalations_by_agent,

        -- g. internal help
        a.ih_requests_by_agent,
        a.assistance_ih_requests_by_agent,
        a.reassignment_ih_requests_by_agent,

        -- Booleans
        a.was_first_solved_by_agent,
        a.was_finally_solved_by_agent,
        a.was_first_escalated_by_agent,
        (a.ticket_csat_score_for_agent is not null) as has_csat,
        (a.ticket_aisat_score_for_agent is not null) as has_aisat,
        a.has_qa,
        a.is_qa_passed,
        (a.ticket_csat_score_for_agent >= 4) as has_positive_csat,
        (a.ticket_csat_score_for_agent = 3) as has_neutral_csat,
        (a.ticket_csat_score_for_agent <= 2) as has_negative_csat,
        (a.ticket_aisat_score_for_agent >= 4) as has_positive_aisat,
        (a.ticket_aisat_score_for_agent = 3) as has_neutral_aisat,
        (a.ticket_aisat_score_for_agent <= 2) as has_negative_aisat,
        a.is_agent_assigned


    from
        int_agent_tickets_daily_activity as a

        left join int_users as u
            on a.agent_user_id = u.user_id
)

select *
from final
