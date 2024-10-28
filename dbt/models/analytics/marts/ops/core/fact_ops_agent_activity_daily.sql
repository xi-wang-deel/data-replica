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
        agent_name,
        agent_department,
        agent_team,
        agent_job_title,

        -- Numerics
        zd_tickets_assigned,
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
        zd_first_reply_time_breaches as zd_frt_breaches,
        zd_next_reply_time_breaches as zd_nrt_breaches,
        zd_requester_wait_time_breaches as zd_tpt_breaches,
        zd_resolution_time_breaches as zd_trt_breaches,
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
        jira_issues_assigned,
        jira_issues_finally_resolved,
        jira_handlings,

        -- Dates
        reporting_date,

        -- Booleans
        is_agent_active

    from {{ ref('int_core_ops_agent_daily_activity') }}

    where startswith(agent_department, 'COGS') -- filter for operations team members
)

select *
from final
