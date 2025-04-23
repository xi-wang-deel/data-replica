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
        a.unique_key,
        a.deel_user_id,
        a.zendesk_user_id,
        a.jira_user_id,

        -- Strings
        a.deel_work_email,
        a.manager_deel_work_email,
        a.agent_name,
        a.agent_department,
        a.agent_team,
        a.agent_job_title,
        case -- this logic is replicated in fact_ops_headcount_support_rate, ideally we move it upstream to feed into both
            when d.department_tier_3 = 'FinTech Operations'
                then coalesce(nullif(d.department_tier_4, ''), 'FinTech Other')
            when d.department_tier_2 in ('Customer Operations', 'Operations')
                then nullif(d.department_tier_3, '')
            when d.department_tier_2 in ('Safeguard Global', 'Safeguard Pay')
                then 'Payroll Operations'
            else nullif(d.department_tier_2, '')
        end as ops_formatted_department,

        -- Numerics
        a.zd_tickets_assigned,
        a.zd_tickets_handled,
        a.zd_tickets_finally_solved,
        a.zd_tickets_with_csat,
        a.zd_tickets_with_positive_csat,
        a.zd_tickets_with_neutral_csat,
        a.zd_tickets_with_negative_csat,
        a.zd_tickets_with_aisat,
        a.zd_tickets_with_positive_aisat,
        a.zd_tickets_with_neutral_aisat,
        a.zd_tickets_with_negative_aisat,
        a.zd_tickets_with_qa,
        a.zd_tickets_with_passed_qa,
        a.zd_handlings,
        a.zd_csat_total,
        a.zd_avg_csat_score,
        a.zd_aisat_total,
        a.zd_avg_aisat_score,
        a.zd_qa_score_total,
        a.zd_avg_qa_score,
        sum(a.zd_csat_total) over (partition by a.zendesk_user_id order by a.reporting_date rows between 27 preceding and current row)
        / sum(a.zd_tickets_with_csat) over (partition by a.zendesk_user_id order by a.reporting_date rows between 27 preceding and current row)
            as zd_avg_csat_score_sma28,
        sum(a.zd_aisat_total) over (partition by a.zendesk_user_id order by a.reporting_date rows between 27 preceding and current row)
        / sum(a.zd_tickets_with_aisat) over (partition by a.zendesk_user_id order by a.reporting_date rows between 27 preceding and current row)
            as zd_avg_aisat_score_sma28,
        a.zd_total_business_seconds_used_to_fulfill_frt,
        a.zd_total_business_seconds_used_to_fulfill_nrt,
        a.zd_total_business_seconds_used_to_fulfill_tpt,
        a.zd_total_business_seconds_used_to_fulfill_trt,
        a.zd_first_reply_time_breaches as zd_frt_breaches,
        a.zd_next_reply_time_breaches as zd_nrt_breaches,
        a.zd_requester_wait_time_breaches as zd_tpt_breaches,
        a.zd_resolution_time_breaches as zd_trt_breaches,
        a.zd_first_reply_time_breached_fulfillments as zd_frt_breached_fulfillments,
        a.zd_next_reply_time_breached_fulfillments as zd_nrt_breached_fulfillments,
        a.zd_requester_wait_time_breached_fulfillments as zd_tpt_breached_fulfillments,
        a.zd_resolution_time_breached_fulfillments as zd_trt_breached_fulfillments,
        a.zd_first_reply_time_fulfillments as zd_frt_fulfillments,
        a.zd_next_reply_time_fulfillments as zd_nrt_fulfillments,
        a.zd_requester_wait_time_fulfillments as zd_tpt_fulfillments,
        a.zd_resolution_time_fulfillments as zd_trt_fulfillments,
        a.zd_tickets_with_frt_still_unreplied_at_least_24_hours_after_breach,
        a.zd_tickets_with_nrt_still_unreplied_at_least_24_hours_after_breach,
        a.zd_tickets_with_tpt_still_unsolved_at_least_24_hours_after_breach,
        a.zd_tickets_with_frt_still_unreplied,
        a.zd_tickets_with_nrt_still_unreplied,
        a.zd_tickets_with_tpt_still_unsolved,
        a.zd_tickets_with_frt_breach,
        a.zd_tickets_with_nrt_breach,
        a.zd_tickets_with_trt_breach,
        a.zd_tickets_with_tpt_breach,
        a.zd_public_comments,
        a.zd_internal_comments,
        a.zd_escalations_to_zd,
        a.zd_escalations_to_jira,
        a.zd_incorrect_escalations_to_zd,
        a.zd_incorrect_escalations_to_jira,
        a.jira_issues_assigned,
        a.jira_issues_finally_resolved,
        a.jira_handlings,
        a.jira_issues_handled,
        a.jira_issues_with_csat,
        a.jira_issues_with_positive_csat,
        a.jira_issues_with_neutral_csat,
        a.jira_issues_with_negative_csat,
        a.jira_csat_total,
        a.jira_avg_csat_score,
        sum(a.jira_csat_total) over (partition by a.jira_user_id order by a.reporting_date rows between 27 preceding and current row)
        / sum(a.jira_issues_with_csat) over (partition by a.jira_user_id order by a.reporting_date rows between 27 preceding and current row)
            as jira_avg_csat_score_sma28,


        -- Dates
        a.reporting_date,

        -- Booleans
        a.is_agent_active

    from
        {{ ref('int_core_ops_agent_daily_activity') }} as a

        left join {{ ref('dim_deelers_categorization') }} as d
            on a.hris_profile_id = d.hris_profile_id

    where startswith(a.agent_department, 'COGS') -- filter for operations team members
)

select *
from final
