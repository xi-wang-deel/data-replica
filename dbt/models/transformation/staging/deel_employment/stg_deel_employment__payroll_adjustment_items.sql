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
        try_to_number(gross_wages::varchar) as gross_wages,
        try_to_number(subject_wages_without_limit::varchar) as subject_wages_without_limit,
        try_to_number(taxable_wages::varchar) as taxable_wages
        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from {{ source('deel_employment_stream', 'payroll_tax_adjustment_items') }}
    where
        "_meta/op" != 'd'
)

select *
from final
