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
    cd.created_at,
    cd.updated_at

from
    {{ active_snapshot('eor_country_data_snapshot') }} cd
left join {{ source('deel_public', 'employee_onboarding_steps_durations') }} sd on sd.country = cd.country_code

