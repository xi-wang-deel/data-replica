-- int_core_ops_agent_daily_activity.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

/*
 Import CTEs below
 - int_zendesk_support_deel__agent_tickets_daily_activity to get the zendesk agent activity
 - int_jira_deel__agent_issues_daily_activity to get the Jira agent activity
 */
with

date_spine as (
    select date
    from {{ ref('int_date') }}
    where date <= current_date
),

deel_employees as (
    select
        deel_user_id,
        zendesk_user_id::string as zendesk_user_id,
        jira_user_id::string as jira_user_id,
        hris_profile_id,
        deel_work_email,
        name,
        job_title,
        department,
        team,
        manager_deel_work_email,
        coalesce(end_date, current_date) as contract_end_date
    from {{ ref('int_deel_employees') }}
),

zendesk_agent_tickets_daily as (
    select *
    from {{ ref('int_zendesk_support_deel__agent_tickets_daily_activity') }}
),

jira_agent_issues_daily as (
    select *
    from {{ ref('int_jira_deel__agent_issues_daily_activity') }}
),

/*
 Aggregate CTES
    The CTEs below aggregate the object x agent x day data from Jira and Zendesk to an agent x day level
 */

daily_agent_zendesk_events as (
/*
    CTE to aggregate zendesk ticket events on an "agent_user_id" level
    */
    select
        agent_user_id,
        d_date as date,
        count(distinct ticket_id) as tickets_touched,
        count(distinct case when times_assigned_to_agent > 0 then ticket_id end) as tickets_assigned,
        count(distinct case when times_handled_by_agent > 0 then ticket_id end) as tickets_handled,
        count(distinct case when was_finally_solved_by_agent = true then ticket_id end) as tickets_finally_solved,
        count(distinct case when ticket_csat_score_for_agent is not null then ticket_id end) as tickets_with_csat,
        count(distinct case when ticket_csat_score_for_agent >= 4 then ticket_id end) as tickets_with_positive_csat,
        count(distinct case when ticket_csat_score_for_agent = 3 then ticket_id end) as tickets_with_neutral_csat,
        count(distinct case when ticket_csat_score_for_agent <= 2 then ticket_id end) as tickets_with_negative_csat,
        count(distinct case when ticket_aisat_score_for_agent is not null then ticket_id end) as tickets_with_aisat,
        count(distinct case when ticket_aisat_score_for_agent >= 4 then ticket_id end) as tickets_with_positive_aisat,
        count(distinct case when ticket_aisat_score_for_agent = 3 then ticket_id end) as tickets_with_neutral_aisat,
        count(distinct case when ticket_aisat_score_for_agent <= 2 then ticket_id end) as tickets_with_negative_aisat,
        count(distinct case when has_qa then ticket_id end) as tickets_with_qa,
        count(distinct case when is_qa_passed then ticket_id end) as tickets_with_passed_qa,
        sum(times_handled_by_agent) as handlings,
        sum(ticket_csat_score_for_agent) as csat_total,
        sum(ticket_aisat_score_for_agent) as aisat_total,
        sum(agent_qa_score) as qa_score_total,
        csat_total / nullif(tickets_with_csat, 0) as avg_csat_score,
        aisat_total / nullif(tickets_with_aisat, 0) as avg_aisat_score,
        qa_score_total / nullif(tickets_with_qa, 0) as avg_qa_score,
        sum(first_reply_breach_count_by_agent) as first_reply_time_breaches,
        sum(next_reply_breach_count_by_agent) as next_reply_time_breaches,
        sum(requester_wait_time_breach_count_by_agent) as requester_wait_time_breaches,
        sum(resolution_time_breach_count_by_agent) as resolution_time_breaches,
        sum(first_reply_time_sla_breached_fulfillment_count_by_agent) as first_reply_time_breached_fulfillments,
        sum(next_reply_time_sla_breached_fulfillment_count_by_agent) as next_reply_time_breached_fulfillments,
        sum(requester_wait_time_sla_breached_fulfillment_count_by_agent) as requester_wait_time_breached_fulfillments,
        sum(resolution_time_sla_breached_fulfillment_count_by_agent) as resolution_time_breached_fulfillments,
        sum(first_reply_time_sla_fulfilled_count_by_agent) as first_reply_time_fulfillments,
        sum(next_reply_time_sla_fulfilled_count_by_agent) as next_reply_time_fulfillments,
        sum(requester_wait_time_sla_fulfilled_count_by_agent) as requester_wait_time_fulfillments,
        sum(resolution_time_sla_fulfilled_count_by_agent) as resolution_time_fulfillments,
        sum(first_reply_time_fulfilled_instances_by_agent) as first_reply_time_fulfilled_instances,
        sum(next_reply_time_fulfilled_instances_by_agent) as next_reply_time_fulfilled_instances,
        sum(reply_time_fulfilled_instances_by_agent) as reply_time_fulfilled_instances,
        sum(requester_wait_time_fulfilled_instances_by_agent) as requester_wait_time_fulfilled_instances,
        sum(resolution_time_fulfilled_instances_by_agent) as resolution_time_fulfilled_instances,
        sum(speed_of_answer_fulfilled_instances_by_agent) as speed_of_answer_fulfilled_instances,
        count(distinct case when first_reply_breach_count_by_agent > 0 then ticket_id end) as tickets_with_frt_breach,
        count(distinct case when next_reply_breach_count_by_agent > 0 then ticket_id end) as tickets_with_nrt_breach,
        count(distinct case when requester_wait_time_breach_count_by_agent > 0 then ticket_id end) as tickets_with_tpt_breach,
        count(distinct case when resolution_time_breach_count_by_agent > 0 then ticket_id end) as tickets_with_trt_breach,
        sum(total_business_seconds_used_to_fulfill_frt_by_agent) as total_business_seconds_used_to_fulfill_frt,
        sum(total_business_seconds_used_to_fulfill_nrt_by_agent) as total_business_seconds_used_to_fulfill_nrt,
        sum(total_business_seconds_used_to_fulfill_tpt_by_agent) as total_business_seconds_used_to_fulfill_tpt,
        sum(total_business_seconds_used_to_fulfill_trt_by_agent) as total_business_seconds_used_to_fulfill_trt,
        sum(total_business_seconds_used_to_fulfill_rt_by_agent) as total_business_seconds_used_to_fulfill_rt,
        sum(total_business_seconds_used_to_fulfill_speed_of_answer_by_agent) as total_business_seconds_used_to_fulfill_speed_of_answer,
        sum(public_comment_count_by_agent) as public_comments,
        sum(internal_comment_count_by_agent) as internal_comments,
        sum(escalations_to_zd_by_agent) as escalations_to_zd,
        sum(escalations_to_jira_by_agent) as escalations_to_jira,
        sum(incorrect_escalations_to_zd_by_agent) as incorrect_escalations_to_zd,
        sum(incorrect_escalations_to_jira_by_agent) as incorrect_escalations_to_jira

    from zendesk_agent_tickets_daily
    where agent_user_id != 'no_user_attributed'
    group by all
),

