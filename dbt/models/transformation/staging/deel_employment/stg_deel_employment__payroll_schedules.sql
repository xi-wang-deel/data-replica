-- stg_deel_employment__payroll_schedules.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_schedule_id,
        payroll_settings_id,

        -- Strings
        lock_month,
        pay_month,

        -- Numerics
        start_day_in_month,
        end_day_in_month,
        lock_day_in_month,
        pay_day_in_month,
        pay_date_offset_from_end,
        index,


        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        _record_merged_at::timestamp_tz as _fivetran_synced

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_schedules') }}
    where "_meta/op" != 'd'
)

select *
from final
