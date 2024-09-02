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
    from {{ ref('dim_date') }}
    where date <= current_date
),

deel_employees as (
    select
        deel_user_id,
        zendesk_user_id::string as zendesk_user_id,
        jira_user_id::string as jira_user_id,
        deel_work_email,
        name,
        job_title,
        department,
        team,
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
    select
        agent_user_id,
        d_date as date,
        count(distinct ticket_id) as tickets_touched,
        count(distinct case when times_assigned_to_agent > 0 then ticket_id end) as tickets_assigned,
        count(distinct case when was_finally_solved_by_agent = true then ticket_id end) as tickets_finally_solved,
        count(distinct case when ticket_csat_score_for_agent is not null then ticket_id end) as tickets_with_csat,
        count(distinct case when ticket_csat_score_for_agent >= 4 then ticket_id end) as tickets_with_positive_csat,
        count(distinct case when ticket_csat_score_for_agent = 3 then ticket_id end) as tickets_with_neutral_csat,
        count(distinct case when ticket_csat_score_for_agent <= 2 then ticket_id end) as tickets_with_negative_csat,
        count(distinct case when has_qa then ticket_id end) as tickets_with_qa,
        count(distinct case when is_qa_passed then ticket_id end) as tickets_with_passed_qa,
        sum(times_handled_by_agent) as handlings,
        sum(ticket_csat_score_for_agent) as csat_total,
        sum(agent_qa_score) as qa_score_total,
        csat_total / nullif(tickets_with_csat, 0) as avg_csat_score,
        qa_score_total / nullif(tickets_with_qa, 0) as avg_qa_score

    from zendesk_agent_tickets_daily
    where agent_user_id != 'no_user_attributed'
    group by all
),

daily_agent_jira_events as (
    select
        agent_user_id,
        d_date as date,
        count(distinct issue_id) as issues_touched,
        count(distinct case when times_assigned_to_agent > 0 then issue_id end) as issues_assigned,
        count(distinct case when was_finally_resolved_by_agent = true then issue_id end) as issues_finally_resolved,
        sum(times_handled_by_agent) as handlings

    from jira_agent_issues_daily
    where agent_user_id != 'no_user_attributed'
    group by all
),

user_activity_ranges as ( -- join min and max activity dates from ZD and Jira for each user
    select
        daily_agent_zendesk_events.agent_user_id::string as zendesk_user_id,
        deel_employees.jira_user_id::string as jira_user_id,
        deel_employees.deel_user_id,
        deel_employees.deel_work_email,
        deel_employees.name,
        deel_employees.job_title,
        deel_employees.department,
        deel_employees.team,
        deel_employees.contract_end_date,
        min(daily_agent_zendesk_events.date)::date as start_date,
        max(daily_agent_zendesk_events.date)::date as end_date
    from
        daily_agent_zendesk_events
        left join deel_employees
            on daily_agent_zendesk_events.agent_user_id = deel_employees.zendesk_user_id
    group by all

    union

    select
        deel_employees.zendesk_user_id::string as zendesk_user_id,
        daily_agent_jira_events.agent_user_id::string as jira_user_id,
        deel_employees.deel_user_id,
        deel_employees.deel_work_email,
        deel_employees.name,
        deel_employees.job_title,
        deel_employees.department,
        deel_employees.team,
        deel_employees.contract_end_date,
        min(daily_agent_jira_events.date)::date as start_date,
        max(daily_agent_jira_events.date)::date as end_date
    from
        daily_agent_jira_events
        left join deel_employees
            on daily_agent_jira_events.agent_user_id = deel_employees.jira_user_id
    group by all
),

combined_user_ranges as ( -- gets the ultimate max and min activity dates per user across both tools
    select
        zendesk_user_id,
        jira_user_id,
        deel_user_id,
        deel_work_email,
        name,
        job_title,
        department,
        team,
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

        -- Strings
        u.deel_work_email,
        u.name as agent_name,
        u.department as agent_department, -- these columns could be removed from this model and referenced instead by a joined "Deel employees" model
        u.team as agent_team,
        u.job_title as agent_job_title,

        -- Numerics
        coalesce(z.tickets_touched, 0) as zd_tickets_touched,
        coalesce(z.tickets_assigned, 0) as zd_tickets_assigned,
        coalesce(z.tickets_finally_solved, 0) as zd_tickets_finally_solved,
        coalesce(z.tickets_with_csat, 0) as zd_tickets_with_csat,
        coalesce(z.tickets_with_positive_csat, 0) as zd_tickets_with_positive_csat,
        coalesce(z.tickets_with_neutral_csat, 0) as zd_tickets_with_neutral_csat,
        coalesce(z.tickets_with_negative_csat, 0) as zd_tickets_with_negative_csat,
        coalesce(z.tickets_with_qa, 0) as zd_tickets_with_qa,
        coalesce(z.tickets_with_passed_qa, 0) as zd_tickets_with_passed_qa,
        coalesce(z.handlings, 0) as zd_handlings,
        z.csat_total as zd_csat_total,
        z.avg_csat_score as zd_avg_csat_score,
        z.qa_score_total as zd_qa_score_total,
        z.avg_qa_score as zd_avg_qa_score,
        coalesce(j.issues_touched, 0) as jira_issues_touched,
        coalesce(j.issues_assigned, 0) as jira_issues_assigned,
        coalesce(j.issues_finally_resolved, 0) as jira_issues_finally_resolved,
        coalesce(j.handlings, 0) as jira_handlings,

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
)

select *
from final