daily_assigned_zendesk_events as (
/*
    CTE to aggregate zendesk ticket levels that are linked to the EOD assigned user
    TO DO: these will eventually be merged with the agent_user_id but this requires more fiddly work and creating a tickets daily SCD model
    */
    select
        eod_assigned_agent_id,
        d_date as date,
        count(distinct case when days_since_frt_first_breached_and_still_unreplied > 0 then ticket_id end)
            as tickets_with_frt_still_unreplied_at_least_24_hours_after_breach,
        count(distinct case when days_since_nrt_first_breached_and_still_unreplied > 0 then ticket_id end)
            as tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach,
        count(distinct case when days_since_tpt_first_breached_and_still_unsolved > 0 then ticket_id end)
            as tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach

    from zendesk_agent_tickets_daily
    where eod_assigned_agent_id is not null
    group by all
),

daily_agent_jira_events as (
    select
        agent_user_id,
        d_date as date,
        count(distinct issue_id) as issues_touched,
        count(distinct case when times_assigned_to_agent > 0 then issue_id end) as issues_assigned,
        count(distinct case when was_finally_resolved_by_agent = true then issue_id end) as issues_finally_resolved,
        count(distinct case when times_handled_by_agent > 0 then issue_id end) as issues_handled,
        sum(times_handled_by_agent) as handlings,
        sum(issue_csat_score_for_agent) as csat_total_score,
        count(distinct case when issue_csat_score_for_agent is not null then issue_id end) as issues_with_csat,
        count(distinct case when issue_csat_score_for_agent >= 4 then issue_id end) as issues_with_positive_csat,
        count(distinct case when issue_csat_score_for_agent = 3 then issue_id end) as issues_with_neutral_csat,
        count(distinct case when issue_csat_score_for_agent <= 2 then issue_id end) as issues_with_negative_csat,
        csat_total_score / nullif(issues_with_csat, 0) as avg_csat_score

    from jira_agent_issues_daily
    where agent_user_id != 'no_user_attributed'
    group by all
),

