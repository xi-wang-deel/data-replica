-- stg_deel_employment__payroll_taxes.sql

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
        id as payroll_tax_id,
        employment_payroll_event_id,
        entity_tax_id,
        tax_id,
        entity_registration_id,

        -- Strings
        -- Numerics
        tax_amount,
        tax_ytd_amount,
        tax_qtd_amount,
        tax_rate,
        gross_wages,
        subject_wages_without_limit,
        taxable_wages,

        -- Booleans
        is_resident,

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_employment', 'payroll_taxes') }}
    where
        _fivetran_deleted = false
)

select *
from final
