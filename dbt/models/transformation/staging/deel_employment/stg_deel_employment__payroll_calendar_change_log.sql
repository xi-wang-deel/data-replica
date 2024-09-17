-- stg_deel_employment__payroll_calendar_change_log.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_calendar_change_log_id,
        payroll_settings_id,
        uploaded_by as uploader_id,

        -- Strings

        -- Numerics
        tax_year,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as calendar_uploaded_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_calendar_change_log') }}
    where _fivetran_deleted = false
)

select *
from final
