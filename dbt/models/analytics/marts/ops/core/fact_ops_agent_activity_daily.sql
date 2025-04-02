-- fact_ops_agent_activity_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        unique_key,
        deel_user_id,
        zendesk_user_id,
        jira_user_id,

        -- Strings
        deel_work_email,
        manager_deel_work_email,
        agent_name,
        agent_department,
        agent_team,
        agent_job_title,

        -- Numerics
        zd_tickets_assigned,
        zd_tickets_handled,
        zd_tickets_finally_solved,
        zd_tickets_with_csat,
        zd_tickets_with_positive_csat,
        zd_tickets_with_neutral_csat,
        zd_tickets_with_negative_csat,
        zd_tickets_with_qa,
        zd_tickets_with_passed_qa,
        zd_handlings,
        zd_csat_total,
        zd_avg_csat_score,
        zd_qa_score_total,
        zd_avg_qa_score,
        sum(zd_csat_total) over (partition by zendesk_user_id order by reporting_date rows between 27 preceding and current row)
        / sum(zd_tickets_with_csat) over (partition by zendesk_user_id order by reporting_date rows between 27 preceding and current row)
            as zd_avg_csat_score_sma28,
        zd_total_business_seconds_used_to_fulfill_frt,
        zd_total_business_seconds_used_to_fulfill_nrt,
        zd_total_business_seconds_used_to_fulfill_tpt,
        zd_total_business_seconds_used_to_fulfill_trt,
        zd_first_reply_time_breaches as zd_frt_breaches,
        zd_next_reply_time_breaches as zd_nrt_breaches,
        zd_requester_wait_time_breaches as zd_tpt_breaches,
        zd_resolution_time_breaches as zd_trt_breaches,
        zd_first_reply_time_breached_fulfillments as zd_frt_breached_fulfillments,
        zd_next_reply_time_breached_fulfillments as zd_nrt_breached_fulfillments,
        zd_requester_wait_time_breached_fulfillments as zd_tpt_breached_fulfillments,
        zd_resolution_time_breached_fulfillments as zd_trt_breached_fulfillments,
        zd_first_reply_time_fulfillments as zd_frt_fulfillments,
        zd_next_reply_time_fulfillments as zd_nrt_fulfillments,
        zd_requester_wait_time_fulfillments as zd_tpt_fulfillments,
        zd_resolution_time_fulfillments as zd_trt_fulfillments,
        zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach,
        zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach,
        zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach,
        zd_tickets_with_frt_still_unreplied,
        zd_tickets_with_nrt_still_unreplied,
        zd_tickets_with_tpt_still_unsolved,
        zd_tickets_with_frt_breach,
        zd_tickets_with_nrt_breach,
        zd_tickets_with_trt_breach,
        zd_tickets_with_tpt_breach,
        zd_public_comments,
        zd_internal_comments,
        zd_escalations_to_zd,
        zd_escalations_to_jira,
        zd_incorrect_escalations_to_zd,
        zd_incorrect_escalations_to_jira,
        jira_issues_assigned,
        jira_issues_finally_resolved,
        jira_handlings,
        jira_issues_handled,
        jira_issues_with_csat,
        jira_issues_with_positive_csat,
        jira_issues_with_neutral_csat,
        jira_issues_with_negative_csat,
        jira_csat_total,
        jira_avg_csat_score,
        sum(jira_csat_total) over (partition by jira_user_id order by reporting_date rows between 27 preceding and current row)
        / sum(jira_issues_with_csat) over (partition by jira_user_id order by reporting_date rows between 27 preceding and current row)
            as jira_avg_csat_score_sma28,


        -- Dates
        reporting_date,

        -- Booleans
        is_agent_active

    from {{ ref('int_core_ops_agent_daily_activity') }}

    where startswith(agent_department, 'COGS') -- filter for operations team members
)

select *
from final
