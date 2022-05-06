{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    country_data_id,
    country_code,
    standard_day_work_hours,
    max_day_work_hours,
    standard_week_work_days,
    max_week_work_days,
    min_sick_days,
    max_sick_days,
    min_probation,
    max_probation,
    insurance_fee,
    onboarding_time_frame,
    country_owner_email,
    hiring_guide_country_name,
    min_holiday,
    max_holidays_yearly_rollover,
    min_salary,
    max_salary,
    start_date_buffer,
    created_at,
    updated_at

from
    {{ active_snapshot('eor_country_data_snapshot') }}

