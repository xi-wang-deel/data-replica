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
        created_at::timestamp_ntz as liability_report_created_at,
        updated_at::timestamp_ntz as liability_report_updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'deel_liabilities_reports') }}
    where "_meta/op" != 'd'
)

select *
from final
