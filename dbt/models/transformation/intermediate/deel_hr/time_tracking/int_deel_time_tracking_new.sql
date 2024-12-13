-- int_deel_time_tracking_new.sql

-- Refactor Notice:
-- This model, `int_deel_time_tracking_new`, is part of a refactoring effort. It temporarily
-- replaces the legacy `int_deel_time_tracking` model. Once it's confirmed that the
-- original model can be deprecated, we will remove the old model, update dependencies
-- accordingly, and rename this model by removing the '_new' suffix to maintain the 
-- standard naming convention. This step ensures minimal disruption and maintains
-- data integrity during the transition period.


{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

-- NOTE: commenting out payroll data for now

/*
with payroll_events as (
    select
        pe.contract_oid,
        pe.payroll_event_id,
        pe.created_at as payroll_event_created_at,
        pe.cycle_start_date,
        pe.cycle_end_date,
        pe.cycle_lock_at,
        datediff(day, pe.cycle_start_date, pe.cycle_end_date) as days_in_cycle,
        {{ datediff_hours_excluding_weekends('pe.cycle_start_date', 'pe.cycle_end_date') }} / 24 as weekdays_in_cycle,
        dateadd(day, 1, pe.cycle_end_date) as submission_cut_off_date
    from
        {{ ref('int_deel_employment_payroll_events_joined') }} as pe
),
*/

with contract_had_a_shift_submission_in_the_last_month as (
    select
        contract_id,
        datediff(day, max(shift_created_at), current_date) <= 31 as has_shift_in_last_month
    from {{ ref('stg_deel_time_tracking__shifts') }}
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['contracts.contract_oid', 'shifts.shift_id', 'schedules.schedule_id']) }} as deel_time_tracking_id,
        contracts.internal_contract_id,
        contracts.contract_oid,
        contracts.employee_contract_id,
        contracts.legal_entity_id as contract_legal_entity_id,
        contracts.contract_hourly_rate,
        contracts.is_hourly as is_contract_hourly,
        contracts.contract_country,
        contracts.contract_type,
        contracts.created_at as contract_created_at,
        shifts.shift_id,
        shifts.shift_created_at,
        shifts.shift_last_update_at,
        shifts.shift_description,
        shifts.shift_type,
        shifts.shift_total_hours,
        shifts.shift_total_break,
        shifts.shift_worked_hours,
        shifts.shift_start_at,
        shifts.shift_end_at,
        shifts.hourly_report_id,
        shifts.approval_request_id,
        shifts.submit_type as shift_submit_type,
        shifts.calculated_payment as shift_calculated_payment,
        shifts.is_half_day as shift_is_half_day,
        shifts.shift_date_utc_start_at,
        schedules.organization_id as schedule_organization_id,
        schedules.employment_type as schedule_employment_type,
        schedules.name as schedule_name,
        schedules.work_hours_per_week,
        schedules.daily_break_hours,
        schedules.is_default as is_schedule_default,
        schedules.created_at as schedule_created_at,
        schedules.has_start_end_time as schedule_has_start_end_time,
        schedules.has_work_duration as schedule_has_work_duration,
        schedules.has_working_dates as schedule_has_working_dates,
        schedules.is_salaried_eor_employee,
        schedules.is_salaried_direct_employee_payroll,
        schedules.is_hourly_direct_employee_payroll,
        schedules.is_hourly_eor_employee,
        schedules.schedule_id,
        shift_in_last_month.has_shift_in_last_month
        /*
        pe.payroll_event_id,
        pe.days_in_cycle,
        pe.cycle_start_date,
        pe.payroll_event_created_at,
        pe.cycle_lock_at,
        pe.cycle_end_date,
        pe.submission_cut_off_date,
        pe.weekdays_in_cycle
        */
    from
        {{ ref('stg_deel_time_tracking__contracts') }} as contracts
        left join {{ ref('stg_deel_time_tracking__shifts') }} as shifts
            on contracts.contract_oid = shifts.contract_id
        left join {{ ref('stg_deel_time_tracking__schedules') }} as schedules
            on contracts.schedule_id = schedules.schedule_id
        left join contract_had_a_shift_submission_in_the_last_month as shift_in_last_month
            on contracts.contract_oid = shift_in_last_month.contract_id
-- left join payroll_events as pe
--     on ttc.contract_oid = pe.contract_oid
)

select * from final
