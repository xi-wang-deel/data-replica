-- stg_deel_employment__payroll_calendar.sql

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
        id as payroll_calendar_id,
        payroll_settings_id,
        uploaded_by as uploaded_by_user_id,

        -- Strings

        -- Numerics
        index,
        tax_year,

        -- Booleans

        -- Dates
        cycle_start_date,
        payroll_submission_date::timestamp_ntz as payroll_submission_date,
        payroll_processing_date::timestamp_ntz as payroll_processing_date,
        payroll_approval_date::timestamp_ntz as payroll_approval_date,
        payroll_funding_date::timestamp_ntz as payroll_funding_date,
        payment_receipt_date::timestamp_ntz as payment_receipt_date,
        payslips_published_date::timestamp_ntz as payslips_published_date,
        pay_date::timestamp_ntz as pay_date,


        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at
        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_calendar') }}
    where "_meta/op" != 'd'
)

select *
from final
