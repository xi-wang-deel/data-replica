-- int_ops_p4p_individual_metrics.sql
{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

{# 
This model contains one row for employee and month, calculating multiple performance KPIs across tools. 
These calculations will be available to be used toghether with the KPI configurations in order to generate the scores.

These metrics will be pivoted in a downstream model, so they are all casted to float in order to make the formatting compatible.
#}

with

agent_daily_activity as (
    select * from {{ ref('int_core_ops_agent_daily_activity') }}
),

zendesk_tickets as (
    select * from {{ ref('int_zendesk_support_deel__tickets') }}
),

zendesk_daily as (
    select * from {{ ref('int_zendesk_support_deel__agent_tickets_daily_activity') }}
),

zendesk_users as (
    select * from {{ ref('int_zendesk_support_deel__users') }}
),

jira_users as (
    select * from {{ ref('stg_jira_deel__user') }}
),

jira_daily_activity as (
    select * from {{ ref('int_jira_deel__agent_issues_daily_activity') }}
),

jira_slas as (
    select * from {{ ref('int_jira_deel__slas') }}
),

intryc_evaluations as (
    select * from {{ ref('int_intryc_evaluations') }}
),

workbench_tasks as (
    select * from {{ ref('int_ops_workbench_tasks') }}
),

calcom_calls as (
    select * from {{ ref('int_calcom_bookings') }}
),

daily_activity as (
    select
        deel_work_email as employee_email,
        date_trunc('month', reporting_date) as reporting_month,
        -- Actions
        cast(sum(zd_tickets_assigned) as float) as zd_n_times_assigned,
        cast(sum(zd_tickets_handled) as float) as zd_n_times_handled,
        cast(sum(zd_tickets_finally_solved) as float) as zd_n_times_solved,
        cast(sum(zd_escalations_to_jira + zd_escalations_to_zd) as float) as zd_n_times_escalated,
        cast(sum(zd_incorrect_escalations_to_zd + zd_incorrect_escalations_to_jira) as float) as zd_n_times_incorrectly_escalated,

        -- AISAT and CSAT
        cast(sum(zd_aisat_total) / nullif(sum(zd_tickets_with_aisat), 0) as float) as zd_avg_aisat,
        cast(sum(zd_csat_total) / nullif(sum(zd_tickets_with_csat), 0) as float) as zd_avg_csat,
        cast(
            (coalesce(sum(zd_aisat_total), 0) + coalesce(sum(zd_csat_total), 0))
            / nullif(coalesce(sum(zd_tickets_with_aisat), 0) + coalesce(sum(zd_tickets_with_csat), 0), 0) as float
        ) as zd_avg_aicsat,

        -- SLA Metrics (minutes)
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_tpt)
                / nullif(sum(zd_requester_wait_time_instances), 0)
            )
            / 60.0 as float
        ) as zd_avg_tpt_minutes,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_frt)
                / nullif(sum(zd_first_reply_time_instances), 0)
            )
            / 60.0 as float
        ) as zd_avg_frt_minutes,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_nrt)
                / nullif(sum(zd_next_reply_time_instances), 0)
            )
            / 60.0 as float
        ) as zd_avg_nrt_minutes,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_rt)
                / nullif(sum(zd_reply_time_instances), 0)
            )
            / 60.0 as float
        ) as zd_avg_rt_minutes,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_speed_of_answer)
                / nullif(sum(zd_speed_of_answer_instances), 0)
            )
            / 60.0 as float
        ) as zd_avg_speed_of_answer_minutes,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_trt)
                / nullif(sum(zd_resolution_time_instances), 0)
            )
            / 60.0 as float
        ) as zd_avg_trt_minutes,

        -- SLA Metrics (hours)
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_tpt)
                / nullif(sum(zd_requester_wait_time_instances), 0)
            )
            / 3600.0 as float
        ) as zd_avg_tpt_hours,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_frt)
                / nullif(sum(zd_first_reply_time_instances), 0)
            )
            / 3600.0 as float
        ) as zd_avg_frt_hours,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_nrt)
                / nullif(sum(zd_next_reply_time_instances), 0)
            )
            / 3600.0 as float
        ) as zd_avg_nrt_hours,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_rt)
                / nullif(sum(zd_reply_time_instances), 0)
            )
            / 3600.0 as float
        ) as zd_avg_rt_hours,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_speed_of_answer)
                / nullif(sum(zd_speed_of_answer_instances), 0)
            )
            / 3600.0 as float
        ) as zd_avg_speed_of_answer_hours,
        cast(
            (
                sum(zd_total_business_seconds_used_to_fulfill_trt)
                / nullif(sum(zd_resolution_time_instances), 0)
            )
            / 3600.0 as float
        ) as zd_avg_trt_hours
    from agent_daily_activity
    where
        reporting_date::date >= '2025-07-01'
        and reporting_date::date < current_date()
    group by
        1, 2
),

