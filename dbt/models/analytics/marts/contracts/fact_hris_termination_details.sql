{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly']
  )
}}

select
    -- IDs
    t.termination_id,
    t.profile_id,
    t.termination_reason_id,
    t.responsibility_assignee,
    t.executed_by,
    t.contract_id,
    t.agent_profile_id,

    -- Strings
    t.additional_details,
    t.status,
    t.type,
    t.state,
    t.payroll_type,

    -- Numerics
    t.confirmed_vacation_days_used,

    -- Booleans
    t.is_voluntary,
    t.confirmed_client_notification,

    -- Dates

    -- Timestamps
    t.effective_from,
    t.created_at,
    t.last_date_of_work,
    t.desired_end_date

    -- Semi-structured data

from {{ ref('int_hris_termination_details') }} as t
