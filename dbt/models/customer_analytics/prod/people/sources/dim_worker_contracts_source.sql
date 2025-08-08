-- dim_worker_contracts_source.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_people',
    tags = ['ddd', 'ddd_source'],
    enabled = False
    )
}}

with final as (
    select
        contract_oid as contract_id,
        hris_employment_id,
        deel_people_id,
        organization_uuid as organization_id,
        legal_entity_id,
        group_id,
        user_id,
        worker_id,
        contract_name,
        job_title,
        seniority_level,
        contract_scope,
        contract_country_code,
        contract_state,
        group_name,
        contract_type,
        contract_category,
        status,
        worker_status,
        background_check_status,
        pdf,
        description,
        payroll_department,
        payroll_division,
        compensation_currency,
        compensation_scale,
        compensation_rate,
        annualized_compensation_estimated,
        number_of_onboarding_reminders_sent,
        termination_notice_days,
        remaining_days_until_final_payment,
        is_primary_employment,
        is_hourly_compensation,
        is_contract_active,
        has_withdrawal_or_payment_method,
        has_performed_withdrawal,
        first_work_date,
        on_deel_at,
        termination_end_date,
        expected_end_date,
        actual_end_date,
        end_date,
        created_at,
        invite_sent_at,
        onboarding_due_date,
        next_payment_due_date,
        last_login_at,
        final_cycle_start_date,
        final_cycle_end_date,
        custom_fields
    from {{ ref('ddd_int_worker_contracts') }}
    where organization_id is not null

)

select *
from final