zendesk_distinct_counts as (
    select
        -- Agent and Date Information
        agent.email as employee_email,
        date_trunc('month', zd.d_date) as reporting_month, -- Can be aggregated daily or monthly

        -- Distinct tickets
        cast(count(distinct case when zd.times_assigned_to_agent > 0 then zd.ticket_id end) as float) as zd_n_tickets_assigned,
        cast(count(distinct case when zd.times_handled_by_agent > 0 then zd.ticket_id end) as float) as zd_n_tickets_handled,
        cast(count(distinct case when zd.was_finally_solved_by_agent then zd.ticket_id end) as float) as zd_n_tickets_solved,
        cast(count(distinct case when zd.escalations_to_jira_by_agent + zd.escalations_to_zd_by_agent > 0 then zd.ticket_id end) as float)
            as zd_n_tickets_escalated,
        cast(
            count(distinct case
                when
                    zd.was_finally_solved_by_agent
                    and regexp_like(
                        tickets.all_tags_aggregated,
                        'call_suggested_done|scheduled_call|ai-call-transcript|escalated_to_phone_support|l1_voice_mail|instant_calcom_call'
                    )
                    then zd.ticket_id
            end) as float
        ) as zd_n_calls,

        -- Escalations and assistance
        cast(
            count(distinct case when zd.escalations_to_jira_by_agent + zd.escalations_to_zd_by_agent > 0 then zd.ticket_id end)
            / nullif(count(distinct case when zd.times_assigned_to_agent > 0 then zd.ticket_id end), 0) as float
        ) as zd_escalation_rate,
        cast(
            count(distinct case when zd.assistance_ih_requests_by_agent > 0 then zd.ticket_id end)
            / nullif(count(distinct case when zd.times_assigned_to_agent > 0 then zd.ticket_id end), 0) as float
        ) as zd_ih_assistance_rate,
        cast(
            sum(zd.incorrect_escalations_to_jira_by_agent + zd.incorrect_escalations_to_zd_by_agent)
            / nullif(sum(zd.escalations_to_jira_by_agent + zd.escalations_to_zd_by_agent), 0) as float
        ) as zd_incorrect_escalation_rate
    from
        zendesk_daily as zd
        left join
            zendesk_users as agent
            on zd.agent_user_id = agent.user_id
        left join
            zendesk_tickets as tickets
            on zd.ticket_id = tickets.ticket_id
    where
        zd.d_date::date >= '2025-07-01'
        and zd.d_date::date < current_date()
        and zd.agent_user_id != 'no_user_attributed'
    group by
        1, 2
),

jira_metrics as (
    select
        assigned_user.email as employee_email,
        date_trunc('month', jira_daily_activity.d_date) as reporting_month, -- Can be aggregated daily or monthly

        -- Distinct tickets
        cast(count(distinct case when jira_daily_activity.was_finally_resolved_by_agent then jira_daily_activity.issue_id end) as float)
            as jira_n_tickets_solved,

        -- SLA
        cast(
            sum(
                iff(
                    jira_slas.sla_name = 'Total Processing Time' and jira_daily_activity.was_finally_resolved_by_agent,
                    jira_slas.elapsed_time_business_hs_open,
                    0
                )
            )
            / nullif(count(distinct jira_slas.issue_id), 0)
            as float
        ) * 60 as jira_avg_tpt_minutes,
        cast(
            sum(
                iff(
                    jira_slas.sla_name = 'Total Processing Time' and jira_daily_activity.was_finally_resolved_by_agent,
                    jira_slas.elapsed_time_business_hs_open,
                    0
                )
            )
            / nullif(count(distinct jira_slas.issue_id), 0)
            as float)
            as jira_avg_tpt_hours

    from jira_daily_activity
        left join
            jira_slas
            on jira_daily_activity.issue_id = jira_slas.issue_id
        left join jira_users as assigned_user
            on jira_daily_activity.eod_assigned_agent_id = assigned_user.id
    where
        jira_daily_activity.d_date >= '2025-07-01'
        and jira_daily_activity.d_date < current_date()
    group by 1, 2
),

