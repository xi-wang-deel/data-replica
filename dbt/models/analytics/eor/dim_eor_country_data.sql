{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    cd.country_data_id,
    cd.country_code,
    cd.standard_day_work_hours,
    cd.max_day_work_hours,
    cd.standard_week_work_days,
    cd.max_week_work_days,
    cd.min_sick_days,
    cd.max_sick_days,
    cd.min_probation,
    cd.max_probation,
    cd.insurance_fee,
    cd.onboarding_time_frame,
    sd.country_owner_email,
    cd.hiring_guide_country_name,
    cd.min_holiday,
    cd.max_holidays_yearly_rollover,
    cd.min_salary,
    cd.max_salary,
    cd.start_date_buffer,
    cd.expected_registration_date_rule_type,
    cd.expected_registration_date_offset_in_days,
    cd.min_part_time_probation,
    cd.max_part_time_probation,
    cd.vat_percentage,
    cd.min_part_time_holiday,
    cd.maximum_limitation,
    cd.min_part_time_holiday_type,
    cd.definite_contract,
    cd.adjustments_information_box,
    cd.is_change_request_limited_to_vacations,
    cd.holidays_rollover_type,
    cd.is_active,
    cd.is_reduction_allowed,
    cd.created_at,
    cd.updated_at

from
    {{ active_snapshot('eor_country_data_snapshot') }} cd
left join {{ source('deel_public', 'employee_onboarding_steps_durations') }} sd on sd.country = cd.country_code

