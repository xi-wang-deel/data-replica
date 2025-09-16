-- stg_deel_employment_stream__payroll_tax_report_jobs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment_stream',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_tax_report_job_id,
        payroll_tax_event_id,
        reported_by_profile_id,

        -- Strings
        status,
        type,
        vendor,
        period,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        reported_at,
        flow_published_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_tax_report_jobs') }}
    where "_meta/op" != 'd'
)

select *
from final
