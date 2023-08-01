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
        to_date(cycle_start_date) as cycle_start_date,
        payroll_submission_date,
        payroll_processing_date,
        payroll_approval_date,
        payroll_funding_date,
        payment_receipt_date,
        payslips_published_date,
        pay_date,


        -- Timestamps
        created_at,
        updated_at
        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_calendar') }}
    where _fivetran_deleted = false
)

select *
from final
