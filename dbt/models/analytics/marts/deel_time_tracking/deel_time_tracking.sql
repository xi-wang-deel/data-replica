-- deel_time_tracking.sql

{{
  config(
    materialized = 'table',
    unique_key = 'shift_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_time_tracking',
    tags = ['hourly']
  )
}}

with final as (
    select
        --IDS
        shift_id,
        time_sheet_id,
        payroll_event_id,
        contract_oid,
        employee_contract_id,
        client_profile_id,
        contract_id,
        client_team_id,
        -- Strings
        shift_description,
        shift_type,
        time_sheet_status,
        contract_type,
        contract_country,
        name,
        invited_client_email,
        --Numerics
        shift_total_hours,
        shift_total_break,
        shift_worked_hours,
        cycle_rank,
        days_in_cycle,
        weekdays_in_cycle,
        contract_hourly_rate,
        contract_status,
        admin_dash_link,
        invited_contractor_email,
        work_hours_per_week,
        -- Booleans
        is_hourly,
        --Date
        shift_created_at,
        shift_approval_due_date,
        cycle_start_date,
        cycle_end_date,
        submission_cut_off_date,
        --Timestamps
        shift_start_at,
        shift_end_at,
        payroll_event_created_at,
        cycle_lock_at,
        contract_created_at
    from {{ ref('int_deel_time_tracking') }}
)

select *
from final


