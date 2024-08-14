-- stg_deel_employment__deel_liabilities_reports.sql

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
        id as deel_liability_report_id,
        payroll_event_id,
        payroll_package_id::string as payroll_package_id,

        -- Strings
        payroll_event_version,

        -- Numerics
        -- Booleans
        -- Dates
        -- Timestamps
        created_at as liability_report_created_at,
        updated_at as liability_report_updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'deel_liabilities_reports') }}
    where _fivetran_deleted = false
)

select *
from final
