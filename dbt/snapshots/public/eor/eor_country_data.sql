{% snapshot eor_country_data_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'country_data_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select
    id as country_data_id,
    country as country_code,
    standard_work_days_hours as standard_day_work_hours,
    max_day_work_hours,
    standard_work_week_days as standard_week_work_days,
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
    updated_at,
    deleted_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'eor_country_data') }}

{% endsnapshot %}

