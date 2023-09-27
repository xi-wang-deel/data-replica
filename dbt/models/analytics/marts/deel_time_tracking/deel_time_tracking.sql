-- deel_time_tracking.sql

{{
  config(
    materialized = 'table',
    unique_key = '',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_time_tracking',
    tags = ['hourly']
  )
}}

select
          shift_id
        , time_sheet_id
        , shift_start_at
        , shift_end_at
        , shift_description
        , shift_type
        , shift_total_hours
        , shift_total_break
        , shift_worked_hours
        , shift_approval_due_date
        , time_sheet_status
        , payroll_event_id
        , payroll_event_created_at
        , cycle_start_date
        , cycle_end_date
        , cycle_lock_at
        , cycle_rank
        , days_in_cycle
        , weekdays_in_cycle
        , submission_cut_off_date
        , contract_oid
        , employee_contract_id
        , contract_type
        , contract_country
        , is_hourly
        , contract_hourly_rate
        , name
        , invited_client_email
        , client_profile_id
        , contract_status
        , contract_id
        , admin_dash_link
        , invited_contractor_email
        , work_hours_per_week
from {{ ref('int_deel_time_tracking') }}
