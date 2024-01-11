--zendesk_support_deel__tickets_field_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with ticket_field_history as (
    select *
    from {{ ref('int_zendesk_support_deel__tickets_field_history') }}
),

ticket_sla_metrics as (
    select *
    from {{ ref('int_zendesk_support_deel__slas') }}
),

incremental_count_of_cx_distinct_assignees as (
    select
        t.ticket_id,
        t.field_name,
        t.updated,
        t.value,
        row_number() over (partition by t.ticket_id, t.value order by t.updated asc) as number_of_distinct_assignees,
        iff(t.group_assigned in (
            'Support L1', 'Norah', 'People', 'Payments', 'Platform', 'People Emails and Jira',
            'People Emails and Jira - Priority', 'Payments Emails and Jira',
            'Payments Emails and Jira - Priority', 'Platform Emails and Jira',
            'Platform Emails and Jira - Priority'
        ), row_number() over (partition by t.ticket_id, t.value order by t.updated asc), null) as number_of_cx_distinct_assignees
    from ticket_field_history as t
    where
        t.field_name = 'assignee_id'
        and t.value is not null
    order by t.updated asc
)

select

    t.ticket_id,
    t.field_name,
    t.updated,
    t.updated_half_interval,
    t.value,
    t.root_cause,
    t.deel_advance_root_cause,
    t.is_update_active,
    case
        when t.root_cause ilike 'payments%' then 'Payments'
        when t.root_cause ilike 'integrations%' then 'Integrations'
        when t.root_cause ilike 'contractor_contracts%' then 'Contracts'
        when t.root_cause ilike 'eor%' then 'EOR'
        when t.root_cause ilike 'product%' then 'Home'
        when t.root_cause ilike 'account%' then 'Home'
        else 'other'
    end as root_cause_team,
    t.user_id,
    t.user_name,
    t.user_role,
    t.support_team_lead,
    t.group_name,
    t.group_updated_at,
    t.group_assigned,
    t.group_assigned_category,
    t.is_support_l1_group,
    t.new_status,
    t.previous_status,
    t.following_status,
    t.previous_user,
    t.previous_user_name,
    t.assigned_agent_id,
    t.assigned_agent,
    t.assigned_agent_team_lead,
    t.assigned_agent_role,
    t.assigned_agent_pod,
    t.assigned_agent_age,
    t.assigned_agent_cohort,
    t.agent_cohort_starting_flag,
    t.assigned_agent_cohort_flag,
    t.assigned_agent_timezone,
    t.custom_country,
    t.is_agent_support_l1_group,
    t.was_reopened,
    t.tag,
    t.reopened_by,
    t.created_at,
    t.time_handling,
    t.previous_status_update,
    t.following_status_update,
    t.user_comment_time,
    t.response_time,
    t.time_to_response_seconds,
    t.assignment_time,
    t.waiting_time_seconds,    ----time between assignment and response/status change
    t.time_from_assignment_to_status_change_seconds,
    t.requested_internal_help,
    t.internal_help_request_type,
    t.is_last_daily_status,
    t.days_since_created,
    iff(
        t.field_name = 'assignee_id' and t.value is not null,
        count(ica.number_of_distinct_assignees) over (partition by ica.ticket_id order by ica.updated asc),
        null
    ) as incremental_count_assignees,
    iff(
        t.field_name = 'assignee_id' and t.value is not null,
        count(ica.number_of_cx_distinct_assignees) over (partition by ica.ticket_id order by ica.updated asc),
        null
    ) as incremental_count_cx_assignees,
    iff(
        ica.number_of_cx_distinct_assignees = 1,
        sum(ica.number_of_cx_distinct_assignees) over (partition by ica.ticket_id, ica.number_of_cx_distinct_assignees = 1 order by ica.updated asc),
        null
    ) as incremental_count_distinct_cx_assignees,
    s.sla_name,
    s.sla_breached_at

    -- IDs


    -- Strings


    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
    ticket_field_history as t
    left join incremental_count_of_cx_distinct_assignees as ica
        on
            t.ticket_id = ica.ticket_id
            and t.updated = ica.updated
            and t.value = ica.value
    left join ticket_sla_metrics as s
        on
            t.ticket_id = s.ticket_id
            and t.field_name = s.metric
            and t.updated >= (s.sla_applied_at - interval '5 second')
