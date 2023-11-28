-- stg_deel_public__eor_final_payments.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- Primary Key
        id as eor_final_payment_id,

        -- IDs
        eor_contract_id,
        cycle_id,
        payroll_id,

        -- Strings
        invoice_type,

        -- Dates
        payroll_start,
        payroll_end,
        cycle_start,
        cycle_end,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'eor_final_payments') }}
    where _fivetran_deleted = false
)


select *
from final
