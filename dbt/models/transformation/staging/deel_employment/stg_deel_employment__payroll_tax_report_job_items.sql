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
        created_at,
        updated_at,

        -- Semi-structured data
        data,
        original_data

    from {{ source('deel_employment', 'payroll_tax_report_job_items') }}
    where
      _fivetran_deleted = false
)

select *
from  final