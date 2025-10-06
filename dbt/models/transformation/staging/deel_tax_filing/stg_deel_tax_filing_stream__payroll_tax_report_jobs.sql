-- stg_deel_tax_filing_stream__payroll_tax_report_jobs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_tax_filing_stream',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payroll_tax_report_job_id,

        -- Strings
        report_url,
        status,
        vendor,

        -- Numerics
        total_tax_amount,
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        flow_published_at

        -- Semi-structured data

    from {{ source('deel_tax_filing_stream', 'payroll_tax_report_jobs') }}
    where "_meta/op" != 'd'
)

select *
from final
