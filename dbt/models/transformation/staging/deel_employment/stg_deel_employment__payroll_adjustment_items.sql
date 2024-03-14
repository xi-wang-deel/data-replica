-- stg_deel_employment__payroll_adjustment_items.sql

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
        id as payroll_adjustment_item_id,
        employment_id,
        payroll_tax_adjustment_id as payroll_adjustment_id,
        tax_id,

        -- Strings
        -- Numerics
        tax_amount,
        tax_rate,
        gross_wages,
        subject_wages_without_limit,
        taxable_wages
        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ source('deel_employment', 'payroll_tax_adjustment_items') }}
    where
        _fivetran_deleted = false
)

select *
from final
