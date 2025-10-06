-- stg_deel_tax_filing_stream__omitted_payroll_event_logs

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
        id as omitted_payroll_event_logs_id,
        payroll_event_id,
        payroll_tax_report_job_id,

        -- Strings
        reason::varchar as reason,
        vendor,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        flow_published_at

        -- Semi-structured data

    from {{ source('deel_tax_filing_stream', 'omitted_payroll_event_logs') }}
    where "_meta/op" != 'd'
)

select *
from final