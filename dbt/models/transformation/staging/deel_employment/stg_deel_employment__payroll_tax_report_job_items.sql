--stg_deel_employment__payroll_tax_report_job_items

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
        id::string as payroll_tax_report_job_item_id,
        payroll_tax_report_job_id,
        payroll_reconciliation_id,
        tax_id,
        payroll_event_id,
        legal_entity_id,
        legal_entity_public_id,

        -- Strings
        status as tax_report_status,
        vendor,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(data) as data,
        parse_json(original_data) as original_data

    from {{ source('deel_employment_stream', 'payroll_tax_report_job_items') }}
    where
        "_meta/op" != 'd'
)

select *
from final
