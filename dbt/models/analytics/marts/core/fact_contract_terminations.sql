--  fact_contract_terminations.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['hourly'],
  )
}}

with final as (
    select

        -- Primary Key
        termination_id,

        -- ID's
        contract_id,
        termination_reason_id,
        organization_id,
        ic_termination_initiated_by_profile_id,
        ic_termination_letter_id,
        ic_termination_letter_file_id,
        hris_termination_responsibility_assignee,
        hris_termination_executed_by,
        hris_termination_agent_profile_id,
        hris_termination_icp_profile_id,

        -- Strings
        contract_type_main,
        termination_reason,
        termination_impact,
        termination_type,
        termination_description,
        ic_termination_frequency,
        ic_termination_initiated_by_side,
        ic_termination_cancel_signature_reason,
        ic_termination_signature_requirement_type,
        hris_termination_status,
        hris_termination_additional_details,
        hris_termination_state,
        hris_termination_payroll_type,
        hris_termination_severance_state,
        hris_termination_severance_type,
        hris_termination_severance_time_unit,
        hris_termination_severance_currency,
        hris_confirmed_timeoff_unit,

        -- Numerics
        hris_termination_severance_amount,
        hris_termination_confirmed_vacation_days_used,
        hris_termination_confirmed_vacation_days_to_be_paid_out,
        hris_termination_total_processing_minutes,
        hris_termination_minutes_to_submit_termination_request,
        hris_confirmed_timeoff_value_to_be_paid_out,

        -- Booleans
        is_termination_executed,
        is_termination_addressable,
        ic_is_termination_letter_signed,
        hris_termination_is_voluntary,
        hris_termination_confirmed_client_notification,
        hris_termination_is_termination_marked_open,
        hris_termination_is_vacation_days_confirmed_with_client,
        hris_termination_is_severance_confirmed_with_icp,
        hris_termination_is_end_date_confirmed_with_client,
        hris_is_auto_approved,

        -- Dates
        termination_end_date,
        termination_desired_end_date,
        hris_termination_last_date_of_work,

        -- Timestamps
        termination_created_at,
        termination_updated_at,
        ic_termination_letter_client_signed_at,
        ic_termination_letter_worker_signed_at,
        ic_termination_letter_signed_at,
        ic_termination_letter_created_at,
        hris_termination_client_confirmed_at,
        hris_termination_prm_confirmed_at

    from {{ ref('int_contract_terminations') }}
)

select *
from final
