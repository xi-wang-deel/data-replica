-- stg_deel_time_tracking__schedules

{{ config(
    materialized = 'view',
    schema = 'deel_time_tracking',
    tags = ['hourly']
) }}


with final as (
    select
        -- IDs
        id as schedule_id,
        public_id,
        organization_id,
        original_schedule_id,

        -- Strings
        employment_type,
        name,

        -- Numerics
        work_hours_per_week,
        daily_break_hours,

        -- Booleans
        readonly,
        is_default,
        config['haveStartEndTime']::varchar as has_start_end_time,
        config['haveWorkDuration']::varchar as has_work_duration,
        config['haveWorkingDates']::varchar as has_working_dates,
        array_contains('SALARIED_EOR_EMPLOYEE'::variant, worker_types) as is_salaried_eor_employee,
        array_contains('SALARIED_DIRECT_EMPLOYEE_PAYROLL'::variant, worker_types) as is_salaried_direct_employee_payroll,
        array_contains('HOURLY_DIRECT_EMPLOYEE_PAYROLL'::variant, worker_types) as is_hourly_direct_employee_payroll,
        array_contains('HOURLY_EOR_EMPLOYEE'::variant, worker_types) as is_hourly_eor_employee,

        -- Timestamps
        flow_published_at::timestamp_tz as _fivetran_synced,
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_time_tracking_stream', 'schedules') }}
    where
        "_meta/op" != 'd'
)

select *
from final
