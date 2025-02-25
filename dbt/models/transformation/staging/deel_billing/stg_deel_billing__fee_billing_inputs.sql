-- stg_deel_billing__fee_billing_inputs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_billing',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as fee_billing_input_id,
        idempotency_key,
        fee_billing_period_id,
        fee_billing_invoice_id,

        -- Strings
        input_type,

        -- Numerics
        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from
        {{ source('deel_billing', 'fee_billing_inputs') }}
    where
        _fivetran_deleted = false
        and deleted_at is null

)

select *
from final
