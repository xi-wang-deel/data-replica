{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select

    ticket_id,
    field_name,
    updated,
    updated_half_interval,
    value,
    root_cause,
    deel_advance_root_cause,
    is_update_active,
    case
        when root_cause ilike 'payments%' then 'Payments'
        when root_cause ilike 'integrations%' then 'Integrations'
        when root_cause ilike 'contractor_contracts%' then 'Contracts'
        when root_cause ilike 'eor%' then 'EOR'
        when root_cause ilike 'product%' then 'Home'
        when root_cause ilike 'account%' then 'Home'
        else 'other'
    end as root_cause_team,
    user_id,
    user_name,
    user_role,
    support_team_lead,
    group_name,
    group_updated_at,
    group_assigned,
    is_support_l1_group,
    new_status,
    previous_status,
    following_status,
    previous_user,
    previous_user_name,
    assigned_agent_id,
    assigned_agent,
    assigned_agent_team_lead,
    assigned_agent_role,
    assigned_agent_pod,
    assigned_agent_age,
    assigned_agent_cohort,
    agent_cohort_starting_flag,
    assigned_agent_cohort_flag,
    assigned_agent_timezone,
    custom_country,
    is_agent_support_l1_group,
    was_reopened,
    tag,
    reopened_by,
    created_at,
    time_handling,
    previous_status_update,
    following_status_update,
    user_comment_time,
    response_time,
    time_to_response_seconds,
    assignment_time,
    waiting_time_seconds,    ----time between assignment and response/status change
    time_from_assignment_to_status_change_seconds,
    requested_internal_help,
    internal_help_request_type,
    is_last_daily_status,
    days_since_created
    -- IDs


    -- Strings


    -- Numerics


    -- Booleans


    -- Dates


    -- Timestamps


    -- Semi-structured data


from
     {{ ref('int_zendesk_support_deel__tickets_field_history') }}