user_activity_ranges as ( -- join min and max activity dates from ZD and Jira for each user
    select
        daily_agent_zendesk_events.agent_user_id::string as zendesk_user_id,
        deel_employees.jira_user_id::string as jira_user_id,
        deel_employees.deel_user_id,
        deel_employees.hris_profile_id,
        deel_employees.deel_work_email,
        deel_employees.name,
        deel_employees.job_title,
        deel_employees.department,
        deel_employees.team,
        deel_employees.manager_deel_work_email,
        deel_employees.contract_end_date,
        min(daily_agent_zendesk_events.date)::date as start_date,
        max(daily_agent_zendesk_events.date)::date as end_date
    from
        daily_agent_zendesk_events
        left join deel_employees
            on daily_agent_zendesk_events.agent_user_id = deel_employees.zendesk_user_id
    group by all

    union distinct

    select
        deel_employees.zendesk_user_id::string as zendesk_user_id,
        daily_agent_jira_events.agent_user_id::string as jira_user_id,
        deel_employees.deel_user_id,
        deel_employees.hris_profile_id,
        deel_employees.deel_work_email,
        deel_employees.name,
        deel_employees.job_title,
        deel_employees.department,
        deel_employees.team,
        deel_employees.manager_deel_work_email,
        deel_employees.contract_end_date,
        min(daily_agent_jira_events.date)::date as start_date,
        max(daily_agent_jira_events.date)::date as end_date
    from
        daily_agent_jira_events
        left join deel_employees
            on daily_agent_jira_events.agent_user_id = deel_employees.jira_user_id
    group by all

    union distinct

    select
        daily_assigned_zendesk_events.eod_assigned_agent_id::string as zendesk_user_id,
        deel_employees.jira_user_id::string as jira_user_id,
        deel_employees.deel_user_id,
        deel_employees.hris_profile_id,
        deel_employees.deel_work_email,
        deel_employees.name,
        deel_employees.job_title,
        deel_employees.department,
        deel_employees.team,
        deel_employees.manager_deel_work_email,
        deel_employees.contract_end_date,
        min(daily_assigned_zendesk_events.date)::date as start_date,
        max(daily_assigned_zendesk_events.date)::date as end_date
    from
        daily_assigned_zendesk_events
        left join deel_employees
            on daily_assigned_zendesk_events.eod_assigned_agent_id = deel_employees.zendesk_user_id
    group by all
),

