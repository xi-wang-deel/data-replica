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
        try_to_number(gross_wages::varchar) as gross_wages,
        try_to_number(subject_wages_without_limit::varchar) as subject_wages_without_limit,
        try_to_number(taxable_wages::varchar) as taxable_wages,

        -- Booleans
        is_resident,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'payroll_taxes') }}
    where
        "_meta/op" != 'd'
)

select *
from final
