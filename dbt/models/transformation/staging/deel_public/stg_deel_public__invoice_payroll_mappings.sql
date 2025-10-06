-- stg_deel_public__invoice_payroll_mappings

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as invoice_payroll_mapping_id,
        payroll_event_id,
        invoice_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

        -- Other

    from {{ source('deel_public', 'invoice_payroll_mappings') }}
    where _fivetran_deleted = false
)

select *
from final
