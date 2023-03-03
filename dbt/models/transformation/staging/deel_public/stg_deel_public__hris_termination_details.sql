{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

select
    -- IDs
    id as termination_id,

    --removing hris as it seems that the data is both HRIS and GP
    hris_profile_id as profile_id,
    hris_termination_reason_id as termination_reason_id,
    responsibility_assignee,
    executed_by,
    contract_id,
    agent_profile_id,

    -- Strings
    additional_details,
    status,
    type,
    state,
    payroll_type,

    -- Numerics
    confirmed_vacation_days_used,

    -- Booleans
    is_voluntary,
    confirmed_client_notification,

    -- Dates

    -- Timestamps
    effective_from,
    creation_date as created_at,
    last_date_of_work,
    desired_end_date

    -- Semi-structured data

from {{ active_snapshot('deel_public__hris_termination_details_snapshot') }}