combined_user_ranges as ( -- gets the ultimate max and min activity dates per user across both tools
    select
        zendesk_user_id,
        jira_user_id,
        deel_user_id,
        hris_profile_id,
        deel_work_email,
        name,
        job_title,
        department,
        team,
        manager_deel_work_email,
        contract_end_date,
        min(start_date)::date as start_date,
        min(end_date)::date as end_date
    from user_activity_ranges
    group by all
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['date_spine.date', 'u.deel_user_id', 'u.zendesk_user_id', 'u.jira_user_id']) }} as unique_key,
        u.deel_user_id,
        u.zendesk_user_id,
        u.jira_user_id,
        u.hris_profile_id,

        -- Strings
        u.deel_work_email,
        u.name as agent_name,
        u.department as agent_department, -- these columns could be removed from this model and referenced instead by a joined "Deel employees" model
        u.team as agent_team,
        u.manager_deel_work_email,
        u.job_title as agent_job_title,

        -- Numerics
        coalesce(z.tickets_touched, 0) as zd_tickets_touched,
        coalesce(z.tickets_assigned, 0) as zd_tickets_assigned,
        coalesce(z.tickets_handled, 0) as zd_tickets_handled,
        coalesce(z.tickets_finally_solved, 0) as zd_tickets_finally_solved,
        coalesce(z.tickets_with_csat, 0) as zd_tickets_with_csat,
        coalesce(z.tickets_with_positive_csat, 0) as zd_tickets_with_positive_csat,
        coalesce(z.tickets_with_neutral_csat, 0) as zd_tickets_with_neutral_csat,
        coalesce(z.tickets_with_negative_csat, 0) as zd_tickets_with_negative_csat,
        coalesce(z.tickets_with_aisat, 0) as zd_tickets_with_aisat,
        coalesce(z.tickets_with_positive_aisat, 0) as zd_tickets_with_positive_aisat,
        coalesce(z.tickets_with_neutral_aisat, 0) as zd_tickets_with_neutral_aisat,
        coalesce(z.tickets_with_negative_aisat, 0) as zd_tickets_with_negative_aisat,
        coalesce(z.tickets_with_qa, 0) as zd_tickets_with_qa,
        coalesce(z.tickets_with_passed_qa, 0) as zd_tickets_with_passed_qa,
        coalesce(z.handlings, 0) as zd_handlings,
        z.csat_total as zd_csat_total,
        z.avg_csat_score as zd_avg_csat_score,
        z.aisat_total as zd_aisat_total,
        z.avg_aisat_score as zd_avg_aisat_score,
        z.qa_score_total as zd_qa_score_total,
        z.avg_qa_score as zd_avg_qa_score,
        z.total_business_seconds_used_to_fulfill_frt as zd_total_business_seconds_used_to_fulfill_frt,
        z.total_business_seconds_used_to_fulfill_nrt as zd_total_business_seconds_used_to_fulfill_nrt,
        z.total_business_seconds_used_to_fulfill_tpt as zd_total_business_seconds_used_to_fulfill_tpt,
        z.total_business_seconds_used_to_fulfill_trt as zd_total_business_seconds_used_to_fulfill_trt,
        z.total_business_seconds_used_to_fulfill_rt as zd_total_business_seconds_used_to_fulfill_rt,
        z.total_business_seconds_used_to_fulfill_speed_of_answer as zd_total_business_seconds_used_to_fulfill_speed_of_answer,
        coalesce(z.first_reply_time_breaches, 0) as zd_first_reply_time_breaches,
        coalesce(z.next_reply_time_breaches, 0) as zd_next_reply_time_breaches,
        coalesce(z.requester_wait_time_breaches, 0) as zd_requester_wait_time_breaches,
        coalesce(z.resolution_time_breaches, 0) as zd_resolution_time_breaches,
        coalesce(z.first_reply_time_breached_fulfillments, 0) as zd_first_reply_time_breached_fulfillments,
        coalesce(z.next_reply_time_breached_fulfillments, 0) as zd_next_reply_time_breached_fulfillments,
        coalesce(z.requester_wait_time_breached_fulfillments, 0) as zd_requester_wait_time_breached_fulfillments,
        coalesce(z.resolution_time_breached_fulfillments, 0) as zd_resolution_time_breached_fulfillments,
        coalesce(z.first_reply_time_fulfillments, 0) as zd_first_reply_time_fulfillments,
        coalesce(z.next_reply_time_fulfillments, 0) as zd_next_reply_time_fulfillments,
        coalesce(z.requester_wait_time_fulfillments, 0) as zd_requester_wait_time_fulfillments,
        coalesce(z.resolution_time_fulfillments, 0) as zd_resolution_time_fulfillments,
        coalesce(z.first_reply_time_fulfilled_instances, 0) as zd_first_reply_time_instances,
        coalesce(z.next_reply_time_fulfilled_instances, 0) as zd_next_reply_time_instances,
        coalesce(z.reply_time_fulfilled_instances, 0) as zd_reply_time_instances,
        coalesce(z.requester_wait_time_fulfilled_instances, 0) as zd_requester_wait_time_instances,
        coalesce(z.resolution_time_fulfilled_instances, 0) as zd_resolution_time_instances,
        coalesce(z.speed_of_answer_fulfilled_instances, 0) as zd_speed_of_answer_instances,
        coalesce(z.tickets_with_frt_breach, 0) as zd_tickets_with_frt_breach,
        coalesce(z.tickets_with_nrt_breach, 0) as zd_tickets_with_nrt_breach,
        coalesce(z.tickets_with_tpt_breach, 0) as zd_tickets_with_tpt_breach,
        coalesce(z.tickets_with_trt_breach, 0) as zd_tickets_with_trt_breach,
        coalesce(z_eod_assigned.tickets_with_frt_still_unreplied_at_least_24_hours_after_breach, 0)
            as zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach,
        coalesce(z_eod_assigned.tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach, 0)
            as zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach,
        coalesce(z_eod_assigned.tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach, 0)
            as zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach,
        zd_tickets_with_frt_breach + zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach
            as zd_tickets_with_frt_still_unreplied,
        zd_tickets_with_nrt_breach + zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach
            as zd_tickets_with_nrt_still_unreplied,
        zd_tickets_with_tpt_breach + zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach
            as zd_tickets_with_tpt_still_unsolved,
        z.public_comments as zd_public_comments,
        z.internal_comments as zd_internal_comments,
        coalesce(z.escalations_to_zd, 0) as zd_escalations_to_zd,
        coalesce(z.escalations_to_jira, 0) as zd_escalations_to_jira,
        coalesce(z.incorrect_escalations_to_zd, 0) as zd_incorrect_escalations_to_zd,
        coalesce(z.incorrect_escalations_to_jira, 0) as zd_incorrect_escalations_to_jira,

        coalesce(j.issues_touched, 0) as jira_issues_touched,
        coalesce(j.issues_assigned, 0) as jira_issues_assigned,
        coalesce(j.issues_finally_resolved, 0) as jira_issues_finally_resolved,
        coalesce(j.handlings, 0) as jira_handlings,
        coalesce(j.issues_handled, 0) as jira_issues_handled,
        coalesce(j.issues_with_csat, 0) as jira_issues_with_csat,
        coalesce(j.issues_with_positive_csat, 0) as jira_issues_with_positive_csat,
        coalesce(j.issues_with_neutral_csat, 0) as jira_issues_with_neutral_csat,
        coalesce(j.issues_with_negative_csat, 0) as jira_issues_with_negative_csat,
        j.csat_total_score as jira_csat_total,
        j.avg_csat_score as jira_avg_csat_score,

        -- Dates
        date_spine.date as reporting_date,

        -- Booleans
        u.contract_end_date > date_spine.date as is_agent_active


    from
        date_spine

        inner join combined_user_ranges as u
            on date_spine.date between u.start_date and u.end_date

        left join daily_agent_zendesk_events as z
            on
                date_spine.date = z.date
                and u.zendesk_user_id = z.agent_user_id

        left join daily_agent_jira_events as j
            on
                date_spine.date = j.date
                and u.jira_user_id = j.agent_user_id
        -- join below to be removed with refactoring later on
        left join daily_assigned_zendesk_events as z_eod_assigned
            on
                date_spine.date = z_eod_assigned.date
                and u.zendesk_user_id = z_eod_assigned.eod_assigned_agent_id
)

select *
from final