intryc_qa_score as (
    select
        reviewee_email as employee_email,
        date_trunc('month', completed_at) as reporting_month,
        avg(score) as intryc_qa_score,
        avg(case when coalesce(scorecard_name, 'AutoQA') not like '%AutoQA%' then score end) as intryc_qa_score_manual
    from
        intryc_evaluations
    where
        evaluation_status = 'COMPLETED'
        and completed_at >= '2025-07-01'
        and completed_at < current_date()
    group by
        1, 2
),

workbench as (
    select
        assignee_email as employee_email,
        cast(date_trunc('month', completed_at) as timestamp_ntz) as reporting_month,
        cast(count(distinct case when name like '%Payment Issue%' and status = 'CLOSED' then task_id end) as float)
            as workbench_n_tasks_fintech,
        cast(count(distinct case when status = 'CLOSED' then task_id end) as float) as workbench_n_tasks
    from workbench_tasks
    where
        completed_at >= '2025-07-01'
        and completed_at < current_date()
    group by
        1, 2
),

calcom as (
    select
        booking_host_email as employee_email,
        cast(date_trunc('month', started_at) as timestamp_ntz) as reporting_month,
        count(*) as calcom_n_calls
    from
        calcom_calls
    where
        started_at >= '2025-07-01'
        and started_at < current_date()
    group by 1, 2
),

-- Generate spine with all the employees and months using union distinct
all_keys as (
    select
        employee_email,
        reporting_month
    from daily_activity
    union distinct
    select
        employee_email,
        reporting_month
    from zendesk_distinct_counts
    union distinct
    select
        employee_email,
        reporting_month
    from jira_metrics
    union distinct
    select
        employee_email,
        reporting_month
    from intryc_qa_score
    union distinct
    select
        employee_email,
        reporting_month
    from workbench
    union distinct
    select
        employee_email,
        reporting_month
    from calcom
),

-- Starting from the spine, join all the metrics, generating one row for each employee and month
all_metrics_joined as (
    select
        a.employee_email as employee_email,
        a.reporting_month as reporting_month,
        da.* exclude (employee_email, reporting_month),
        zd.* exclude (employee_email, reporting_month),
        jira.* exclude (employee_email, reporting_month),
        wb.* exclude (employee_email, reporting_month),
        intryc.* exclude (employee_email, reporting_month),
        calcom.calcom_n_calls as calcom_n_calls,
        zd.zd_n_calls + calcom.calcom_n_calls as zd_calcom_calls,
        1 - zd.zd_ih_assistance_rate - (zd.zd_incorrect_escalation_rate * 2) - (zd.zd_escalation_rate * 0.5) as zd_independence_score
    from all_keys as a
        left join daily_activity as da
            on a.employee_email = da.employee_email and a.reporting_month = da.reporting_month
        left join zendesk_distinct_counts as zd
            on a.employee_email = zd.employee_email and a.reporting_month = zd.reporting_month
        left join jira_metrics as jira
            on a.employee_email = jira.employee_email and a.reporting_month = jira.reporting_month
        left join intryc_qa_score as intryc
            on a.employee_email = intryc.employee_email and a.reporting_month = intryc.reporting_month
        left join workbench as wb
            on a.employee_email = wb.employee_email and a.reporting_month = wb.reporting_month
        left join calcom as calcom
            on a.employee_email = calcom.employee_email and a.reporting_month = calcom.reporting_month
),

-- Add unique key
final as (
    select
        m.*,
        {{ dbt_utils.generate_surrogate_key(['m.employee_email', 'm.reporting_month']) }} as unique_key
    from
        all_metrics_joined as m
)

select * from final
